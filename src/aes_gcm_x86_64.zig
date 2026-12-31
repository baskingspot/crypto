// Copyright (c) 2008 The OpenSSL Project. All rights reserved.
// SPDX-License-Identifier: Apache-2.0
//
// Changed for Zig from AWS-LC v5.18.0 (aab3ef02096e74352532e22ed1664588d65aad90)
// and OpenSSL 4.1.1.

//! AES-GCM composition for the x86_64 stitched kernels.
//!
//! The AVX-512/VAES path follows OpenSSL's provider composition: its assembly
//! initializes the H table and counter, handles full AAD blocks and the whole
//! payload, and finalizes the partial multiply, length block, and tag. The
//! AWS-LC SSE 6x path uses OpenSSL's batched GHASH and a four-block CTR tail;
//! std remains the fallback on unsupported targets.

const std = @import("std");
const crypto = std.crypto;
const assert = std.debug.assert;
const mem = std.mem;
const testing = std.testing;

const arch = @import("arch");
const stdx = @import("stdx");
const ct = stdx.ct;

const cpu = @import("cpu.zig");

pub const compiled = cpu.x86_64_linux;

const block_length = 16;
const HTable = [16][block_length]u8;

// This is the x86 AES_KEY layout used by AWS-LC. Unlike the aarch64 schedule,
// rounds is the number of aesenc rounds: 9 for AES-128 and 13 for AES-256.
pub const AesKey = extern struct {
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
extern fn baskingspot_gcm_gmult_x86_64(
    xi: *[block_length]u8,
    table: *const HTable,
) callconv(.c) void;
extern fn baskingspot_gcm_ghash_x86_64(
    xi: *[block_length]u8,
    table: *const HTable,
    input: [*]const u8,
    len: usize,
) callconv(.c) void;
extern fn baskingspot_aesni_ctr32_4x_x86_64(
    input: [*]const u8,
    output: [*]u8,
    key: *const AesKey,
    counter: *const [block_length]u8,
) callconv(.c) void;
extern fn baskingspot_aes_gcm_init_avx512(
    key: *const AesKey,
    context: *GcmContext,
) callconv(.c) void;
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
extern fn baskingspot_aes_gcm_finalize_avx512(
    context: *GcmContext,
    partial_len: u64,
) callconv(.c) void;
extern fn baskingspot_gcm_gmult_avx512(
    xi: *[block_length]u8,
    context: *const GcmContext,
) callconv(.c) void;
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

// Test-only shims: switch to a private stack, paint it, call the kernel, and
// report whether the 768-byte H-power frame came back zero. See
// `src/asm/aes_gcm_scrub_probe_x86_64.S`.
extern fn baskingspot_aes_gcm_scrub_probe_enc(
    key: *const AesKey,
    context: *GcmContext,
    partial_len: *u64,
    input: [*]const u8,
    len: usize,
    output: [*]u8,
) callconv(.c) i64;
extern fn baskingspot_aes_gcm_scrub_probe_dec(
    key: *const AesKey,
    context: *GcmContext,
    partial_len: *u64,
    input: [*]const u8,
    len: usize,
    output: [*]u8,
) callconv(.c) i64;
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
    const info = arch.x86_64.detect();
    // The stitched SSE kernel uses VEX-encoded instructions and vzeroupper,
    // so it needs the OS AVX state, not just AES-NI and PCLMULQDQ.
    if (!info.has(.pclmul) or !info.has(.ssse3) or !info.has(.movbe) or
        !info.has(.aes) or !info.has(.avx))
    {
        available_state.store(kernel_unavailable, .release);
        return kernel_unavailable;
    }
    const avx512 = info.has(.avx512f) and info.has(.avx512dq) and
        info.has(.avx512bw) and info.has(.avx512vl);
    const path: u8 = if (avx512 and info.has(.avx2) and info.has(.vaes) and info.has(.vpclmulqdq))
        kernel_avx512
    else
        kernel_sse;
    available_state.store(path, .release);
    return path;
}

