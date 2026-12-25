// Copyright (c) 2014, Google Inc.
// SPDX-License-Identifier: ISC
//
// Changed for Zig from AWS-LC v5.18.0 (aab3ef02096e74352532e22ed1664588d65aad90).
// The large-message SVE2 composition derives from OpenSSL 4.1.1 (Apache-2.0); see THIRD_PARTY.md.

//! ChaCha20-Poly1305 composition for the aarch64 kernels.
//!
//! Small messages and hosts without SVE2 use AWS-LC's stitched kernel. Large
//! SVE2 messages use OpenSSL's SVE2 ChaCha20 and separate radix-2^26 NEON
//! Poly1305 passes. The AEAD API and authentication check stay here, as in the
//! C compositions.

const std = @import("std");
const crypto = std.crypto;
const assert = std.debug.assert;
const mem = std.mem;
const testing = std.testing;
const builtin = @import("builtin");

const arch = @import("arch");
const stdx = @import("stdx");
const ct = stdx.ct;

const common = @import("chacha20_poly1305_native.zig");
const cpu = @import("cpu.zig");

pub const compiled = cpu.aarch64_asm and
    std.Target.aarch64.featureSetHas(builtin.cpu.features, .neon);

pub const tag_length = common.tag_length;
pub const nonce_length = common.nonce_length;
pub const key_length = common.key_length;

const OpenData = common.OpenData;
const SealData = common.SealData;

extern fn baskingspot_chacha20_poly1305_open(
    out_plaintext: [*]u8,
    ciphertext: [*]const u8,
    plaintext_len: usize,
    ad: [*]const u8,
    ad_len: usize,
    data: *OpenData,
) callconv(.c) void;

extern fn baskingspot_chacha20_poly1305_seal(
    out_ciphertext: [*]u8,
    plaintext: [*]const u8,
    plaintext_len: usize,
    ad: [*]const u8,
    ad_len: usize,
    data: *SealData,
) callconv(.c) void;

extern fn baskingspot_chacha20_neon(
    out: [*]u8,
    in: [*]const u8,
    len: usize,
    key: *const [key_length]u8,
    counter_nonce: *const [16]u8,
) callconv(.c) void;

extern fn baskingspot_chacha20_sve(
    out: [*]u8,
    in: [*]const u8,
    len: usize,
    key: *const [key_length]u8,
    counter_nonce: *const [16]u8,
) callconv(.c) void;

const PolyContext = extern struct {
    hash: [3]u64,
    is_base2_26: u64,
    r: [2]u64,
    powers: [18]u64,
};

comptime {
    assert(@sizeOf(PolyContext) == 192);
    assert(@alignOf(PolyContext) == 8);
    assert(@offsetOf(PolyContext, "is_base2_26") == 24);
    assert(@offsetOf(PolyContext, "r") == 32);
}

extern fn baskingspot_poly1305_blocks_neon(
    ctx: *PolyContext,
    input: [*]const u8,
    len: usize,
    padbit: u32,
) callconv(.c) void;

extern fn baskingspot_poly1305_emit_neon(
    ctx: *PolyContext,
    tag: *[tag_length]u8,
    nonce: *const [tag_length]u8,
) callconv(.c) void;

// The separate passes amortize their extra traversal and Poly1305 setup on
// large messages, but the NEON ChaCha pair regressed Neoverse-N2. Select them
// only with the SVE2 ChaCha core; all other hosts retain the stitched kernel.
const two_pass_threshold = 4096;

/// Linux `AT_HWCAP` and macOS arm64 report the NEON/ASIMD instructions used by
/// both kernels. Other aarch64 targets and targets without ASIMD retain the std
/// implementation. Detection runs once; every later call reads an atomic.
pub fn available() bool {
    if (comptime !compiled) return false;
    return arch.aarch64.detect().has(.neon);
}

fn sve2Available() bool {
    if (comptime !compiled) return false;
    const info = arch.aarch64.detect();
    return info.has(.sve) and info.has(.sve2);
}

pub fn encrypt(
    ciphertext: []u8,
    tag: *[tag_length]u8,
    plaintext: []const u8,
    ad: []const u8,
    npub: [nonce_length]u8,
    key: *const [key_length]u8,
) void {
    assert(ciphertext.len == plaintext.len);
    common.assertLength(plaintext.len);
    if (plaintext.len >= two_pass_threshold and sve2Available()) {
        return encryptTwoPass(ciphertext, tag, plaintext, ad, npub, key);
    }
    encryptStitched(ciphertext, tag, plaintext, ad, npub, key);
}

