// Copyright (c) 2008 The OpenSSL Project. All rights reserved.
// SPDX-License-Identifier: Apache-2.0
//
// Changed for Zig from AWS-LC v5.14.0 (7821a7544c6dce1bb5fc927aa273d4ee7a536988)
// and OpenSSL 3.5.9.

//! AES-GCM composition for the x86_64 stitched kernels.
//!
//! The AVX-512/VAES path follows OpenSSL's provider composition: its assembly
//! initializes the H table and counter, handles full AAD blocks and the whole
//! payload, and finalizes the partial multiply, length block, and tag. The
//! AWS-LC SSE 6x path and std remain its runtime fallbacks.
const std = @import("std");
const builtin = @import("builtin");
const crypto = std.crypto;
const mem = std.mem;
const assert = std.debug.assert;
const testing = std.testing;

pub const compiled = builtin.cpu.arch == .x86_64 and builtin.os.tag == .linux;

const block_length = 16;
const HTable = [16][block_length]u8;

// This is the x86 AES_KEY layout used by AWS-LC. Unlike the aarch64 schedule,
// rounds is the number of aesenc rounds: 9 for AES-128 and 13 for AES-256.
const AesKey = extern struct {
    round_keys: [15][block_length]u8,
    rounds: u32,
};

// OpenSSL and AWS-LC share this GCM128_CONTEXT prefix. OpenSSL's AVX-512
// kernel never reads the H field at byte 80; it uses the sixteen-power H table
// at byte 96, with H<<1 at byte 336 (table[15]). The SSE kernel uses only the
// table prefix needed by its 6x loop.
const GcmContext = extern struct {
    counter: [block_length]u8,
    partial_block: [block_length]u8,
    tag_mask: [block_length]u8,
    ad_len: u64,
    message_len: u64,
    xi: [block_length]u8,
    h: [block_length]u8,
    table: HTable align(16),
};

comptime {
    assert(@sizeOf(AesKey) == 244);
    assert(@offsetOf(AesKey, "rounds") == 240);
    assert(@sizeOf(HTable) == 256);
    assert(@offsetOf(GcmContext, "xi") == 64);
    assert(@offsetOf(GcmContext, "h") == 80);
    assert(@offsetOf(GcmContext, "table") == 96);
    assert(@sizeOf(GcmContext) == 352);
}

extern fn baskingspot_aes_set_encrypt_key_x86_64(
    secret: [*]const u8,
    bits: c_int,
    key: *AesKey,
) callconv(.c) c_int;
extern fn baskingspot_aes_encrypt_x86_64(
    input: *const [block_length]u8,
    output: *[block_length]u8,
    key: *const AesKey,
) callconv(.c) void;
extern fn baskingspot_gcm_init_x86_64(table: *HTable, h: *const [block_length]u8) callconv(.c) void;
extern fn baskingspot_gcm_gmult_x86_64(xi: *[block_length]u8, table: *const HTable) callconv(.c) void;
extern fn baskingspot_aes_gcm_init_avx512(key: *const AesKey, context: *GcmContext) callconv(.c) void;
extern fn baskingspot_aes_gcm_setiv_avx512(
    key: *const AesKey,
    context: *GcmContext,
    iv: [*]const u8,
    iv_len: usize,
) callconv(.c) void;
extern fn baskingspot_aes_gcm_update_aad_avx512(
    context: *GcmContext,
    ad: [*]const u8,
    ad_len: usize,
) callconv(.c) void;
extern fn baskingspot_aes_gcm_finalize_avx512(context: *GcmContext, partial_len: u64) callconv(.c) void;
extern fn baskingspot_gcm_gmult_avx512(xi: *[block_length]u8, context: *const GcmContext) callconv(.c) void;
extern fn baskingspot_aes_gcm_encrypt_avx512(
    key: *const AesKey,
    context: *GcmContext,
    partial_len: *u64,
    input: [*]const u8,
    len: usize,
    output: [*]u8,
) callconv(.c) void;
extern fn baskingspot_aes_gcm_decrypt_avx512(
    key: *const AesKey,
    context: *GcmContext,
    partial_len: *u64,
    input: [*]const u8,
    len: usize,
    output: [*]u8,
) callconv(.c) void;
extern fn baskingspot_aesni_gcm_encrypt(
    input: [*]const u8,
    output: [*]u8,
    len: usize,
    key: *const AesKey,
    counter: *[block_length]u8,
    table: *const HTable,
    xi: *[block_length]u8,
) callconv(.c) usize;
extern fn baskingspot_aesni_gcm_decrypt(
    input: [*]const u8,
    output: [*]u8,
    len: usize,
    key: *const AesKey,
    counter: *[block_length]u8,
    table: *const HTable,
    xi: *[block_length]u8,
) callconv(.c) usize;

