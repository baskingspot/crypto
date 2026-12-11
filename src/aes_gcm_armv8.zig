//! AES-128-GCM composition for the aarch64 4x stitched kernels.
//!
//! AAD, partial blocks, the length block, and authentication stay here, outside
//! the assembly kernel, as in AWS-LC. The only payload loop is the checked-in
//! translation in aes_gcm_armv8.S.
const std = @import("std");
const builtin = @import("builtin");
const crypto = std.crypto;
const mem = std.mem;
const assert = std.debug.assert;

pub const compiled = builtin.cpu.arch == .aarch64 and builtin.os.tag == .linux;

const block_length = 16;
const HTable = [6][block_length]u8;
const Vec = @Vector(2, u64);

// AES_KEY's AES-128 prefix and rounds field have the layout the AWS-LC kernel
// expects. The unused AES-192/256 slots are zeroed because the kernel loads
// them before its AES-128 branch, but they are never used as round keys.
const AesKey = extern struct {
    round_keys: [15][block_length]u8,
    rounds: u32,
};

comptime {
    assert(@sizeOf(AesKey) == 244);
    assert(@offsetOf(AesKey, "rounds") == 240);
    assert(@sizeOf(HTable) == 96);
}

extern fn baskingspot_gcm_init_v8(table: *HTable, h: *const [block_length]u8) callconv(.c) void;
extern fn baskingspot_gcm_gmult_v8(xi: *[block_length]u8, table: *const HTable) callconv(.c) void;
extern fn baskingspot_aes_gcm_enc_kernel(
    input: [*]const u8,
    len_bits: usize,
    output: [*]u8,
    xi: *[block_length]u8,
    counter: *[block_length]u8,
    key: *const AesKey,
    table: *const HTable,
) callconv(.c) usize;
extern fn baskingspot_aes_gcm_dec_kernel(
    input: [*]const u8,
    len_bits: usize,
    output: [*]u8,
    xi: *[block_length]u8,
    counter: *[block_length]u8,
    key: *const AesKey,
    table: *const HTable,
) callconv(.c) usize;

/// Linux reports both instructions used by the kernel. Other aarch64 targets
/// and targets without AES+PMULL retain the generic native implementation.
pub fn available() bool {
    if (comptime !compiled) return false;
    const getauxval = if (builtin.link_libc) std.c.getauxval else std.os.linux.getauxval;
    const hwcap = getauxval(std.elf.AT.HWCAP);
    const required = std.os.linux.HWCAP.AES | std.os.linux.HWCAP.PMULL;
    return hwcap & required == required;
}

const sbox = [256]u8{
    0x63, 0x7c, 0x77, 0x7b, 0xf2, 0x6b, 0x6f, 0xc5, 0x30, 0x01, 0x67, 0x2b, 0xfe, 0xd7, 0xab, 0x76,
    0xca, 0x82, 0xc9, 0x7d, 0xfa, 0x59, 0x47, 0xf0, 0xad, 0xd4, 0xa2, 0xaf, 0x9c, 0xa4, 0x72, 0xc0,
    0xb7, 0xfd, 0x93, 0x26, 0x36, 0x3f, 0xf7, 0xcc, 0x34, 0xa5, 0xe5, 0xf1, 0x71, 0xd8, 0x31, 0x15,
    0x04, 0xc7, 0x23, 0xc3, 0x18, 0x96, 0x05, 0x9a, 0x07, 0x12, 0x80, 0xe2, 0xeb, 0x27, 0xb2, 0x75,
    0x09, 0x83, 0x2c, 0x1a, 0x1b, 0x6e, 0x5a, 0xa0, 0x52, 0x3b, 0xd6, 0xb3, 0x29, 0xe3, 0x2f, 0x84,
    0x53, 0xd1, 0x00, 0xed, 0x20, 0xfc, 0xb1, 0x5b, 0x6a, 0xcb, 0xbe, 0x39, 0x4a, 0x4c, 0x58, 0xcf,
    0xd0, 0xef, 0xaa, 0xfb, 0x43, 0x4d, 0x33, 0x85, 0x45, 0xf9, 0x02, 0x7f, 0x50, 0x3c, 0x9f, 0xa8,
    0x51, 0xa3, 0x40, 0x8f, 0x92, 0x9d, 0x38, 0xf5, 0xbc, 0xb6, 0xda, 0x21, 0x10, 0xff, 0xf3, 0xd2,
    0xcd, 0x0c, 0x13, 0xec, 0x5f, 0x97, 0x44, 0x17, 0xc4, 0xa7, 0x7e, 0x3d, 0x64, 0x5d, 0x19, 0x73,
    0x60, 0x81, 0x4f, 0xdc, 0x22, 0x2a, 0x90, 0x88, 0x46, 0xee, 0xb8, 0x14, 0xde, 0x5e, 0x0b, 0xdb,
    0xe0, 0x32, 0x3a, 0x0a, 0x49, 0x06, 0x24, 0x5c, 0xc2, 0xd3, 0xac, 0x62, 0x91, 0x95, 0xe4, 0x79,
    0xe7, 0xc8, 0x37, 0x6d, 0x8d, 0xd5, 0x4e, 0xa9, 0x6c, 0x56, 0xf4, 0xea, 0x65, 0x7a, 0xae, 0x08,
    0xba, 0x78, 0x25, 0x2e, 0x1c, 0xa6, 0xb4, 0xc6, 0xe8, 0xdd, 0x74, 0x1f, 0x4b, 0xbd, 0x8b, 0x8a,
    0x70, 0x3e, 0xb5, 0x66, 0x48, 0x03, 0xf6, 0x0e, 0x61, 0x35, 0x57, 0xb9, 0x86, 0xc1, 0x1d, 0x9e,
    0xe1, 0xf8, 0x98, 0x11, 0x69, 0xd9, 0x8e, 0x94, 0x9b, 0x1e, 0x87, 0xe9, 0xce, 0x55, 0x28, 0xdf,
    0x8c, 0xa1, 0x89, 0x0d, 0xbf, 0xe6, 0x42, 0x68, 0x41, 0x99, 0x2d, 0x0f, 0xb0, 0x54, 0xbb, 0x16,
};

