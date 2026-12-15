//! AWS-LC p256-nistz point multiplication for P-256 ECDH, keygen, and ECDSA.
//!
//! Coordinates are four little-endian 64-bit limbs in the Montgomery domain,
//! matching std.crypto.ecc.P256's internal field representation. SEC1 parsing,
//! scalar range checks, and point validation stay in the native backend. The
//! assembly is used on aarch64 (Linux and macOS) and x86_64 Linux; every other
//! target keeps std's point multiplication.
//!
//! Derived from AWS-LC v5.14.0 (7821a7544c6dce1bb5fc927aa273d4ee7a536988),
//! crypto/fipsmodule/ec/p256-nistz.c. The variable-point driver uses a signed
//! five-bit window and a sixteen-entry table of Jacobian points. Its affine
//! conversion uses the same P-256 inversion addition chain as the reference.

const std = @import("std");
const crypto = std.crypto;
const P256 = crypto.ecc.P256;
const assert = std.debug.assert;
const mem = std.mem;
const testing = std.testing;

const stdx = @import("stdx");
const ct = stdx.ct;

const cpu = @import("cpu.zig");
const aarch64_asm = cpu.aarch64_asm;
const x86_64_linux = cpu.x86_64_linux;
const precomputed = @import("p256_nistz_table.zig");
const AffinePoint = precomputed.AffinePoint;

pub const compiled = aarch64_asm or x86_64_linux;

pub const FieldElement = [4]u64;
pub const Point = extern struct {
    x: FieldElement,
    y: FieldElement,
    z: FieldElement,
};

extern fn baskingspot_p256_nistz256_neg(
    res: *FieldElement,
    a: *const FieldElement,
) callconv(.c) void;
extern fn baskingspot_p256_nistz256_mul_mont(
    res: *FieldElement,
    a: *const FieldElement,
    b: *const FieldElement,
) callconv(.c) void;
extern fn baskingspot_p256_nistz256_sqr_mont(
    res: *FieldElement,
    a: *const FieldElement,
) callconv(.c) void;
extern fn baskingspot_p256_nistz256_select_w5(
    val: *Point,
    table: *const [16]Point,
    index: c_int,
) callconv(.c) void;
extern fn baskingspot_p256_nistz256_point_double(
    r: *Point,
    a: *const Point,
) callconv(.c) void;
extern fn baskingspot_p256_nistz256_point_add(
    r: *Point,
    a: *const Point,
    b: *const Point,
) callconv(.c) void;
extern fn baskingspot_p256_nistz256_select_w7(
    val: *AffinePoint,
    table: *const [64]AffinePoint,
    index: c_int,
) callconv(.c) void;
extern fn baskingspot_p256_nistz256_point_add_affine(
    r: *Point,
    a: *const Point,
    b: *const AffinePoint,
) callconv(.c) void;

// ziglint-ignore: Z006 — preserve the assembly's OpenSSL-derived symbol name.
extern var baskingspot_p256_ia32cap_P: [4]u32;

// 0 is uninitialized, 1 is being initialized, and 2 is ready. The assembly
// reads the capability vector only after an acquire load observes ready.
var x86_state: std.atomic.Value(u8) = .init(0);

fn initializeX86Capabilities() void {
    while (true) {
        switch (x86_state.load(.acquire)) {
            2 => return,
            0 => {
                if (x86_state.cmpxchgStrong(0, 1, .acquire, .acquire) != null) {
                    std.atomic.spinLoopHint();
                    continue;
                }

                const max_leaf = cpu.cpuid(0, 0).eax;
                const basic = if (max_leaf >= 1) cpu.cpuid(1, 0) else mem.zeroes(cpu.CpuidLeaf);
                var features = if (max_leaf >= 7) cpu.cpuid(7, 0).ebx else 0;

                // The AVX2 table selection uses YMM registers. BMI2/ADX point
                // arithmetic does not, but AWS-LC disables ADX without XSAVE
                // to avoid the Knights Landing path.
                const ymm_saved = basic.ecx & (1 << 27) != 0 and
                    cpu.xgetbv0() & cpu.xcr0_ymm == cpu.xcr0_ymm;
                if (!ymm_saved) features &= ~@as(u32, 1 << 5);
                if (basic.ecx & (1 << 26) == 0) features &= ~@as(u32, 1 << 19);

                baskingspot_p256_ia32cap_P[2] = features;
                x86_state.store(2, .release);
                return;
            },
            else => std.atomic.spinLoopHint(),
        }
    }
}

