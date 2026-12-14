//! Runtime CPU feature detection for native Linux assembly kernels.
//!
//! Each hardware wrapper queries features lazily on first use and caches the
//! result in an atomic so the hot path only performs an acquire load.

const std = @import("std");
const atomic = std.atomic;
const elf = std.elf;
const linux = std.os.linux;
const builtin = @import("builtin");

pub const aarch64_linux = builtin.cpu.arch == .aarch64 and builtin.os.tag == .linux;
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
