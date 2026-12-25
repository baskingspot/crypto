//! Fast constant-time P-384 and P-521 arithmetic from crypto-notes note 000002.
//!
//! The C and shared assembly live under `src/fastp` and `src/asm`. The C
//! layer is the upstream implementation; symbol names in the assembly carry
//! the `baskingspot_fastp_` prefix. CPU feature bits come from
//! `baskingspot/arch` instead of the upstream `cpu.c`, and the 70 KiB work
//! area comes from a small static pool so callers do not need a large stack.

const std = @import("std");

const arch = @import("arch");

const cpu = @import("cpu.zig");

pub const compiled = cpu.aarch64_asm or cpu.x86_64_linux;

const Curve = extern struct { words: [41136]u64 };
const Work = extern struct { words: [8928]u64 };

const fp_ifma: u32 = 1;
const fp_mulx: u32 = 2;
const fp_a64: u32 = 4;
const fp_dit: u32 = 8;
const fp_sb: u32 = 16;
const fp_avx2: u32 = 32;
const fp_paced: u32 = 64;
const fp_wide: u32 = 128;
const fp_pairs: u32 = 256;
const fp_spaced: u32 = 512;
const fp_short: u32 = 1024;
const fp_sve2: u32 = 2048;
const fp_mixed: u32 = 8192;
const fp_tuned: u32 = 65536;
const fp_lanes: u32 = 262144;

extern fn fastp_init(
    curve: *Curve,
    work: *Work,
    bits: c_int,
    cpu_bits: c_uint,
) c_int;
extern fn fastp_public_key(
    curve: *const Curve,
    work: *Work,
    point: [*]u8,
    secret: [*]const u8,
) c_int;
extern fn fastp_ecdh(
    curve: *const Curve,
    work: *Work,
    shared: [*]u8,
    secret: [*]const u8,
    point: [*]const u8,
    seed: [*]const u8,
) c_int;
extern fn fastp_sign(
    curve: *const Curve,
    work: *Work,
    signature: [*]u8,
    secret: [*]const u8,
    nonce: [*]const u8,
    digest: [*]const u8,
    length: usize,
) c_int;
extern fn fastp_verify(
    curve: *const Curve,
    work: *Work,
    point: [*]const u8,
    digest: [*]const u8,
    length: usize,
    signature: [*]const u8,
) c_int;
extern fn fastp_check_point(
    curve: *const Curve,
    work: *Work,
    point: [*]const u8,
) c_int;

const work_slots = 8;
const WorkSlot = struct {
    work: Work align(64) = undefined,
    in_use: std.atomic.Value(u8) = .init(0),
};
var work_pool: [work_slots]WorkSlot = @splat(.{});

const WorkLease = struct {
    index: ?u8,
    work: *Work,

    fn release(self: WorkLease) void {
        if (self.index) |index| {
            work_pool[index].in_use.store(0, .release);
        } else {
            std.heap.page_allocator.destroy(self.work);
        }
    }
};

fn acquireWork() ?WorkLease {
    for (&work_pool, 0..) |*slot, index| {
        if (slot.in_use.cmpxchgStrong(0, 1, .acquire, .monotonic) == null) {
            return .{ .index = @intCast(index), .work = &slot.work };
        }
    }
    const work = std.heap.page_allocator.create(Work) catch return null;
    return .{ .index = null, .work = work };
}

const CurveState = struct {
    state: std.atomic.Value(u8) = .init(0),
    curve: Curve align(64) = undefined,
    init_work: Work align(64) = undefined,

    fn get(self: *CurveState, bits: c_int) ?*const Curve {
        while (true) {
            switch (self.state.load(.acquire)) {
                2 => return &self.curve,
                3 => return null,
                0 => {
                    if (self.state.cmpxchgStrong(0, 1, .acquire, .acquire) != null) {
                        std.atomic.spinLoopHint();
                        continue;
                    }
                    const rc = fastp_init(
                        &self.curve,
                        &self.init_work,
                        bits,
                        @intCast(cpuBits()),
                    );
                    self.state.store(if (rc == 0) 2 else 3, .release);
                    return if (rc == 0) &self.curve else null;
                },
                else => std.atomic.spinLoopHint(),
            }
        }
    }
};

