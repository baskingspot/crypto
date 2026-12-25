//! Constant-time native FIPS 204 ML-DSA-44, ML-DSA-65, and ML-DSA-87.
//!
//! Derived from Zig 0.17.1 `std/crypto/ml_dsa.zig` (MIT license) with three
//! structural hardening changes:
//!
//! 1. `expandS` uses constant-time oblivious butterfly compaction instead of
//!    branching on secret rejection-sampling nibbles.
//! 2. `sampleInBallSecret` scans candidate bytes and applies Fisher-Yates
//!    swaps obliviously so `c_tilde` stays classified across rejected signing
//!    attempts without secret-indexed loads or stores.
//! 3. `Signer.finalize` evaluates all four Fiat-Shamir norm/hint checks
//!    unconditionally with branchless `stdx.ct` masks, declassifying only the
//!    combined retry bit and the accepted public signature.
//!
//! SHAKE-128 and SHAKE-256 run through `mlkem_keccak` so supported Linux
//! targets use the assembly Keccak-f[1600] kernels.

const std = @import("std");
const crypto = std.crypto;
const errors = crypto.errors;
const ContextTooLongError = errors.ContextTooLongError;
const EncodingError = errors.EncodingError;
const SignatureVerificationError = errors.SignatureVerificationError;
const assert = std.debug.assert;
const print = std.debug.print;
const mem = std.mem;
const testing = std.testing;
const builtin = @import("builtin");

const stdx = @import("stdx");
const ct = stdx.ct;

const keccak = @import("mlkem_keccak.zig");

// ziglint-ignore: Z032 — retain the derived std implementation.
pub const MLDSA44 = MldsaImpl(.{
    .name = "ML-DSA-44",
    .k = 4,
    .l = 4,
    .eta = 2,
    .omega = 80,
    .tau = 39,
    .gamma1_bits = 17,
    .gamma2 = 95232,
    .tr_size = 64,
    .ctilde_size = 32,
});

// ziglint-ignore: Z032 — retain the derived std implementation.
pub const MLDSA65 = MldsaImpl(.{
    .name = "ML-DSA-65",
    .k = 6,
    .l = 5,
    .eta = 4,
    .omega = 55,
    .tau = 49,
    .gamma1_bits = 19,
    .gamma2 = 261888,
    .tr_size = 64,
    .ctilde_size = 48,
});

// ziglint-ignore: Z032 — retain the derived std implementation.
pub const MLDSA87 = MldsaImpl(.{
    .name = "ML-DSA-87",
    .k = 8,
    .l = 7,
    .eta = 2,
    .omega = 75,
    .tau = 60,
    .gamma1_bits = 19,
    .gamma2 = 261888,
    .tr_size = 64,
    .ctilde_size = 64,
});

// ziglint-ignore: Z006 — retain the derived std implementation.
const N: usize = 256;
// ziglint-ignore: Z006 — retain the derived std implementation.
const Q: u32 = 8380417;
// ziglint-ignore: Z006 — retain the derived std implementation.
const Q_BITS: u32 = 23;
// ziglint-ignore: Z006 — retain the derived std implementation.
const D: u32 = 13;
// ziglint-ignore: Z006 — retain the derived std implementation.
const Q_INV: u32 = 4236238847;
// ziglint-ignore: Z006 — retain the derived std implementation.
const R_OVER_256: u32 = 41978;
// ziglint-ignore: Z006 — retain the derived std implementation.
const ZETA: u32 = 1753;

const Params = struct {
    name: []const u8,
    k: u8,
    l: u8,
    eta: u8,
    omega: u16,
    tau: u16,
    gamma1_bits: u8,
    gamma2: u32,
    tr_size: usize,
    ctilde_size: usize,
};

inline fn rawSignMask(val: u32) u32 {
    return @bitCast(@as(i32, @bitCast(val)) >> 31);
}

inline fn le2Q(x: u32) u32 {
    const x1 = x >> 23;
    const x2 = x & 0x7fffff;
    return x2 +% (x1 << 13) -% x1;
}

inline fn le2qModQ(x: u32) u32 {
    const r = x -% Q;
    return r +% (rawSignMask(r) & Q);
}

inline fn modQ(x: u32) u32 {
    return le2qModQ(le2Q(x));
}

inline fn montReduceLe2Q(x: u64) u32 {
    const m = (x *% Q_INV) & 0xffffffff;
    return @truncate((x +% m * @as(u64, Q)) >> 32);
}

fn modularPow(base: u32, exp: u32, modulus: u32) u32 {
    var result: u64 = 1;
    var b: u64 = base % modulus;
    var e: u32 = exp;
    while (e > 0) : (e >>= 1) {
        if ((e & 1) != 0) result = (result * b) % modulus;
        b = (b * b) % modulus;
    }
    return @intCast(result);
}

fn toMont(x: u32) u32 {
    const r2_mod_q: u64 = comptime blk: {
        var r: u64 = 1;
        for (0..32) |_| r = (r * 2) % Q;
        break :blk (r * r) % Q;
    };
    return montReduceLe2Q(@as(u64, x) * r2_mod_q);
}

const zetas = computeZetas();
const inv_zetas = computeInvZetas();

fn computeZetas() [N]u32 {
    @setEvalBranchQuota(100000);
    var ret: [N]u32 = undefined;
    for (0..N) |i| {
        const brv_i = @bitReverse(@as(u8, @intCast(i)));
        ret[i] = toMont(modularPow(ZETA, brv_i, Q));
    }
    return ret;
}

fn computeInvZetas() [N]u32 {
    @setEvalBranchQuota(100000);
    var ret: [N]u32 = undefined;
    const inv_zeta = modularPow(ZETA, Q - 2, Q);
    for (0..N) |i| {
        const idx = 255 - i;
        const brv_idx = @bitReverse(@as(u8, @intCast(idx)));
        const exp: u32 = 256 - @as(u32, brv_idx);
        ret[i] = toMont(modularPow(inv_zeta, exp, Q));
    }
    return ret;
}

inline fn power2Round(a: u32) struct { a0_plus_q: u32, a1: u32 } {
    var a0 = a & ((1 << D) - 1);
    a0 -%= (1 << (D - 1)) + 1;
    a0 +%= rawSignMask(a0) & (1 << D);
    a0 -%= (1 << (D - 1)) - 1;
    return .{
        .a0_plus_q = Q +% a0,
        .a1 = (a -% a0) >> D,
    };
}

inline fn decompose(a: u32, comptime gamma2: u32) struct { a0_plus_q: u32, a1: u32 } {
    const alpha = 2 * gamma2;
    var a1 = (a + 127) >> 7;
    if (alpha == 523776) {
        a1 = (a1 * 1025 + (1 << 21)) >> 22;
        a1 &= 15;
    } else if (alpha == 190464) {
        a1 = (a1 * 11275 + (1 << 23)) >> 24;
        a1 ^= ct.signMask(43 -% a1) & a1;
    } else {
        @compileError("unsupported gamma2/alpha value");
    }
    var a0_plus_q = a -% a1 * alpha;
    a0_plus_q +%= ct.signMask(a0_plus_q -% (Q - 1) / 2) & Q;
    return .{ .a0_plus_q = a0_plus_q, .a1 = a1 };
}

