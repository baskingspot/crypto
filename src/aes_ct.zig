//! Constant-time bitsliced AES-128 and AES-256 block cipher.
//!
//! Used for encrypted private-key loading (`decryptCbc`) so key expansion and
//! decryption never touch secret-indexed lookup tables on baseline CPUs where
//! `std.crypto.core.aes` falls back to its T-table implementation.
//!
//! One 16-byte AES block is transposed into eight `u16` bit-planes, one per
//! bit position 0..7 across all 16 bytes (column-major: byte `4*col + row` is
//! bit `4*col + row` of each plane). Every S-box evaluation computes `x^254` in
//! `GF(2^8) / (x^8 + x^4 + x^3 + x + 1)` with pure bitwise arithmetic.

const std = @import("std");
const crypto = std.crypto;
const assert = std.debug.assert;
const math = std.math;
const mem = std.mem;
const testing = std.testing;

const Planes = [8]u16;

fn loadBlock(bytes: [16]u8) Planes {
    var out: Planes = @splat(0);
    inline for (0..16) |idx| {
        const b = bytes[idx];
        inline for (0..8) |bit| {
            out[bit] |= @as(u16, (b >> bit) & 1) << idx;
        }
    }
    return out;
}

fn storeBlock(planes: Planes) [16]u8 {
    var out: [16]u8 = @splat(0);
    inline for (0..16) |idx| {
        var b: u8 = 0;
        inline for (0..8) |bit| {
            b |= @as(u8, @truncate((planes[bit] >> idx) & 1)) << bit;
        }
        out[idx] = b;
    }
    return out;
}

fn xorPlanes(a: Planes, b: Planes) Planes {
    var out: Planes = undefined;
    inline for (0..8) |i| out[i] = a[i] ^ b[i];
    return out;
}

/// Multiply every byte lane by `x` in GF(2^8) modulo `x^8 + x^4 + x^3 + x + 1`.
fn xtime(a: Planes) Planes {
    const top = a[7];
    return .{
        top,
        a[0] ^ top,
        a[1],
        a[2] ^ top,
        a[3] ^ top,
        a[4],
        a[5],
        a[6],
    };
}

fn gfMul(a_in: Planes, b: Planes) Planes {
    var a = a_in;
    var acc: Planes = @splat(0);
    inline for (0..8) |bit| {
        const mask = b[bit];
        inline for (0..8) |k| acc[k] ^= a[k] & mask;
        if (bit < 7) a = xtime(a);
    }
    return acc;
}

fn gfSq(a: Planes) Planes {
    return gfMul(a, a);
}

/// Multiplicative inverse in GF(2^8) via x^254 (with 0 -> 0).
fn gfInv(x: Planes) Planes {
    const x2 = gfSq(x);
    const x3 = gfMul(x2, x);
    const x6 = gfSq(x3);
    const x12 = gfSq(x6);
    const x15 = gfMul(x12, x3);
    const x30 = gfSq(x15);
    const x60 = gfSq(x30);
    const x120 = gfSq(x60);
    const x126 = gfMul(x120, x6);
    const x252 = gfSq(x126);
    return gfMul(x252, x2);
}

fn affine(x: Planes) Planes {
    const c: u8 = 0x63;
    var out: Planes = undefined;
    inline for (0..8) |i| {
        const c_mask: u16 = if (((c >> i) & 1) != 0) 0xffff else 0;
        out[i] = x[i] ^ x[(i + 4) % 8] ^ x[(i + 5) % 8] ^ x[(i + 6) % 8] ^ x[(i + 7) % 8] ^ c_mask;
    }
    return out;
}

fn invAffine(x: Planes) Planes {
    const d: u8 = 0x05;
    var out: Planes = undefined;
    inline for (0..8) |i| {
        const d_mask: u16 = if (((d >> i) & 1) != 0) 0xffff else 0;
        out[i] = x[(i + 2) % 8] ^ x[(i + 5) % 8] ^ x[(i + 7) % 8] ^ d_mask;
    }
    return out;
}

