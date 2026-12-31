// The unroll8 composition is changed for Zig from OpenSSL 4.1.1; see THIRD_PARTY.md.
//! AES-GCM composition for the aarch64 4x and unroll8 stitched kernels.
//!
//! AAD, partial blocks, the length block, and authentication stay here, outside
//! the assembly kernels. The payload loops are the checked-in translations in
//! `src/asm/aes_gcm_armv8.S` and `aes_gcm_armv8_unroll8_openssl.S`.

const std = @import("std");
const crypto = std.crypto;
const assert = std.debug.assert;
const mem = std.mem;
const testing = std.testing;
const builtin = @import("builtin");

const arch = @import("arch");
const stdx = @import("stdx");
const ct = stdx.ct;

const cpu = @import("cpu.zig");

pub const compiled = cpu.aarch64_asm;

const block_length = 16;
// On CPUs with EOR3 (`has_unroll8`), `CachedKey` keeps the GHASH table in
// native unroll8 layout right after `xi`, so the unroll8 kernel runs in place
// with zero table copy or shuffle and beats the 4x fallback at every full-block
// length. The cutoff is 16 bytes (one full AES block), not 512 bytes.
// Non-EOR3 CPUs keep `has_unroll8 == false` and use the 4x kernel. Valgrind
// masks SHA3 out of HWCAP, so memcheck exercises only the 4x kernel; the
// unroll8 path has no memcheck coverage.
const unroll8_threshold = 16;
// OpenSSL's unroll8 kernel addresses H1-H8 through Xi, matching the Xi, H,
// Htable fields in gcm128_context. The 4x fallback uses only the first six
// entries, through H4 and its Karatsuba constants. The AWS-LC and OpenSSL
// generators use opposite 64-bit lane order, so each path has its own gmult.
const HTable = [12][block_length]u8;
const Vec = @Vector(2, u64);

// AES_KEY's round keys and rounds field have the layout both assembly kernels
// expect. Unused slots are zeroed because the AWS-LC AES-128 path loads later
// keys before its round-count branch, but never uses them as round keys.
pub const AesKey = extern struct {
    round_keys: [15][block_length]u8,
    rounds: u32,
};

comptime {
    assert(@sizeOf(AesKey) == 244);
    assert(@offsetOf(AesKey, "rounds") == 240);
    assert(@sizeOf(HTable) == 192);
}

extern fn baskingspot_aes128_set_encrypt_key_v8(
    secret: *const [16]u8,
    key: *AesKey,
) callconv(.c) void;
extern fn baskingspot_aes256_set_encrypt_key_v8(
    secret: *const [32]u8,
    key: *AesKey,
) callconv(.c) void;
extern fn baskingspot_gcm_init_v8(table: *HTable, h: *const [block_length]u8) callconv(.c) void;
extern fn baskingspot_gcm_unroll8_init_v8(
    table: *HTable,
    h: *const [block_length]u8,
) callconv(.c) void;
extern fn baskingspot_gcm_gmult_v8(xi: *[block_length]u8, table: *const HTable) callconv(.c) void;
extern fn baskingspot_gcm_unroll8_gmult_v8(
    xi: *[block_length]u8,
    table: *const HTable,
) callconv(.c) void;
extern fn baskingspot_aes_gcm_enc_kernel(
    input: [*]const u8,
    len_bits: u64,
    output: [*]u8,
    xi: *[block_length]u8,
    counter: *[block_length]u8,
    key: *const AesKey,
    table: *const HTable,
) callconv(.c) usize;
extern fn baskingspot_aes_gcm_dec_kernel(
    input: [*]const u8,
    len_bits: u64,
    output: [*]u8,
    xi: *[block_length]u8,
    counter: *[block_length]u8,
    key: *const AesKey,
    table: *const HTable,
) callconv(.c) usize;
extern fn baskingspot_unroll8_eor3_aes_gcm_enc_128_kernel(
    input: [*]const u8,
    len_bits: u64,
    output: [*]u8,
    xi: *[block_length]u8,
    counter: *[block_length]u8,
    key: *const AesKey,
) callconv(.c) usize;
extern fn baskingspot_unroll8_eor3_aes_gcm_dec_128_kernel(
    input: [*]const u8,
    len_bits: u64,
    output: [*]u8,
    xi: *[block_length]u8,
    counter: *[block_length]u8,
    key: *const AesKey,
) callconv(.c) usize;
extern fn baskingspot_unroll8_eor3_aes_gcm_enc_256_kernel(
    input: [*]const u8,
    len_bits: u64,
    output: [*]u8,
    xi: *[block_length]u8,
    counter: *[block_length]u8,
    key: *const AesKey,
) callconv(.c) usize;
extern fn baskingspot_unroll8_eor3_aes_gcm_dec_256_kernel(
    input: [*]const u8,
    len_bits: u64,
    output: [*]u8,
    xi: *[block_length]u8,
    counter: *[block_length]u8,
    key: *const AesKey,
) callconv(.c) usize;

/// Linux `AT_HWCAP` and macOS `sysctlbyname` report the instructions used by
/// the kernels. Other aarch64 targets and targets without AES+PMULL retain the
/// generic native implementation; SHA3/EOR3 selects unroll8 over the 4x
/// fallback. Detection runs once; every later call reads an atomic.
fn detectAvailable() bool {
    const info = arch.aarch64.detect();
    return info.has(.aes) and info.has(.pmull);
}

fn detectUnroll8Available() bool {
    return detectAvailable() and arch.aarch64.detect().has(.sha3);
}

pub fn available() bool {
    if (comptime !compiled) return false;
    return detectAvailable();
}