inline fn makeHint(z0: u32, r1: u32, comptime gamma2: u32) u32 {
    const cond1 = ct.le(z0, gamma2);
    const cond2 = ct.gt(z0, Q - gamma2);
    const cond3 = ct.eq(z0, Q - gamma2) & ct.eq(r1, @as(u32, 0));
    return (~(cond1 | cond2 | cond3)) & 1;
}

fn useHint(rp: u32, hint: u32, comptime gamma2: u32) u32 {
    const decomp = decompose(rp, gamma2);
    var rp1 = decomp.a1;
    if (hint == 0) return rp1;
    if (gamma2 == 261888) {
        rp1 = if (decomp.a0_plus_q > Q) (rp1 + 1) & 15 else (rp1 -% 1) & 15;
    } else if (gamma2 == 95232) {
        if (decomp.a0_plus_q > Q) {
            rp1 = if (rp1 == 43) 0 else rp1 + 1;
        } else {
            rp1 = if (rp1 == 0) 43 else rp1 - 1;
        }
    } else {
        @compileError("unsupported gamma2 value");
    }
    return rp1;
}

inline fn centeredToPositive(val: u32, comptime gamma1: u32) u32 {
    var result = gamma1 -% val;
    result +%= rawSignMask(result) & Q;
    return result;
}

const Poly = struct {
    cs: [N]u32,

    const zero: Poly = .{ .cs = @splat(0) };

    fn add(a: *Poly, b: *const Poly) void {
        for (0..N) |i| a.cs[i] += b.cs[i];
    }

    fn sub(a: *Poly, b: *const Poly) void {
        for (0..N) |i| a.cs[i] +%= @as(u32, 2 * Q) -% b.cs[i];
    }

    fn reduceLe2Q(p: *Poly) void {
        for (0..N) |i| p.cs[i] = le2Q(p.cs[i]);
    }

    fn normalize(p: *Poly) void {
        for (0..N) |i| p.cs[i] = modQ(p.cs[i]);
    }

    fn normalizeAssumingLe2Q(p: *Poly) void {
        for (0..N) |i| p.cs[i] = le2qModQ(p.cs[i]);
    }

    fn mulHatInto(a: *const Poly, b: *const Poly, out: *Poly) void {
        for (0..N) |i| {
            out.cs[i] = montReduceLe2Q(@as(u64, a.cs[i]) * @as(u64, b.cs[i]));
        }
    }

    fn nttInPlace(p: *Poly) void {
        var k: usize = 0;
        var l: usize = N / 2;
        while (l > 0) : (l >>= 1) {
            var offset: usize = 0;
            while (offset < N - l) : (offset += 2 * l) {
                k += 1;
                const zeta: u64 = zetas[k];
                for (offset..offset + l) |j| {
                    const t = montReduceLe2Q(zeta * @as(u64, p.cs[j + l]));
                    p.cs[j + l] = p.cs[j] +% (2 * Q -% t);
                    p.cs[j] +%= t;
                }
            }
        }
    }

    // ziglint-ignore: Z032 — retain the derived std implementation.
    fn invNTTInPlace(p: *Poly) void {
        var k: usize = 0;
        var l: usize = 1;
        while (l < N) : (l <<= 1) {
            var offset: usize = 0;
            while (offset < N - l) : (offset += 2 * l) {
                const zeta: u64 = inv_zetas[k];
                k += 1;
                for (offset..offset + l) |j| {
                    const t = p.cs[j];
                    p.cs[j] = t +% p.cs[j + l];
                    p.cs[j + l] = montReduceLe2Q(zeta * @as(u64, t +% 256 * Q -% p.cs[j + l]));
                }
            }
        }
        for (0..N) |j| {
            p.cs[j] = montReduceLe2Q(@as(u64, R_OVER_256) * @as(u64, p.cs[j]));
        }
    }

    fn power2RoundPoly(p: *const Poly, t0: *Poly, t1: *Poly) void {
        for (0..N) |i| {
            const r = power2Round(p.cs[i]);
            t0.cs[i] = r.a0_plus_q;
            t1.cs[i] = r.a1;
        }
    }

    /// All-ones mask when any coefficient has centered infinity norm >= bound.
    fn exceedsMask(p: *const Poly, bound: u32) u32 {
        var acc: u32 = 0;
        for (0..N) |i| {
            const half_q: i32 = @intCast((Q - 1) / 2);
            const x: i32 = half_q - @as(i32, @intCast(p.cs[i]));
            const abs_x = x ^ (x >> 31);
            const norm: u32 = @intCast(half_q - abs_x);
            acc |= ct.ge(norm, bound);
        }
        return acc;
    }
};

