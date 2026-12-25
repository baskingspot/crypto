//! AES-GCM over Zig's std primitives, with the software-AES batch padded.
//!
//! std.crypto's protected software AES reads a full bitsliced batch even when
//! its AEAD caller requests one block (aes/soft.zig bitslicedOperation). The
//! unused input blocks are undefined. Encrypting a zero-filled full batch here
//! preserves the requested block's output without reading undefined memory.
//! The GCM composition follows std.crypto's aes_gcm.zig.

const std = @import("std");
const crypto = std.crypto;
const assert = std.debug.assert;
const print = std.debug.print;
const mem = std.mem;
const testing = std.testing;

const stdx = @import("stdx");
const ct = stdx.ct;

const armv8 = @import("aes_gcm_armv8.zig");
const x86_64 = @import("aes_gcm_x86_64.zig");

const Aes128GcmReference = AesGcm(PaddedAes(crypto.core.aes.Aes128));
const Aes256GcmReference = AesGcm(PaddedAes(crypto.core.aes.Aes256));

/// AES-GCM uses a stitched kernel only when the target and runtime CPU provide
/// every required instruction. Every other target retains the std composition.
pub const Aes128Gcm = struct {
    pub const tag_length = 16;
    pub const nonce_length = 12;
    pub const key_length = 16;

    pub fn encrypt(
        ciphertext: []u8,
        tag: *[tag_length]u8,
        plaintext: []const u8,
        ad: []const u8,
        npub: [nonce_length]u8,
        key: *const [key_length]u8,
    ) void {
        if (comptime armv8.compiled) {
            if (armv8.available()) return armv8.encrypt(ciphertext, tag, plaintext, ad, npub, key);
        }
        if (comptime x86_64.compiled) {
            if (x86_64.available()) return x86_64.encrypt(
                ciphertext,
                tag,
                plaintext,
                ad,
                npub,
                key,
            );
        }
        Aes128GcmReference.encrypt(ciphertext, tag, plaintext, ad, npub, key.*);
    }

    pub fn decrypt(
        plaintext: []u8,
        ciphertext: []const u8,
        tag: [tag_length]u8,
        ad: []const u8,
        npub: [nonce_length]u8,
        key: *const [key_length]u8,
    ) crypto.errors.AuthenticationError!void {
        if (comptime armv8.compiled) {
            if (armv8.available()) return armv8.decrypt(plaintext, ciphertext, tag, ad, npub, key);
        }
        if (comptime x86_64.compiled) {
            if (x86_64.available()) return x86_64.decrypt(
                plaintext,
                ciphertext,
                tag,
                ad,
                npub,
                key,
            );
        }
        return Aes128GcmReference.decrypt(plaintext, ciphertext, tag, ad, npub, key.*);
    }
};

pub const Aes256Gcm = struct {
    pub const tag_length = 16;
    pub const nonce_length = 12;
    pub const key_length = 32;

    pub fn encrypt(
        ciphertext: []u8,
        tag: *[tag_length]u8,
        plaintext: []const u8,
        ad: []const u8,
        npub: [nonce_length]u8,
        key: *const [key_length]u8,
    ) void {
        if (comptime armv8.compiled) {
            if (armv8.available()) return armv8.encrypt(ciphertext, tag, plaintext, ad, npub, key);
        }
        if (comptime x86_64.compiled) {
            if (x86_64.available()) return x86_64.encrypt(
                ciphertext,
                tag,
                plaintext,
                ad,
                npub,
                key,
            );
        }
        Aes256GcmReference.encrypt(ciphertext, tag, plaintext, ad, npub, key.*);
    }

    pub fn decrypt(
        plaintext: []u8,
        ciphertext: []const u8,
        tag: [tag_length]u8,
        ad: []const u8,
        npub: [nonce_length]u8,
        key: *const [key_length]u8,
    ) crypto.errors.AuthenticationError!void {
        if (comptime armv8.compiled) {
            if (armv8.available()) return armv8.decrypt(plaintext, ciphertext, tag, ad, npub, key);
        }
        if (comptime x86_64.compiled) {
            if (x86_64.available()) return x86_64.decrypt(
                plaintext,
                ciphertext,
                tag,
                ad,
                npub,
                key,
            );
        }
        return Aes256GcmReference.decrypt(plaintext, ciphertext, tag, ad, npub, key.*);
    }
};