/// Single-block AES-128 encryption needs only ARMv8 AES (`aese`/`aesmc`), not
/// `pmull` or `sha3`.
pub fn blockAvailable() bool {
    if (comptime !compiled) return false;
    return arch.aarch64.detect().has(.aes);
}

fn unroll8Available() bool {
    if (comptime !compiled) return false;
    return detectUnroll8Available();
}

pub fn expandKeyInto(out: *AesKey, secret: anytype) void {
    comptime assert(secret.len == 16 or secret.len == 32);
    out.* = .{ .round_keys = @splat(@splat(0)), .rounds = 0 };
    if (comptime secret.len == 16) {
        baskingspot_aes128_set_encrypt_key_v8(secret, out);
    } else {
        baskingspot_aes256_set_encrypt_key_v8(secret, out);
    }
    assert(out.rounds == if (comptime secret.len == 16) 10 else 14);
}

inline fn encryptBlockRounds(
    comptime rounds: usize,
    key: *const AesKey,
    input: Vec,
) Vec {
    var state = input;
    inline for (0..rounds - 1) |round| {
        const rk = mem.bytesToValue(Vec, &key.round_keys[round]);
        state = asm (
            \\.arch_extension aes
            \\ aese %[s].16b, %[k].16b
            \\ aesmc %[s].16b, %[s].16b
            : [s] "=w" (-> Vec),
            : [_] "0" (state),
              [k] "w" (rk),
        );
    }
    const last_rk = mem.bytesToValue(Vec, &key.round_keys[rounds - 1]);
    state = asm (
        \\.arch_extension aes
        \\ aese %[s].16b, %[k].16b
        : [s] "=w" (-> Vec),
        : [_] "0" (state),
          [k] "w" (last_rk),
    );
    return state ^ mem.bytesToValue(Vec, &key.round_keys[rounds]);
}

pub fn encryptBlock(
    key: *const AesKey,
    input: *const [block_length]u8,
    output: *[block_length]u8,
) void {
    assert(key.rounds == 10 or key.rounds == 14);
    const in_vec = mem.bytesToValue(Vec, input);
    const out_vec = switch (key.rounds) {
        10 => encryptBlockRounds(10, key, in_vec),
        14 => encryptBlockRounds(14, key, in_vec),
        else => unreachable,
    };
    output.* = mem.toBytes(out_vec);
}

// Inline single-block GHASH multiply matching `baskingspot_gcm_unroll8_gmult_v8`
// (H in OpenSSL unroll8 lane order, h_mid = Karatsuba H.lo ^ H.hi).
inline fn gmultVec(xi: Vec, h: Vec, h_mid: Vec) Vec {
    if (comptime builtin.cpu.arch.endian() != .little) {
        var bytes = mem.toBytes(xi);
        var tbl: HTable = undefined;
        tbl[0] = mem.toBytes(h);
        tbl[1] = mem.toBytes(h_mid);
        baskingspot_gcm_unroll8_gmult_v8(&bytes, &tbl);
        return mem.bytesToValue(Vec, &bytes);
    }
    return asm (
        \\.arch_extension aes
        \\ movi v19.16b, #0xe1
        \\ shl v19.2d, v19.2d, #57
        \\ rev64 v17.16b, %[xi].16b
        \\ ext v3.16b, v17.16b, v17.16b, #8
        \\ pmull v0.1q, %[h].1d, v3.1d
        \\ eor v17.16b, v17.16b, v3.16b
        \\ pmull2 v2.1q, %[h].2d, v3.2d
        \\ pmull v1.1q, %[hm].1d, v17.1d
        \\ ext v17.16b, v0.16b, v2.16b, #8
        \\ eor v18.16b, v0.16b, v2.16b
        \\ eor v1.16b, v1.16b, v17.16b
        \\ eor v1.16b, v1.16b, v18.16b
        \\ pmull v18.1q, v0.1d, v19.1d
        \\ ins v2.d[0], v1.d[1]
        \\ ins v1.d[1], v0.d[0]
        \\ eor v0.16b, v1.16b, v18.16b
        \\ ext v18.16b, v0.16b, v0.16b, #8
        \\ pmull v0.1q, v0.1d, v19.1d
        \\ eor v18.16b, v18.16b, v2.16b
        \\ eor v0.16b, v0.16b, v18.16b
        \\ rev64 v0.16b, v0.16b
        \\ ext %[out].16b, v0.16b, v0.16b, #8
        : [out] "=&w" (-> Vec),
        : [xi] "w" (xi),
          [h] "w" (h),
          [hm] "w" (h_mid),
        : .{
          .v0 = true,
          .v1 = true,
          .v2 = true,
          .v3 = true,
          .v17 = true,
          .v18 = true,
          .v19 = true,
        });
}

inline fn absorbVec(
    initial_xi: Vec,
    h: Vec,
    h_mid: Vec,
    bytes: []const u8,
) Vec {
    var xi = initial_xi;
    if (bytes.len == 0) return xi;
    if (bytes.len == block_length) {
        return gmultVec(xi ^ mem.bytesToValue(Vec, bytes[0..block_length]), h, h_mid);
    }
    var offset: usize = 0;
    while (offset + block_length <= bytes.len) : (offset += block_length) {
        const blk = mem.bytesToValue(Vec, bytes[offset..][0..block_length]);
        xi = gmultVec(xi ^ blk, h, h_mid);
    }
    if (offset == bytes.len) return xi;
    var final_block: [block_length]u8 = @splat(0);
    @memcpy(final_block[0 .. bytes.len - offset], bytes[offset..]);
    return gmultVec(xi ^ mem.bytesToValue(Vec, &final_block), h, h_mid);
}