/// The baseline kernels need only the mandatory aarch64 NEON and x86_64 SSE2
/// states. x86_64 additionally initializes the vector used by the assembly's
/// AVX2 and BMI2/ADX runtime branches.
pub fn available() bool {
    if (comptime !compiled) return false;
    if (comptime x86_64_linux) initializeX86Capabilities();
    return true;
}

pub fn boothRecodeW5(in: u64) u64 {
    const s = ~((in >> 5) -% 1);
    var d = (1 << 6) -% in -% 1;
    d = (d & s) | (in & ~s);
    d = (d >> 1) + (d & 1);
    return (d << 1) + (s & 1);
}

pub fn boothRecodeW7(in: u64) u64 {
    const s = ~((in >> 7) -% 1);
    var d = (1 << 8) -% in -% 1;
    d = (d & s) | (in & ~s);
    d = (d >> 1) + (d & 1);
    return (d << 1) + (s & 1);
}

pub fn copyConditional(dst: *FieldElement, src: *const FieldElement, move: u64) void {
    const mask1 = @as(u64, 0) -% move;
    const mask2 = ~mask1;
    inline for (0..4) |i| dst[i] = (src[i] & mask1) ^ (dst[i] & mask2);
}

pub fn selectW5(out: *Point, table: *const [16]Point, wvalue: u64) void {
    baskingspot_p256_nistz256_select_w5(out, table, @intCast(wvalue >> 1));
}

pub fn selectW7(out: *AffinePoint, table: *const [64]AffinePoint, wvalue: u64) void {
    baskingspot_p256_nistz256_select_w7(out, table, @intCast(wvalue >> 1));
}

fn isNotZero(in: u64) u64 {
    return (in | (@as(u64, 0) -% in)) >> 63;
}

fn negateSelectedY(point: *Point, wvalue: u64) void {
    var tmp: FieldElement = undefined;
    baskingspot_p256_nistz256_neg(&tmp, &point.y);
    copyConditional(&point.y, &tmp, wvalue & 1);
}

fn windowedMul(point: P256, scalar: *const [32]u8) Point {
    var table: [16]Point align(64) = undefined;
    table[0] = .{
        .x = point.x.limbs,
        .y = point.y.limbs,
        .z = P256.Fe.one.limbs,
    };

    const double = baskingspot_p256_nistz256_point_double;
    const add = baskingspot_p256_nistz256_point_add;
    double(&table[1], &table[0]);
    add(&table[2], &table[1], &table[0]);
    double(&table[3], &table[1]);
    double(&table[5], &table[2]);
    double(&table[7], &table[3]);
    double(&table[11], &table[5]);
    add(&table[4], &table[3], &table[0]);
    add(&table[6], &table[5], &table[0]);
    add(&table[8], &table[7], &table[0]);
    add(&table[12], &table[11], &table[0]);
    double(&table[13], &table[6]);
    double(&table[9], &table[4]);
    add(&table[14], &table[13], &table[0]);
    add(&table[10], &table[9], &table[0]);
    double(&table[15], &table[7]);

    const little_endian = P256.Fe.orderSwap(scalar.*);
    var p_str: [33]u8 = @splat(0);
    @memcpy(p_str[0..32], &little_endian);
    defer crypto.secureZero(u8, &p_str);

    const mask: u64 = 0x3f;
    var r: Point align(32) = undefined;
    var h: Point align(32) = undefined;
    var index: usize = 255;
    var wvalue = (@as(u64, p_str[(index - 1) / 8]) >> @intCast((index - 1) % 8)) & mask;
    selectW5(&r, &table, boothRecodeW5(wvalue));

    while (index >= 5) {
        if (index != 255) {
            const off = (index - 1) / 8;
            wvalue = @as(u64, p_str[off]) | (@as(u64, p_str[off + 1]) << 8);
            wvalue = (wvalue >> @intCast((index - 1) % 8)) & mask;
            wvalue = boothRecodeW5(wvalue);
            selectW5(&h, &table, wvalue);
            negateSelectedY(&h, wvalue);
            add(&r, &r, &h);
        }

        index -= 5;
        inline for (0..5) |_| double(&r, &r);
    }

    wvalue = (@as(u64, p_str[0]) << 1) & mask;
    wvalue = boothRecodeW5(wvalue);
    selectW5(&h, &table, wvalue);
    negateSelectedY(&h, wvalue);
    add(&r, &r, &h);
    return r;
}