fn subWord(word: u32) u32 {
    return (@as(u32, sbox[@as(u8, @truncate(word >> 24))]) << 24) |
        (@as(u32, sbox[@as(u8, @truncate(word >> 16))]) << 16) |
        (@as(u32, sbox[@as(u8, @truncate(word >> 8))]) << 8) |
        sbox[@as(u8, @truncate(word))];
}

fn expandKey(secret: [16]u8) AesKey {
    var words: [44]u32 = undefined;
    inline for (0..4) |i| words[i] = mem.readInt(u32, secret[i * 4 ..][0..4], .big);
    const rcon = [10]u32{ 0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40, 0x80, 0x1b, 0x36 };
    inline for (4..44) |i| {
        var temp = words[i - 1];
        if (i % 4 == 0) {
            temp = subWord((temp << 8) | (temp >> 24)) ^ (rcon[i / 4 - 1] << 24);
        }
        words[i] = words[i - 4] ^ temp;
    }

    var result: AesKey = .{ .round_keys = @splat(@splat(0)), .rounds = 10 };
    inline for (0..44) |i| {
        mem.writeInt(u32, result.round_keys[i / 4][(i % 4) * 4 ..][0..4], words[i], .big);
    }
    return result;
}

fn encryptBlock(key: *const AesKey, input: *const [block_length]u8) [block_length]u8 {
    var state = mem.bytesToValue(Vec, input);
    inline for (0..9) |round| {
        const round_key = mem.bytesToValue(Vec, &key.round_keys[round]);
        state = asm (
            \\ mov %[out].16b, %[in].16b
            \\ aese %[out].16b, %[round_key].16b
            \\ aesmc %[out].16b, %[out].16b
            : [out] "=&x" (-> Vec),
            : [in] "x" (state),
              [round_key] "x" (round_key),
        );
    }
    const round_key = mem.bytesToValue(Vec, &key.round_keys[9]);
    state = asm (
        \\ mov %[out].16b, %[in].16b
        \\ aese %[out].16b, %[round_key].16b
        : [out] "=&x" (-> Vec),
        : [in] "x" (state),
          [round_key] "x" (round_key),
    );
    state ^= mem.bytesToValue(Vec, &key.round_keys[10]);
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

fn init(ad: []const u8, npub: [12]u8, secret: [16]u8) State {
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

fn crypt(
    comptime is_decrypt: bool,
    output: []u8,
    input: []const u8,
    ad: []const u8,
    npub: [12]u8,
    secret: [16]u8,
) [block_length]u8 {
    assert(output.len == input.len);
    assert(input.len <= block_length * ((1 << 32) - 2));
    var state = init(ad, npub, secret);
    defer crypto.secureZero(u8, mem.asBytes(&state));

    const full_len = input.len & ~@as(usize, block_length - 1);
    if (full_len != 0) {
        const processed = if (is_decrypt)
            baskingspot_aes_gcm_dec_kernel(
                input.ptr,
                full_len * 8,
                output.ptr,
                &state.xi,
                &state.counter,
                &state.key,
                &state.table,
            )
        else
            baskingspot_aes_gcm_enc_kernel(
                input.ptr,
                full_len * 8,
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
    key: [16]u8,
) void {
    tag.* = crypt(false, ciphertext, plaintext, ad, npub, key);
}

pub fn decrypt(
    plaintext: []u8,
    ciphertext: []const u8,
    tag: [block_length]u8,
    ad: []const u8,
    npub: [12]u8,
    key: [16]u8,
) crypto.errors.AuthenticationError!void {
    const computed_tag = crypt(true, plaintext, ciphertext, ad, npub, key);
    if (!crypto.timing_safe.eql([block_length]u8, computed_tag, tag)) {
        crypto.secureZero(u8, plaintext);
        return error.AuthenticationFailed;
    }
}

test "AES-128 key schedule and block encryption" {
    if (comptime !compiled) return error.SkipZigTest;
    if (!available()) return error.SkipZigTest;
    const key = expandKey(.{
        0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07,
        0x08, 0x09, 0x0a, 0x0b, 0x0c, 0x0d, 0x0e, 0x0f,
    });
    const plaintext = [16]u8{
        0x00, 0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77,
        0x88, 0x99, 0xaa, 0xbb, 0xcc, 0xdd, 0xee, 0xff,
    };
    const expected = [16]u8{
        0x69, 0xc4, 0xe0, 0xd8, 0x6a, 0x7b, 0x04, 0x30,
        0xd8, 0xcd, 0xb7, 0x80, 0x70, 0xb4, 0xc5, 0x5a,
    };
    try std.testing.expectEqualSlices(u8, &expected, &encryptBlock(&key, &plaintext));
}