inline fn scrubVec(ptr: *align(16) [block_length]u8) void {
    const zero: Vec = @splat(0);
    @as(*volatile Vec, @ptrCast(ptr)).* = zero;
}

inline fn scrubTable(table: *align(16) HTable) void {
    const zero: Vec = @splat(0);
    const vecs: *volatile [12]Vec = @ptrCast(table);
    inline for (0..12) |i| vecs[i] = zero;
}

// The 4x (AWS-LC) and unroll8 (OpenSSL) init routines emit the same H powers
// with opposite 64-bit lane order for entries 0, 2, 3, and 5; entries 1 and 4
// already agree, and unroll8 also fills entries 6..11 with H^5..H^8.
// When `has_unroll8` is true, `CachedKey` stores the 192-byte table in native
// unroll8 order so the hot unroll8 path copies without shuffling; when
// `has_unroll8` is false (non-EOR3 CPUs), it stores native 4x order directly.
inline fn swapLanes(value: Vec) Vec {
    return @shuffle(u64, value, undefined, [2]i32{ 1, 0 });
}

inline fn load4xTable(src: *const HTable, dst: *HTable) void {
    inline for (0..6) |i| {
        const value = mem.bytesToValue(Vec, &src[i]);
        const restored = if (i == 0 or i == 2 or i == 3 or i == 5)
            swapLanes(value)
        else
            value;
        dst[i] = mem.toBytes(restored);
    }
}

/// Key-dependent state shared by every seal/open under one AEAD context.
///
/// `xi` sits immediately before a 16-byte spacer (holding `has_unroll8`) and
/// the 192-byte `HTable` at offset 32, matching OpenSSL's `gcm128_context`
/// layout so mutable callers (`crypto.aead.Context`, `EncryptContext`,
/// `DecryptContext`) run the `unroll8` kernel directly in place without
/// copying or scrubbing the 192-byte table per packet. `xi` is zeroed before
/// returning from every call.
pub const CachedKey = extern struct {
    xi: [block_length]u8 align(16),
    has_unroll8: bool,
    reserved: [block_length - 1]u8,
    table: HTable align(16),
    key: AesKey,

    comptime {
        assert(@offsetOf(CachedKey, "xi") == 0);
        assert(@offsetOf(CachedKey, "table") == 32);
    }

    fn initKernelsInto(out: *CachedKey, secret: anytype, unroll8: bool) void {
        out.xi = @splat(0);
        out.reserved = @splat(0);
        expandKeyInto(&out.key, secret);
        out.table = @splat(@splat(0));
        var h: [block_length]u8 = undefined;
        defer crypto.secureZero(u8, &h);
        ghashSubkeyInto(&out.key, &h);
        if (unroll8) {
            baskingspot_gcm_unroll8_init_v8(&out.table, &h);
        } else {
            baskingspot_gcm_init_v8(&out.table, &h);
        }
        out.has_unroll8 = unroll8;
    }

    pub fn initInto(out: *CachedKey, secret: anytype) void {
        initKernelsInto(out, secret, unroll8Available());
    }

    fn initForLengthInto(out: *CachedKey, secret: anytype, message_len: usize) void {
        initKernelsInto(
            out,
            secret,
            unroll8Available() and message_len >= unroll8_threshold,
        );
    }
};

fn ghashSubkeyInto(key: *const AesKey, out: *[block_length]u8) void {
    var h: [block_length]u8 = undefined;
    defer crypto.secureZero(u8, &h);
    encryptBlock(key, &@splat(0), &h);
    // CRYPTO_ghash_init passes two big-endian loads stored in native u64s.
    inline for (0..2) |half| {
        inline for (0..8) |i| out[half * 8 + i] = h[half * 8 + 7 - i];
    }
}

// Xi must be immediately followed by H and Htable for OpenSSL's Xi-relative
// H-power loads. The unroll8 kernels address Htable at offset 32 from Xi and
// never read the H slot, so it stays as a spacer.
const Unroll8State = extern struct {
    xi: [block_length]u8 align(16),
    reserved: [block_length]u8 align(16),
    table: HTable align(16),
};

comptime {
    assert(@offsetOf(Unroll8State, "xi") == 0);
    assert(@offsetOf(Unroll8State, "reserved") == 16);
    assert(@offsetOf(Unroll8State, "table") == 32);
}

fn kernelBitLength(full_len: usize) u64 {
    assert(full_len <= std.math.maxInt(u32));
    const len_bits = @as(u64, full_len) * 8;
    assert(len_bits <= std.math.maxInt(u64));
    return len_bits;
}

inline fn unroll8CryptRounds(
    comptime is_decrypt: bool,
    comptime rounds: usize,
    input: [*]const u8,
    len_bits: u64,
    output: [*]u8,
    xi: *[block_length]u8,
    counter: *[block_length]u8,
    key: *const AesKey,
) usize {
    return if (rounds == 10)
        if (is_decrypt)
            baskingspot_unroll8_eor3_aes_gcm_dec_128_kernel(
                input,
                len_bits,
                output,
                xi,
                counter,
                key,
            )
        else
            baskingspot_unroll8_eor3_aes_gcm_enc_128_kernel(
                input,
                len_bits,
                output,
                xi,
                counter,
                key,
            )
    else if (is_decrypt)
        baskingspot_unroll8_eor3_aes_gcm_dec_256_kernel(
            input,
            len_bits,
            output,
            xi,
            counter,
            key,
        )
    else
        baskingspot_unroll8_eor3_aes_gcm_enc_256_kernel(
            input,
            len_bits,
            output,
            xi,
            counter,
            key,
        );
}