fn PolyVec(comptime len: u8) type {
    return struct {
        ps: [len]Poly,

        const Self = @This();
        const zero: Self = .{ .ps = @splat(.zero) };

        fn add(a: *Self, b: *const Self) void {
            inline for (0..len) |i| a.ps[i].add(&b.ps[i]);
        }

        fn sub(a: *Self, b: *const Self) void {
            inline for (0..len) |i| a.ps[i].sub(&b.ps[i]);
        }

        fn ntt(v: *Self) void {
            inline for (0..len) |i| v.ps[i].nttInPlace();
        }

        fn invNTT(v: *Self) void {
            inline for (0..len) |i| v.ps[i].invNTTInPlace();
        }

        fn reduceLe2Q(v: *Self) void {
            inline for (0..len) |i| v.ps[i].reduceLe2Q();
        }

        fn normalize(v: *Self) void {
            inline for (0..len) |i| v.ps[i].normalize();
        }

        fn normalizeAssumingLe2Q(v: *Self) void {
            inline for (0..len) |i| v.ps[i].normalizeAssumingLe2Q();
        }

        /// Constant-time check across every polynomial in the vector.
        fn exceedsMask(v: *const Self, bound: u32) u32 {
            var acc: u32 = 0;
            for (0..len) |i| acc |= v.ps[i].exceedsMask(bound);
            return acc;
        }

        fn power2RoundVec(v: *const Self, t0_out: *Self, t1_out: *Self) void {
            for (0..len) |i| v.ps[i].power2RoundPoly(&t0_out.ps[i], &t1_out.ps[i]);
        }

        fn packT1(v: *const Self, buf: []u8) void {
            const poly_size = (N * (Q_BITS - D)) / 8;
            inline for (0..len) |i| polyPackT1(&v.ps[i], buf[i * poly_size ..][0..poly_size]);
        }

        fn unpackT1(buf: []const u8) Self {
            const poly_size = (N * (Q_BITS - D)) / 8;
            var res: Self = undefined;
            inline for (0..len) |i| res.ps[i] = polyUnpackT1(buf[i * poly_size ..][0..poly_size]);
            return res;
        }

        fn packLeGamma1(v: *const Self, comptime gamma1_bits: u8, buf: []u8) void {
            const poly_size = ((gamma1_bits + 1) * N) / 8;
            inline for (0..len) |i| {
                polyPackLeGamma1(&v.ps[i], gamma1_bits, buf[i * poly_size ..][0..poly_size]);
            }
        }

        fn unpackLeGamma1(comptime gamma1_bits: u8, buf: []const u8) Self {
            const poly_size = ((gamma1_bits + 1) * N) / 8;
            var res: Self = undefined;
            inline for (0..len) |i| {
                polyUnpackLeGamma1Into(
                    gamma1_bits,
                    buf[i * poly_size ..][0..poly_size],
                    &res.ps[i],
                );
            }
            return res;
        }

        fn packW1(v: *const Self, comptime gamma1_bits: u8, buf: []u8) void {
            const poly_size = (N * (Q_BITS - gamma1_bits)) / 8;
            inline for (0..len) |i| {
                polyPackW1(&v.ps[i], gamma1_bits, buf[i * poly_size ..][0..poly_size]);
            }
        }

        fn decomposeVec(v: *const Self, comptime gamma2: u32, w0_out: *Self, w1_out: *Self) void {
            for (0..len) |i| {
                for (0..N) |j| {
                    const r = decompose(v.ps[i].cs[j], gamma2);
                    w0_out.ps[i].cs[j] = r.a0_plus_q;
                    w1_out.ps[i].cs[j] = r.a1;
                }
            }
        }

        fn makeHintVec(
            w0mcs2pct0: *const Self,
            w1: *const Self,
            comptime gamma2: u32,
            hint_out: *Self,
        ) u32 {
            var pop: u32 = 0;
            for (0..len) |i| {
                for (0..N) |j| {
                    const h = makeHint(w0mcs2pct0.ps[i].cs[j], w1.ps[i].cs[j], gamma2);
                    hint_out.ps[i].cs[j] = h;
                    pop += h;
                }
            }
            return pop;
        }

        fn useHintVec(v: *Self, hint: *const Self, comptime gamma2: u32) void {
            for (0..len) |i| {
                for (0..N) |j| {
                    v.ps[i].cs[j] = useHint(v.ps[i].cs[j], hint.ps[i].cs[j], gamma2);
                }
            }
        }

        fn mulBy2toD(v: *Self) void {
            for (0..len) |i| {
                for (0..N) |j| v.ps[i].cs[j] <<= D;
            }
        }

        fn deriveUniformLeGamma1Into(
            comptime gamma1_bits: u8,
            seed: *const [64]u8,
            nonce: u16,
            out: *Self,
        ) void {
            for (0..len) |i| {
                expandMaskInto(gamma1_bits, seed, nonce + @as(u16, @intCast(i)), &out.ps[i]);
            }
        }

        /// Pack accepted (public) hints into the FIPS 204 sparse encoding.
        fn packHint(v: *const Self, comptime omega: u16, buf: []u8) void {
            var idx: usize = 0;
            for (0..len) |i| {
                for (0..N) |j| {
                    if (v.ps[i].cs[j] != 0) {
                        buf[idx] = @intCast(j);
                        idx += 1;
                    }
                }
                buf[omega + i] = @intCast(idx);
            }
            while (idx < omega) : (idx += 1) buf[idx] = 0;
        }

        fn unpackHint(comptime omega: u16, buf: []const u8) ?Self {
            var res: Self = .{ .ps = @splat(.zero) };
            var prev_sop: u8 = 0;
            for (0..len) |i| {
                const sop = buf[omega + i];
                if (sop < prev_sop or sop > omega) return null;
                var j = prev_sop;
                while (j < sop) : (j += 1) {
                    if (j > prev_sop and buf[j] <= buf[j - 1]) return null;
                    res.ps[i].cs[buf[j]] = 1;
                }
                prev_sop = sop;
            }
            var j = prev_sop;
            while (j < omega) : (j += 1) {
                if (buf[j] != 0) return null;
            }
            return res;
        }
    };
}

fn Mat(comptime k: u8, comptime l: u8) type {
    return struct {
        rows: [k]PolyVec(l),

        const Self = @This();
        const VecL = PolyVec(l);
        const VecK = PolyVec(k);

        /// Expand public matrix A from public seed `rho` via SHAKE-128.
        fn deriveInto(rho: *const [32]u8, out: *Self) void {
            for (0..k) |i| {
                for (0..l) |j| {
                    const nonce: u16 = (@as(u16, @intCast(i)) << 8) | @as(u16, @intCast(j));
                    out.rows[i].ps[j] = polyDeriveUniform(rho, nonce);
                }
            }
        }

        fn mulVecInto(self: *const Self, v_hat: *const VecL, out: *VecK) void {
            var product: Poly = undefined;
            defer crypto.secureZero(u8, mem.asBytes(&product));
            for (0..k) |i| {
                out.ps[i] = Poly.zero;
                for (0..l) |j| {
                    self.rows[i].ps[j].mulHatInto(&v_hat.ps[j], &product);
                    out.ps[i].add(&product);
                }
                out.ps[i].reduceLe2Q();
                out.ps[i].invNTTInPlace();
            }
        }
    };
}

fn polyPackT1(p: *const Poly, buf: []u8) void {
    var j: usize = 0;
    var i: usize = 0;
    while (i < buf.len) : (i += 5) {
        buf[i] = @truncate(p.cs[j]);
        buf[i + 1] = @truncate((p.cs[j] >> 8) | (p.cs[j + 1] << 2));
        buf[i + 2] = @truncate((p.cs[j + 1] >> 6) | (p.cs[j + 2] << 4));
        buf[i + 3] = @truncate((p.cs[j + 2] >> 4) | (p.cs[j + 3] << 6));
        buf[i + 4] = @truncate(p.cs[j + 3] >> 2);
        j += 4;
    }
}

fn polyUnpackT1(buf: []const u8) Poly {
    var p = Poly.zero;
    var j: usize = 0;
    var i: usize = 0;
    while (i < buf.len) : (i += 5) {
        p.cs[j] = (@as(u32, buf[i]) | (@as(u32, buf[i + 1]) << 8)) & 0x3ff;
        p.cs[j + 1] = ((@as(u32, buf[i + 1]) >> 2) | (@as(u32, buf[i + 2]) << 6)) & 0x3ff;
        p.cs[j + 2] = ((@as(u32, buf[i + 2]) >> 4) | (@as(u32, buf[i + 3]) << 4)) & 0x3ff;
        p.cs[j + 3] = ((@as(u32, buf[i + 3]) >> 6) | (@as(u32, buf[i + 4]) << 2)) & 0x3ff;
        j += 4;
    }
    return p;
}

fn polyPackLeGamma1(p: *const Poly, comptime gamma1_bits: u8, buf: []u8) void {
    const gamma1: u32 = @as(u32, 1) << gamma1_bits;
    if (gamma1_bits == 17) {
        var j: usize = 0;
        var i: usize = 0;
        while (i < buf.len) : (i += 9) {
            const p0 = centeredToPositive(p.cs[j], gamma1);
            const p1 = centeredToPositive(p.cs[j + 1], gamma1);
            const p2 = centeredToPositive(p.cs[j + 2], gamma1);
            const p3 = centeredToPositive(p.cs[j + 3], gamma1);
            buf[i] = @truncate(p0);
            buf[i + 1] = @truncate(p0 >> 8);
            buf[i + 2] = @truncate((p0 >> 16) | (p1 << 2));
            buf[i + 3] = @truncate(p1 >> 6);
            buf[i + 4] = @truncate((p1 >> 14) | (p2 << 4));
            buf[i + 5] = @truncate(p2 >> 4);
            buf[i + 6] = @truncate((p2 >> 12) | (p3 << 6));
            buf[i + 7] = @truncate(p3 >> 2);
            buf[i + 8] = @truncate(p3 >> 10);
            j += 4;
        }
    } else if (gamma1_bits == 19) {
        var j: usize = 0;
        var i: usize = 0;
        while (i < buf.len) : (i += 5) {
            const p0 = centeredToPositive(p.cs[j], gamma1);
            const p1 = centeredToPositive(p.cs[j + 1], gamma1);
            buf[i] = @truncate(p0);
            buf[i + 1] = @truncate(p0 >> 8);
            buf[i + 2] = @truncate((p0 >> 16) | (p1 << 4));
            buf[i + 3] = @truncate(p1 >> 4);
            buf[i + 4] = @truncate(p1 >> 12);
            j += 2;
        }
    } else {
        @compileError("gamma1_bits must be 17 or 19");
    }
}