fn encryptStitched(
    ciphertext: []u8,
    tag: *[tag_length]u8,
    plaintext: []const u8,
    ad: []const u8,
    npub: [nonce_length]u8,
    key: *const [key_length]u8,
) void {
    var data: SealData = .{ .in = .{
        .key = key.*,
        .counter = 0,
        .nonce = npub,
        .extra_ciphertext = tag,
        .extra_ciphertext_len = 0,
    } };
    defer crypto.secureZero(u8, mem.asBytes(&data));
    baskingspot_chacha20_poly1305_seal(
        ciphertext.ptr,
        plaintext.ptr,
        plaintext.len,
        ad.ptr,
        ad.len,
        &data,
    );
    tag.* = data.out.tag;
}

pub fn decrypt(
    plaintext: []u8,
    ciphertext: []const u8,
    tag: [tag_length]u8,
    ad: []const u8,
    npub: [nonce_length]u8,
    key: *const [key_length]u8,
) crypto.errors.AuthenticationError!void {
    assert(plaintext.len == ciphertext.len);
    common.assertLength(ciphertext.len);
    if (ciphertext.len >= two_pass_threshold and sve2Available()) {
        return decryptTwoPass(plaintext, ciphertext, tag, ad, npub, key);
    }
    return decryptStitched(plaintext, ciphertext, tag, ad, npub, key);
}

fn decryptStitched(
    plaintext: []u8,
    ciphertext: []const u8,
    tag: [tag_length]u8,
    ad: []const u8,
    npub: [nonce_length]u8,
    key: *const [key_length]u8,
) crypto.errors.AuthenticationError!void {
    var data: OpenData = .{ .in = .{
        .key = key.*,
        .counter = 0,
        .nonce = npub,
    } };
    defer crypto.secureZero(u8, mem.asBytes(&data));
    baskingspot_chacha20_poly1305_open(
        plaintext.ptr,
        ciphertext.ptr,
        ciphertext.len,
        ad.ptr,
        ad.len,
        &data,
    );
    var valid = ct.eq(&data.out.tag, &tag);
    ct.declassify(&valid);
    if (valid == 0) {
        crypto.secureZero(u8, plaintext);
        return error.AuthenticationFailed;
    }
}

fn chacha20(
    out: []u8,
    in: []const u8,
    npub: [nonce_length]u8,
    key: *const [key_length]u8,
    counter: u32,
) void {
    chacha20Kernel(out, in, npub, key, counter, sve2Available());
}

fn chacha20Kernel(
    out: []u8,
    in: []const u8,
    npub: [nonce_length]u8,
    key: *const [key_length]u8,
    counter: u32,
    use_sve2: bool,
) void {
    assert(out.len == in.len);
    if (in.len == 0) return;
    var counter_nonce: [16]u8 = undefined;
    mem.writeInt(u32, counter_nonce[0..4], counter, .little);
    @memcpy(counter_nonce[4..], &npub);
    defer crypto.secureZero(u8, &counter_nonce);
    if (use_sve2) {
        baskingspot_chacha20_sve(out.ptr, in.ptr, in.len, key, &counter_nonce);
    } else {
        baskingspot_chacha20_neon(out.ptr, in.ptr, in.len, key, &counter_nonce);
    }
}

fn derivePolyKey(npub: [nonce_length]u8, key: *const [key_length]u8) [32]u8 {
    var zeros: [64]u8 = @splat(0);
    var block: [64]u8 = undefined;
    chacha20(&block, &zeros, npub, key, 0);
    crypto.secureZero(u8, &zeros);
    defer crypto.secureZero(u8, &block);
    return block[0..32].*;
}

fn polyInit(ctx: *PolyContext, key: *const [32]u8) void {
    @memset(mem.asBytes(ctx), 0);
    ctx.r[0] = mem.readInt(u64, key[0..8], .little) & 0x0ffffffc0fffffff;
    ctx.r[1] = mem.readInt(u64, key[8..16], .little) & 0x0ffffffc0ffffffc;
}