inline fn makeLengthVec(ad_len: usize, input_len: usize) Vec {
    const ad_bits = @as(u64, ad_len) * 8;
    const msg_bits = @as(u64, input_len) * 8;
    if (comptime builtin.cpu.arch.endian() == .little) {
        return .{ @byteSwap(ad_bits), @byteSwap(msg_bits) };
    }
    return .{ ad_bits, msg_bits };
}

inline fn ctEqTag(a: Vec, b: Vec) u8 {
    const diff = a ^ b;
    var acc: u64 = diff[0] | diff[1];
    // Fold 64-bit nonzero into 1 bit without branching (constant-time).
    acc |= acc >> 32;
    acc |= acc >> 16;
    acc |= acc >> 8;
    acc |= acc >> 4;
    acc |= acc >> 2;
    acc |= acc >> 1;
    return @truncate((acc & 1) ^ 1);
}

inline fn makeCounterVecs(npub: [12]u8) struct { j0: Vec, j2: Vec, j3: Vec } {
    const lo = mem.readInt(u64, npub[0..8], .little);
    const mid: u64 = mem.readInt(u32, npub[8..12], .little);
    if (comptime builtin.cpu.arch.endian() == .little) {
        return .{
            .j0 = .{ lo, mid | (@as(u64, 0x0100_0000) << 32) },
            .j2 = .{ lo, mid | (@as(u64, 0x0200_0000) << 32) },
            .j3 = .{ lo, mid | (@as(u64, 0x0300_0000) << 32) },
        };
    }
    const lo_be = mem.readInt(u64, npub[0..8], .big);
    const mid_be: u64 = mem.readInt(u32, npub[8..12], .big);
    return .{
        .j0 = .{ lo_be, (mid_be << 32) | 1 },
        .j2 = .{ lo_be, (mid_be << 32) | 2 },
        .j3 = .{ lo_be, (mid_be << 32) | 3 },
    };
}

fn cryptSpecialized(
    comptime is_decrypt: bool,
    comptime use_unroll8: bool,
    comptime rounds: usize,
    comptime in_place_xi: bool,
    output: []u8,
    input: []const u8,
    ad: []const u8,
    npub: [12]u8,
    cached: if (in_place_xi) *CachedKey else *const CachedKey,
) Vec {
    assert(output.len == input.len);
    assert(input.len <= block_length * ((1 << 32) - 2));
    assert(!use_unroll8 or cached.has_unroll8);
    assert(cached.key.rounds == rounds);

    // Build J0 (counter = 1) and J2 (counter = 2) in registers so J0 enters
    // AES directly without a narrow-store -> wide-load forwarding stall.
    const ctrs = makeCounterVecs(npub);
    const tag_mask = encryptBlockRounds(rounds, &cached.key, ctrs.j0);
    var counter: [block_length]u8 align(16) = mem.toBytes(ctrs.j2);
    defer scrubVec(&counter);

    const h_raw = mem.bytesToValue(Vec, &cached.table[0]);
    const h = if (comptime use_unroll8)
        h_raw
    else if (cached.has_unroll8)
        h_raw
    else
        swapLanes(h_raw);
    const h_mid = mem.bytesToValue(Vec, &cached.table[1]);

    const xi_after_ad = absorbVec(@splat(0), h, h_mid, ad);
    const full_len = input.len & ~@as(usize, block_length - 1);

    var xi_vec = xi_after_ad;
    if (comptime use_unroll8) {
        if (comptime in_place_xi) {
            cached.xi = mem.toBytes(xi_after_ad);
            defer scrubVec(&cached.xi);
            if (full_len != 0) {
                const processed = unroll8CryptRounds(
                    is_decrypt,
                    rounds,
                    input.ptr,
                    kernelBitLength(full_len),
                    output.ptr,
                    &cached.xi,
                    &counter,
                    &cached.key,
                );
                assert(processed == full_len);
            }
            xi_vec = mem.bytesToValue(Vec, &cached.xi);
        } else {
            var u8_state: Unroll8State = undefined;
            u8_state.xi = mem.toBytes(xi_after_ad);
            u8_state.table = cached.table;
            defer {
                scrubVec(&u8_state.xi);
                scrubTable(&u8_state.table);
            }
            if (full_len != 0) {
                const processed = unroll8CryptRounds(
                    is_decrypt,
                    rounds,
                    input.ptr,
                    kernelBitLength(full_len),
                    output.ptr,
                    &u8_state.xi,
                    &counter,
                    &cached.key,
                );
                assert(processed == full_len);
            }
            xi_vec = mem.bytesToValue(Vec, &u8_state.xi);
        }
    } else {
        var xi_buf: [block_length]u8 align(16) = mem.toBytes(xi_after_ad);
        defer scrubVec(&xi_buf);
        if (full_len != 0) {
            var local_4x: HTable align(16) = undefined;
            const table_ptr: *const HTable = if (cached.has_unroll8) blk: {
                load4xTable(&cached.table, &local_4x);
                break :blk &local_4x;
            } else &cached.table;
            defer if (cached.has_unroll8) scrubTable(&local_4x);
            const full_len_bits = kernelBitLength(full_len);
            const processed = if (is_decrypt)
                baskingspot_aes_gcm_dec_kernel(
                    input.ptr,
                    full_len_bits,
                    output.ptr,
                    &xi_buf,
                    &counter,
                    &cached.key,
                    table_ptr,
                )
            else
                baskingspot_aes_gcm_enc_kernel(
                    input.ptr,
                    full_len_bits,
                    output.ptr,
                    &xi_buf,
                    &counter,
                    &cached.key,
                    table_ptr,
                );
            assert(processed == full_len);
        }
        xi_vec = mem.bytesToValue(Vec, &xi_buf);
    }

    // Reload H and H_mid from L1-resident cached.table after the assembly call
    // instead of spilling two 128-bit registers across the call boundary.
    const h_post_raw = mem.bytesToValue(Vec, &cached.table[0]);
    const h_post = if (comptime use_unroll8)
        h_post_raw
    else if (cached.has_unroll8)
        h_post_raw
    else
        swapLanes(h_post_raw);
    const h_mid_post = mem.bytesToValue(Vec, &cached.table[1]);

    if (full_len != input.len) {
        const ctr_vec = mem.bytesToValue(Vec, &counter);
        var stream: [block_length]u8 align(16) = mem.toBytes(
            encryptBlockRounds(rounds, &cached.key, ctr_vec),
        );
        defer scrubVec(&stream);
        var final_block: [block_length]u8 = @splat(0);
        defer crypto.secureZero(u8, &final_block);
        for (input[full_len..], 0..) |byte, i| {
            const transformed = byte ^ stream[i];
            output[full_len + i] = transformed;
            final_block[i] = if (is_decrypt) byte else transformed;
        }
        xi_vec = gmultVec(xi_vec ^ mem.bytesToValue(Vec, &final_block), h_post, h_mid_post);
    }

    const final_xi = gmultVec(xi_vec ^ makeLengthVec(ad.len, input.len), h_post, h_mid_post);
    return final_xi ^ tag_mask;
}