fn subBytes(x: Planes) Planes {
    return affine(gfInv(x));
}

fn invSubBytes(x: Planes) Planes {
    return gfInv(invAffine(x));
}

fn invShiftRows(x: Planes) Planes {
    var out: Planes = undefined;
    inline for (0..8) |i| {
        const p = x[i];
        out[i] = (p & 0x1111) |
            math.rotl(u16, p & 0x2222, 4) |
            math.rotl(u16, p & 0x4444, 8) |
            math.rotr(u16, p & 0x8888, 4);
    }
    return out;
}

fn rotRows1(x: Planes) Planes {
    var out: Planes = undefined;
    inline for (0..8) |i| out[i] = ((x[i] & 0xeeee) >> 1) | ((x[i] & 0x1111) << 3);
    return out;
}

fn rotRows2(x: Planes) Planes {
    var out: Planes = undefined;
    inline for (0..8) |i| out[i] = ((x[i] & 0xcccc) >> 2) | ((x[i] & 0x3333) << 2);
    return out;
}

fn rotRows3(x: Planes) Planes {
    var out: Planes = undefined;
    inline for (0..8) |i| out[i] = ((x[i] & 0x8888) >> 3) | ((x[i] & 0x7777) << 1);
    return out;
}

fn invMixColumns(s: Planes) Planes {
    const x2 = xtime(s);
    const x4 = xtime(x2);
    const x8 = xtime(x4);
    const m0e = xorPlanes(xorPlanes(x8, x4), x2);
    const m0b = xorPlanes(xorPlanes(x8, x2), s);
    const m0d = xorPlanes(xorPlanes(x8, x4), s);
    const m09 = xorPlanes(x8, s);
    return xorPlanes(
        xorPlanes(m0e, rotRows1(m0b)),
        xorPlanes(rotRows2(m0d), rotRows3(m09)),
    );
}

fn subWord(word: [4]u8) [4]u8 {
    var block: [16]u8 = @splat(0);
    block[0..4].* = word;
    const out = storeBlock(subBytes(loadBlock(block)));
    return out[0..4].*;
}

fn rotWord(word: [4]u8) [4]u8 {
    return .{ word[1], word[2], word[3], word[0] };
}

fn xorWord(a: [4]u8, b: [4]u8) [4]u8 {
    return .{ a[0] ^ b[0], a[1] ^ b[1], a[2] ^ b[2], a[3] ^ b[3] };
}

const rcon = [_]u8{ 0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40, 0x80, 0x1b, 0x36 };

fn AesDecryptCtx(comptime key_bits: comptime_int) type {
    comptime assert(key_bits == 128 or key_bits == 256);
    const key_len = key_bits / 8;
    const nk = key_len / 4;
    const nr = nk + 6;

    return struct {
        const Self = @This();
        round_keys: [nr + 1]Planes,

        pub fn init(key: [key_len]u8) Self {
            var self: Self = undefined;
            initInto(&self, key);
            return self;
        }

        pub fn initInto(ctx: *Self, key: [key_len]u8) void {
            var words: [4 * (nr + 1)][4]u8 = undefined;
            defer crypto.secureZero(u8, mem.asBytes(&words));
            for (0..nk) |i| words[i] = key[i * 4 ..][0..4].*;
            for (nk..words.len) |i| {
                var temp = words[i - 1];
                if (i % nk == 0) {
                    temp = subWord(rotWord(temp));
                    temp[0] ^= rcon[i / nk - 1];
                } else if (nk > 6 and i % nk == 4) {
                    temp = subWord(temp);
                }
                words[i] = xorWord(words[i - nk], temp);
            }

            for (0..nr + 1) |round| {
                var block: [16]u8 = undefined;
                defer crypto.secureZero(u8, &block);
                for (0..4) |col| {
                    block[col * 4 ..][0..4].* = words[round * 4 + col];
                }
                ctx.round_keys[round] = loadBlock(block);
            }
        }

        pub fn decrypt(self: *const Self, out: *[16]u8, input: *const [16]u8) void {
            var state = xorPlanes(loadBlock(input.*), self.round_keys[nr]);
            var round: usize = nr - 1;
            while (round >= 1) : (round -= 1) {
                state = invShiftRows(state);
                state = invSubBytes(state);
                state = xorPlanes(state, self.round_keys[round]);
                state = invMixColumns(state);
            }
            state = invShiftRows(state);
            state = invSubBytes(state);
            state = xorPlanes(state, self.round_keys[0]);
            out.* = storeBlock(state);
        }
    };
}