// AEAD fields are padded with zeroes to a full Poly1305 block. That block
// retains padbit=1; this is not Poly1305's stand-alone partial-block encoding.
fn polyUpdatePadded(ctx: *PolyContext, input: []const u8) void {
    const full_len = input.len & ~@as(usize, 15);
    if (full_len != 0) {
        baskingspot_poly1305_blocks_neon(ctx, input.ptr, full_len, 1);
    }
    const rem = input.len - full_len;
    if (rem != 0) {
        var block: [16]u8 = @splat(0);
        @memcpy(block[0..rem], input[full_len..]);
        baskingspot_poly1305_blocks_neon(ctx, &block, block.len, 1);
        crypto.secureZero(u8, &block);
    }
}

fn polyFinish(
    ctx: *PolyContext,
    ad_len: usize,
    ciphertext_len: usize,
    key: *const [32]u8,
) [tag_length]u8 {
    var lengths: [16]u8 = undefined;
    mem.writeInt(u64, lengths[0..8], @intCast(ad_len), .little);
    mem.writeInt(u64, lengths[8..16], @intCast(ciphertext_len), .little);
    baskingspot_poly1305_blocks_neon(ctx, &lengths, lengths.len, 1);
    crypto.secureZero(u8, &lengths);

    var tag: [tag_length]u8 = undefined;
    const s: *const [tag_length]u8 = key[16..32];
    baskingspot_poly1305_emit_neon(ctx, &tag, s);
    return tag;
}

fn polyTag(ciphertext: []const u8, ad: []const u8, key: *const [32]u8) [tag_length]u8 {
    var ctx: PolyContext = undefined;
    polyInit(&ctx, key);
    defer crypto.secureZero(u8, mem.asBytes(&ctx));

    polyUpdatePadded(&ctx, ad);
    polyUpdatePadded(&ctx, ciphertext);
    return polyFinish(&ctx, ad.len, ciphertext.len, key);
}

fn encryptTwoPass(
    ciphertext: []u8,
    tag: *[tag_length]u8,
    plaintext: []const u8,
    ad: []const u8,
    npub: [nonce_length]u8,
    key: *const [key_length]u8,
) void {
    var poly_key = derivePolyKey(npub, key);
    defer crypto.secureZero(u8, &poly_key);
    var ctx: PolyContext = undefined;
    polyInit(&ctx, &poly_key);
    defer crypto.secureZero(u8, mem.asBytes(&ctx));
    // Authenticate the AAD before the output pass: `ad` may alias `ciphertext`,
    // and the stitched kernel and x86 paths have the same ordering.
    polyUpdatePadded(&ctx, ad);
    chacha20(ciphertext, plaintext, npub, key, 1);
    polyUpdatePadded(&ctx, ciphertext);
    tag.* = polyFinish(&ctx, ad.len, ciphertext.len, &poly_key);
}

fn decryptTwoPass(
    plaintext: []u8,
    ciphertext: []const u8,
    tag: [tag_length]u8,
    ad: []const u8,
    npub: [nonce_length]u8,
    key: *const [key_length]u8,
) crypto.errors.AuthenticationError!void {
    var poly_key = derivePolyKey(npub, key);
    defer crypto.secureZero(u8, &poly_key);
    const expected = polyTag(ciphertext, ad, &poly_key);
    var valid = ct.eq(&expected, &tag);
    ct.declassify(&valid);
    if (valid == 0) {
        crypto.secureZero(u8, plaintext);
        return error.AuthenticationFailed;
    }
    chacha20(plaintext, ciphertext, npub, key, 1);
}

const Reference = crypto.aead.chacha_poly.ChaCha20Poly1305;

fn expectFailedOpenZero(
    plaintext: []u8,
    ciphertext: []const u8,
    tag: [tag_length]u8,
    ad: []const u8,
    nonce: [nonce_length]u8,
    key: *const [key_length]u8,
) !void {
    @memset(plaintext, 0xaa);
    try testing.expectError(
        error.AuthenticationFailed,
        decrypt(plaintext, ciphertext, tag, ad, nonce, key),
    );
    for (plaintext) |byte| try testing.expectEqual(@as(u8, 0), byte);
}