fn PaddedAes(comptime Aes: type) type {
    const Base = crypto.core.aes;

    return struct {
        const Self = @This();

        pub const key_bits = Aes.key_bits;
        pub const block = Aes.block;
        pub const block_length = Aes.block.block_length;

        inner: Base.AesEncryptCtx(Aes),

        fn initEnc(key: [key_bits / 8]u8) Self {
            return .{ .inner = Aes.initEnc(key) };
        }

        pub fn encrypt(
            self: Self,
            out: *[block_length]u8,
            input: *const [block_length]u8,
        ) void {
            if (Base.has_hardware_support) return self.inner.encrypt(out, input);

            const count = block.parallel.optimal_parallel_blocks;
            var source: [count * block_length]u8 = @splat(0);
            source[0..block_length].* = input.*;
            var encrypted: [count * block_length]u8 = undefined;
            self.inner.encryptWide(count, &encrypted, &source);
            out.* = encrypted[0..block_length].*;
        }

        pub fn encryptWide(
            self: Self,
            comptime count: usize,
            out: *[count * block_length]u8,
            input: *const [count * block_length]u8,
        ) void {
            self.inner.encryptWide(count, out, input);
        }

        pub fn xorWide(
            self: Self,
            comptime count: usize,
            out: *[count * block_length]u8,
            input: *const [count * block_length]u8,
            counters: [count * block_length]u8,
        ) void {
            self.inner.xorWide(count, out, input, counters);
        }
    };
}

fn AesGcm(comptime Aes: anytype) type {
    assert(Aes.block.block_length == 16);

    return struct {
        pub const tag_length = 16;
        pub const nonce_length = 12;
        pub const key_length = Aes.key_bits / 8;

        const AuthenticationError = crypto.errors.AuthenticationError;

        pub fn encrypt(
            ciphertext: []u8,
            tag: *[tag_length]u8,
            plaintext: []const u8,
            ad: []const u8,
            npub: [nonce_length]u8,
            key: [key_length]u8,
        ) void {
            assert(ciphertext.len == plaintext.len);
            assert(plaintext.len <= 16 * ((1 << 32) - 2));

            var aes = Aes.initEnc(key);
            defer crypto.secureZero(u8, mem.asBytes(&aes));
            var h: [16]u8 = undefined;
            defer crypto.secureZero(u8, &h);
            aes.encrypt(&h, &@splat(0));

            var t: [16]u8 = undefined;
            defer crypto.secureZero(u8, &t);
            var j: [16]u8 = undefined;
            defer crypto.secureZero(u8, &j);
            j[0..nonce_length].* = npub;
            mem.writeInt(u32, j[nonce_length..][0..4], 1, .big);
            aes.encrypt(&t, &j);

            const block_count = @divCeil(ad.len, Ghash.block_length) +
                @divCeil(ciphertext.len, Ghash.block_length) + 1;
            var mac = Ghash.initForBlockCount(&h, block_count);
            defer crypto.secureZero(u8, mem.asBytes(&mac));
            mac.update(ad);
            mac.pad();

            mem.writeInt(u32, j[nonce_length..][0..4], 2, .big);
            modes.ctr(@TypeOf(aes), aes, ciphertext, plaintext, j, .big);
            mac.update(ciphertext);
            mac.pad();

            var final_block = h;
            defer crypto.secureZero(u8, &final_block);
            mem.writeInt(u64, final_block[0..8], @as(u64, ad.len) * 8, .big);
            mem.writeInt(u64, final_block[8..16], @as(u64, plaintext.len) * 8, .big);
            mac.update(&final_block);
            mac.final(tag);
            for (t, 0..) |x, i| tag[i] ^= x;
        }

        pub fn decrypt(
            plaintext: []u8,
            ciphertext: []const u8,
            tag: [tag_length]u8,
            ad: []const u8,
            npub: [nonce_length]u8,
            key: [key_length]u8,
        ) AuthenticationError!void {
            assert(plaintext.len == ciphertext.len);
            assert(ciphertext.len <= 16 * ((1 << 32) - 2));

            var aes = Aes.initEnc(key);
            defer crypto.secureZero(u8, mem.asBytes(&aes));
            var h: [16]u8 = undefined;
            defer crypto.secureZero(u8, &h);
            aes.encrypt(&h, &@splat(0));

            var t: [16]u8 = undefined;
            defer crypto.secureZero(u8, &t);
            var j: [16]u8 = undefined;
            defer crypto.secureZero(u8, &j);
            j[0..nonce_length].* = npub;
            mem.writeInt(u32, j[nonce_length..][0..4], 1, .big);
            aes.encrypt(&t, &j);

            const block_count = @divCeil(ad.len, Ghash.block_length) +
                @divCeil(ciphertext.len, Ghash.block_length) + 1;
            var mac = Ghash.initForBlockCount(&h, block_count);
            defer crypto.secureZero(u8, mem.asBytes(&mac));
            mac.update(ad);
            mac.pad();
            mac.update(ciphertext);
            mac.pad();

            var final_block = h;
            defer crypto.secureZero(u8, &final_block);
            mem.writeInt(u64, final_block[0..8], @as(u64, ad.len) * 8, .big);
            mem.writeInt(u64, final_block[8..16], @as(u64, ciphertext.len) * 8, .big);
            mac.update(&final_block);
            var computed_tag: [Ghash.mac_length]u8 = undefined;
            defer crypto.secureZero(u8, &computed_tag);
            mac.final(&computed_tag);
            for (t, 0..) |x, i| computed_tag[i] ^= x;

            var valid = ct.eq(&computed_tag, &tag);
            ct.declassify(&valid);
            if (valid == 0) {
                crypto.secureZero(u8, plaintext);
                return error.AuthenticationFailed;
            }

            mem.writeInt(u32, j[nonce_length..][0..4], 2, .big);
            modes.ctr(@TypeOf(aes), aes, plaintext, ciphertext, j, .big);
        }
    };
}