const CpuidLeaf = struct { eax: u32, ebx: u32, ecx: u32, edx: u32 };

fn cpuid(leaf_id: u32, subid: u32) CpuidLeaf {
    var eax: u32 = undefined;
    var ebx: u32 = undefined;
    var ecx: u32 = undefined;
    var edx: u32 = undefined;
    asm volatile ("cpuid"
        : [eax] "={eax}" (eax),
          [ebx] "={ebx}" (ebx),
          [ecx] "={ecx}" (ecx),
          [edx] "={edx}" (edx),
        : [leaf] "{eax}" (leaf_id),
          [subleaf] "{ecx}" (subid),
    );
    return .{ .eax = eax, .ebx = ebx, .ecx = ecx, .edx = edx };
}

fn xgetbv0() u64 {
    var eax: u32 = undefined;
    var edx: u32 = undefined;
    asm volatile ("xgetbv"
        : [eax] "={eax}" (eax),
          [edx] "={edx}" (edx),
        : [xcr] "{ecx}" (@as(u32, 0)),
    );
    return @as(u64, edx) << 32 | eax;
}

const kernel_unavailable: u8 = 1;
const kernel_sse: u8 = 2;
const kernel_avx512: u8 = 3;

// Detection runs once; later calls read an atomic. The SSE path requires
// AES-NI, PCLMULQDQ, MOVBE, and SSSE3. AVX-512 additionally requires F/VL/BW/DQ,
// VAES, VPCLMULQDQ, and OS-managed XMM/YMM/opmask/ZMM state.
var available_state: std.atomic.Value(u8) = .init(0);

fn kernelPath() u8 {
    if (comptime !compiled) return kernel_unavailable;
    switch (available_state.load(.acquire)) {
        kernel_unavailable, kernel_sse, kernel_avx512 => |path| return path,
        else => {},
    }
    const max_leaf = cpuid(0, 0);
    if (max_leaf.eax == 0) {
        available_state.store(kernel_unavailable, .release);
        return kernel_unavailable;
    }
    const leaf = cpuid(1, 0);
    const pclmul = @as(u32, 1) << 1;
    const ssse3 = @as(u32, 1) << 9;
    const movbe = @as(u32, 1) << 22;
    const aes = @as(u32, 1) << 25;
    const required = pclmul | ssse3 | movbe | aes;
    if (leaf.ecx & required != required) {
        available_state.store(kernel_unavailable, .release);
        return kernel_unavailable;
    }

    var path = kernel_sse;
    if (max_leaf.eax >= 7) {
        const extended = cpuid(7, 0);
        const osxsave = @as(u32, 1) << 27;
        const avx = @as(u32, 1) << 28;
        const avx2 = @as(u32, 1) << 5;
        const avx512f = @as(u32, 1) << 16;
        const avx512dq = @as(u32, 1) << 17;
        const avx512bw = @as(u32, 1) << 30;
        const avx512vl = @as(u32, 1) << 31;
        const vaes = @as(u32, 1) << 9;
        const vpclmulqdq = @as(u32, 1) << 10;
        const avx512_required = avx512f | avx512dq | avx512bw | avx512vl | avx2;
        const gcm_required = vaes | vpclmulqdq;
        if (leaf.ecx & (osxsave | avx) == (osxsave | avx) and
            extended.ebx & avx512_required == avx512_required and
            extended.ecx & gcm_required == gcm_required)
        {
            const xcr0_sse_ymm_zmm = 0xe6;
            if (xgetbv0() & xcr0_sse_ymm_zmm == xcr0_sse_ymm_zmm) path = kernel_avx512;
        }
    }
    available_state.store(path, .release);
    return path;
}