pub const Aes128DecryptCtx = AesDecryptCtx(128);
pub const Aes256DecryptCtx = AesDecryptCtx(256);

test "aes_ct AES-128 matches FIPS 197 Appendix C.1" {
    const key = [16]u8{
        0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07,
        0x08, 0x09, 0x0a, 0x0b, 0x0c, 0x0d, 0x0e, 0x0f,
    };
    const expected_pt = [16]u8{
        0x00, 0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77,
        0x88, 0x99, 0xaa, 0xbb, 0xcc, 0xdd, 0xee, 0xff,
    };
    const ct = [16]u8{
        0x69, 0xc4, 0xe0, 0xd8, 0x6a, 0x7b, 0x04, 0x30,
        0xd8, 0xcd, 0xb7, 0x80, 0x70, 0xb4, 0xc5, 0x5a,
    };
    const ctx: Aes128DecryptCtx = .init(key);
    var pt: [16]u8 = undefined;
    ctx.decrypt(&pt, &ct);
    try testing.expectEqualSlices(u8, &expected_pt, &pt);
}

test "aes_ct AES-256 matches FIPS 197 Appendix C.3" {
    const key = [32]u8{
        0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07,
        0x08, 0x09, 0x0a, 0x0b, 0x0c, 0x0d, 0x0e, 0x0f,
        0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17,
        0x18, 0x19, 0x1a, 0x1b, 0x1c, 0x1d, 0x1e, 0x1f,
    };
    const expected_pt = [16]u8{
        0x00, 0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77,
        0x88, 0x99, 0xaa, 0xbb, 0xcc, 0xdd, 0xee, 0xff,
    };
    const ct = [16]u8{
        0x8e, 0xa2, 0xb7, 0xca, 0x51, 0x67, 0x45, 0xbf,
        0xea, 0xfc, 0x49, 0x90, 0x4b, 0x49, 0x60, 0x89,
    };
    const ctx: Aes256DecryptCtx = .init(key);
    var pt: [16]u8 = undefined;
    ctx.decrypt(&pt, &ct);
    try testing.expectEqualSlices(u8, &expected_pt, &pt);
}

test "aes_ct matches std AES-128 and AES-256 over random blocks" {
    var prng: std.Random.DefaultPrng = .init(0xae5c_7128);
    const rand = prng.random();
    for (0..32) |_| {
        var key128: [16]u8 = undefined;
        var key256: [32]u8 = undefined;
        var pt: [16]u8 = undefined;
        rand.bytes(&key128);
        rand.bytes(&key256);
        rand.bytes(&pt);

        var ct128: [16]u8 = undefined;
        crypto.core.aes.Aes128.initEnc(key128).encrypt(&ct128, &pt);
        var out128: [16]u8 = undefined;
        const dec128: Aes128DecryptCtx = .init(key128);
        dec128.decrypt(&out128, &ct128);
        try testing.expectEqualSlices(u8, &pt, &out128);

        var ct256: [16]u8 = undefined;
        crypto.core.aes.Aes256.initEnc(key256).encrypt(&ct256, &pt);
        var out256: [16]u8 = undefined;
        const dec256: Aes256DecryptCtx = .init(key256);
        dec256.decrypt(&out256, &ct256);
        try testing.expectEqualSlices(u8, &pt, &out256);
    }
}