test "ChaCha20-Poly1305 stitched kernels differential and failure contract" {
    if (comptime !compiled) return error.SkipZigTest;
    if (!available()) return error.SkipZigTest;
    const lengths = [_]usize{
        0,   1,   15,  16,  17,  63,  64,  65,  127, 128, 129, 191, 192,
        193, 255, 256, 257, 319, 320, 321, 575, 576, 577, 640, 641, 1024,
    };
    const aad_lengths = [_]usize{ 0, 1, 15, 16, 17 };
    const key = [key_length]u8{
        0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07,
        0x08, 0x09, 0x0a, 0x0b, 0x0c, 0x0d, 0x0e, 0x0f,
        0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17,
        0x18, 0x19, 0x1a, 0x1b, 0x1c, 0x1d, 0x1e, 0x1f,
    };
    const nonce = [nonce_length]u8{
        0xa0, 0xa1, 0xa2, 0xa3, 0xa4, 0xa5,
        0xa6, 0xa7, 0xa8, 0xa9, 0xaa, 0xab,
    };
    var source: [1024]u8 = undefined;
    var aad_bytes: [17]u8 = undefined;
    for (&source, 0..) |*byte, i| byte.* = @truncate(i *% 37 +% 11);
    for (&aad_bytes, 0..) |*byte, i| byte.* = @truncate(i *% 19 +% 7);

    inline for (lengths) |len| {
        inline for (aad_lengths) |aad_len| {
            const ad = aad_bytes[0..aad_len];
            var expected_ciphertext: [1024]u8 = undefined;
            var expected_tag: [tag_length]u8 = undefined;
            Reference.encrypt(
                expected_ciphertext[0..len],
                &expected_tag,
                source[0..len],
                ad,
                nonce,
                key,
            );

            var ciphertext: [1024]u8 = undefined;
            var tag: [tag_length]u8 = undefined;
            encrypt(ciphertext[0..len], &tag, source[0..len], ad, nonce, &key);
            try testing.expectEqualSlices(u8, expected_ciphertext[0..len], ciphertext[0..len]);
            try testing.expectEqualSlices(u8, &expected_tag, &tag);

            var expected_open: [1024]u8 = undefined;
            try Reference.decrypt(
                expected_open[0..len],
                ciphertext[0..len],
                tag,
                ad,
                nonce,
                key,
            );
            var opened: [1024]u8 = undefined;
            try decrypt(opened[0..len], ciphertext[0..len], tag, ad, nonce, &key);
            try testing.expectEqualSlices(u8, expected_open[0..len], opened[0..len]);
            try testing.expectEqualSlices(u8, source[0..len], opened[0..len]);

            var bad_tag = tag;
            bad_tag[len % tag_length] ^= 0x80;
            try expectFailedOpenZero(opened[0..len], ciphertext[0..len], bad_tag, ad, nonce, &key);

            if (len != 0) {
                var bad_ciphertext = ciphertext;
                bad_ciphertext[len - 1] ^= 1;
                try expectFailedOpenZero(
                    opened[0..len],
                    bad_ciphertext[0..len],
                    tag,
                    ad,
                    nonce,
                    &key,
                );
            }
            if (aad_len != 0) {
                var bad_aad = aad_bytes;
                bad_aad[aad_len - 1] ^= 1;
                try expectFailedOpenZero(
                    opened[0..len],
                    ciphertext[0..len],
                    tag,
                    bad_aad[0..aad_len],
                    nonce,
                    &key,
                );
            }
        }
    }
}