pub fn available() bool {
    return kernelPath() != kernel_unavailable;
}

pub fn kernelName() []const u8 {
    return switch (kernelPath()) {
        kernel_avx512 => "avx512",
        kernel_sse => "sse",
        else => "std",
    };
}

fn expandKey(secret: anytype) AesKey {
    comptime assert(secret.len == 16 or secret.len == 32);
    var result: AesKey = .{ .round_keys = @splat(@splat(0)), .rounds = 0 };
    const status = baskingspot_aes_set_encrypt_key_x86_64(&secret, secret.len * 8, &result);
    assert(status == 0);
    assert(result.rounds == if (comptime secret.len == 16) 9 else 13);
    return result;
}

fn encryptBlock(key: *const AesKey, input: *const [block_length]u8) [block_length]u8 {
    assert(key.rounds == 9 or key.rounds == 13);
    var output: [block_length]u8 = undefined;
    baskingspot_aes_encrypt_x86_64(input, &output, key);
    return output;
}

/// Key-dependent state shared by every seal/open under one AEAD context.
/// The table layout matches the selected stitched kernel; callers still retain
/// the original key for the std fallback on targets without x86 support.
pub const CachedKey = struct {
    key: AesKey,
    table: HTable align(64),
    avx512: bool,

    pub fn init(secret: anytype) CachedKey {
        var result: CachedKey = undefined;
        result.key = expandKey(secret);
        result.avx512 = kernelPath() == kernel_avx512;
        if (result.avx512) {
            var context: GcmContext = undefined;
            defer crypto.secureZero(u8, mem.asBytes(&context));
            baskingspot_aes_gcm_init_avx512(&result.key, &context);
            result.table = context.table;
            return result;
        }

        const h = encryptBlock(&result.key, &@splat(0));
        // CRYPTO_ghash_init passes two big-endian loads stored in native u64s.
        var h_swapped: [block_length]u8 = undefined;
        inline for (0..2) |half| {
            inline for (0..8) |i| h_swapped[half * 8 + i] = h[half * 8 + 7 - i];
        }
        baskingspot_gcm_init_x86_64(&result.table, &h_swapped);
        return result;
    }
};

const State = struct {
    key: *const AesKey,
    context: GcmContext align(64),
    avx512: bool,
};

fn absorbBlock(state: *State, block: *const [block_length]u8) void {
    for (&state.context.xi, block) |*left, right| left.* ^= right;
    if (state.avx512) {
        baskingspot_gcm_gmult_avx512(&state.context.xi, &state.context);
    } else {
        baskingspot_gcm_gmult_x86_64(&state.context.xi, &state.context.table);
    }
}

fn absorb(state: *State, bytes: []const u8) void {
    var offset: usize = 0;
    while (offset + block_length <= bytes.len) : (offset += block_length) {
        absorbBlock(state, bytes[offset..][0..block_length]);
    }
    if (offset == bytes.len) return;
    var final_block: [block_length]u8 = @splat(0);
    @memcpy(final_block[0 .. bytes.len - offset], bytes[offset..]);
    absorbBlock(state, &final_block);
}

