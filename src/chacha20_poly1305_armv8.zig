// Copyright (c) 2014, Google Inc.
// SPDX-License-Identifier: ISC
//
// Changed for Zig from AWS-LC v5.14.0 (7821a7544c6dce1bb5fc927aa273d4ee7a536988).

//! ChaCha20-Poly1305 composition for the aarch64 stitched kernels.
//!
//! The assembly authenticates AAD and ciphertext while running ChaCha20. The
//! AEAD API and authentication check stay here, as in AWS-LC's C composition.

const std = @import("std");
const crypto = std.crypto;
const assert = std.debug.assert;
const mem = std.mem;
const testing = std.testing;
const builtin = @import("builtin");

const stdx = @import("stdx");
const ct = stdx.ct;

const common = @import("chacha20_poly1305_native.zig");
const cpu = @import("cpu.zig");

pub const compiled = cpu.aarch64_linux and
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

/// Linux reports the NEON/ASIMD instructions used by both kernels. Other
/// aarch64 targets and targets without ASIMD retain the std implementation.
/// The auxv walk runs once; every later call reads an atomic.
var available_cache: cpu.FeatureCache = .empty;

fn detectAvailable() bool {
    return cpu.armHwcap() & std.os.linux.HWCAP.ASIMD != 0;
}

pub fn available() bool {
    if (comptime !compiled) return false;
    return available_cache.get(detectAvailable);
}

pub fn encrypt(
    ciphertext: []u8,
    tag: *[tag_length]u8,
    plaintext: []const u8,
    ad: []const u8,
    npub: [nonce_length]u8,
    key: [key_length]u8,
) void {
    assert(ciphertext.len == plaintext.len);
    common.assertLength(plaintext.len);
    var data: SealData = .{ .in = .{
        .key = key,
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
    key: [key_length]u8,
) crypto.errors.AuthenticationError!void {
    assert(plaintext.len == ciphertext.len);
    common.assertLength(ciphertext.len);
    var data: OpenData = .{ .in = .{
        .key = key,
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

const Reference = crypto.aead.chacha_poly.ChaCha20Poly1305;

fn expectFailedOpenZero(
    plaintext: []u8,
    ciphertext: []const u8,
    tag: [tag_length]u8,
    ad: []const u8,
    nonce: [nonce_length]u8,
    key: [key_length]u8,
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
            encrypt(ciphertext[0..len], &tag, source[0..len], ad, nonce, key);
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
            try decrypt(opened[0..len], ciphertext[0..len], tag, ad, nonce, key);
            try testing.expectEqualSlices(u8, expected_open[0..len], opened[0..len]);
            try testing.expectEqualSlices(u8, source[0..len], opened[0..len]);

            var bad_tag = tag;
            bad_tag[len % tag_length] ^= 0x80;
            try expectFailedOpenZero(opened[0..len], ciphertext[0..len], bad_tag, ad, nonce, key);

            if (len != 0) {
                var bad_ciphertext = ciphertext;
                bad_ciphertext[len - 1] ^= 1;
                try expectFailedOpenZero(opened[0..len], bad_ciphertext[0..len], tag, ad, nonce, key);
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
                    key,
                );
            }
        }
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
    encrypt(&message, &tag, &message, ad, nonce, key);
    var expected: [295]u8 = undefined;
    var expected_tag: [tag_length]u8 = undefined;
    Reference.encrypt(&expected, &expected_tag, &original, ad, nonce, key);
    try testing.expectEqualSlices(u8, &expected, &message);
    try testing.expectEqualSlices(u8, &expected_tag, &tag);

    try decrypt(&message, &message, tag, ad, nonce, key);
    try testing.expectEqualSlices(u8, &original, &message);

    // In-place failure at a main-loop length: the wrapper must zero the whole
    // buffer after the assembly has written unauthenticated plaintext.
    var failed: [576]u8 = undefined;
    for (&failed, 0..) |*byte, i| byte.* = @truncate(i *% 31 +% 5);
    var failed_tag: [tag_length]u8 = undefined;
    encrypt(&failed, &failed_tag, &failed, ad, nonce, key);
    failed_tag[0] ^= 1;
    try testing.expectError(
        error.AuthenticationFailed,
        decrypt(&failed, &failed, failed_tag, ad, nonce, key),
    );
    for (failed) |byte| try testing.expectEqual(@as(u8, 0), byte);
}