const Ghash = crypto.onetimeauth.Ghash;
const modes = crypto.core.modes;

fn stitchedEncrypt(
    comptime Gcm: type,
    cached: anytype,
    ciphertext: []u8,
    tag: *[16]u8,
    plaintext: []const u8,
    ad: []const u8,
    nonce: [12]u8,
    key: *const [Gcm.key_length]u8,
) void {
    if (comptime x86_64.compiled) {
        if (cached.*) |*cached_key| {
            return x86_64.encryptCached(ciphertext, tag, plaintext, ad, nonce, cached_key);
        }
    }
    Gcm.encrypt(ciphertext, tag, plaintext, ad, nonce, key);
}

fn stitchedDecrypt(
    comptime Gcm: type,
    cached: anytype,
    plaintext: []u8,
    ciphertext: []const u8,
    tag: [16]u8,
    ad: []const u8,
    nonce: [12]u8,
    key: *const [Gcm.key_length]u8,
) crypto.errors.AuthenticationError!void {
    if (comptime x86_64.compiled) {
        if (cached.*) |*cached_key| {
            return x86_64.decryptCached(plaintext, ciphertext, tag, ad, nonce, cached_key);
        }
    }
    return Gcm.decrypt(plaintext, ciphertext, tag, ad, nonce, key);
}