fn initState(ad: []const u8, npub: [12]u8, cached: *const CachedKey) State {
    var result: State = undefined;
    result.key = &cached.key;
    result.context = undefined;
    result.context.table = cached.table;
    result.context.xi = @splat(0);
    result.avx512 = cached.avx512;
    if (result.avx512) {
        // setiv stores E(K,J0) in tag_mask and byte-reversed, pre-increment J0
        // in counter, exactly as OpenSSL's vaes_gcm_setiv composition requires.
        baskingspot_aes_gcm_setiv_avx512(result.key, &result.context, &npub, npub.len);
        result.context.ad_len = ad.len;

        // OpenSSL's update_aad entry takes full blocks. Its provider XORs a
        // trailing partial AAD block into reflected Xi and reduces it before
        // payload processing (or as the first step of finalization).
        const full_len = ad.len & ~@as(usize, block_length - 1);
        if (full_len != 0) {
            baskingspot_aes_gcm_update_aad_avx512(&result.context, ad.ptr, full_len);
        }
        for (ad[full_len..], 0..) |byte, i| result.context.xi[block_length - 1 - i] ^= byte;
        if (full_len != ad.len) {
            baskingspot_gcm_gmult_avx512(&result.context.xi, &result.context);
        }
        return result;
    }

    result.context.counter[0..12].* = npub;
    mem.writeInt(u32, result.context.counter[12..16], 1, .big);
    result.context.tag_mask = encryptBlock(result.key, &result.context.counter);
    // The SSE kernel keeps Yi big-endian and post-increment.
    mem.writeInt(u32, result.context.counter[12..16], 2, .big);
    absorb(&result, ad);
    return result;
}

fn finalTag(state: *State, ad_len: usize, message_len: usize) [block_length]u8 {
    var length_block: [block_length]u8 = undefined;
    mem.writeInt(u64, length_block[0..8], @as(u64, ad_len) * 8, .big);
    mem.writeInt(u64, length_block[8..16], @as(u64, message_len) * 8, .big);
    absorbBlock(state, &length_block);
    for (&state.context.xi, state.context.tag_mask) |*byte, mask| byte.* ^= mask;
    return state.context.xi;
}

fn incrementCounter(counter: *[block_length]u8) void {
    const value = mem.readInt(u32, counter[12..16], .big);
    mem.writeInt(u32, counter[12..16], value +% 1, .big);
}