fn expectTwoPassMatches(
    len: usize,
    aad_len: usize,
    source: *const [16384]u8,
    aad_bytes: *const [33]u8,
    nonce: [nonce_length]u8,
    key: [key_length]u8,
) !void {
    const ad = aad_bytes[0..aad_len];
    var expected_ciphertext: [16384]u8 = undefined;
    var expected_tag: [tag_length]u8 = undefined;
    Reference.encrypt(expected_ciphertext[0..len], &expected_tag, source[0..len], ad, nonce, key);

    var stitched_ciphertext: [16384]u8 = undefined;
    var stitched_tag: [tag_length]u8 = undefined;
    encryptStitched(stitched_ciphertext[0..len], &stitched_tag, source[0..len], ad, nonce, &key);
    try testing.expectEqualSlices(u8, expected_ciphertext[0..len], stitched_ciphertext[0..len]);
    try testing.expectEqualSlices(u8, &expected_tag, &stitched_tag);

    var ciphertext: [16384]u8 = undefined;
    var tag: [tag_length]u8 = undefined;
    encryptTwoPass(ciphertext[0..len], &tag, source[0..len], ad, nonce, &key);
    try testing.expectEqualSlices(u8, expected_ciphertext[0..len], ciphertext[0..len]);
    try testing.expectEqualSlices(u8, &expected_tag, &tag);
    try testing.expectEqualSlices(u8, &stitched_tag, &tag);

    var opened: [16384]u8 = undefined;
    try decryptTwoPass(opened[0..len], ciphertext[0..len], tag, ad, nonce, &key);
    try testing.expectEqualSlices(u8, source[0..len], opened[0..len]);
    try decryptStitched(opened[0..len], ciphertext[0..len], tag, ad, nonce, &key);
    try testing.expectEqualSlices(u8, source[0..len], opened[0..len]);

    const exercise_alias_and_tamper = aad_len == 17 and switch (len) {
        two_pass_threshold, 8193, 8255, 8704 + 17, 16383 => true,
        else => false,
    };
    if (exercise_alias_and_tamper) {
        var message: [16384]u8 = source.*;
        encryptTwoPass(message[0..len], &tag, message[0..len], ad, nonce, &key);
        try testing.expectEqualSlices(u8, expected_ciphertext[0..len], message[0..len]);
        try decryptTwoPass(message[0..len], message[0..len], tag, ad, nonce, &key);
        try testing.expectEqualSlices(u8, source[0..len], message[0..len]);

        var bad_tag = tag;
        bad_tag[0] ^= 1;
        try expectFailedOpenZero(message[0..len], ciphertext[0..len], bad_tag, ad, nonce, &key);

        var bad_ciphertext: [16384]u8 = ciphertext;
        bad_ciphertext[len - 1] ^= 1;
        try expectFailedOpenZero(message[0..len], bad_ciphertext[0..len], tag, ad, nonce, &key);

        var bad_aad = aad_bytes.*;
        bad_aad[aad_len - 1] ^= 1;
        try expectFailedOpenZero(
            message[0..len],
            ciphertext[0..len],
            tag,
            bad_aad[0..aad_len],
            nonce,
            &key,
        );
    }

    if (len >= two_pass_threshold) {
        var dispatched_ciphertext: [16384]u8 = undefined;
        var dispatched_tag: [tag_length]u8 = undefined;
        encrypt(dispatched_ciphertext[0..len], &dispatched_tag, source[0..len], ad, nonce, &key);
        try testing.expectEqualSlices(
            u8,
            expected_ciphertext[0..len],
            dispatched_ciphertext[0..len],
        );
        try testing.expectEqualSlices(u8, &expected_tag, &dispatched_tag);
        try decrypt(
            dispatched_ciphertext[0..len],
            dispatched_ciphertext[0..len],
            dispatched_tag,
            ad,
            nonce,
            &key,
        );
        try testing.expectEqualSlices(u8, source[0..len], dispatched_ciphertext[0..len]);
    }
}

test "ChaCha20-Poly1305 two-pass matches std and stitched kernels" {
    if (comptime !compiled) return error.SkipZigTest;
    if (!available()) return error.SkipZigTest;
    const key = [key_length]u8{
        0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07,
        0x08, 0x09, 0x0a, 0x0b, 0x0c, 0x0d, 0x0e, 0x0f,
        0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17,
        0x18, 0x19, 0x1a, 0x1b, 0x1c, 0x1d, 0x1e, 0x1f,
    };
    const nonce = [nonce_length]u8{
        0xa0, 0xa1, 0xa2, 0xa3, 0xa4, 0xa5,
        0xa6, 0xa7, 0xa8, 0xa9, 0xaa, 0xab,
    };
    var source: [16384]u8 = undefined;
    var aad_bytes: [33]u8 = undefined;
    for (&source, 0..) |*byte, i| byte.* = @truncate(i *% 37 +% 11);
    for (&aad_bytes, 0..) |*byte, i| byte.* = @truncate(i *% 19 +% 7);

    const aad_lengths = [_]usize{ 0, 1, 15, 16, 17, 31, 32, 33 };
    for (0..65) |len| {
        for (aad_lengths) |aad_len| {
            try expectTwoPassMatches(len, aad_len, &source, &aad_bytes, nonce, key);
        }
    }
    for ([_]usize{ 128, 255, 256, 1024, 8193, 8255, 8704 + 17, 16383, 16384 }) |len| {
        for (aad_lengths) |aad_len| {
            try expectTwoPassMatches(len, aad_len, &source, &aad_bytes, nonce, key);
        }
    }
    // Exercise the exact threshold, including exact-alias operation and the
    // authenticate-before-decrypt failure contract.
    try expectTwoPassMatches(two_pass_threshold, 17, &source, &aad_bytes, nonce, key);

    var ciphertext: [two_pass_threshold]u8 = undefined;
    var tag: [tag_length]u8 = undefined;
    encrypt(&ciphertext, &tag, source[0..two_pass_threshold], aad_bytes[0..17], nonce, &key);

    var tampered_ciphertext = ciphertext;
    tampered_ciphertext[two_pass_threshold / 2] ^= 1;
    var opened: [two_pass_threshold]u8 = undefined;
    try expectFailedOpenZero(&opened, &tampered_ciphertext, tag, aad_bytes[0..17], nonce, &key);

    var tampered_ad: [33]u8 = aad_bytes;
    tampered_ad[16] ^= 1;
    try expectFailedOpenZero(&opened, &ciphertext, tag, tampered_ad[0..17], nonce, &key);
}