pub fn available() bool {
    return kernelPath() != kernel_unavailable;
}

/// Single-block AES-128 encryption (`baskingspot_aes_set_encrypt_key_x86_64` /
/// `baskingspot_aes_encrypt_x86_64`) uses only SSE2 + AES-NI, not AVX or
/// PCLMULQDQ.
pub fn blockAvailable() bool {
    if (comptime !compiled) return false;
    return arch.x86_64.detect().has(.aes);
}

pub fn kernelName() []const u8 {
    return switch (kernelPath()) {
        kernel_avx512 => "avx512",
        kernel_sse => "sse",
        else => "std",
    };
}

pub fn expandKeyInto(out: *AesKey, secret: anytype) void {
    comptime assert(secret.len == 16 or secret.len == 32);
    out.* = .{ .round_keys = @splat(@splat(0)), .rounds = 0 };
    const status = baskingspot_aes_set_encrypt_key_x86_64(secret, secret.len * 8, out);
    assert(status == 0);
    assert(out.rounds == if (comptime secret.len == 16) 9 else 13);
}

/// Encrypt one block into caller-owned storage so the block (a key-dependent
/// value when counter 1 or the GHASH subkey) has no unwiped return slot.
pub fn encryptBlock(
    key: *const AesKey,
    input: *const [block_length]u8,
    output: *[block_length]u8,
) void {
    assert(key.rounds == 9 or key.rounds == 13);
    baskingspot_aes_encrypt_x86_64(input, output, key);
}

/// Key-dependent state shared by every seal/open under one AEAD context.
/// The table layout matches the selected stitched kernel; callers still retain
/// the original key for the std fallback on targets without x86 support.
pub const CachedKey = struct {
    key: AesKey,
    table: HTable align(64),
    avx512: bool,

    pub fn initInto(out: *CachedKey, secret: anytype) void {
        expandKeyInto(&out.key, secret);
        out.avx512 = kernelPath() == kernel_avx512;
        if (out.avx512) {
            var context: GcmContext = undefined;
            defer crypto.secureZero(u8, mem.asBytes(&context));
            baskingspot_aes_gcm_init_avx512(&out.key, &context);
            out.table = context.table;
            return;
        }

        var h: [block_length]u8 = undefined;
        defer crypto.secureZero(u8, &h);
        encryptBlock(&out.key, &@splat(0), &h);
        // CRYPTO_ghash_init passes two big-endian loads stored in native u64s.
        var h_swapped: [block_length]u8 = undefined;
        defer crypto.secureZero(u8, &h_swapped);
        inline for (0..2) |half| {
            inline for (0..8) |i| h_swapped[half * 8 + i] = h[half * 8 + 7 - i];
        }
        baskingspot_gcm_init_x86_64(&out.table, &h_swapped);
    }
};

const Avx512State = struct {
    key: *const AesKey,
    context: GcmContext align(64),
};

// The cached H table stays in the AeadContext. Per-call state contains only
// the nonce-dependent counter, tag mask, and chaining value.
const SseState = struct {
    key: *const AesKey,
    table: *const HTable,
    counter: [block_length]u8,
    tag_mask: [block_length]u8,
    xi: [block_length]u8,
};

fn absorbBlock(state: *SseState, block: *const [block_length]u8) void {
    for (&state.xi, block) |*left, right| left.* ^= right;
    baskingspot_gcm_gmult_x86_64(&state.xi, state.table);
}

fn absorb(state: *SseState, bytes: []const u8) void {
    const full_len = bytes.len & ~@as(usize, block_length - 1);
    if (full_len != 0) {
        baskingspot_gcm_ghash_x86_64(&state.xi, state.table, bytes.ptr, full_len);
    }
    if (full_len == bytes.len) return;
    var final_block: [block_length]u8 = @splat(0);
    @memcpy(final_block[0 .. bytes.len - full_len], bytes[full_len..]);
    absorbBlock(state, &final_block);
}