fn crypt(
    comptime is_decrypt: bool,
    output: []u8,
    input: []const u8,
    ad: []const u8,
    npub: [12]u8,
    cached: *const CachedKey,
) [block_length]u8 {
    assert(output.len == input.len);
    assert(input.len <= block_length * ((1 << 32) - 2));
    var state = initState(ad, npub, cached);
    defer crypto.secureZero(u8, mem.asBytes(&state));

    const full_len = input.len & ~@as(usize, block_length - 1);
    var offset: usize = 0;
    if (state.avx512) {
        // OpenSSL's six-argument ABI accepts the whole input, including a
        // partial tail. The caller owns message_len; the kernel returns 0..16
        // bytes pending reduction in Xi (16 is possible at a block boundary).
        // Although the C declaration is unsigned int *, the assembly accesses
        // mres/ares as one 64-bit slot, so reserve and zero both 32-bit halves.
        state.context.message_len = input.len;
        var partial_len: u64 = 0;
        if (input.len != 0) {
            if (is_decrypt) {
                baskingspot_aes_gcm_decrypt_avx512(
                    state.key,
                    &state.context,
                    &partial_len,
                    input.ptr,
                    input.len,
                    output.ptr,
                );
            } else {
                baskingspot_aes_gcm_encrypt_avx512(
                    state.key,
                    &state.context,
                    &partial_len,
                    input.ptr,
                    input.len,
                    output.ptr,
                );
            }
        }
        // finalize first reduces a non-zero pending block, then absorbs the
        // AAD/message bit lengths and XORs E(K,J0), in that order.
        assert(partial_len <= block_length);
        baskingspot_aes_gcm_finalize_avx512(&state.context, partial_len);
        return state.context.xi;
    }
    if (full_len >= if (is_decrypt) 96 else 288) {
        // The SSE entries retain AWS-LC's byte-length ABI. Decrypt accepts at
        // least 96 bytes and encrypt at least 288; both return a multiple of
        // 96 and leave at most five full blocks for the fallback below.
        const processed = if (is_decrypt)
            baskingspot_aesni_gcm_decrypt(
                input.ptr,
                output.ptr,
                full_len,
                state.key,
                &state.context.counter,
                &state.context.table,
                &state.context.xi,
            )
        else
            baskingspot_aesni_gcm_encrypt(
                input.ptr,
                output.ptr,
                full_len,
                state.key,
                &state.context.counter,
                &state.context.table,
                &state.context.xi,
            );
        assert(processed == full_len - full_len % 96);
        offset = processed;
    }

    while (offset != full_len) : (offset += block_length) {
        // Keep the ciphertext block before writing output so in-place decrypt
        // authenticates the original bytes.
        const source_block: [block_length]u8 = input[offset..][0..block_length].*;
        const stream = encryptBlock(state.key, &state.context.counter);
        var transformed: [block_length]u8 = undefined;
        for (source_block, stream, 0..) |byte, mask, i| transformed[i] = byte ^ mask;
        output[offset..][0..block_length].* = transformed;
        absorbBlock(&state, if (is_decrypt) &source_block else &transformed);
        incrementCounter(&state.context.counter);
    }

    if (full_len != input.len) {
        const stream = encryptBlock(state.key, &state.context.counter);
        var final_block: [block_length]u8 = @splat(0);
        for (input[full_len..], 0..) |byte, i| {
            const transformed = byte ^ stream[i];
            output[full_len + i] = transformed;
            final_block[i] = if (is_decrypt) byte else transformed;
        }
        absorbBlock(&state, &final_block);
    }
    return finalTag(&state, ad.len, input.len);
}

pub fn encryptCached(
    ciphertext: []u8,
    tag: *[block_length]u8,
    plaintext: []const u8,
    ad: []const u8,
    npub: [12]u8,
    cached: *const CachedKey,
) void {
    tag.* = crypt(false, ciphertext, plaintext, ad, npub, cached);
}