fn polyUnpackLeGamma1Into(comptime gamma1_bits: u8, buf: []const u8, p: *Poly) void {
    const gamma1: u32 = @as(u32, 1) << gamma1_bits;
    if (gamma1_bits == 17) {
        var j: usize = 0;
        var i: usize = 0;
        while (i < buf.len) : (i += 9) {
            const p0 = @as(u32, buf[i]) |
                (@as(u32, buf[i + 1]) << 8) |
                ((@as(u32, buf[i + 2]) & 0x3) << 16);
            const p1 = (@as(u32, buf[i + 2]) >> 2) |
                (@as(u32, buf[i + 3]) << 6) |
                ((@as(u32, buf[i + 4]) & 0xf) << 14);
            const p2 = (@as(u32, buf[i + 4]) >> 4) |
                (@as(u32, buf[i + 5]) << 4) |
                ((@as(u32, buf[i + 6]) & 0x3f) << 12);
            const p3 = (@as(u32, buf[i + 6]) >> 6) |
                (@as(u32, buf[i + 7]) << 2) |
                (@as(u32, buf[i + 8]) << 10);
            p.cs[j] = centeredToPositive(p0, gamma1);
            p.cs[j + 1] = centeredToPositive(p1, gamma1);
            p.cs[j + 2] = centeredToPositive(p2, gamma1);
            p.cs[j + 3] = centeredToPositive(p3, gamma1);
            j += 4;
        }
    } else if (gamma1_bits == 19) {
        var j: usize = 0;
        var i: usize = 0;
        while (i < buf.len) : (i += 5) {
            const p0 = @as(u32, buf[i]) |
                (@as(u32, buf[i + 1]) << 8) |
                ((@as(u32, buf[i + 2]) & 0xf) << 16);
            const p1 = (@as(u32, buf[i + 2]) >> 4) |
                (@as(u32, buf[i + 3]) << 4) |
                (@as(u32, buf[i + 4]) << 12);
            p.cs[j] = centeredToPositive(p0, gamma1);
            p.cs[j + 1] = centeredToPositive(p1, gamma1);
            j += 2;
        }
    } else {
        @compileError("gamma1_bits must be 17 or 19");
    }
}

fn polyPackW1(p: *const Poly, comptime gamma1_bits: u8, buf: []u8) void {
    if (gamma1_bits == 17) {
        var j: usize = 0;
        var i: usize = 0;
        while (i < buf.len) : (i += 3) {
            buf[i] = @truncate(p.cs[j] | (p.cs[j + 1] << 6));
            buf[i + 1] = @truncate((p.cs[j + 1] >> 2) | (p.cs[j + 2] << 4));
            buf[i + 2] = @truncate((p.cs[j + 2] >> 4) | (p.cs[j + 3] << 2));
            j += 4;
        }
    } else if (gamma1_bits == 19) {
        var j: usize = 0;
        for (0..buf.len) |i| {
            buf[i] = @truncate(p.cs[j] | (p.cs[j + 1] << 4));
            j += 2;
        }
    } else {
        @compileError("gamma1_bits must be 17 or 19");
    }
}

fn polyDeriveUniform(rho: *const [32]u8, nonce: u16) Poly {
    const domain_sep = [2]u8{ @truncate(nonce), @truncate(nonce >> 8) };
    var h: keccak.Shake128 = .init(.{});
    h.update(rho);
    h.update(&domain_sep);

    var buf: [keccak.Shake128.block_length]u8 = undefined;
    var ret: Poly = undefined;
    var coef_idx: usize = 0;
    while (coef_idx < N) {
        h.squeeze(&buf);
        var j: usize = 0;
        while (j < buf.len and coef_idx < N) : (j += 3) {
            const t = (@as(u32, buf[j]) |
                (@as(u32, buf[j + 1]) << 8) |
                (@as(u32, buf[j + 2]) << 16)) & 0x7fffff;
            if (t < Q) {
                ret.cs[coef_idx] = t;
                coef_idx += 1;
            }
        }
    }
    return ret;
}