fn crypt(
    comptime is_decrypt: bool,
    output: []u8,
    input: []const u8,
    ad: []const u8,
    npub: [12]u8,
    cached: *const CachedKey,
    use_unroll8: bool,
) [block_length]u8 {
    return mem.toBytes(switch (cached.key.rounds) {
        10 => if (use_unroll8)
            cryptSpecialized(is_decrypt, true, 10, false, output, input, ad, npub, cached)
        else
            cryptSpecialized(is_decrypt, false, 10, false, output, input, ad, npub, cached),
        14 => if (use_unroll8)
            cryptSpecialized(is_decrypt, true, 14, false, output, input, ad, npub, cached)
        else
            cryptSpecialized(is_decrypt, false, 14, false, output, input, ad, npub, cached),
        else => unreachable,
    });
}

fn useUnroll8(cached: *const CachedKey, message_len: usize) bool {
    return cached.has_unroll8 and message_len >= unroll8_threshold;
}

/// Two-slice zero-copy encrypt for unroll8 when `head` fits within the first
/// 16-byte AES block (`1 <= head.len <= 16`) and total length reaches the
/// unroll8 threshold. Combines `head` with the leading bytes of `body` for
/// block 0 (counter 2) and feeds `body[16 - head.len ..]` directly into the
/// stitched unroll8 kernel at counter 3 without copying `body`.
fn encrypt2Unroll8Mut(
    comptime rounds: usize,
    output: []u8,
    head: []const u8,
    body: []const u8,
    ad: []const u8,
    npub: [12]u8,
    cached: *CachedKey,
) Vec {
    const total_len = head.len + body.len;
    assert(output.len == total_len);
    assert(head.len > 0);
    assert(head.len <= block_length);
    assert(total_len >= block_length);
    assert(cached.has_unroll8);
    assert(cached.key.rounds == rounds);

    const ctrs = makeCounterVecs(npub);
    const tag_mask = encryptBlockRounds(rounds, &cached.key, ctrs.j0);
    const h = mem.bytesToValue(Vec, &cached.table[0]);
    const h_mid = mem.bytesToValue(Vec, &cached.table[1]);

    const xi_after_ad = absorbVec(@splat(0), h, h_mid, ad);

    var first_in: [block_length]u8 align(16) = undefined;
    defer scrubVec(&first_in);
    @memcpy(first_in[0..head.len], head);
    const take = block_length - head.len;
    if (take > 0) @memcpy(first_in[head.len..block_length], body[0..take]);
    const first_ct = encryptBlockRounds(rounds, &cached.key, ctrs.j2) ^
        mem.bytesToValue(Vec, &first_in);
    output[0..block_length].* = mem.toBytes(first_ct);
    const xi_after_first = gmultVec(xi_after_ad ^ first_ct, h, h_mid);

    const rest = body[take..];
    const full_len = rest.len & ~@as(usize, block_length - 1);
    var counter: [block_length]u8 align(16) = mem.toBytes(ctrs.j3);
    defer scrubVec(&counter);

    cached.xi = mem.toBytes(xi_after_first);
    defer scrubVec(&cached.xi);
    if (full_len != 0) {
        const processed = unroll8CryptRounds(
            false,
            rounds,
            rest.ptr,
            kernelBitLength(full_len),
            output.ptr + block_length,
            &cached.xi,
            &counter,
            &cached.key,
        );
        assert(processed == full_len);
    }
    var xi_vec = mem.bytesToValue(Vec, &cached.xi);

    const h_post = mem.bytesToValue(Vec, &cached.table[0]);
    const h_mid_post = mem.bytesToValue(Vec, &cached.table[1]);

    if (full_len != rest.len) {
        const ctr_vec = mem.bytesToValue(Vec, &counter);
        var stream: [block_length]u8 align(16) = mem.toBytes(
            encryptBlockRounds(rounds, &cached.key, ctr_vec),
        );
        defer scrubVec(&stream);
        var final_block: [block_length]u8 = @splat(0);
        defer crypto.secureZero(u8, &final_block);
        const out_tail = output[block_length + full_len ..];
        for (rest[full_len..], 0..) |byte, i| {
            const transformed = byte ^ stream[i];
            out_tail[i] = transformed;
            final_block[i] = transformed;
        }
        xi_vec = gmultVec(xi_vec ^ mem.bytesToValue(Vec, &final_block), h_post, h_mid_post);
    }

    const final_xi = gmultVec(xi_vec ^ makeLengthVec(ad.len, total_len), h_post, h_mid_post);
    return final_xi ^ tag_mask;
}