fn initAvx512State(
    ad: []const u8,
    npub: [12]u8,
    cached: *const CachedKey,
    result: *Avx512State,
) void {
    assert(cached.avx512);
    result.key = &cached.key;
    result.context = undefined;
    result.context.table = cached.table;
    result.context.xi = @splat(0);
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
}

/// Initialise caller-owned SSE state in place so the tag mask E(K,J0) and
/// chaining value have no unwiped by-value return copy.
fn initSseState(
    ad: []const u8,
    npub: [12]u8,
    cached: *const CachedKey,
    result: *SseState,
) void {
    assert(!cached.avx512);
    result.* = .{
        .key = &cached.key,
        .table = &cached.table,
        .counter = undefined,
        .tag_mask = undefined,
        .xi = @splat(0),
    };
    result.counter[0..12].* = npub;
    mem.writeInt(u32, result.counter[12..16], 1, .big);
    encryptBlock(result.key, &result.counter, &result.tag_mask);
    // The SSE kernel keeps Yi big-endian and post-increment.
    mem.writeInt(u32, result.counter[12..16], 2, .big);
    absorb(result, ad);
}

fn finalTag(state: *SseState, ad_len: usize, message_len: usize) [block_length]u8 {
    var length_block: [block_length]u8 = undefined;
    mem.writeInt(u64, length_block[0..8], @as(u64, ad_len) * 8, .big);
    mem.writeInt(u64, length_block[8..16], @as(u64, message_len) * 8, .big);
    absorbBlock(state, &length_block);
    for (&state.xi, state.tag_mask) |*byte, mask| byte.* ^= mask;
    return state.xi;
}

fn advanceCounter(counter: *[block_length]u8, blocks: u32) void {
    const value = mem.readInt(u32, counter[12..16], .big);
    mem.writeInt(u32, counter[12..16], value +% blocks, .big);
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
    if (cached.avx512) {
        var state: Avx512State = undefined;
        initAvx512State(ad, npub, cached, &state);
        defer crypto.secureZero(u8, mem.asBytes(&state));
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

    var state: SseState = undefined;
    initSseState(ad, npub, cached, &state);
    defer crypto.secureZero(u8, mem.asBytes(&state));
    cryptSseBody(is_decrypt, &state, input, output);
    return finalTag(&state, ad.len, input.len);
}

fn cryptSseBody(
    comptime is_decrypt: bool,
    state: *SseState,
    input: []const u8,
    output: []u8,
) void {
    assert(input.len == output.len);
    const full_len = input.len & ~@as(usize, block_length - 1);
    var offset: usize = 0;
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
                &state.counter,
                state.table,
                &state.xi,
            )
        else
            baskingspot_aesni_gcm_encrypt(
                input.ptr,
                output.ptr,
                full_len,
                state.key,
                &state.counter,
                state.table,
                &state.xi,
            );
        assert(processed == full_len - full_len % 96);
        offset = processed;
    }

    // Match OpenSSL's tail composition: GHASH ciphertext before an in-place
    // decrypt overwrites it, use four-way AES for the common 64-byte tail, and
    // reduce the whole tail with one GHASH call instead of one call per block.
    const tail_start = offset;
    if (is_decrypt and offset != full_len) {
        baskingspot_gcm_ghash_x86_64(
            &state.xi,
            state.table,
            input.ptr + offset,
            full_len - offset,
        );
    }
    while (full_len - offset >= 4 * block_length) : (offset += 4 * block_length) {
        baskingspot_aesni_ctr32_4x_x86_64(
            input.ptr + offset,
            output.ptr + offset,
            state.key,
            &state.counter,
        );
        advanceCounter(&state.counter, 4);
    }
    while (offset != full_len) : (offset += block_length) {
        const source_block: [block_length]u8 = input[offset..][0..block_length].*;
        var stream: [block_length]u8 = undefined;
        defer crypto.secureZero(u8, &stream);
        encryptBlock(state.key, &state.counter, &stream);
        var transformed: [block_length]u8 = undefined;
        for (source_block, stream, 0..) |byte, mask, i| transformed[i] = byte ^ mask;
        output[offset..][0..block_length].* = transformed;
        advanceCounter(&state.counter, 1);
    }
    if (!is_decrypt and tail_start != full_len) {
        baskingspot_gcm_ghash_x86_64(
            &state.xi,
            state.table,
            output.ptr + tail_start,
            full_len - tail_start,
        );
    }

    if (full_len != input.len) {
        var stream: [block_length]u8 = undefined;
        defer crypto.secureZero(u8, &stream);
        encryptBlock(state.key, &state.counter, &stream);
        var final_block: [block_length]u8 = @splat(0);
        defer crypto.secureZero(u8, &final_block);
        for (input[full_len..], 0..) |byte, i| {
            const transformed = byte ^ stream[i];
            output[full_len + i] = transformed;
            final_block[i] = if (is_decrypt) byte else transformed;
        }
        absorbBlock(state, &final_block);
    }
}