/// Constant-time FIPS 204 `ExpandS` (Algorithm 27).
///
/// Squeezes a fixed batch of SHAKE-256 bytes (`M = 384` nibbles for eta=2,
/// `M = 680` for eta=4; probability of < 256 valid nibbles is < 10^-20) and
/// packs the accepted coefficients to the front with an oblivious butterfly
/// compaction network: no secret branches and no secret-indexed loads/stores.
fn expandSInto(comptime eta: u8, seed: *const [64]u8, nonce: u16, p: *Poly) void {
    comptime assert(eta == 2 or eta == 4);
    const batch_bytes: usize = if (eta == 2) 192 else 340;
    const batch_nibbles = batch_bytes * 2;
    comptime assert(batch_nibbles % 8 == 0 and batch_nibbles < 1024);

    var input: [66]u8 = undefined;
    defer crypto.secureZero(u8, &input);
    @memcpy(input[0..64], seed);
    input[64] = @truncate(nonce);
    input[65] = @truncate(nonce >> 8);

    var h: keccak.Shake256 = .init(.{});
    defer crypto.secureZero(u8, mem.asBytes(&h));
    h.update(&input);

    var buf: [batch_bytes]u8 = undefined;
    defer crypto.secureZero(u8, &buf);
    h.squeeze(&buf);

    // Pack `(dist: u11, valid: u1, nibble_val: u4)` into one `u16` per sample.
    // `dist < batch_nibbles < 1024`, `valid` is bit 4, and `nibble_val <= 8` fits in bits 0..3.
    var entries: [batch_nibbles]u16 = undefined;
    defer crypto.secureZero(u8, mem.asBytes(&entries));

    var invalid_count: u16 = 0;
    for (0..batch_bytes) |j| {
        const nibbles = [2]u32{ @as(u32, buf[j]) & 15, @as(u32, buf[j]) >> 4 };
        inline for (0..2) |half| {
            const idx = j * 2 + half;
            const t = nibbles[half];
            const ok: u16 = if (eta == 2)
                @truncate(ct.le(t, @as(u32, 14)) & 1)
            else
                @truncate(ct.le(t, @as(u32, 8)) & 1);
            const val: u16 = if (eta == 2)
                @truncate(t -% ((205 * t) >> 10) * 5)
            else
                @truncate(t);
            entries[idx] = (invalid_count << 5) | (ok << 4) | val;
            invalid_count += 1 - ok;
        }
    }

    // Oblivious left-packing: move every valid element left by `dist`.
    // Because `dist` is non-decreasing, valid elements never collide.
    const V8 = @Vector(8, u16);
    const valid_bit: u16 = 1 << 4;
    inline for (0..10) |bit| {
        const stride: usize = @as(usize, 1) << bit;
        if (stride < batch_nibbles) {
            const move_test: u16 = valid_bit | (@as(u16, 1) << (5 + bit));
            if (stride < 8) {
                for (stride..batch_nibbles) |j| {
                    const src = entries[j];
                    const m = ct.valueBarrier(ct.eq(src & move_test, move_test));
                    entries[j - stride] = ct.select(m, src, entries[j - stride]);
                    entries[j] = src & ~(m & valid_bit);
                }
            } else {
                const test_v: V8 = @splat(move_test);
                const valid_v: V8 = @splat(valid_bit);
                const zero_v: V8 = @splat(0);
                var j: usize = stride;
                while (j + 8 <= batch_nibbles) : (j += 8) {
                    const src: V8 = entries[j..][0..8].*;
                    const dst: V8 = entries[j - stride ..][0..8].*;
                    const move = (src & test_v) == test_v;
                    entries[j - stride ..][0..8].* = @select(u16, move, src, dst);
                    entries[j..][0..8].* = src & ~@select(u16, move, valid_v, zero_v);
                }
                while (j < batch_nibbles) : (j += 1) {
                    const src = entries[j];
                    const m = ct.valueBarrier(ct.eq(src & move_test, move_test));
                    entries[j - stride] = ct.select(m, src, entries[j - stride]);
                    entries[j] = src & ~(m & valid_bit);
                }
            }
        }
    }

    p.* = Poly.zero;
    for (0..N) |i| p.cs[i] = Q + eta - @as(u32, entries[i] & 0xf);

    const total_valid: u32 = @intCast(batch_nibbles - invalid_count);
    if (!ct.declassifyValue(ct.valueBarrier(ct.ge(total_valid, @as(u32, N))) != 0)) {
        @branchHint(.unlikely);
        // Probability < 10^-20; finish any remaining tail coefficients if
        // an astronomically biased stream ever occurred.
        var pos: usize = ct.declassifyValue(total_valid);
        var extra: [keccak.Shake256.block_length]u8 = undefined;
        defer crypto.secureZero(u8, &extra);
        while (pos < N) {
            h.squeeze(&extra);
            for (extra) |byte| {
                const nibs = [2]u32{ @as(u32, byte) & 15, @as(u32, byte) >> 4 };
                inline for (nibs) |t| {
                    if (ct.declassifyValue(if (eta == 2) t <= 14 else t <= 8) and pos < N) {
                        p.cs[pos] = if (eta == 2)
                            Q + eta - (t -% ((205 * t) >> 10) * 5)
                        else
                            Q + eta - t;
                        pos += 1;
                    }
                }
            }
        }
    }
}

/// Fast FIPS 204 `SampleInBall` for public `c_tilde` during verification.
fn sampleInBallPublic(comptime tau: u16, seed: []const u8) Poly {
    var p = Poly.zero;
    var buf: [keccak.Shake256.block_length]u8 = undefined;
    var h: keccak.Shake256 = .init(.{});
    h.update(seed);
    h.squeeze(&buf);

    var signs: u64 = mem.readInt(u64, buf[0..8], .little);
    var buf_off: usize = 8;
    var i: u16 = N - tau;
    while (i < N) : (i += 1) {
        var b: u16 = undefined;
        while (true) {
            if (buf_off >= buf.len) {
                h.squeeze(&buf);
                buf_off = 0;
            }
            b = buf[buf_off];
            buf_off += 1;
            if (b <= i) break;
        }
        p.cs[i] = p.cs[b];
        p.cs[b] = if ((signs & 1) != 0) Q - 1 else 1;
        signs >>= 1;
    }
    return p;
}

/// Constant-time FIPS 204 `SampleInBall` (Algorithm 18) for signing.
///
/// Keeps `c_tilde` classified across rejected Fiat-Shamir iterations by
/// scanning a fixed SHAKE-256 block (128 candidate bytes, failure prob < 10^-30)
/// and applying every Fisher-Yates swap obliviously with SIMD vector masks.
fn sampleInBallSecretInto(comptime tau: u16, seed: []const u8, p: *Poly) void {
    const V8 = @Vector(8, u32);
    const iota8: V8 = .{ 0, 1, 2, 3, 4, 5, 6, 7 };
    const chosen_len = ((tau + 7) / 8) * 8;

    const batch_bytes = keccak.Shake256.block_length;
    var buf: [batch_bytes]u8 = undefined;
    defer crypto.secureZero(u8, &buf);

    var h: keccak.Shake256 = .init(.{});
    defer crypto.secureZero(u8, mem.asBytes(&h));
    h.update(seed);
    h.squeeze(&buf);

    const signs: u64 = mem.readInt(u64, buf[0..8], .little);

    var chosen: [chosen_len]u32 = @splat(0);
    defer crypto.secureZero(u8, mem.asBytes(&chosen));
    var step: u32 = 0;
    for (buf[8..]) |raw| {
        const byte: u32 = raw;
        const step_v = ct.valueBarrier(step);
        const i_cur: u32 = @as(u32, N - tau) + step_v;
        const accept_mask: u32 = ct.valueBarrier(ct.lt(step_v, @as(u32, tau)) & ct.le(byte, i_cur));
        const accept_v: V8 = @splat(accept_mask);
        const step_splat: V8 = @splat(step_v);
        const byte_v: V8 = @splat(byte);
        var k: usize = 0;
        while (k < chosen_len) : (k += 8) {
            const idx_v: V8 = iota8 + @as(V8, @splat(@intCast(k)));
            const eq_mask: V8 = @select(
                u32,
                idx_v == step_splat,
                @as(V8, @splat(0xffffffff)),
                @as(V8, @splat(0)),
            );
            const m = accept_v & eq_mask;
            const cur: V8 = chosen[k..][0..8].*;
            chosen[k..][0..8].* = ct.select(m, byte_v, cur);
        }
        step = step_v + (accept_mask & 1);
    }

    if (!ct.declassifyValue(ct.valueBarrier(ct.eq(step, @as(u32, tau))) != 0)) {
        @branchHint(.unlikely);
        var cur: usize = ct.declassifyValue(step);
        var extra: [keccak.Shake256.block_length]u8 = undefined;
        defer crypto.secureZero(u8, &extra);
        while (cur < tau) {
            h.squeeze(&extra);
            for (extra) |raw| {
                const i_cur: u32 = @intCast((N - tau) + cur);
                if (ct.declassifyValue(@as(u32, raw) <= i_cur) and cur < tau) {
                    chosen[cur] = raw;
                    cur += 1;
                }
            }
        }
    }

    p.* = Poly.zero;
    const all_ones: V8 = @splat(0xffffffff);
    const zero_v: V8 = @splat(0);
    for (0..tau) |k| {
        const i: usize = (N - tau) + k;
        const b = ct.valueBarrier(chosen[k]);
        const sign_bit: u1 = @truncate(signs >> @intCast(k));
        const new_val: u32 = ct.select(ct.mask(u32, sign_bit != 0), Q - 1, 1);

        const b_v: V8 = @splat(b);
        const new_v: V8 = @splat(new_val);
        var acc_v: V8 = zero_v;
        var pos: usize = 0;
        while (pos < N) : (pos += 8) {
            const idx_v: V8 = iota8 + @as(V8, @splat(@intCast(pos)));
            const m: V8 = @select(u32, idx_v == b_v, all_ones, zero_v);
            const cur: V8 = p.cs[pos..][0..8].*;
            acc_v |= cur & m;
            p.cs[pos..][0..8].* = ct.select(m, new_v, cur);
        }
        const val_b = @reduce(.Or, acc_v);
        const eq_i = ct.valueBarrier(ct.eq(b, @as(u32, @intCast(i))));
        p.cs[i] = ct.select(eq_i, new_val, val_b);
    }
}