fn firstWvalueW7(index: *usize, p_str: *const [33]u8) u64 {
    index.* = 7;
    return boothRecodeW7((@as(u64, p_str[0]) << 1) & 0xff);
}

fn nextWvalueW7(index: *usize, p_str: *const [33]u8) u64 {
    const off = (index.* - 1) / 8;
    var wvalue = @as(u64, p_str[off]) | (@as(u64, p_str[off + 1]) << 8);
    wvalue = (wvalue >> @intCast((index.* - 1) % 8)) & 0xff;
    index.* += 7;
    return boothRecodeW7(wvalue);
}

/// Fixed-base multiplication for public-key generation and ECDSA signing.
/// ECDH uses windowedMul; verification uses the variable-time public driver.
fn pointMulBase(scalar: *const [32]u8) Point {
    const little_endian = P256.Fe.orderSwap(scalar.*);
    var p_str: [33]u8 = @splat(0);
    @memcpy(p_str[0..32], &little_endian);
    defer crypto.secureZero(u8, &p_str);

    var t: AffinePoint align(32) = undefined;
    var p: Point align(32) = undefined;
    var index: usize = 0;
    var wvalue = firstWvalueW7(&index, &p_str);
    selectW7(&t, &precomputed.precomputed[0], wvalue);

    baskingspot_p256_nistz256_neg(&p.z, &t.y);
    copyConditional(&t.y, &p.z, wvalue & 1);
    p.x = t.x;
    p.y = t.y;
    p.z = @splat(0);
    const one_mont: FieldElement = .{
        0x0000000000000001,
        0xffffffff00000000,
        0xffffffffffffffff,
        0x00000000fffffffe,
    };
    copyConditional(&p.z, &one_mont, isNotZero(wvalue >> 1));

    for (1..37) |i| {
        wvalue = nextWvalueW7(&index, &p_str);
        selectW7(&t, &precomputed.precomputed[i], wvalue);
        var neg_y: FieldElement align(32) = undefined;
        baskingspot_p256_nistz256_neg(&neg_y, &t.y);
        copyConditional(&t.y, &neg_y, wvalue & 1);
        baskingspot_p256_nistz256_point_add_affine(&p, &p, &t);
    }
    return p;
}

fn sqrMont(res: *FieldElement, a: *const FieldElement) void {
    baskingspot_p256_nistz256_sqr_mont(res, a);
}

fn mulMont(res: *FieldElement, a: *const FieldElement, b: *const FieldElement) void {
    baskingspot_p256_nistz256_mul_mont(res, a, b);
}

