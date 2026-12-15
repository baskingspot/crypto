//! Runtime CPU feature detection for native assembly kernels.
//!
//! Each hardware wrapper queries features lazily on first use and caches the
//! result in an atomic so the hot path only performs an acquire load.

const std = @import("std");
const atomic = std.atomic;
const elf = std.elf;
const linux = std.os.linux;
const builtin = @import("builtin");

pub const aarch64_linux = builtin.cpu.arch == .aarch64 and builtin.os.tag == .linux;
pub const aarch64_macos = builtin.cpu.arch == .aarch64 and builtin.os.tag == .macos;
pub const aarch64_asm = aarch64_linux or aarch64_macos;
pub const x86_64_linux = builtin.cpu.arch == .x86_64 and builtin.os.tag == .linux;

/// XCR0 bitmasks indicating OS-managed vector register state.
pub const xcr0_ymm: u64 = 0x6; // SSE + YMM
pub const xcr0_zmm: u64 = 0xe6; // SSE + YMM + opmask + ZMM_Hi256 + Hi16_ZMM

pub const CpuidLeaf = struct {
    eax: u32,
    ebx: u32,
    ecx: u32,
    edx: u32,
};

pub fn cpuid(leaf: u32, subleaf: u32) CpuidLeaf {
    var eax: u32 = undefined;
    var ebx: u32 = undefined;
    var ecx: u32 = undefined;
    var edx: u32 = undefined;
    asm volatile ("cpuid"
        : [_] "={eax}" (eax),
          [_] "={ebx}" (ebx),
          [_] "={ecx}" (ecx),
          [_] "={edx}" (edx),
        : [_] "{eax}" (leaf),
          [_] "{ecx}" (subleaf),
    );
    return .{ .eax = eax, .ebx = ebx, .ecx = ecx, .edx = edx };
}

pub fn xgetbv0() u64 {
    var eax: u32 = undefined;
    var edx: u32 = undefined;
    asm volatile ("xgetbv"
        : [eax] "={eax}" (eax),
          [edx] "={edx}" (edx),
        : [xcr] "{ecx}" (@as(u32, 0)),
    );
    return (@as(u64, edx) << 32) | eax;
}

/// True when CPUID leaf 0 identifies an AMD processor ("AuthenticAMD").
pub fn x86IsAmd() bool {
    const vendor = cpuid(0, 0);
    return vendor.ebx == 0x68747541 and
        vendor.edx == 0x69746e65 and
        vendor.ecx == 0x444d4163;
}

/// Linux `AT_HWCAP` bitmask on aarch64, reading through libc when linked or
/// walking the ELF auxiliary vector directly on freestanding/static builds.
pub fn armHwcap() usize {
    if (builtin.link_libc) return std.c.getauxval(elf.AT.HWCAP);
    const auxv = linux.elf_aux_maybe orelse return 0;
    var i: usize = 0;
    while (auxv[i].a_type != elf.AT.NULL) : (i += 1) {
        if (auxv[i].a_type == elf.AT.HWCAP) return auxv[i].a_un.a_val;
    }
    return 0;
}

/// Linux `AT_HWCAP2` bitmask on aarch64. SVE2 is reported here rather than in
/// `AT_HWCAP`; Darwin has no SVE2 userspace ABI and never queries this value.
pub fn armHwcap2() usize {
    if (builtin.link_libc) return std.c.getauxval(elf.AT.HWCAP2);
    const auxv = linux.elf_aux_maybe orelse return 0;
    var i: usize = 0;
    while (auxv[i].a_type != elf.AT.NULL) : (i += 1) {
        if (auxv[i].a_type == elf.AT.HWCAP2) return auxv[i].a_un.a_val;
    }
    return 0;
}

/// Query a boolean `hw.optional.*` sysctl on Darwin arm64.
fn darwinSysctlBool(name: [*:0]const u8) bool {
    var value: c_int = 0;
    var len: usize = @sizeOf(c_int);
    return std.c.sysctlbyname(name, &value, &len, null, 0) == 0 and value != 0;
}

/// True when the host supports ARMv8 AES and PMULL instructions.
pub fn aarch64HasAesPmull() bool {
    if (comptime aarch64_macos) {
        return darwinSysctlBool("hw.optional.arm.FEAT_AES") and
            darwinSysctlBool("hw.optional.arm.FEAT_PMULL");
    }
    if (comptime aarch64_linux) {
        const required = linux.HWCAP.AES | linux.HWCAP.PMULL;
        return armHwcap() & required == required;
    }
    return false;
}

/// True when the host supports ARMv8 Advanced SIMD (NEON).
pub fn aarch64HasNeon() bool {
    if (comptime aarch64_macos) return true;
    if (comptime aarch64_linux) return armHwcap() & linux.HWCAP.ASIMD != 0;
    return false;
}

/// True when Linux advertises SVE2 and its OS-managed vector state.
pub fn aarch64HasSve2() bool {
    if (comptime aarch64_linux) {
        return armHwcap2() & linux.HWCAP.@"2".SVE2 != 0;
    }
    return false;
}

/// True when the host supports ARMv8.2 SHA3/EOR3 instructions.
pub fn aarch64HasSha3() bool {
    if (comptime aarch64_macos) {
        return darwinSysctlBool("hw.optional.arm.FEAT_SHA3") or
            darwinSysctlBool("hw.optional.armv8_2_sha3");
    }
    if (comptime aarch64_linux) return armHwcap() & linux.HWCAP.SHA3 != 0;
    return false;
}

/// True when the host supports ARMv8.2 SHA-512 hardware instructions.
pub fn aarch64HasSha512() bool {
    if (comptime aarch64_macos) {
        return darwinSysctlBool("hw.optional.arm.FEAT_SHA512") or
            darwinSysctlBool("hw.optional.armv8_2_sha512");
    }
    if (comptime aarch64_linux) return armHwcap() & linux.HWCAP.SHA512 != 0;
    return false;
}

/// True when the host prefers s2n-bignum's wide-multiplier `_alt` X25519 kernels.
pub fn aarch64HasWideMultiplier() bool {
    // Apple Silicon M-series cores have high 64x64 multiplier throughput;
    // benchmarking on M-series shows `_alt` is ~29% faster than the generic kernel.
    if (comptime aarch64_macos) return true;
    if (comptime aarch64_linux) {
        // Match CRYPTO_is_ARMv8_wide_multiplier_capable(). MIDR_EL1 is readable
        // by userspace only when Linux advertises CPUID in AT_HWCAP.
        if (armHwcap() & (@as(usize, 1) << 11) == 0) return false;
        const midr = asm volatile ("mrs %[ret], MIDR_EL1"
            : [ret] "=r" (-> u64),
        );
        const implementer = @as(u8, @truncate(midr >> 24));
        const part = @as(u12, @truncate(midr >> 4));
        return implementer == 0x41 and (part == 0xd40 or part == 0xd4f or part == 0xd84);
    }
    return false;
}

/// Idempotent once-initialized boolean cache for runtime feature detection.
/// 0 is uninitialized, 1 is false, and 2 is true.
pub const FeatureCache = struct {
    state: atomic.Value(u8),

    pub const empty: FeatureCache = .{ .state = .init(0) };

    pub fn get(self: *FeatureCache, comptime detect: fn () bool) bool {
        switch (self.state.load(.acquire)) {
            1 => return false,
            2 => return true,
            else => {},
        }
        const enabled = detect();
        self.state.store(if (enabled) 2 else 1, .release);
        return enabled;
    }
};