pub fn encrypt2CachedMut(
    comptime rounds: usize,
    ciphertext: []u8,
    tag: *[block_length]u8,
    head: []const u8,
    body: []const u8,
    ad: []const u8,
    npub: [12]u8,
    cached: *CachedKey,
) void {
    const total_len = head.len + body.len;
    assert(ciphertext.len == total_len);
    if (head.len == 0) {
        return encryptCachedMut(rounds, ciphertext, tag, body, ad, npub, cached);
    }
    if (body.len == 0) {
        return encryptCachedMut(rounds, ciphertext, tag, head, ad, npub, cached);
    }
    if (head.len <= block_length and useUnroll8(cached, total_len)) {
        tag.* = mem.toBytes(
            encrypt2Unroll8Mut(rounds, ciphertext, head, body, ad, npub, cached),
        );
        return;
    }
    @memcpy(ciphertext[0..head.len], head);
    @memcpy(ciphertext[head.len..], body);
    encryptCachedMut(rounds, ciphertext, tag, ciphertext, ad, npub, cached);
}

pub fn encryptCachedMut(
    comptime rounds: usize,
    ciphertext: []u8,
    tag: *[block_length]u8,
    plaintext: []const u8,
    ad: []const u8,
    npub: [12]u8,
    cached: *CachedKey,
) void {
    const computed = if (useUnroll8(cached, plaintext.len))
        cryptSpecialized(false, true, rounds, true, ciphertext, plaintext, ad, npub, cached)
    else
        @call(
            .never_inline,
            cryptSpecialized,
            .{ false, false, rounds, true, ciphertext, plaintext, ad, npub, cached },
        );
    tag.* = mem.toBytes(computed);
}

pub fn decryptCachedMut(
    comptime rounds: usize,
    plaintext: []u8,
    ciphertext: []const u8,
    tag: *const [block_length]u8,
    ad: []const u8,
    npub: [12]u8,
    cached: *CachedKey,
) crypto.errors.AuthenticationError!void {
    const computed = if (useUnroll8(cached, ciphertext.len))
        cryptSpecialized(true, true, rounds, true, plaintext, ciphertext, ad, npub, cached)
    else
        @call(
            .never_inline,
            cryptSpecialized,
            .{ true, false, rounds, true, plaintext, ciphertext, ad, npub, cached },
        );
    var valid = ctEqTag(computed, mem.bytesToValue(Vec, tag));
    ct.declassify(&valid);
    if (valid == 0) {
        crypto.secureZero(u8, plaintext);
        return error.AuthenticationFailed;
    }
}

pub fn encryptCached(
    ciphertext: []u8,
    tag: *[block_length]u8,
    plaintext: []const u8,
    ad: []const u8,
    npub: [12]u8,
    cached: *const CachedKey,
) void {
    tag.* = crypt(
        false,
        ciphertext,
        plaintext,
        ad,
        npub,
        cached,
        useUnroll8(cached, plaintext.len),
    );
}

pub fn decryptCached(
    plaintext: []u8,
    ciphertext: []const u8,
    tag: [block_length]u8,
    ad: []const u8,
    npub: [12]u8,
    cached: *const CachedKey,
) crypto.errors.AuthenticationError!void {
    const computed = switch (cached.key.rounds) {
        10 => if (useUnroll8(cached, ciphertext.len))
            cryptSpecialized(true, true, 10, false, plaintext, ciphertext, ad, npub, cached)
        else
            cryptSpecialized(true, false, 10, false, plaintext, ciphertext, ad, npub, cached),
        14 => if (useUnroll8(cached, ciphertext.len))
            cryptSpecialized(true, true, 14, false, plaintext, ciphertext, ad, npub, cached)
        else
            cryptSpecialized(true, false, 14, false, plaintext, ciphertext, ad, npub, cached),
        else => unreachable,
    };
    var valid = ctEqTag(computed, mem.bytesToValue(Vec, &tag));
    ct.declassify(&valid);
    if (valid == 0) {
        crypto.secureZero(u8, plaintext);
        return error.AuthenticationFailed;
    }
}

pub fn encrypt(
    ciphertext: []u8,
    tag: *[block_length]u8,
    plaintext: []const u8,
    ad: []const u8,
    npub: [12]u8,
    key: anytype,
) void {
    var cached: CachedKey = undefined;
    CachedKey.initForLengthInto(&cached, key, plaintext.len);
    defer crypto.secureZero(u8, mem.asBytes(&cached));
    encryptCached(ciphertext, tag, plaintext, ad, npub, &cached);
}

pub fn decrypt(
    plaintext: []u8,
    ciphertext: []const u8,
    tag: [block_length]u8,
    ad: []const u8,
    npub: [12]u8,
    key: anytype,
) crypto.errors.AuthenticationError!void {
    var cached: CachedKey = undefined;
    CachedKey.initForLengthInto(&cached, key, ciphertext.len);
    defer crypto.secureZero(u8, mem.asBytes(&cached));
    return decryptCached(plaintext, ciphertext, tag, ad, npub, &cached);
}