pub fn encrypt2Cached(
    ciphertext: []u8,
    tag: *[block_length]u8,
    head: []const u8,
    body: []const u8,
    ad: []const u8,
    npub: [12]u8,
    cached: *const CachedKey,
) void {
    const total_len = head.len + body.len;
    assert(ciphertext.len == total_len);
    if (head.len == 0) {
        return encryptCached(ciphertext, tag, body, ad, npub, cached);
    }
    if (body.len == 0) {
        return encryptCached(ciphertext, tag, head, ad, npub, cached);
    }
    if (cached.avx512) {
        var state: Avx512State = undefined;
        initAvx512State(ad, npub, cached, &state);
        defer crypto.secureZero(u8, mem.asBytes(&state));
        state.context.message_len = total_len;
        var partial_len: u64 = 0;
        baskingspot_aes_gcm_encrypt_avx512(
            state.key,
            &state.context,
            &partial_len,
            head.ptr,
            head.len,
            ciphertext.ptr,
        );
        baskingspot_aes_gcm_encrypt_avx512(
            state.key,
            &state.context,
            &partial_len,
            body.ptr,
            body.len,
            ciphertext.ptr + head.len,
        );
        baskingspot_aes_gcm_finalize_avx512(&state.context, partial_len);
        tag.* = state.context.xi;
        return;
    }
    if (head.len <= block_length and total_len >= block_length) {
        var state: SseState = undefined;
        initSseState(ad, npub, cached, &state);
        defer crypto.secureZero(u8, mem.asBytes(&state));

        var first_in: [block_length]u8 = undefined;
        defer crypto.secureZero(u8, &first_in);
        @memcpy(first_in[0..head.len], head);
        const take = block_length - head.len;
        if (take > 0) @memcpy(first_in[head.len..block_length], body[0..take]);

        var stream: [block_length]u8 = undefined;
        defer crypto.secureZero(u8, &stream);
        encryptBlock(state.key, &state.counter, &stream);
        var first_ct: [block_length]u8 = undefined;
        for (first_in, stream, 0..) |byte, mask, i| first_ct[i] = byte ^ mask;
        ciphertext[0..block_length].* = first_ct;
        advanceCounter(&state.counter, 1);
        absorbBlock(&state, &first_ct);

        cryptSseBody(false, &state, body[take..], ciphertext[block_length..]);
        tag.* = finalTag(&state, ad.len, total_len);
        return;
    }
    @memcpy(ciphertext[0..head.len], head);
    @memcpy(ciphertext[head.len..], body);
    tag.* = crypt(false, ciphertext, ciphertext, ad, npub, cached);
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
    var valid = ct.eq(&computed_tag, &tag);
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
    CachedKey.initInto(&cached, key);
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
    CachedKey.initInto(&cached, key);
    defer crypto.secureZero(u8, mem.asBytes(&cached));
    return decryptCached(plaintext, ciphertext, tag, ad, npub, &cached);
}

test "x86_64 AES-GCM kernel is available on a capable host" {
    if (comptime !compiled) return error.SkipZigTest;
    try testing.expect(available());
}

