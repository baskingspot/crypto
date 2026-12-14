//! AES-GCM composition for the aarch64 4x stitched kernels.
//!
//! AAD, partial blocks, the length block, and authentication stay here, outside
//! the assembly kernel, as in AWS-LC. The only payload loop is the checked-in
//! translation in `src/asm/aes_gcm_armv8.S`.

const std = @import("std");
const crypto = std.crypto;
const assert = std.debug.assert;
const mem = std.mem;
const testing = std.testing;

const stdx = @import("stdx");
const ct = stdx.ct;

const cpu = @import("cpu.zig");

pub const compiled = cpu.aarch64_asm;

const block_length = 16;
const HTable = [6][block_length]u8;
const Vec = @Vector(2, u64);

// AES_KEY's round keys and rounds field have the layout the AWS-LC kernel
// expects. Unused slots are zeroed because the AES-128 path loads later keys
// before its round-count branch, but never uses them as round keys.
pub const AesKey = extern struct {
    round_keys: [15][block_length]u8,
    rounds: u32,
};

comptime {
    assert(@sizeOf(AesKey) == 244);
    assert(@offsetOf(AesKey, "rounds") == 240);
    assert(@sizeOf(HTable) == 96);
}

extern fn baskingspot_aes128_set_encrypt_key_v8(secret: *const [16]u8, key: *AesKey) callconv(.c) void;
extern fn baskingspot_aes256_set_encrypt_key_v8(secret: *const [32]u8, key: *AesKey) callconv(.c) void;
extern fn baskingspot_gcm_init_v8(table: *HTable, h: *const [block_length]u8) callconv(.c) void;
extern fn baskingspot_gcm_gmult_v8(xi: *[block_length]u8, table: *const HTable) callconv(.c) void;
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

/// Linux `AT_HWCAP` and macOS `sysctlbyname` report both instructions used by
/// the kernel. Other aarch64 targets and targets without AES+PMULL retain the
/// generic native implementation. Detection runs once; every later call reads
/// an atomic.
var available_cache: cpu.FeatureCache = .empty;

fn detectAvailable() bool {
    return cpu.aarch64HasAesPmull();
}

pub fn available() bool {
    if (comptime !compiled) return false;
    return available_cache.get(detectAvailable);
}

pub fn expandKey(secret: anytype) AesKey {
    comptime assert(secret.len == 16 or secret.len == 32);
    var result: AesKey = .{ .round_keys = @splat(@splat(0)), .rounds = 0 };
    if (comptime secret.len == 16) {
        baskingspot_aes128_set_encrypt_key_v8(&secret, &result);
    } else {
        baskingspot_aes256_set_encrypt_key_v8(&secret, &result);
    }
    assert(result.rounds == if (comptime secret.len == 16) 10 else 14);
    return result;
}

pub fn encryptBlock(key: *const AesKey, input: *const [block_length]u8) [block_length]u8 {
    assert(key.rounds == 10 or key.rounds == 14);
    var state = mem.bytesToValue(Vec, input);
    for (0..14) |round| {
        if (round + 1 == key.rounds) break;
        const round_key = mem.bytesToValue(Vec, &key.round_keys[round]);
        state = asm (
            \\.arch_extension aes
            \\ mov %[out].16b, %[in].16b
            \\ aese %[out].16b, %[round_key].16b
            \\ aesmc %[out].16b, %[out].16b
            : [out] "=&x" (-> Vec),
            : [in] "x" (state),
              [round_key] "x" (round_key),
        );
    }
    const round_key = mem.bytesToValue(Vec, &key.round_keys[key.rounds - 1]);
    state = asm (
        \\.arch_extension aes
        \\ mov %[out].16b, %[in].16b
        \\ aese %[out].16b, %[round_key].16b
        : [out] "=&x" (-> Vec),
        : [in] "x" (state),
          [round_key] "x" (round_key),
    );
    state ^= mem.bytesToValue(Vec, &key.round_keys[key.rounds]);
    return mem.toBytes(state);
}

fn absorbBlock(state: *[block_length]u8, table: *const HTable, block: *const [block_length]u8) void {
    for (state, block) |*left, right| left.* ^= right;
    baskingspot_gcm_gmult_v8(state, table);
}

fn absorb(state: *[block_length]u8, table: *const HTable, bytes: []const u8) void {
    var offset: usize = 0;
    while (offset + block_length <= bytes.len) : (offset += block_length) {
        absorbBlock(state, table, bytes[offset..][0..block_length]);
    }
    if (offset == bytes.len) return;
    var final_block: [block_length]u8 = @splat(0);
    @memcpy(final_block[0 .. bytes.len - offset], bytes[offset..]);
    absorbBlock(state, table, &final_block);
}