fn expectKernelDifferential(comptime Gcm: type, key: [Gcm.key_length]u8) !void {
    if (comptime !compiled) return error.SkipZigTest;
    if (!available()) return error.SkipZigTest;

    const max_message = 16 * 1024 + 1;
    const boundaries = [_]usize{
        127, 128, 129, 255, 256, 257, 1023, 1024, 1025, 16383, 16384, 16385,
    };
    var lengths: [65 + boundaries.len]usize = undefined;
    for (lengths[0..65], 0..) |*len, i| len.* = i;
    @memcpy(lengths[65..], &boundaries);

    const nonce: [12]u8 = .{
        0xa0, 0xa1, 0xa2, 0xa3, 0xa4, 0xa5,
        0xa6, 0xa7, 0xa8, 0xa9, 0xaa, 0xab,
    };
    var cached: CachedKey = undefined;
    CachedKey.initInto(&cached, &key);
    defer crypto.secureZero(u8, mem.asBytes(&cached));
    var plaintext: [max_message]u8 = undefined;
    var aad: [1000]u8 = undefined;
    for (&plaintext, 0..) |*byte, i| byte.* = @truncate(i *% 37 +% 11);
    for (&aad, 0..) |*byte, i| byte.* = @truncate(i *% 19 +% 7);

    for (lengths) |len| {
        // The largest cases also authenticate a multi-block AAD partial tail.
        const ad = aad[0..if (len >= 16384) aad.len else len % 37];
        var expected_ciphertext: [max_message]u8 = undefined;
        var expected_tag: [16]u8 = undefined;
        Gcm.encrypt(expected_ciphertext[0..len], &expected_tag, plaintext[0..len], ad, nonce, key);
        var expected_open: [max_message]u8 = undefined;
        try Gcm.decrypt(
            expected_open[0..len],
            expected_ciphertext[0..len],
            expected_tag,
            ad,
            nonce,
            key,
        );

        for ([_]bool{ false, true }) |use_unroll8| {
            const enabled = if (use_unroll8) cached.has_unroll8 else true;
            if (!enabled) continue;
            var ciphertext: [max_message]u8 = undefined;
            const tag = crypt(
                false,
                ciphertext[0..len],
                plaintext[0..len],
                ad,
                nonce,
                &cached,
                use_unroll8,
            );
            try testing.expectEqualSlices(u8, expected_ciphertext[0..len], ciphertext[0..len]);
            try testing.expectEqualSlices(u8, &expected_tag, &tag);

            var opened: [max_message]u8 = undefined;
            const opened_tag = crypt(
                true,
                opened[0..len],
                ciphertext[0..len],
                ad,
                nonce,
                &cached,
                use_unroll8,
            );
            try testing.expectEqualSlices(u8, expected_open[0..len], opened[0..len]);
            try testing.expectEqualSlices(u8, plaintext[0..len], opened[0..len]);
            try testing.expectEqualSlices(u8, &expected_tag, &opened_tag);
        }
    }
}

test "AES-128-GCM aarch64 4x and unroll8 kernels match std" {
    const key: [16]u8 = .{
        0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07,
        0x08, 0x09, 0x0a, 0x0b, 0x0c, 0x0d, 0x0e, 0x0f,
    };
    try expectKernelDifferential(crypto.aead.aes_gcm.Aes128Gcm, key);
}

test "AES-256-GCM aarch64 4x and unroll8 kernels match std" {
    const key: [32]u8 = .{
        0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07,
        0x08, 0x09, 0x0a, 0x0b, 0x0c, 0x0d, 0x0e, 0x0f,
        0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17,
        0x18, 0x19, 0x1a, 0x1b, 0x1c, 0x1d, 0x1e, 0x1f,
    };
    try expectKernelDifferential(crypto.aead.aes_gcm.Aes256Gcm, key);
}

test "aarch64 AES-GCM kernel bit length preserves 2 GiB messages" {
    const full_len: usize = 2 * 1024 * 1024 * 1024;
    const len_bits = kernelBitLength(full_len);
    try testing.expect(len_bits >= @as(u64, 1) << 32);
    try testing.expectEqual(@as(u64, 17_179_869_184), len_bits);
}

// The hybrid cached table relies on the two generators agreeing up to a 64-bit
// lane swap on entries 0, 2, 3, and 5. Fail here if an upstream kernel update
// changes either table layout.
test "aarch64 AES-GCM 4x and unroll8 tables share one cached layout" {
    if (comptime !compiled) return error.SkipZigTest;
    if (!available()) return error.SkipZigTest;

    var seed: u64 = 0x9e37_79b9_7f4a_7c15;
    for (0..64) |_| {
        var secret: [16]u8 = undefined;
        for (&secret) |*byte| {
            seed = seed *% 6364136223846793005 +% 1442695040888963407;
            byte.* = @truncate(seed >> 56);
        }
        var key: AesKey = undefined;
        defer crypto.secureZero(u8, mem.asBytes(&key));
        expandKeyInto(&key, &secret);
        var h: [block_length]u8 = undefined;
        defer crypto.secureZero(u8, &h);
        ghashSubkeyInto(&key, &h);

        var table_4x: HTable = undefined;
        defer crypto.secureZero(u8, mem.asBytes(&table_4x));
        var table_unroll8: HTable = undefined;
        defer crypto.secureZero(u8, mem.asBytes(&table_unroll8));
        baskingspot_gcm_init_v8(&table_4x, &h);
        baskingspot_gcm_unroll8_init_v8(&table_unroll8, &h);

        for (0..6) |i| {
            var expected = table_unroll8[i];
            if (i == 0 or i == 2 or i == 3 or i == 5) {
                expected = mem.toBytes(swapLanes(mem.bytesToValue(Vec, &expected)));
            }
            try testing.expectEqualSlices(u8, &expected, &table_4x[i]);
        }

        var cached: CachedKey = undefined;
        defer crypto.secureZero(u8, mem.asBytes(&cached));
        CachedKey.initInto(&cached, &secret);
        if (unroll8Available()) {
            try testing.expect(cached.has_unroll8);
            for (0..12) |i| {
                try testing.expectEqualSlices(u8, &table_unroll8[i], &cached.table[i]);
            }
        } else {
            for (0..6) |i| {
                try testing.expectEqualSlices(u8, &table_4x[i], &cached.table[i]);
            }
        }
    }
}