test "x86_64 batched GHASH matches iterated multiplication" {
    if (comptime !compiled) return error.SkipZigTest;
    if (kernelPath() != kernel_sse) return error.SkipZigTest;
    var cached: CachedKey = undefined;
    CachedKey.initInto(&cached, &@as([16]u8, @splat(0x42)));
    defer crypto.secureZero(u8, mem.asBytes(&cached));
    var blocks: [16 * block_length]u8 = undefined;
    for (&blocks, 0..) |*byte, i| byte.* = @truncate(i *% 37 +% 11);

    for (1..17) |block_count| {
        const input = blocks[0 .. block_count * block_length];
        var expected: [block_length]u8 = @splat(0);
        for (0..block_count) |i| {
            for (&expected, input[i * block_length ..][0..block_length]) |*left, right| {
                left.* ^= right;
            }
            baskingspot_gcm_gmult_x86_64(&expected, &cached.table);
        }
        var actual: [block_length]u8 = @splat(0);
        baskingspot_gcm_ghash_x86_64(&actual, &cached.table, input.ptr, input.len);
        try testing.expectEqualSlices(u8, &expected, &actual);
    }
}

test "AVX-512 epilogue zeroes the H powers on every exit" {
    if (comptime !compiled) return error.SkipZigTest;
    if (kernelPath() != kernel_avx512) return error.SkipZigTest;

    var cached: CachedKey = undefined;
    CachedKey.initInto(&cached, &@as([32]u8, @splat(0x5c)));
    defer crypto.secureZero(u8, mem.asBytes(&cached));
    var input: [1024]u8 = undefined;
    for (&input, 0..) |*byte, i| byte.* = @truncate(i *% 7 +% 3);

    for ([_]usize{ 257, 1024 }) |len| {
        var output: [1024]u8 = undefined;
        inline for (.{ true, false }) |is_encrypt| {
            var state: Avx512State = undefined;
            initAvx512State(&[_]u8{}, @splat(0x11), &cached, &state);
            defer crypto.secureZero(u8, mem.asBytes(&state));
            var partial_len: u64 = 0;
            const result = if (is_encrypt)
                baskingspot_aes_gcm_scrub_probe_enc(
                    &cached.key,
                    &state.context,
                    &partial_len,
                    &input,
                    len,
                    &output,
                )
            else
                baskingspot_aes_gcm_scrub_probe_dec(
                    &cached.key,
                    &state.context,
                    &partial_len,
                    &input,
                    len,
                    &output,
                );
            try testing.expectEqual(@as(i64, -1), result);
        }
    }
}

test "x86_64 four-block CTR matches block encryption across wrap" {
    if (comptime !compiled) return error.SkipZigTest;
    if (kernelPath() != kernel_sse) return error.SkipZigTest;
    var cached: CachedKey = undefined;
    CachedKey.initInto(&cached, &@as([16]u8, @splat(0x24)));
    defer crypto.secureZero(u8, mem.asBytes(&cached));
    const input: [4 * block_length]u8 = @splat(0xa5);
    var counter: [block_length]u8 = @splat(0x5a);
    mem.writeInt(u32, counter[12..16], 0xfffffffe, .big);
    var expected: [4 * block_length]u8 = undefined;
    for (0..4) |i| {
        var stream: [block_length]u8 = undefined;
        encryptBlock(&cached.key, &counter, &stream);
        for (input[i * block_length ..][0..block_length], stream, 0..) |byte, mask, j| {
            expected[i * block_length + j] = byte ^ mask;
        }
        advanceCounter(&counter, 1);
    }
    counter = @splat(0x5a);
    mem.writeInt(u32, counter[12..16], 0xfffffffe, .big);
    var actual: [4 * block_length]u8 = undefined;
    baskingspot_aesni_ctr32_4x_x86_64(&input, &actual, &cached.key, &counter);
    try testing.expectEqualSlices(u8, &expected, &actual);
}