const State = struct {
    key: AesKey,
    table: HTable align(16),
    xi: [block_length]u8,
    counter: [block_length]u8,
    tag_mask: [block_length]u8,
};

fn init(ad: []const u8, npub: [12]u8, secret: anytype) State {
    var result: State = undefined;
    result.key = expandKey(secret);
    result.xi = @splat(0);
    result.counter[0..12].* = npub;
    mem.writeInt(u32, result.counter[12..16], 1, .big);
    result.tag_mask = encryptBlock(&result.key, &result.counter);
    mem.writeInt(u32, result.counter[12..16], 2, .big);
    const h = encryptBlock(&result.key, &@splat(0));
    // CRYPTO_ghash_init passes two big-endian loads stored in native u64s.
    var h_swapped: [block_length]u8 = undefined;
    inline for (0..2) |half| {
        inline for (0..8) |i| h_swapped[half * 8 + i] = h[half * 8 + 7 - i];
    }
    baskingspot_gcm_init_v8(&result.table, &h_swapped);
    absorb(&result.xi, &result.table, ad);
    return result;
}

fn finalTag(state: *State, ad_len: usize, message_len: usize) [block_length]u8 {
    var length_block: [block_length]u8 = undefined;
    mem.writeInt(u64, length_block[0..8], @as(u64, ad_len) * 8, .big);
    mem.writeInt(u64, length_block[8..16], @as(u64, message_len) * 8, .big);
    absorbBlock(&state.xi, &state.table, &length_block);
    for (&state.xi, state.tag_mask) |*byte, mask| byte.* ^= mask;
    return state.xi;
}

fn kernelBitLength(full_len: usize) u64 {
    assert(full_len <= std.math.maxInt(u32));
    const len_bits = @as(u64, full_len) * 8;
    assert(len_bits <= std.math.maxInt(u64));
    return len_bits;
}

fn crypt(
    comptime is_decrypt: bool,
    output: []u8,
    input: []const u8,
    ad: []const u8,
    npub: [12]u8,
    secret: anytype,
) [block_length]u8 {
    assert(output.len == input.len);
    assert(input.len <= block_length * ((1 << 32) - 2));
    var state = init(ad, npub, secret);
    defer crypto.secureZero(u8, mem.asBytes(&state));

    const full_len = input.len & ~@as(usize, block_length - 1);
    if (full_len != 0) {
        const full_len_bits = kernelBitLength(full_len);
        const processed = if (is_decrypt)
            baskingspot_aes_gcm_dec_kernel(
                input.ptr,
                full_len_bits,
                output.ptr,
                &state.xi,
                &state.counter,
                &state.key,
                &state.table,
            )
        else
            baskingspot_aes_gcm_enc_kernel(
                input.ptr,
                full_len_bits,
                output.ptr,
                &state.xi,
                &state.counter,
                &state.key,
                &state.table,
            );
        assert(processed == full_len);
    }

    if (full_len != input.len) {
        // The kernel leaves the next counter in the same form as AWS-LC's
        // fallback loop; an untouched counter already starts at two.
        const stream = encryptBlock(&state.key, &state.counter);
        var final_block: [block_length]u8 = @splat(0);
        for (input[full_len..], 0..) |byte, i| {
            const transformed = byte ^ stream[i];
            output[full_len + i] = transformed;
            final_block[i] = if (is_decrypt) byte else transformed;
        }
        absorbBlock(&state.xi, &state.table, &final_block);
    }
    return finalTag(&state, ad.len, input.len);
}

pub fn encrypt(
    ciphertext: []u8,
    tag: *[block_length]u8,
    plaintext: []const u8,
    ad: []const u8,
    npub: [12]u8,
    key: anytype,
) void {
    tag.* = crypt(false, ciphertext, plaintext, ad, npub, key);
}

pub fn decrypt(
    plaintext: []u8,
    ciphertext: []const u8,
    tag: [block_length]u8,
    ad: []const u8,
    npub: [12]u8,
    key: anytype,
) crypto.errors.AuthenticationError!void {
    var computed_tag = crypt(true, plaintext, ciphertext, ad, npub, key);
    defer crypto.secureZero(u8, &computed_tag);
    var valid = ct.eq(&computed_tag, &tag);
    ct.declassify(&valid);
    if (valid == 0) {
        crypto.secureZero(u8, plaintext);
        return error.AuthenticationFailed;
    }
}

test "aarch64 AES-GCM kernel bit length preserves 2 GiB messages" {
    const full_len: usize = 2 * 1024 * 1024 * 1024;
    const len_bits = kernelBitLength(full_len);
    try testing.expect(len_bits >= @as(u64, 1) << 32);
    try testing.expectEqual(@as(u64, 17_179_869_184), len_bits);
}