test "aarch64 AES-GCM cached key switches kernels at the unroll8 threshold" {
    if (comptime !compiled) return error.SkipZigTest;
    if (!available()) return error.SkipZigTest;

    const key: [16]u8 = .{
        0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17,
        0x18, 0x19, 0x1a, 0x1b, 0x1c, 0x1d, 0x1e, 0x1f,
    };
    const nonce: [12]u8 = .{
        0xb0, 0xb1, 0xb2, 0xb3, 0xb4, 0xb5,
        0xb6, 0xb7, 0xb8, 0xb9, 0xba, 0xbb,
    };
    const ad = "threshold cross";
    const lengths = [_]usize{ 0, 15, 16, 64, 511, 512, 513, 1024, 4096 };
    var cached: CachedKey = undefined;
    CachedKey.initInto(&cached, &key);
    defer crypto.secureZero(u8, mem.asBytes(&cached));
    var plaintext: [4096]u8 = undefined;
    for (&plaintext, 0..) |*byte, i| byte.* = @truncate(i *% 29 +% 5);
    const Gcm = crypto.aead.aes_gcm.Aes128Gcm;
    for (lengths) |len| {
        var expected_ciphertext: [4096]u8 = undefined;
        var expected_tag: [16]u8 = undefined;
        Gcm.encrypt(
            expected_ciphertext[0..len],
            &expected_tag,
            plaintext[0..len],
            ad,
            nonce,
            key,
        );
        var ciphertext: [4096]u8 = undefined;
        var tag: [16]u8 = undefined;
        encryptCached(
            ciphertext[0..len],
            &tag,
            plaintext[0..len],
            ad,
            nonce,
            &cached,
        );
        try testing.expectEqualSlices(u8, expected_ciphertext[0..len], ciphertext[0..len]);
        try testing.expectEqualSlices(u8, &expected_tag, &tag);

        var opened: [4096]u8 = undefined;
        try decryptCached(opened[0..len], ciphertext[0..len], tag, ad, nonce, &cached);
        try testing.expectEqualSlices(u8, plaintext[0..len], opened[0..len]);
    }
}

test "aarch64 AES-GCM mutable cached path matches std and scrubs xi" {
    if (comptime !compiled) return error.SkipZigTest;
    if (!available()) return error.SkipZigTest;

    const key: [16]u8 = .{
        0x20, 0x21, 0x22, 0x23, 0x24, 0x25, 0x26, 0x27,
        0x28, 0x29, 0x2a, 0x2b, 0x2c, 0x2d, 0x2e, 0x2f,
    };
    const nonce: [12]u8 = .{
        0xc0, 0xc1, 0xc2, 0xc3, 0xc4, 0xc5,
        0xc6, 0xc7, 0xc8, 0xc9, 0xca, 0xcb,
    };
    const ad = "mutable cached aead";
    const lengths = [_]usize{ 0, 1, 15, 16, 17, 64, 128, 256, 512, 1424, 4096 };
    const zero_xi: [16]u8 = @splat(0);

    var cached: CachedKey = undefined;
    CachedKey.initInto(&cached, &key);
    defer crypto.secureZero(u8, mem.asBytes(&cached));

    var plaintext: [4096]u8 = undefined;
    for (&plaintext, 0..) |*byte, i| byte.* = @truncate(i *% 31 +% 7);
    const Gcm = crypto.aead.aes_gcm.Aes128Gcm;

    for (lengths) |len| {
        var expected_ct: [4096]u8 = undefined;
        var expected_tag: [16]u8 = undefined;
        Gcm.encrypt(expected_ct[0..len], &expected_tag, plaintext[0..len], ad, nonce, key);

        var ct_buf: [4096]u8 = undefined;
        var tag: [16]u8 = undefined;
        encryptCachedMut(10, ct_buf[0..len], &tag, plaintext[0..len], ad, nonce, &cached);
        try testing.expectEqualSlices(u8, &zero_xi, &cached.xi);
        try testing.expectEqualSlices(u8, expected_ct[0..len], ct_buf[0..len]);
        try testing.expectEqualSlices(u8, &expected_tag, &tag);

        // In-place decrypt.
        var in_place: [4096]u8 = undefined;
        @memcpy(in_place[0..len], ct_buf[0..len]);
        try decryptCachedMut(10, in_place[0..len], in_place[0..len], &tag, ad, nonce, &cached);
        try testing.expectEqualSlices(u8, &zero_xi, &cached.xi);
        try testing.expectEqualSlices(u8, plaintext[0..len], in_place[0..len]);

        // Tampered tag must fail and zero both plaintext and cached.xi.
        var bad_tag = tag;
        bad_tag[0] ^= 0x01;
        var bad_out: [4096]u8 = @splat(0xff);
        try testing.expectError(
            error.AuthenticationFailed,
            decryptCachedMut(10, bad_out[0..len], ct_buf[0..len], &bad_tag, ad, nonce, &cached),
        );
        try testing.expectEqualSlices(u8, &zero_xi, &cached.xi);
        for (bad_out[0..len]) |b| try testing.expectEqual(@as(u8, 0), b);
    }
}