/// Set r to the inverse square of `in`, with input and output in the
/// Montgomery domain. This is the addition chain from p256-nistz.c.
fn inverseSquareMont(r: *FieldElement, in: *const FieldElement) void {
    var x2: FieldElement = undefined;
    var x3: FieldElement = undefined;
    var x6: FieldElement = undefined;
    var x12: FieldElement = undefined;
    var x15: FieldElement = undefined;
    var x30: FieldElement = undefined;
    var x32: FieldElement = undefined;

    sqrMont(&x2, in);
    mulMont(&x2, &x2, in);
    sqrMont(&x3, &x2);
    mulMont(&x3, &x3, in);

    sqrMont(&x6, &x3);
    for (1..3) |_| sqrMont(&x6, &x6);
    mulMont(&x6, &x6, &x3);

    sqrMont(&x12, &x6);
    for (1..6) |_| sqrMont(&x12, &x12);
    mulMont(&x12, &x12, &x6);

    sqrMont(&x15, &x12);
    for (1..3) |_| sqrMont(&x15, &x15);
    mulMont(&x15, &x15, &x3);

    sqrMont(&x30, &x15);
    for (1..15) |_| sqrMont(&x30, &x30);
    mulMont(&x30, &x30, &x15);

    sqrMont(&x32, &x30);
    sqrMont(&x32, &x32);
    mulMont(&x32, &x32, &x2);

    var ret: FieldElement = undefined;
    sqrMont(&ret, &x32);
    for (1..32) |_| sqrMont(&ret, &ret);
    mulMont(&ret, &ret, in);

    for (0..128) |_| sqrMont(&ret, &ret);
    mulMont(&ret, &ret, &x32);

    for (0..32) |_| sqrMont(&ret, &ret);
    mulMont(&ret, &ret, &x32);

    for (0..30) |_| sqrMont(&ret, &ret);
    mulMont(&ret, &ret, &x30);

    sqrMont(&ret, &ret);
    sqrMont(r, &ret);
}

fn affineX(result: *const Point, out: *[32]u8) error{IdentityElement}!void {
    if (ct.declassifyValue(ct.isZero(&result.z) != 0)) return error.IdentityElement;

    var z_inv2: FieldElement = undefined;
    inverseSquareMont(&z_inv2, &result.z);
    var affine_x: FieldElement = undefined;
    mulMont(&affine_x, &z_inv2, &result.x);

    const non_mont_one: FieldElement = .{ 1, 0, 0, 0 };
    mulMont(&affine_x, &affine_x, &non_mont_one);
    inline for (0..4) |i| {
        mem.writeInt(u64, out[i * 8 ..][0..8], affine_x[3 - i], .big);
    }
}

fn affineSec1(result: *const Point) error{IdentityElement}![65]u8 {
    if (ct.declassifyValue(ct.isZero(&result.z) != 0)) return error.IdentityElement;

    var z_inv2: FieldElement = undefined;
    inverseSquareMont(&z_inv2, &result.z);
    var z_inv1: FieldElement = undefined;
    mulMont(&z_inv1, &z_inv2, &result.z);
    var z_inv3: FieldElement = undefined;
    mulMont(&z_inv3, &z_inv2, &z_inv1);

    var affine_x: FieldElement = undefined;
    var affine_y: FieldElement = undefined;
    mulMont(&affine_x, &z_inv2, &result.x);
    mulMont(&affine_y, &z_inv3, &result.y);

    const non_mont_one: FieldElement = .{ 1, 0, 0, 0 };
    mulMont(&affine_x, &affine_x, &non_mont_one);
    mulMont(&affine_y, &affine_y, &non_mont_one);

    var out: [65]u8 = undefined;
    out[0] = 0x04;
    inline for (0..4) |i| {
        mem.writeInt(u64, out[1 + i * 8 ..][0..8], affine_x[3 - i], .big);
        mem.writeInt(u64, out[33 + i * 8 ..][0..8], affine_y[3 - i], .big);
    }
    return out;
}

/// Multiply the P-256 generator by a scalar already checked to be in
/// [1, n - 1], returning the big-endian affine x coordinate (#26).
pub fn baseMulX(scalar: *const [32]u8, out: *[32]u8) error{IdentityElement}!void {
    const result = pointMulBase(scalar);
    return affineX(&result, out);
}