fn expectStitchedDifferential(
    comptime Gcm: type,
    comptime Reference: type,
    key: [Gcm.key_length]u8,
) !void {
    const max_message = 16 * 1024;
    var lengths: [4099]usize = undefined;
    for (lengths[0..4098], 0..) |*len, i| len.* = i;
    lengths[4098] = max_message;
    const nonce: [12]u8 = .{
        0xa0, 0xa1, 0xa2, 0xa3, 0xa4, 0xa5,
        0xa6, 0xa7, 0xa8, 0xa9, 0xaa, 0xab,
    };
    var plaintext: [max_message]u8 = undefined;
    var aad: [1000]u8 = undefined;
    for (&plaintext, 0..) |*byte, i| byte.* = @truncate(i *% 37 +% 11);
    for (&aad, 0..) |*byte, i| byte.* = @truncate(i *% 19 +% 7);
    var cached: if (x86_64.compiled) ?x86_64.CachedKey else void =
        if (comptime x86_64.compiled)
            if (x86_64.available()) blk: {
                var c: x86_64.CachedKey = undefined;
                x86_64.CachedKey.initInto(&c, &key);
                break :blk c;
            } else null
        else {};

    for (lengths) |len| {
        // Keep the short-AAD rotation and exercise full multi-block AAD plus
        // a partial tail at the largest message size.
        const ad = aad[0..if (len == max_message) aad.len else len % 37];
        var expected_ciphertext: [max_message]u8 = undefined;
        var expected_tag: [16]u8 = undefined;
        Reference.encrypt(
            expected_ciphertext[0..len],
            &expected_tag,
            plaintext[0..len],
            ad,
            nonce,
            key,
        );

        var ciphertext: [max_message]u8 = undefined;
        var tag: [16]u8 = undefined;
        stitchedEncrypt(Gcm, &cached, ciphertext[0..len], &tag, plaintext[0..len], ad, nonce, &key);
        try testing.expectEqualSlices(u8, expected_ciphertext[0..len], ciphertext[0..len]);
        try testing.expectEqualSlices(u8, &expected_tag, &tag);

        var expected_open: [max_message]u8 = undefined;
        try Reference.decrypt(
            expected_open[0..len],
            ciphertext[0..len],
            tag,
            ad,
            nonce,
            key,
        );
        var opened: [max_message]u8 = undefined;
        try stitchedDecrypt(Gcm, &cached, opened[0..len], ciphertext[0..len], tag, ad, nonce, &key);
        try testing.expectEqualSlices(u8, expected_open[0..len], opened[0..len]);
        try testing.expectEqualSlices(u8, plaintext[0..len], opened[0..len]);

        var in_place = plaintext;
        var in_place_tag: [16]u8 = undefined;
        stitchedEncrypt(
            Gcm,
            &cached,
            in_place[0..len],
            &in_place_tag,
            in_place[0..len],
            ad,
            nonce,
            &key,
        );
        try testing.expectEqualSlices(u8, ciphertext[0..len], in_place[0..len]);
        try testing.expectEqualSlices(u8, &tag, &in_place_tag);
        try stitchedDecrypt(
            Gcm,
            &cached,
            in_place[0..len],
            in_place[0..len],
            in_place_tag,
            ad,
            nonce,
            &key,
        );
        try testing.expectEqualSlices(u8, plaintext[0..len], in_place[0..len]);

        var bad_tag = tag;
        bad_tag[len % 16] ^= 0x80;
        @memset(opened[0..len], 0xaa);
        try testing.expectError(
            error.AuthenticationFailed,
            stitchedDecrypt(
                Gcm,
                &cached,
                opened[0..len],
                ciphertext[0..len],
                bad_tag,
                ad,
                nonce,
                &key,
            ),
        );
        for (opened[0..len]) |byte| try testing.expectEqual(@as(u8, 0), byte);
    }
}

test "AES-128-GCM stitched kernel differential and in-place contract" {
    if (comptime !armv8.compiled and !x86_64.compiled) return error.SkipZigTest;
    if (!armv8.available() and !x86_64.available()) return error.SkipZigTest;
    const key = [16]u8{
        0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07,
        0x08, 0x09, 0x0a, 0x0b, 0x0c, 0x0d, 0x0e, 0x0f,
    };
    try expectStitchedDifferential(Aes128Gcm, Aes128GcmReference, key);
}

test "AES-256-GCM stitched kernel differential and in-place contract" {
    if (comptime !armv8.compiled and !x86_64.compiled) return error.SkipZigTest;
    if (!armv8.available() and !x86_64.available()) return error.SkipZigTest;
    const key = [32]u8{
        0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07,
        0x08, 0x09, 0x0a, 0x0b, 0x0c, 0x0d, 0x0e, 0x0f,
        0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17,
        0x18, 0x19, 0x1a, 0x1b, 0x1c, 0x1d, 0x1e, 0x1f,
    };
    try expectStitchedDifferential(Aes256Gcm, Aes256GcmReference, key);
}

test "AES-GCM: report the selected x86_64 kernel" {
    if (comptime !x86_64.compiled) return error.SkipZigTest;
    if (!x86_64.available()) return error.SkipZigTest;
    print("AES-GCM x86_64 kernel: {s}\n", .{x86_64.kernelName()});
}