fn expandMaskInto(comptime gamma1_bits: u8, seed: *const [64]u8, nonce: u16, out: *Poly) void {
    const packed_size = ((gamma1_bits + 1) * N) / 8;
    var buf: [packed_size]u8 = undefined;
    defer crypto.secureZero(u8, &buf);

    var iv: [66]u8 = undefined;
    defer crypto.secureZero(u8, &iv);
    @memcpy(iv[0..64], seed);
    iv[64] = @truncate(nonce);
    iv[65] = @truncate(nonce >> 8);

    var h: keccak.Shake256 = .init(.{});
    defer crypto.secureZero(u8, mem.asBytes(&h));
    h.update(&iv);
    h.squeeze(&buf);

    polyUnpackLeGamma1Into(gamma1_bits, &buf, out);
}

fn crhInto(comptime outsize: usize, inputs: anytype, out: *[outsize]u8) void {
    var h: keccak.Shake256 = .init(.{});
    defer crypto.secureZero(u8, mem.asBytes(&h));
    inline for (inputs) |input| h.update(input);
    h.squeeze(out);
}

fn MldsaImpl(comptime p: Params) type {
    return struct {
        pub const params = p;
        pub const gamma1: u32 = @as(u32, 1) << p.gamma1_bits;
        pub const beta: u32 = p.tau * p.eta;

        const PolyVecL = PolyVec(p.l);
        const PolyVecK = PolyVec(p.k);
        const MatKxL = Mat(p.k, p.l);

        pub const seed_length: usize = 32;
        pub const noise_length: usize = 32;
        pub const public_key_length: usize = 32 + polyT1PackedSize() * p.k;
        pub const signature_length: usize =
            p.ctilde_size + polyLeGamma1PackedSize() * p.l + p.omega + p.k;

        fn polyLeGamma1PackedSize() usize {
            return ((p.gamma1_bits + 1) * N) / 8;
        }

        fn polyT1PackedSize() usize {
            return (N * (Q_BITS - D)) / 8;
        }

        fn polyW1PackedSize() usize {
            return (N * (Q_BITS - p.gamma1_bits)) / 8;
        }

        const SigningKey = struct {
            rho: [32]u8,
            key: [32]u8,
            tr: [p.tr_size]u8,
            A: MatKxL,
            s1_hat: PolyVecL,
            s2_hat: PolyVecK,
            t0_hat: PolyVecK,
        };

        /// Expand a 32-byte seed into caller-owned signing material and public key bytes.
        /// Declassifies only `rho` and `t1` (the public key components).
        fn expandSeed(
            seed: *const [seed_length]u8,
            pk_out: ?*[public_key_length]u8,
            sk: *SigningKey,
        ) void {
            var e_seed: [128]u8 = undefined;
            defer crypto.secureZero(u8, &e_seed);
            crhInto(128, .{ seed, &[_]u8{ p.k, p.l } }, &e_seed);

            @memcpy(&sk.rho, e_seed[0..32]);
            // `rho` is the first 32 bytes of the public key.
            ct.declassify(&sk.rho);
            @memcpy(&sk.key, e_seed[96..128]);
            MatKxL.deriveInto(&sk.rho, &sk.A);

            const s_seed: *const [64]u8 = e_seed[32..96];
            for (0..p.l) |i| expandSInto(p.eta, s_seed, @intCast(i), &sk.s1_hat.ps[i]);
            sk.s1_hat.ntt();

            var s2: PolyVecK = undefined;
            defer crypto.secureZero(u8, mem.asBytes(&s2));
            for (0..p.k) |i| expandSInto(p.eta, s_seed, @intCast(p.l + i), &s2.ps[i]);
            sk.s2_hat = s2;
            sk.s2_hat.ntt();

            var t: PolyVecK = undefined;
            defer crypto.secureZero(u8, mem.asBytes(&t));
            sk.A.mulVecInto(&sk.s1_hat, &t);
            t.add(&s2);
            t.normalize();

            var t1: PolyVecK = undefined;
            t.power2RoundVec(&sk.t0_hat, &t1);
            sk.t0_hat.ntt();

            // `t1` is the remainder of the public key.
            ct.declassify(&t1);
            var pk_bytes: [public_key_length]u8 = undefined;
            @memcpy(pk_bytes[0..32], &sk.rho);
            t1.packT1(pk_bytes[32..]);
            if (pk_out) |dst| @memcpy(dst, &pk_bytes);
            crhInto(p.tr_size, .{&pk_bytes}, &sk.tr);
        }

        pub fn publicKeyFromSeedInto(
            seed: *const [seed_length]u8,
            out: *[public_key_length]u8,
        ) void {
            var sk: SigningKey = undefined;
            defer crypto.secureZero(u8, mem.asBytes(&sk));
            expandSeed(seed, out, &sk);
        }

        pub fn publicKeyFromSeed(seed: *const [seed_length]u8) [public_key_length]u8 {
            var pk_bytes: [public_key_length]u8 = undefined;
            publicKeyFromSeedInto(seed, &pk_bytes);
            return pk_bytes;
        }

        /// FIPS 204 ML-DSA.Sign (pure mode, optional noise and context).
        pub fn signWithContext(
            seed: *const [seed_length]u8,
            message: []const u8,
            context: []const u8,
            noise: ?[noise_length]u8,
            out: *[signature_length]u8,
        ) (ContextTooLongError || error{SigningFailed})!void {
            if (context.len > 255) return error.ContextTooLong;

            var sk: SigningKey = undefined;
            defer crypto.secureZero(u8, mem.asBytes(&sk));
            expandSeed(seed, null, &sk);

            var h: keccak.Shake256 = .init(.{});
            defer crypto.secureZero(u8, mem.asBytes(&h));
            h.update(&sk.tr);
            h.update(&[_]u8{ 0, @intCast(context.len) });
            if (context.len > 0) h.update(context);
            h.update(message);

            var mu: [64]u8 = undefined;
            defer crypto.secureZero(u8, &mu);
            h.squeeze(&mu);

            var rnd: [noise_length]u8 = noise orelse @splat(0);
            defer crypto.secureZero(u8, &rnd);
            var rho_prime: [64]u8 = undefined;
            defer crypto.secureZero(u8, &rho_prime);
            crhInto(64, .{ &sk.key, &rnd, &mu }, &rho_prime);

            var y_nonce: u16 = 0;
            var attempt: u32 = 0;
            while (true) {
                attempt += 1;
                // FIPS 204 Appendix C sets a lower bound of 814 attempts;
                // match fastpq's 1024 so the fallback and fastpq lanes agree.
                if (attempt >= 1024) {
                    @branchHint(.unlikely);
                    return error.SigningFailed;
                }

                var y: PolyVecL = undefined;
                defer crypto.secureZero(u8, mem.asBytes(&y));
                PolyVecL.deriveUniformLeGamma1Into(p.gamma1_bits, &rho_prime, y_nonce, &y);
                y_nonce += @intCast(p.l);

                var y_hat = y;
                defer crypto.secureZero(u8, mem.asBytes(&y_hat));
                y_hat.ntt();
                var w: PolyVecK = undefined;
                defer crypto.secureZero(u8, mem.asBytes(&w));
                sk.A.mulVecInto(&y_hat, &w);
                w.normalize();

                var w0: PolyVecK = undefined;
                defer crypto.secureZero(u8, mem.asBytes(&w0));
                var w1: PolyVecK = undefined;
                defer crypto.secureZero(u8, mem.asBytes(&w1));
                w.decomposeVec(p.gamma2, &w0, &w1);

                var w1_packed: [polyW1PackedSize() * p.k]u8 = undefined;
                defer crypto.secureZero(u8, &w1_packed);
                w1.packW1(p.gamma1_bits, &w1_packed);

                var c_tilde: [p.ctilde_size]u8 = undefined;
                defer crypto.secureZero(u8, &c_tilde);
                crhInto(p.ctilde_size, .{ &mu, &w1_packed }, &c_tilde);

                var c_hat: Poly = undefined;
                defer crypto.secureZero(u8, mem.asBytes(&c_hat));
                sampleInBallSecretInto(p.tau, &c_tilde, &c_hat);
                c_hat.nttInPlace();

                // Reuse w for c*s2, then turn w0 into w0-c*s2.
                for (0..p.k) |i| {
                    c_hat.mulHatInto(&sk.s2_hat.ps[i], &w.ps[i]);
                    w.ps[i].invNTTInPlace();
                }
                w0.sub(&w);
                w0.normalize();

                var z: PolyVecL = undefined;
                defer crypto.secureZero(u8, mem.asBytes(&z));
                for (0..p.l) |i| {
                    c_hat.mulHatInto(&sk.s1_hat.ps[i], &z.ps[i]);
                    z.ps[i].invNTTInPlace();
                }
                z.add(&y);
                z.normalize();

                var ct0: PolyVecK = undefined;
                defer crypto.secureZero(u8, mem.asBytes(&ct0));
                for (0..p.k) |i| {
                    c_hat.mulHatInto(&sk.t0_hat.ps[i], &ct0.ps[i]);
                    ct0.ps[i].invNTTInPlace();
                }
                ct0.reduceLe2Q();
                ct0.normalize();

                const norm_reject_mask: u32 =
                    w0.exceedsMask(p.gamma2 - beta) |
                    z.exceedsMask(gamma1 - beta) |
                    ct0.exceedsMask(p.gamma2);

                // Reuse w0 for w0-c*s2+c*t0 now that its norm check is done.
                w0.add(&ct0);
                w0.reduceLe2Q();
                w0.normalizeAssumingLe2Q();
                var hint: PolyVecK = undefined;
                defer crypto.secureZero(u8, mem.asBytes(&hint));
                const hint_pop = PolyVecK.makeHintVec(&w0, &w1, p.gamma2, &hint);

                // Combine all four Fiat-Shamir rejection checks without
                // short-circuiting so rejected attempts leak neither which
                // check failed nor which polynomial index failed.
                const reject_mask = norm_reject_mask | ct.gt(hint_pop, @as(u32, p.omega));
                if (ct.declassifyValue(ct.valueBarrier(reject_mask) != 0)) continue;

                // Accepted signature components are public output.
                ct.declassify(&c_tilde);
                ct.declassify(&z);
                ct.declassify(&hint);

                var offset: usize = 0;
                @memcpy(out[offset .. offset + p.ctilde_size], &c_tilde);
                offset += p.ctilde_size;
                const z_len = polyLeGamma1PackedSize() * p.l;
                z.packLeGamma1(p.gamma1_bits, out[offset .. offset + z_len]);
                offset += z_len;
                hint.packHint(p.omega, out[offset..]);
                return;
            }
        }

        /// FIPS 204 ML-DSA.Verify (pure mode, with context).
        pub fn verifyWithContext(
            public_key: *const [public_key_length]u8,
            message: []const u8,
            signature: *const [signature_length]u8,
            context: []const u8,
        ) (EncodingError || SignatureVerificationError)!void {
            if (context.len > 255) return error.SignatureVerificationFailed;

            const c_tilde = signature[0..p.ctilde_size];
            const z_len = polyLeGamma1PackedSize() * p.l;
            const z: PolyVecL = .unpackLeGamma1(
                p.gamma1_bits,
                signature[p.ctilde_size..][0..z_len],
            );
            if (z.exceedsMask(gamma1 - beta) != 0) return error.SignatureVerificationFailed;
            const hint = PolyVecK.unpackHint(p.omega, signature[p.ctilde_size + z_len ..]) orelse
                return error.SignatureVerificationFailed;

            const rho: *const [32]u8 = public_key[0..32];
            const t1: PolyVecK = .unpackT1(public_key[32..]);
            var tr: [p.tr_size]u8 = undefined;
            crhInto(p.tr_size, .{public_key}, &tr);

            var h: keccak.Shake256 = .init(.{});
            h.update(&tr);
            h.update(&[_]u8{ 0, @intCast(context.len) });
            if (context.len > 0) h.update(context);
            h.update(message);
            var mu: [64]u8 = undefined;
            h.squeeze(&mu);

            var z_hat = z;
            z_hat.ntt();
            var c_hat = sampleInBallPublic(p.tau, c_tilde);
            c_hat.nttInPlace();
            var t1_2d_hat = t1;
            t1_2d_hat.mulBy2toD();
            t1_2d_hat.ntt();

            // Stream rows of A so verification never materializes the full k*l matrix.
            var az2dct1: PolyVecK = undefined;
            for (0..p.k) |i| {
                var row_dot = Poly.zero;
                for (0..p.l) |j| {
                    const nonce: u16 = (@as(u16, @intCast(i)) << 8) | @as(u16, @intCast(j));
                    const a_poly = polyDeriveUniform(rho, nonce);
                    var product: Poly = undefined;
                    a_poly.mulHatInto(&z_hat.ps[j], &product);
                    row_dot.add(&product);
                }
                var ct1: Poly = undefined;
                t1_2d_hat.ps[i].mulHatInto(&c_hat, &ct1);
                row_dot.sub(&ct1);
                row_dot.reduceLe2Q();
                row_dot.invNTTInPlace();
                row_dot.normalizeAssumingLe2Q();
                az2dct1.ps[i] = row_dot;
            }

            az2dct1.useHintVec(&hint, p.gamma2);
            var w1_packed: [polyW1PackedSize() * p.k]u8 = undefined;
            az2dct1.packW1(p.gamma1_bits, &w1_packed);
            var c_prime: [p.ctilde_size]u8 = undefined;
            crhInto(p.ctilde_size, .{ &mu, &w1_packed }, &c_prime);
            if (ct.eq(&c_prime, c_tilde) == 0) return error.SignatureVerificationFailed;
        }
    };
}