pub fn decryptCached(
    plaintext: []u8,
    ciphertext: []const u8,
    tag: [block_length]u8,
    ad: []const u8,
    npub: [12]u8,
    cached: *const CachedKey,
) crypto.errors.AuthenticationError!void {
    var computed_tag = crypt(true, plaintext, ciphertext, ad, npub, cached);
    defer crypto.secureZero(u8, &computed_tag);
    if (!crypto.timing_safe.eql([block_length]u8, computed_tag, tag)) {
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
    var cached = CachedKey.init(key);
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
    var cached = CachedKey.init(key);
    defer crypto.secureZero(u8, mem.asBytes(&cached));
    return decryptCached(plaintext, ciphertext, tag, ad, npub, &cached);
}

test "AES-128 x86_64 key schedule and block encryption" {
    if (comptime !compiled) return error.SkipZigTest;
    if (!available()) return error.SkipZigTest;
    const secret = [16]u8{
        0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07,
        0x08, 0x09, 0x0a, 0x0b, 0x0c, 0x0d, 0x0e, 0x0f,
    };
    const key = expandKey(secret);
    const expected_round_keys = [11][16]u8{
        .{ 0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09, 0x0a, 0x0b, 0x0c, 0x0d, 0x0e, 0x0f },
        .{ 0xd6, 0xaa, 0x74, 0xfd, 0xd2, 0xaf, 0x72, 0xfa, 0xda, 0xa6, 0x78, 0xf1, 0xd6, 0xab, 0x76, 0xfe },
        .{ 0xb6, 0x92, 0xcf, 0x0b, 0x64, 0x3d, 0xbd, 0xf1, 0xbe, 0x9b, 0xc5, 0x00, 0x68, 0x30, 0xb3, 0xfe },
        .{ 0xb6, 0xff, 0x74, 0x4e, 0xd2, 0xc2, 0xc9, 0xbf, 0x6c, 0x59, 0x0c, 0xbf, 0x04, 0x69, 0xbf, 0x41 },
        .{ 0x47, 0xf7, 0xf7, 0xbc, 0x95, 0x35, 0x3e, 0x03, 0xf9, 0x6c, 0x32, 0xbc, 0xfd, 0x05, 0x8d, 0xfd },
        .{ 0x3c, 0xaa, 0xa3, 0xe8, 0xa9, 0x9f, 0x9d, 0xeb, 0x50, 0xf3, 0xaf, 0x57, 0xad, 0xf6, 0x22, 0xaa },
        .{ 0x5e, 0x39, 0x0f, 0x7d, 0xf7, 0xa6, 0x92, 0x96, 0xa7, 0x55, 0x3d, 0xc1, 0x0a, 0xa3, 0x1f, 0x6b },
        .{ 0x14, 0xf9, 0x70, 0x1a, 0xe3, 0x5f, 0xe2, 0x8c, 0x44, 0x0a, 0xdf, 0x4d, 0x4e, 0xa9, 0xc0, 0x26 },
        .{ 0x47, 0x43, 0x87, 0x35, 0xa4, 0x1c, 0x65, 0xb9, 0xe0, 0x16, 0xba, 0xf4, 0xae, 0xbf, 0x7a, 0xd2 },
        .{ 0x54, 0x99, 0x32, 0xd1, 0xf0, 0x85, 0x57, 0x68, 0x10, 0x93, 0xed, 0x9c, 0xbe, 0x2c, 0x97, 0x4e },
        .{ 0x13, 0x11, 0x1d, 0x7f, 0xe3, 0x94, 0x4a, 0x17, 0xf3, 0x07, 0xa7, 0x8b, 0x4d, 0x2b, 0x30, 0xc5 },
    };
    for (expected_round_keys, key.round_keys[0..11]) |expected_round, actual_round| {
        try testing.expectEqualSlices(u8, &expected_round, &actual_round);
    }
    try testing.expectEqual(@as(u32, 9), key.rounds);

    const plaintext = [16]u8{
        0x00, 0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77,
        0x88, 0x99, 0xaa, 0xbb, 0xcc, 0xdd, 0xee, 0xff,
    };
    const expected = [16]u8{
        0x69, 0xc4, 0xe0, 0xd8, 0x6a, 0x7b, 0x04, 0x30,
        0xd8, 0xcd, 0xb7, 0x80, 0x70, 0xb4, 0xc5, 0x5a,
    };
    try testing.expectEqualSlices(u8, &expected, &encryptBlock(&key, &plaintext));
}

test "AES-256 x86_64 key schedule and block encryption" {
    if (comptime !compiled) return error.SkipZigTest;
    if (!available()) return error.SkipZigTest;
    const secret = [32]u8{
        0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07,
        0x08, 0x09, 0x0a, 0x0b, 0x0c, 0x0d, 0x0e, 0x0f,
        0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17,
        0x18, 0x19, 0x1a, 0x1b, 0x1c, 0x1d, 0x1e, 0x1f,
    };
    const key = expandKey(secret);
    const expected_round_keys = [15][16]u8{
        .{ 0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09, 0x0a, 0x0b, 0x0c, 0x0d, 0x0e, 0x0f },
        .{ 0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17, 0x18, 0x19, 0x1a, 0x1b, 0x1c, 0x1d, 0x1e, 0x1f },
        .{ 0xa5, 0x73, 0xc2, 0x9f, 0xa1, 0x76, 0xc4, 0x98, 0xa9, 0x7f, 0xce, 0x93, 0xa5, 0x72, 0xc0, 0x9c },
        .{ 0x16, 0x51, 0xa8, 0xcd, 0x02, 0x44, 0xbe, 0xda, 0x1a, 0x5d, 0xa4, 0xc1, 0x06, 0x40, 0xba, 0xde },
        .{ 0xae, 0x87, 0xdf, 0xf0, 0x0f, 0xf1, 0x1b, 0x68, 0xa6, 0x8e, 0xd5, 0xfb, 0x03, 0xfc, 0x15, 0x67 },
        .{ 0x6d, 0xe1, 0xf1, 0x48, 0x6f, 0xa5, 0x4f, 0x92, 0x75, 0xf8, 0xeb, 0x53, 0x73, 0xb8, 0x51, 0x8d },
        .{ 0xc6, 0x56, 0x82, 0x7f, 0xc9, 0xa7, 0x99, 0x17, 0x6f, 0x29, 0x4c, 0xec, 0x6c, 0xd5, 0x59, 0x8b },
        .{ 0x3d, 0xe2, 0x3a, 0x75, 0x52, 0x47, 0x75, 0xe7, 0x27, 0xbf, 0x9e, 0xb4, 0x54, 0x07, 0xcf, 0x39 },
        .{ 0x0b, 0xdc, 0x90, 0x5f, 0xc2, 0x7b, 0x09, 0x48, 0xad, 0x52, 0x45, 0xa4, 0xc1, 0x87, 0x1c, 0x2f },
        .{ 0x45, 0xf5, 0xa6, 0x60, 0x17, 0xb2, 0xd3, 0x87, 0x30, 0x0d, 0x4d, 0x33, 0x64, 0x0a, 0x82, 0x0a },
        .{ 0x7c, 0xcf, 0xf7, 0x1c, 0xbe, 0xb4, 0xfe, 0x54, 0x13, 0xe6, 0xbb, 0xf0, 0xd2, 0x61, 0xa7, 0xdf },
        .{ 0xf0, 0x1a, 0xfa, 0xfe, 0xe7, 0xa8, 0x29, 0x79, 0xd7, 0xa5, 0x64, 0x4a, 0xb3, 0xaf, 0xe6, 0x40 },
        .{ 0x25, 0x41, 0xfe, 0x71, 0x9b, 0xf5, 0x00, 0x25, 0x88, 0x13, 0xbb, 0xd5, 0x5a, 0x72, 0x1c, 0x0a },
        .{ 0x4e, 0x5a, 0x66, 0x99, 0xa9, 0xf2, 0x4f, 0xe0, 0x7e, 0x57, 0x2b, 0xaa, 0xcd, 0xf8, 0xcd, 0xea },
        .{ 0x24, 0xfc, 0x79, 0xcc, 0xbf, 0x09, 0x79, 0xe9, 0x37, 0x1a, 0xc2, 0x3c, 0x6d, 0x68, 0xde, 0x36 },
    };
    for (expected_round_keys, key.round_keys) |expected_round, actual_round| {
        try testing.expectEqualSlices(u8, &expected_round, &actual_round);
    }
    try testing.expectEqual(@as(u32, 13), key.rounds);

    const plaintext = [16]u8{
        0x00, 0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77,
        0x88, 0x99, 0xaa, 0xbb, 0xcc, 0xdd, 0xee, 0xff,
    };
    const expected = [16]u8{
        0x8e, 0xa2, 0xb7, 0xca, 0x51, 0x67, 0x45, 0xbf,
        0xea, 0xfc, 0x49, 0x90, 0x4b, 0x49, 0x60, 0x89,
    };
    try testing.expectEqualSlices(u8, &expected, &encryptBlock(&key, &plaintext));
}

test "x86_64 AES-GCM kernel is available on a capable host" {
    if (comptime builtin.cpu.arch != .x86_64 or builtin.os.tag != .linux) return error.SkipZigTest;
    try testing.expect(available());
}