var p384_state: CurveState = .{};
var p521_state: CurveState = .{};

/// Test-only CPU-feature override. Valgrind's synthetic CPUID has no ADX, so
/// memcheck would otherwise select only the portable C field on x86_64.
var test_cpu_bits: ?u32 = null;
pub fn setTestCpuBits(bits: ?u32) void {
    test_cpu_bits = bits;
}
pub fn resetTestCurveState() void {
    p384_state = .{};
    p521_state = .{};
}

fn ensureP384() ?*const Curve {
    return p384_state.get(384);
}

fn ensureP521() ?*const Curve {
    return p521_state.get(521);
}

fn cpuBits() u32 {
    if (test_cpu_bits) |bits| return bits;
    if (comptime !compiled) return 0;
    if (comptime cpu.x86_64_linux) return x86Bits();
    if (comptime cpu.aarch64_linux) return aarch64LinuxBits();
    if (comptime cpu.aarch64_macos) return aarch64MacBits();
    return 0;
}

fn x86Bits() u32 {
    const info = arch.x86_64.detect();
    if (!info.has(.avx)) return 0;
    if (!info.hasAll(&.{ .bmi, .bmi2, .adx, .avx2 })) return 0;

    var bits: u32 = fp_mulx;
    if (info.hasAll(&.{
        .avx512f,
        .avx512dq,
        .avx512bw,
        .avx512vl,
        .avx512ifma,
        .avx512vbmi2,
    })) bits |= fp_ifma | fp_tuned;

    // The upstream detection compares raw CPUID signature fields. Rebuild the
    // same fields from arch's decoded family and model.
    const ext_family: u32 = if (info.family >= 0xf) info.family - 0xf else 0;
    const base_family: u32 = if (info.family >= 0xf) 0xf else info.family;
    const ext_model: u32 = info.model >> 4;
    const base_model: u32 = info.model & 0xf;
    const signature4: u32 = (ext_family << 16) |
        (ext_model << 12) |
        (base_family << 4) |
        base_model;
    const signature16: u32 = (ext_family << 4) | ext_model;
    const signature20: u32 = ext_family;
    const amd = info.vendor == .amd;

    if (!amd and (bits & fp_ifma) != 0 and signature4 != 0x606a) bits |= fp_spaced;
    if (amd) bits |= fp_avx2;
    if (amd and signature20 >= 11) bits |= fp_wide;
    if (amd and signature16 >= 0x83) bits |= fp_tuned;
    if (amd and signature16 >= 0x83 and signature20 == 8) bits |= fp_pairs;
    if (signature4 == 0x5065) bits |= fp_tuned;
    if (signature4 == 0x806f) bits |= fp_paced;
    if (signature4 == 0xc06f) bits |= fp_mixed;
    if (signature4 == 0xa06d) bits |= fp_short;
    if (!info.has(.fma)) bits &= ~fp_tuned;
    return bits;
}

fn aarch64LinuxBits() u32 {
    const info = arch.aarch64.detect();
    const v1 = info.implementer == 0x41 and info.part == 0xd40;
    const v2 = info.implementer == 0x41 and info.part == 0xd4f and
        (info.sve_bytes orelse 0) == 16;
    const n3 = info.implementer == 0x41 and info.part == 0xd8e;
    var bits: u32 = fp_a64;
    if (v1 or v2 or n3) bits |= fp_tuned;
    if (v1 or v2) bits |= fp_lanes;
    if (info.has(.dit)) bits |= fp_dit | fp_pairs;
    if (info.has(.sb)) bits |= fp_sb;
    if (info.has(.sve) and info.has(.sve2)) bits |= fp_sve2;
    return bits;
}

fn aarch64MacBits() u32 {
    const info = arch.aarch64.detect();
    var bits: u32 = fp_a64;
    if (info.has(.dit)) bits |= fp_dit | fp_pairs | fp_tuned;
    if (info.has(.sme)) bits |= fp_wide;
    if (info.has(.sb)) bits |= fp_sb;
    return bits;
}

/// Fixed-base public key. `point` receives x followed by y, big-endian.
pub fn publicKey(secret: *const [48]u8, point: *[96]u8) bool {
    const curve = ensureP384() orelse return false;
    const lease = acquireWork() orelse return false;
    defer lease.release();
    return fastp_public_key(curve, lease.work, point, secret) == 0;
}