test "ChaCha20 SVE2 forced kernel matches NEON at vector and remainder lengths" {
    if (comptime !compiled) return error.SkipZigTest;
    const info = arch.aarch64.detect();
    if (!available() or !info.has(.sve) or !info.has(.sve2)) return error.SkipZigTest;
    const lengths = [_]usize{
        0,   1,    63,   64,   65,   255,  256,       257,   511,   512,
        513, 1024, 4096, 8192, 8193, 8255, 8704 + 17, 16383, 16384,
    };
    const key: [key_length]u8 = @splat(0x42);
    const nonce: [nonce_length]u8 = @splat(0x24);
    var source: [16384]u8 = undefined;
    for (&source, 0..) |*byte, i| byte.* = @truncate(i *% 37 +% 11);

    for (lengths) |len| {
        var expected: [16384]u8 = undefined;
        var actual: [16384]u8 = undefined;
        chacha20Kernel(expected[0..len], source[0..len], nonce, &key, 1, false);
        chacha20Kernel(actual[0..len], source[0..len], nonce, &key, 1, true);
        try testing.expectEqualSlices(u8, expected[0..len], actual[0..len]);

        var in_place: [16384]u8 = source;
        chacha20Kernel(in_place[0..len], in_place[0..len], nonce, &key, 1, true);
        try testing.expectEqualSlices(u8, expected[0..len], in_place[0..len]);
    }
}

test "ChaCha20-Poly1305 stitched kernels support in-place operation" {
    if (comptime !compiled) return error.SkipZigTest;
    if (!available()) return error.SkipZigTest;
    const key: [key_length]u8 = @splat(0x42);
    const nonce: [nonce_length]u8 = @splat(0x24);
    const ad = "in-place associated data";
    var message: [295]u8 = undefined;
    for (&message, 0..) |*byte, i| byte.* = @truncate(i *% 29 +% 3);
    const original = message;

    var tag: [tag_length]u8 = undefined;
    encrypt(&message, &tag, &message, ad, nonce, &key);
    var expected: [295]u8 = undefined;
    var expected_tag: [tag_length]u8 = undefined;
    Reference.encrypt(&expected, &expected_tag, &original, ad, nonce, key);
    try testing.expectEqualSlices(u8, &expected, &message);
    try testing.expectEqualSlices(u8, &expected_tag, &tag);

    try decrypt(&message, &message, tag, ad, nonce, &key);
    try testing.expectEqualSlices(u8, &original, &message);

    // In-place failure at a main-loop length: the wrapper must zero the whole
    // buffer after the assembly has written unauthenticated plaintext.
    var failed: [576]u8 = undefined;
    for (&failed, 0..) |*byte, i| byte.* = @truncate(i *% 31 +% 5);
    var failed_tag: [tag_length]u8 = undefined;
    encrypt(&failed, &failed_tag, &failed, ad, nonce, &key);
    failed_tag[0] ^= 1;
    try testing.expectError(
        error.AuthenticationFailed,
        decrypt(&failed, &failed, failed_tag, ad, nonce, &key),
    );
    for (failed) |byte| try testing.expectEqual(@as(u8, 0), byte);
}