/// Multiply the P-256 generator by a scalar already checked to be in
/// [1, n - 1], returning the 65-byte uncompressed SEC1 public key (#26).
pub fn publicFromSecret(scalar: *const [32]u8) error{IdentityElement}![65]u8 {
    const result = pointMulBase(scalar);
    return affineSec1(&result);
}

/// Multiply a validated, non-identity affine point by a scalar already checked
/// to be in [1, n - 1], returning the affine x coordinate in big-endian form.
pub fn sharedSecret(point: P256, scalar: *const [32]u8, out: *[32]u8) error{IdentityElement}!void {
    // windowedMul reads the point as Jacobian with Z = 1; std's affine
    // coordinates only ever carry Fe.one here.
    assert(std.meta.eql(point.z, P256.Fe.one));
    const result = windowedMul(point, scalar);
    return affineX(&result, out);
}

/// Compute generator_scalar * G + point_scalar * point and return the affine
/// x coordinate. This is the reference's variable-time points_mul_public
/// driver: ECDSA verification inputs are public, so skipping zero windows and
/// indexing the fixed-base table directly is safe.
pub fn doubleScalarMulX(
    generator_scalar: *const [32]u8,
    point: P256,
    point_scalar: *const [32]u8,
    out: *[32]u8,
) error{IdentityElement}!void {
    assert(std.meta.eql(point.z, P256.Fe.one));

    const little_endian = P256.Fe.orderSwap(generator_scalar.*);
    var p_str: [33]u8 = @splat(0);
    @memcpy(p_str[0..32], &little_endian);

    var p: Point align(32) = .{
        .x = @splat(0),
        .y = @splat(0),
        .z = @splat(0),
    };
    var index: usize = 0;
    var wvalue = firstWvalueW7(&index, &p_str);
    if (wvalue >> 1 != 0) {
        const t = precomputed.precomputed[0][@as(usize, @intCast(wvalue >> 1)) - 1];
        p.x = t.x;
        p.y = t.y;
        p.z = .{
            0x0000000000000001,
            0xffffffff00000000,
            0xffffffffffffffff,
            0x00000000fffffffe,
        };
    }
    if (wvalue & 1 != 0) baskingspot_p256_nistz256_neg(&p.y, &p.y);

    for (1..37) |i| {
        wvalue = nextWvalueW7(&index, &p_str);
        if (wvalue >> 1 == 0) continue;
        var t: AffinePoint align(32) =
            precomputed.precomputed[i][@as(usize, @intCast(wvalue >> 1)) - 1];
        if (wvalue & 1 != 0) baskingspot_p256_nistz256_neg(&t.y, &t.y);
        baskingspot_p256_nistz256_point_add_affine(&p, &p, &t);
    }

    var tmp: Point align(32) = windowedMul(point, point_scalar);
    baskingspot_p256_nistz256_point_add(&p, &p, &tmp);
    return affineX(&p, out);
}

fn randomScalar(random: std.Random) [32]u8 {
    while (true) {
        var scalar: [32]u8 = undefined;
        random.bytes(&scalar);
        const parsed = P256.scalar.Scalar.fromBytes(scalar, .big) catch continue;
        if (!parsed.isZero()) return scalar;
    }
}

test "p256-nistz arbitrary-point multiplication matches std over random scalars and points" {
    if (comptime !compiled) return error.SkipZigTest;
    if (!available()) return error.SkipZigTest;

    var prng: std.Random.DefaultPrng = .init(0x20_256);
    const random = prng.random();
    for (0..128) |_| {
        const scalar = randomScalar(random);
        const point_scalar = randomScalar(random);
        const point = P256.basePoint.mul(point_scalar, .big) catch unreachable;
        const expected_point = point.mul(scalar, .big) catch unreachable;
        const expected = expected_point.affineCoordinates().x.toBytes(.big);
        const affine_point =
            P256.fromAffineCoordinates(point.affineCoordinates()) catch unreachable;

        var actual: [32]u8 = undefined;
        try sharedSecret(affine_point, &scalar, &actual);
        try testing.expectEqualSlices(u8, &expected, &actual);
    }
}