/// ECDH shared x-coordinate. `point` is x followed by y, without the SEC1 tag.
pub fn ecdh(
    secret: *const [48]u8,
    point: *const [96]u8,
    seed: *const [32]u8,
    shared: *[48]u8,
) bool {
    const curve = ensureP384() orelse return false;
    const lease = acquireWork() orelse return false;
    defer lease.release();
    return fastp_ecdh(curve, lease.work, shared, secret, point, seed) == 0;
}

/// ECDSA signing with a caller-supplied nonce. `signature` receives r || s.
pub fn sign(
    secret: *const [48]u8,
    nonce: *const [48]u8,
    digest: []const u8,
    signature: *[96]u8,
) bool {
    const curve = ensureP384() orelse return false;
    const lease = acquireWork() orelse return false;
    defer lease.release();
    return fastp_sign(
        curve,
        lease.work,
        signature,
        secret,
        nonce,
        digest.ptr,
        digest.len,
    ) == 0;
}

/// ECDSA verification. `point` is x followed by y; `signature` is r || s.
pub fn verify(
    point: *const [96]u8,
    digest: []const u8,
    signature: *const [96]u8,
) bool {
    const curve = ensureP384() orelse return false;
    const lease = acquireWork() orelse return false;
    defer lease.release();
    return fastp_verify(
        curve,
        lease.work,
        point,
        digest.ptr,
        digest.len,
        signature,
    ) == 0;
}

/// Whether the P-521 curve structure initialized successfully.
pub fn p521Available() bool {
    return ensureP521() != null;
}

/// P-521 fixed-base public key. `point` receives x followed by y.
pub fn p521PublicKey(
    secret: *const [66]u8,
    point: *[132]u8,
) error{LibcryptoFailed}!bool {
    const curve = ensureP521() orelse return error.LibcryptoFailed;
    const lease = acquireWork() orelse return error.LibcryptoFailed;
    defer lease.release();
    return fastp_public_key(curve, lease.work, point, secret) == 0;
}

/// P-521 ECDH shared x-coordinate. `point` is x followed by y.
pub fn p521Ecdh(
    secret: *const [66]u8,
    point: *const [132]u8,
    seed: *const [32]u8,
    shared: *[66]u8,
) error{LibcryptoFailed}!bool {
    const curve = ensureP521() orelse return error.LibcryptoFailed;
    const lease = acquireWork() orelse return error.LibcryptoFailed;
    defer lease.release();
    return fastp_ecdh(curve, lease.work, shared, secret, point, seed) == 0;
}

/// P-521 ECDSA signing with a caller-supplied nonce. `signature` receives r || s.
pub fn p521Sign(
    secret: *const [66]u8,
    nonce: *const [66]u8,
    digest: []const u8,
    signature: *[132]u8,
) error{LibcryptoFailed}!bool {
    const curve = ensureP521() orelse return error.LibcryptoFailed;
    const lease = acquireWork() orelse return error.LibcryptoFailed;
    defer lease.release();
    return fastp_sign(
        curve,
        lease.work,
        signature,
        secret,
        nonce,
        digest.ptr,
        digest.len,
    ) == 0;
}

/// P-521 ECDSA verification. `point` is x followed by y; `signature` is r || s.
pub fn p521Verify(
    point: *const [132]u8,
    digest: []const u8,
    signature: *const [132]u8,
) error{LibcryptoFailed}!bool {
    const curve = ensureP521() orelse return error.LibcryptoFailed;
    const lease = acquireWork() orelse return error.LibcryptoFailed;
    defer lease.release();
    return fastp_verify(
        curve,
        lease.work,
        point,
        digest.ptr,
        digest.len,
        signature,
    ) == 0;
}

/// Whether `point` is a valid affine P-521 point (x followed by y).
pub fn p521CheckPoint(point: *const [132]u8) error{LibcryptoFailed}!bool {
    const curve = ensureP521() orelse return error.LibcryptoFailed;
    const lease = acquireWork() orelse return error.LibcryptoFailed;
    defer lease.release();
    return fastp_check_point(curve, lease.work, point) == 0;
}