test "mldsa_native sampleInBallSecret matches sampleInBallPublic across all tau" {
    var prng: std.Random.DefaultPrng = .init(0x5a3b_1e00);
    const rand = prng.random();
    inline for (.{ .{ 39, 32 }, .{ 49, 48 }, .{ 60, 64 } }) |case| {
        const tau = case[0];
        const seed_len = case[1];
        for (0..32) |_| {
            var seed: [seed_len]u8 = undefined;
            rand.bytes(&seed);
            const pub_poly = sampleInBallPublic(tau, &seed);
            var sec_poly: Poly = undefined;
            sampleInBallSecretInto(tau, &seed, &sec_poly);
            try testing.expectEqualSlices(u32, &pub_poly.cs, &sec_poly.cs);
        }
    }
}

fn residueStackPointer() usize {
    if (comptime builtin.target.cpu.arch == .x86_64) {
        return asm volatile ("mov %%rsp, %[ret]"
            : [ret] "=r" (-> usize),
        );
    }
    if (comptime builtin.target.cpu.arch == .aarch64) {
        return asm volatile ("mov %[ret], sp"
            : [ret] "=r" (-> usize),
        );
    }
    unreachable;
}

noinline fn residuePublicKeyFromSeed(
    comptime M: type,
    seed: *const [M.seed_length]u8,
    out: *[M.public_key_length]u8,
) void {
    out.* = M.publicKeyFromSeed(seed);
}