test "p256-nistz public double-scalar multiplication matches std" {
    if (comptime !compiled) return error.SkipZigTest;
    if (!available()) return error.SkipZigTest;

    var prng: std.Random.DefaultPrng = .init(0x20_258);
    const random = prng.random();
    for (0..64) |_| {
        const generator_scalar = randomScalar(random);
        const point_scalar = randomScalar(random);
        const point = P256.basePoint.mul(randomScalar(random), .big) catch unreachable;
        const affine_point =
            P256.fromAffineCoordinates(point.affineCoordinates()) catch unreachable;
        const expected_point = P256.mulDoubleBasePublic(
            P256.basePoint,
            P256.Fe.orderSwap(generator_scalar),
            point,
            P256.Fe.orderSwap(point_scalar),
            .little,
        ) catch unreachable;
        const expected = expected_point.affineCoordinates().x.toBytes(.big);

        var actual: [32]u8 = undefined;
        try doubleScalarMulX(&generator_scalar, affine_point, &point_scalar, &actual);
        try testing.expectEqualSlices(u8, &expected, &actual);
    }

    const zero: [32]u8 = @splat(0);
    var one: [32]u8 = @splat(0);
    one[31] = 1;
    const order_minus_one: [32]u8 = .{
        0xff, 0xff, 0xff, 0xff, 0x00, 0x00, 0x00, 0x00,
        0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff,
        0xbc, 0xe6, 0xfa, 0xad, 0xa7, 0x17, 0x9e, 0x84,
        0xf3, 0xb9, 0xca, 0xc2, 0xfc, 0x63, 0x25, 0x50,
    };
    var actual: [32]u8 = undefined;
    try doubleScalarMulX(&zero, P256.basePoint, &one, &actual);
    const generator_x = P256.basePoint.affineCoordinates().x.toBytes(.big);
    try testing.expectEqualSlices(u8, &generator_x, &actual);
    try testing.expectError(
        error.IdentityElement,
        doubleScalarMulX(&one, P256.basePoint, &order_minus_one, &actual),
    );
}

test "p256-nistz fixed-base table and window match std over random scalars" {
    if (comptime !compiled) return error.SkipZigTest;
    if (!available()) return error.SkipZigTest;

    var prng: std.Random.DefaultPrng = .init(0x20_257);
    const random = prng.random();
    for (0..64) |_| {
        const scalar = randomScalar(random);
        const expected_point = P256.basePoint.mul(scalar, .big) catch unreachable;
        const expected_sec1 = expected_point.toUncompressedSec1();
        var actual_x: [32]u8 = undefined;
        try baseMulX(&scalar, &actual_x);
        try testing.expectEqualSlices(u8, expected_sec1[1..33], &actual_x);
        const actual_sec1 = try publicFromSecret(&scalar);
        try testing.expectEqualSlices(u8, &expected_sec1, &actual_sec1);
    }
}

test "p256-nistz handles the smallest and largest valid scalars" {
    if (comptime !compiled) return error.SkipZigTest;
    if (!available()) return error.SkipZigTest;

    const scalars = [_][32]u8{
        .{
            0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1,
        },
        .{
            0xff, 0xff, 0xff, 0xff, 0x00, 0x00, 0x00, 0x00,
            0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff,
            0xbc, 0xe6, 0xfa, 0xad, 0xa7, 0x17, 0x9e, 0x84,
            0xf3, 0xb9, 0xca, 0xc2, 0xfc, 0x63, 0x25, 0x50,
        },
    };
    for (&scalars) |*scalar| {
        const expected_point = P256.basePoint.mul(scalar.*, .big) catch unreachable;
        const expected = expected_point.affineCoordinates().x.toBytes(.big);
        var actual: [32]u8 = undefined;
        try sharedSecret(P256.basePoint, scalar, &actual);
        try testing.expectEqualSlices(u8, &expected, &actual);
    }
}