fn expectFips197KeySchedule(
    comptime Impl: type,
    expected_128_rounds: u32,
    expected_256_rounds: u32,
) !void {
    const plaintext = [16]u8{
        0x00, 0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77,
        0x88, 0x99, 0xaa, 0xbb, 0xcc, 0xdd, 0xee, 0xff,
    };

    const secret128 = [16]u8{
        0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07,
        0x08, 0x09, 0x0a, 0x0b, 0x0c, 0x0d, 0x0e, 0x0f,
    };
    var key128: Impl.AesKey = undefined;
    Impl.expandKeyInto(&key128, &secret128);
    const expected_128_keys = [11][16]u8{
        .{
            0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07,
            0x08, 0x09, 0x0a, 0x0b, 0x0c, 0x0d, 0x0e, 0x0f,
        },
        .{
            0xd6, 0xaa, 0x74, 0xfd, 0xd2, 0xaf, 0x72, 0xfa,
            0xda, 0xa6, 0x78, 0xf1, 0xd6, 0xab, 0x76, 0xfe,
        },
        .{
            0xb6, 0x92, 0xcf, 0x0b, 0x64, 0x3d, 0xbd, 0xf1,
            0xbe, 0x9b, 0xc5, 0x00, 0x68, 0x30, 0xb3, 0xfe,
        },
        .{
            0xb6, 0xff, 0x74, 0x4e, 0xd2, 0xc2, 0xc9, 0xbf,
            0x6c, 0x59, 0x0c, 0xbf, 0x04, 0x69, 0xbf, 0x41,
        },
        .{
            0x47, 0xf7, 0xf7, 0xbc, 0x95, 0x35, 0x3e, 0x03,
            0xf9, 0x6c, 0x32, 0xbc, 0xfd, 0x05, 0x8d, 0xfd,
        },
        .{
            0x3c, 0xaa, 0xa3, 0xe8, 0xa9, 0x9f, 0x9d, 0xeb,
            0x50, 0xf3, 0xaf, 0x57, 0xad, 0xf6, 0x22, 0xaa,
        },
        .{
            0x5e, 0x39, 0x0f, 0x7d, 0xf7, 0xa6, 0x92, 0x96,
            0xa7, 0x55, 0x3d, 0xc1, 0x0a, 0xa3, 0x1f, 0x6b,
        },
        .{
            0x14, 0xf9, 0x70, 0x1a, 0xe3, 0x5f, 0xe2, 0x8c,
            0x44, 0x0a, 0xdf, 0x4d, 0x4e, 0xa9, 0xc0, 0x26,
        },
        .{
            0x47, 0x43, 0x87, 0x35, 0xa4, 0x1c, 0x65, 0xb9,
            0xe0, 0x16, 0xba, 0xf4, 0xae, 0xbf, 0x7a, 0xd2,
        },
        .{
            0x54, 0x99, 0x32, 0xd1, 0xf0, 0x85, 0x57, 0x68,
            0x10, 0x93, 0xed, 0x9c, 0xbe, 0x2c, 0x97, 0x4e,
        },
        .{
            0x13, 0x11, 0x1d, 0x7f, 0xe3, 0x94, 0x4a, 0x17,
            0xf3, 0x07, 0xa7, 0x8b, 0x4d, 0x2b, 0x30, 0xc5,
        },
    };
    for (expected_128_keys, key128.round_keys[0..11]) |expected_round, actual_round| {
        try testing.expectEqualSlices(u8, &expected_round, &actual_round);
    }
    try testing.expectEqual(expected_128_rounds, key128.rounds);
    const expected_128_ct = [16]u8{
        0x69, 0xc4, 0xe0, 0xd8, 0x6a, 0x7b, 0x04, 0x30,
        0xd8, 0xcd, 0xb7, 0x80, 0x70, 0xb4, 0xc5, 0x5a,
    };
    var actual_128_ct: [16]u8 = undefined;
    Impl.encryptBlock(&key128, &plaintext, &actual_128_ct);
    try testing.expectEqualSlices(u8, &expected_128_ct, &actual_128_ct);

    const secret256 = [32]u8{
        0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07,
        0x08, 0x09, 0x0a, 0x0b, 0x0c, 0x0d, 0x0e, 0x0f,
        0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17,
        0x18, 0x19, 0x1a, 0x1b, 0x1c, 0x1d, 0x1e, 0x1f,
    };
    var key256: Impl.AesKey = undefined;
    Impl.expandKeyInto(&key256, &secret256);
    const expected_256_keys = [15][16]u8{
        .{
            0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07,
            0x08, 0x09, 0x0a, 0x0b, 0x0c, 0x0d, 0x0e, 0x0f,
        },
        .{
            0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17,
            0x18, 0x19, 0x1a, 0x1b, 0x1c, 0x1d, 0x1e, 0x1f,
        },
        .{
            0xa5, 0x73, 0xc2, 0x9f, 0xa1, 0x76, 0xc4, 0x98,
            0xa9, 0x7f, 0xce, 0x93, 0xa5, 0x72, 0xc0, 0x9c,
        },
        .{
            0x16, 0x51, 0xa8, 0xcd, 0x02, 0x44, 0xbe, 0xda,
            0x1a, 0x5d, 0xa4, 0xc1, 0x06, 0x40, 0xba, 0xde,
        },
        .{
            0xae, 0x87, 0xdf, 0xf0, 0x0f, 0xf1, 0x1b, 0x68,
            0xa6, 0x8e, 0xd5, 0xfb, 0x03, 0xfc, 0x15, 0x67,
        },
        .{
            0x6d, 0xe1, 0xf1, 0x48, 0x6f, 0xa5, 0x4f, 0x92,
            0x75, 0xf8, 0xeb, 0x53, 0x73, 0xb8, 0x51, 0x8d,
        },
        .{
            0xc6, 0x56, 0x82, 0x7f, 0xc9, 0xa7, 0x99, 0x17,
            0x6f, 0x29, 0x4c, 0xec, 0x6c, 0xd5, 0x59, 0x8b,
        },
        .{
            0x3d, 0xe2, 0x3a, 0x75, 0x52, 0x47, 0x75, 0xe7,
            0x27, 0xbf, 0x9e, 0xb4, 0x54, 0x07, 0xcf, 0x39,
        },
        .{
            0x0b, 0xdc, 0x90, 0x5f, 0xc2, 0x7b, 0x09, 0x48,
            0xad, 0x52, 0x45, 0xa4, 0xc1, 0x87, 0x1c, 0x2f,
        },
        .{
            0x45, 0xf5, 0xa6, 0x60, 0x17, 0xb2, 0xd3, 0x87,
            0x30, 0x0d, 0x4d, 0x33, 0x64, 0x0a, 0x82, 0x0a,
        },
        .{
            0x7c, 0xcf, 0xf7, 0x1c, 0xbe, 0xb4, 0xfe, 0x54,
            0x13, 0xe6, 0xbb, 0xf0, 0xd2, 0x61, 0xa7, 0xdf,
        },
        .{
            0xf0, 0x1a, 0xfa, 0xfe, 0xe7, 0xa8, 0x29, 0x79,
            0xd7, 0xa5, 0x64, 0x4a, 0xb3, 0xaf, 0xe6, 0x40,
        },
        .{
            0x25, 0x41, 0xfe, 0x71, 0x9b, 0xf5, 0x00, 0x25,
            0x88, 0x13, 0xbb, 0xd5, 0x5a, 0x72, 0x1c, 0x0a,
        },
        .{
            0x4e, 0x5a, 0x66, 0x99, 0xa9, 0xf2, 0x4f, 0xe0,
            0x7e, 0x57, 0x2b, 0xaa, 0xcd, 0xf8, 0xcd, 0xea,
        },
        .{
            0x24, 0xfc, 0x79, 0xcc, 0xbf, 0x09, 0x79, 0xe9,
            0x37, 0x1a, 0xc2, 0x3c, 0x6d, 0x68, 0xde, 0x36,
        },
    };
    for (expected_256_keys, key256.round_keys) |expected_round, actual_round| {
        try testing.expectEqualSlices(u8, &expected_round, &actual_round);
    }
    try testing.expectEqual(expected_256_rounds, key256.rounds);
    const expected_256_ct = [16]u8{
        0x8e, 0xa2, 0xb7, 0xca, 0x51, 0x67, 0x45, 0xbf,
        0xea, 0xfc, 0x49, 0x90, 0x4b, 0x49, 0x60, 0x89,
    };
    var actual_256_ct: [16]u8 = undefined;
    Impl.encryptBlock(&key256, &plaintext, &actual_256_ct);
    try testing.expectEqualSlices(u8, &expected_256_ct, &actual_256_ct);
}

test "AES hardware key schedules match FIPS 197 Appendix A.1 and A.3" {
    if (comptime armv8.compiled) {
        if (!armv8.available()) return error.SkipZigTest;
        return expectFips197KeySchedule(armv8, 10, 14);
    }
    if (comptime x86_64.compiled) {
        if (!x86_64.available()) return error.SkipZigTest;
        return expectFips197KeySchedule(x86_64, 9, 13);
    }
    return error.SkipZigTest;
}