noinline fn residueSignWithContext(
    comptime M: type,
    seed: *const [M.seed_length]u8,
    noise: [M.noise_length]u8,
    out: *[M.signature_length]u8,
) !void {
    try M.signWithContext(seed, "ML-DSA residue probe", "residue-test", noise, out);
}

fn expectStackAbsent(haystack: []const u8, label: []const u8, needle: []const u8) !void {
    // Polynomial copies can be partial, so search every aligned 64-byte
    // window rather than requiring an entire 1024-byte polynomial to survive.
    const window_len = @min(needle.len, 64);
    var offset: usize = 0;
    while (offset + window_len <= needle.len) : (offset += window_len) {
        if (mem.find(u8, haystack, needle[offset..][0..window_len])) |found| {
            print("ML-DSA stack residue: {s} at {d}\n", .{ label, found });
            return error.SecretResidue;
        }
    }
}

fn expectPolysAbsent(haystack: []const u8, label: []const u8, polys: anytype) !void {
    for (polys) |*poly| try expectStackAbsent(haystack, label, mem.asBytes(poly));
}

test "ML-DSA keygen and signing leave no expanded-key stack residue (#53)" {
    if (comptime builtin.target.cpu.arch != .x86_64 and
        builtin.target.cpu.arch != .aarch64) return error.SkipZigTest;

    const Operation = enum { public_key, sign };
    inline for (.{ MLDSA44, MLDSA65, MLDSA87 }) |M| {
        var seed: [M.seed_length]u8 = undefined;
        defer crypto.secureZero(u8, &seed);
        for (&seed, 0..) |*byte, i| byte.* = @truncate(i *% 197 +% 31);
        var noise: [M.noise_length]u8 = undefined;
        defer crypto.secureZero(u8, &noise);
        for (&noise, 0..) |*byte, i| byte.* = @truncate(i *% 109 +% 17);

        var expected: M.SigningKey = undefined;
        defer crypto.secureZero(u8, mem.asBytes(&expected));
        M.expandSeed(&seed, null, &expected);
        var e_seed: [128]u8 = undefined;
        defer crypto.secureZero(u8, &e_seed);
        crhInto(128, .{ &seed, &[_]u8{ M.params.k, M.params.l } }, &e_seed);
        const s_seed: *const [64]u8 = e_seed[32..96];
        var raw_s1: M.PolyVecL = undefined;
        defer crypto.secureZero(u8, mem.asBytes(&raw_s1));
        for (0..M.params.l) |i| expandSInto(M.params.eta, s_seed, @intCast(i), &raw_s1.ps[i]);

        var public_key: [M.public_key_length]u8 = undefined;
        var signature: [M.signature_length]u8 = undefined;

        // Allocate before painting. Each noinline operation gets a fresh
        // 512 KiB painted frame and an immediate snapshot before any checks.
        const region_len = 512 * 1024;
        const snapshot = try testing.allocator.alloc(u8, region_len);
        defer testing.allocator.free(snapshot);
        const preserved = 128;
        const sp = residueStackPointer();
        const region: [*]volatile u8 = @ptrFromInt(sp - preserved - region_len);
        inline for (@typeInfo(Operation).@"enum".field_values) |value| {
            const operation: Operation = @fromBackingInt(@intCast(value));
            for (0..region_len) |i| region[i] = 0xa5;
            switch (operation) {
                .public_key => residuePublicKeyFromSeed(M, &seed, &public_key),
                .sign => try residueSignWithContext(M, &seed, noise, &signature),
            }
            for (snapshot, 0..) |*byte, i| byte.* = region[i];

            try expectStackAbsent(snapshot, "seed", &seed);
            try expectStackAbsent(snapshot, "K", &expected.key);
            try expectPolysAbsent(snapshot, "NTT(s1)", &expected.s1_hat.ps);
            try expectPolysAbsent(snapshot, "NTT(s2)", &expected.s2_hat.ps);
            try expectPolysAbsent(snapshot, "NTT(t0)", &expected.t0_hat.ps);
            try expectPolysAbsent(snapshot, "raw s1", &raw_s1.ps);
        }
    }
}

test "mldsa_native matches std deterministic keygen, signing, and verify on all sets" {
    var prng: std.Random.DefaultPrng = .init(0x204f_1954);
    const rand = prng.random();
    inline for (.{
        .{ MLDSA44, crypto.sign.mldsa.MLDSA44 },
        .{ MLDSA65, crypto.sign.mldsa.MLDSA65 },
        .{ MLDSA87, crypto.sign.mldsa.MLDSA87 },
    }) |pair| {
        const native = pair[0];
        const reference = pair[1];
        for (0..4) |round| {
            var seed: [32]u8 = undefined;
            var noise: [32]u8 = undefined;
            rand.bytes(&seed);
            rand.bytes(&noise);
            const ctx: []const u8 = if (round % 2 == 0) "" else "baskingspot-mldsa-ctx";
            const msg = "FIPS 204 differential test payload";

            const native_pk = native.publicKeyFromSeed(&seed);
            const std_kp = reference.newKeyFromSeed(&seed);
            const std_pk = std_kp.pk.toBytes();
            try testing.expectEqualSlices(u8, &std_pk, &native_pk);

            var native_sig: [native.signature_length]u8 = undefined;
            const noise_opt: ?[32]u8 = if (round < 2) null else noise;
            try native.signWithContext(&seed, msg, ctx, noise_opt, &native_sig);

            var signer = try std_kp.sk.signerWithContext(noise_opt, ctx);
            signer.update(msg);
            const std_sig = signer.finalize().toBytes();
            try testing.expectEqualSlices(u8, &std_sig, &native_sig);

            try native.verifyWithContext(&native_pk, msg, &native_sig, ctx);
            try testing.expectError(
                error.SignatureVerificationFailed,
                native.verifyWithContext(&native_pk, "wrong", &native_sig, ctx),
            );
        }
    }
}
