// Copyright (c) 2014, Google Inc.
// SPDX-License-Identifier: ISC
//
// Changed for Zig from AWS-LC v5.14.0 (7821a7544c6dce1bb5fc927aa273d4ee7a536988).

//! ChaCha20-Poly1305 composition for the x86_64 hardware kernels.
//!
//! The SSE and AVX2 assembly authenticates while running ChaCha20. AVX-512
//! uses OpenSSL's separate ChaCha20 and Poly1305 entry points, composed here
//! with RFC 8439 padding. The AEAD API and authentication check stay in Zig.

const std = @import("std");
const crypto = std.crypto;
const assert = std.debug.assert;
const print = std.debug.print;
const mem = std.mem;
const testing = std.testing;

const stdx = @import("stdx");
const ct = stdx.ct;

const common = @import("chacha20_poly1305_native.zig");
const OpenData = common.OpenData;
const SealData = common.SealData;
const cpu = @import("cpu.zig");

pub const key_length = common.key_length;
pub const nonce_length = common.nonce_length;
pub const tag_length = common.tag_length;
pub const compiled = cpu.x86_64_linux;

extern fn baskingspot_chacha20_poly1305_open_sse(
    out_plaintext: [*]u8,
    ciphertext: [*]const u8,
    plaintext_len: usize,
    ad: [*]const u8,
    ad_len: usize,
    data: *OpenData,
) callconv(.c) void;

extern fn baskingspot_chacha20_poly1305_open_avx2(
    out_plaintext: [*]u8,
    ciphertext: [*]const u8,
    plaintext_len: usize,
    ad: [*]const u8,
    ad_len: usize,
    data: *OpenData,
) callconv(.c) void;

extern fn baskingspot_chacha20_poly1305_seal_sse(
    out_ciphertext: [*]u8,
    plaintext: [*]const u8,
    plaintext_len: usize,
    ad: [*]const u8,
    ad_len: usize,
    data: *SealData,
) callconv(.c) void;

extern fn baskingspot_chacha20_poly1305_seal_avx2(
    out_ciphertext: [*]u8,
    plaintext: [*]const u8,
    plaintext_len: usize,
    ad: [*]const u8,
    ad_len: usize,
    data: *SealData,
) callconv(.c) void;

extern fn baskingspot_chacha20_avx512(
    out: [*]u8,
    in: [*]const u8,
    len: usize,
    key: [*]const u8,
    counter: *const [4]u32,
) callconv(.c) void;

extern fn baskingspot_poly1305_init_avx512(
    state: *[192]u8,
    key: [*]const u8,
) callconv(.c) void;

extern fn baskingspot_poly1305_blocks_avx512(
    state: *[192]u8,
    in: [*]const u8,
    len: usize,
    padbit: u32,
) callconv(.c) void;

extern fn baskingspot_poly1305_emit_avx512(
    state: *[192]u8,
    tag: *[tag_length]u8,
    nonce: [*]const u8,
) callconv(.c) void;

extern fn baskingspot_poly1305_init_ifma(
    state: *[192]u8,
    key: [*]const u8,
) callconv(.c) void;

extern fn baskingspot_poly1305_blocks_ifma(
    state: *[192]u8,
    in: [*]const u8,
    len: usize,
    padbit: u32,
) callconv(.c) void;

extern fn baskingspot_poly1305_emit_ifma(
    state: *[192]u8,
    tag: *[tag_length]u8,
    nonce: [*]const u8,
) callconv(.c) void;

// Test-only shims: switch to a private stack, paint it, call the stitched
// kernel, and report whether the 320-byte frame came back zero (#56). See
// `src/asm/chacha20_poly1305_scrub_probe_x86_64.S`.
extern fn baskingspot_chacha20_poly1305_scrub_probe_seal_sse(
    out_ciphertext: [*]u8,
    plaintext: [*]const u8,
    plaintext_len: usize,
    ad: [*]const u8,
    ad_len: usize,
    data: *SealData,
) callconv(.c) i64;
extern fn baskingspot_chacha20_poly1305_scrub_probe_open_sse(
    out_plaintext: [*]u8,
    ciphertext: [*]const u8,
    plaintext_len: usize,
    ad: [*]const u8,
    ad_len: usize,
    data: *OpenData,
) callconv(.c) i64;
extern fn baskingspot_chacha20_poly1305_scrub_probe_seal_avx2(
    out_ciphertext: [*]u8,
    plaintext: [*]const u8,
    plaintext_len: usize,
    ad: [*]const u8,
    ad_len: usize,
    data: *SealData,
) callconv(.c) i64;
extern fn baskingspot_chacha20_poly1305_scrub_probe_open_avx2(
    out_plaintext: [*]u8,
    ciphertext: [*]const u8,
    plaintext_len: usize,
    ad: [*]const u8,
    ad_len: usize,
    data: *OpenData,
) callconv(.c) i64;

fn nonceCounter(npub: [nonce_length]u8, initial: u32) [4]u32 {
    return .{
        initial,
        mem.readInt(u32, npub[0..4], .little),
        mem.readInt(u32, npub[4..8], .little),
        mem.readInt(u32, npub[8..12], .little),
    };
}

fn chacha20Avx512(
    out: []u8,
    in: []const u8,
    npub: [nonce_length]u8,
    key: *const [key_length]u8,
    initial_counter: u32,
) void {
    assert(out.len == in.len);
    // OpenSSL's direct AVX-512 entry point expects a non-empty input. Its
    // generic entry point handles the empty case before dispatching here.
    if (in.len == 0) return;
    var counter = nonceCounter(npub, initial_counter);
    defer crypto.secureZero(u8, mem.asBytes(&counter));
    baskingspot_chacha20_avx512(out.ptr, in.ptr, in.len, key, &counter);
}

fn Poly1305Avx512(comptime ifma: bool) type {
    return struct {
        // OpenSSL's opaque poly1305_context storage is 24 eight-byte words.
        state: [192]u8 align(64) = undefined,
        key: [key_length]u8,

        const Self = @This();

        fn init(npub: [nonce_length]u8, key: *const [key_length]u8) Self {
            const zero_block: [64]u8 = @splat(0);
            var first_block: [64]u8 = undefined;
            defer crypto.secureZero(u8, &first_block);
            chacha20Avx512(&first_block, &zero_block, npub, key, 0);

            var self: Self = .{ .key = first_block[0..key_length].* };
            if (comptime ifma) {
                baskingspot_poly1305_init_ifma(&self.state, &self.key);
            } else {
                baskingspot_poly1305_init_avx512(&self.state, &self.key);
            }
            return self;
        }

        fn update(self: *Self, data: []const u8) void {
            const full_len = data.len & ~@as(usize, 15);
            if (full_len != 0) {
                if (comptime ifma) {
                    baskingspot_poly1305_blocks_ifma(&self.state, data.ptr, full_len, 1);
                } else {
                    baskingspot_poly1305_blocks_avx512(&self.state, data.ptr, full_len, 1);
                }
            }
            if (full_len != data.len) {
                // RFC 8439 pad16 bytes are explicit Poly1305 input, not a final
                // standalone partial block. The zero-filled block therefore keeps
                // the usual implicit 2^128 bit before the following input.
                var tail: [tag_length]u8 = @splat(0);
                defer crypto.secureZero(u8, &tail);
                @memcpy(tail[0 .. data.len - full_len], data[full_len..]);
                if (comptime ifma) {
                    baskingspot_poly1305_blocks_ifma(&self.state, &tail, tail.len, 1);
                } else {
                    baskingspot_poly1305_blocks_avx512(&self.state, &tail, tail.len, 1);
                }
            }
        }

        fn final(self: *Self, ad_len: usize, text_len: usize) [tag_length]u8 {
            var lengths: [tag_length]u8 = undefined;
            defer crypto.secureZero(u8, &lengths);
            mem.writeInt(u64, lengths[0..8], ad_len, .little);
            mem.writeInt(u64, lengths[8..16], text_len, .little);
            if (comptime ifma) {
                baskingspot_poly1305_blocks_ifma(&self.state, &lengths, lengths.len, 1);
            } else {
                baskingspot_poly1305_blocks_avx512(&self.state, &lengths, lengths.len, 1);
            }
            var tag: [tag_length]u8 = undefined;
            if (comptime ifma) {
                baskingspot_poly1305_emit_ifma(&self.state, &tag, self.key[tag_length..].ptr);
            } else {
                baskingspot_poly1305_emit_avx512(&self.state, &tag, self.key[tag_length..].ptr);
            }
            return tag;
        }
    };
}

pub const Kernel = enum(u8) {
    unavailable = 1,
    sse = 2,
    avx2 = 3,
    avx512 = 4,
    avx512_ifma = 5,
};

// CPUID and XGETBV run once; every later call reads an atomic. AVX2 is used
// only when the OS saves YMM state and BMI2 is present, as required by the
// stitched kernel. OpenSSL's full-width AVX-512 paths require AVX512F and
// XCR0 XMM+YMM+ZMM state (0xe6); Poly1305's setup also uses AVX2. The IFMA
// path additionally requires AVX512IFMA and the common AVX512VL/BW/DQ set.
// Other x86_64 targets retain the std implementation.
var kernel_state: std.atomic.Value(u8) = .init(0);

fn detectKernel() Kernel {
    if (comptime !compiled) return .unavailable;
    switch (kernel_state.load(.acquire)) {
        1 => return .unavailable,
        2 => return .sse,
        3 => return .avx2,
        4 => return .avx512,
        5 => return .avx512_ifma,
        else => {},
    }
    const max_leaf = cpu.cpuid(0, 0).eax;
    const basic = if (max_leaf >= 1) cpu.cpuid(1, 0) else mem.zeroes(cpu.CpuidLeaf);
    const sse4_1 = basic.ecx & (1 << 19) != 0;
    const osxsave = basic.ecx & (1 << 27) != 0;
    const avx = basic.ecx & (1 << 28) != 0;
    const xcr0 = if (osxsave and avx) cpu.xgetbv0() else 0;
    const ymm_saved = xcr0 & cpu.xcr0_ymm == cpu.xcr0_ymm;
    const zmm_saved = xcr0 & cpu.xcr0_zmm == cpu.xcr0_zmm;
    const extended = if (max_leaf >= 7) cpu.cpuid(7, 0) else mem.zeroes(cpu.CpuidLeaf);
    const avx2 = extended.ebx & (1 << 5) != 0;
    const bmi2 = extended.ebx & (1 << 8) != 0;
    const avx512f = @as(u32, 1) << 16;
    const avx512dq = @as(u32, 1) << 17;
    const avx512ifma = @as(u32, 1) << 21;
    const avx512bw = @as(u32, 1) << 30;
    const avx512vl = @as(u32, 1) << 31;
    const avx512_required = avx512f | avx512dq | avx512bw | avx512vl;
    const ifma_required = avx512_required | avx512ifma;
    const kernel: Kernel = if (zmm_saved and avx2 and extended.ebx & ifma_required == ifma_required)
        .avx512_ifma
    else if (zmm_saved and avx2 and extended.ebx & avx512f != 0)
        .avx512
    else if (sse4_1 and ymm_saved and avx2 and bmi2)
        .avx2
    else if (sse4_1)
        .sse
    else
        .unavailable;
    kernel_state.store(@backingInt(kernel), .release);
    return kernel;
}

pub fn kernelAvailable(kernel: Kernel) bool {
    return switch (detectKernel()) {
        .unavailable => false,
        .sse => kernel == .sse,
        .avx2 => kernel == .sse or kernel == .avx2,
        .avx512 => kernel == .sse or kernel == .avx2 or kernel == .avx512,
        .avx512_ifma => true,
    };
}

pub fn kernelName() []const u8 {
    return switch (detectKernel()) {
        .sse => "sse",
        .avx2 => "avx2",
        .avx512 => "avx512",
        .avx512_ifma => "avx512-ifma",
        .unavailable => "std",
    };
}

pub fn available() bool {
    return detectKernel() != .unavailable;
}

pub fn encryptKernel(
    comptime kernel: Kernel,
    ciphertext: []u8,
    tag: *[tag_length]u8,
    plaintext: []const u8,
    ad: []const u8,
    npub: [nonce_length]u8,
    key: [key_length]u8,
) void {
    assert(ciphertext.len == plaintext.len);
    common.assertLength(plaintext.len);
    if (comptime kernel == .avx512 or kernel == .avx512_ifma) {
        var poly = Poly1305Avx512(kernel == .avx512_ifma).init(npub, &key);
        defer crypto.secureZero(u8, mem.asBytes(&poly));
        poly.update(ad);
        chacha20Avx512(ciphertext, plaintext, npub, &key, 1);
        poly.update(ciphertext);
        tag.* = poly.final(ad.len, ciphertext.len);
        return;
    }
    var data: SealData = .{ .in = .{
        .key = key,
        .counter = 0,
        .nonce = npub,
        .extra_ciphertext = tag,
        .extra_ciphertext_len = 0,
    } };
    defer crypto.secureZero(u8, mem.asBytes(&data));
    if (comptime kernel == .avx2) {
        baskingspot_chacha20_poly1305_seal_avx2(
            ciphertext.ptr,
            plaintext.ptr,
            plaintext.len,
            ad.ptr,
            ad.len,
            &data,
        );
    } else {
        comptime assert(kernel == .sse);
        baskingspot_chacha20_poly1305_seal_sse(
            ciphertext.ptr,
            plaintext.ptr,
            plaintext.len,
            ad.ptr,
            ad.len,
            &data,
        );
    }
    tag.* = data.out.tag;
}

pub fn encrypt(
    ciphertext: []u8,
    tag: *[tag_length]u8,
    plaintext: []const u8,
    ad: []const u8,
    npub: [nonce_length]u8,
    key: [key_length]u8,
) void {
    const kernel = detectKernel();
    assert(kernel != .unavailable);
    switch (kernel) {
        .sse => encryptKernel(.sse, ciphertext, tag, plaintext, ad, npub, key),
        .avx2 => encryptKernel(.avx2, ciphertext, tag, plaintext, ad, npub, key),
        .avx512 => encryptKernel(.avx512, ciphertext, tag, plaintext, ad, npub, key),
        .avx512_ifma => encryptKernel(.avx512_ifma, ciphertext, tag, plaintext, ad, npub, key),
        .unavailable => unreachable,
    }
}

pub fn decryptKernel(
    comptime kernel: Kernel,
    plaintext: []u8,
    ciphertext: []const u8,
    tag: [tag_length]u8,
    ad: []const u8,
    npub: [nonce_length]u8,
    key: [key_length]u8,
) crypto.errors.AuthenticationError!void {
    assert(plaintext.len == ciphertext.len);
    common.assertLength(ciphertext.len);
    if (comptime kernel == .avx512 or kernel == .avx512_ifma) {
        var poly = Poly1305Avx512(kernel == .avx512_ifma).init(npub, &key);
        defer crypto.secureZero(u8, mem.asBytes(&poly));
        poly.update(ad);
        // Authenticate before decrypting so exact in-place operation cannot
        // destroy the ciphertext and failed opens never expose plaintext.
        poly.update(ciphertext);
        const expected_tag = poly.final(ad.len, ciphertext.len);
        var valid = ct.eq(&expected_tag, &tag);
        ct.declassify(&valid);
        if (valid == 0) {
            crypto.secureZero(u8, plaintext);
            return error.AuthenticationFailed;
        }
        chacha20Avx512(plaintext, ciphertext, npub, &key, 1);
        return;
    }
    var data: OpenData = .{ .in = .{
        .key = key,
        .counter = 0,
        .nonce = npub,
    } };
    defer crypto.secureZero(u8, mem.asBytes(&data));
    if (comptime kernel == .avx2) {
        baskingspot_chacha20_poly1305_open_avx2(
            plaintext.ptr,
            ciphertext.ptr,
            ciphertext.len,
            ad.ptr,
            ad.len,
            &data,
        );
    } else {
        comptime assert(kernel == .sse);
        baskingspot_chacha20_poly1305_open_sse(
            plaintext.ptr,
            ciphertext.ptr,
            ciphertext.len,
            ad.ptr,
            ad.len,
            &data,
        );
    }
    var valid = ct.eq(&data.out.tag, &tag);
    ct.declassify(&valid);
    if (valid == 0) {
        crypto.secureZero(u8, plaintext);
        return error.AuthenticationFailed;
    }
}

pub fn decrypt(
    plaintext: []u8,
    ciphertext: []const u8,
    tag: [tag_length]u8,
    ad: []const u8,
    npub: [nonce_length]u8,
    key: [key_length]u8,
) crypto.errors.AuthenticationError!void {
    const kernel = detectKernel();
    assert(kernel != .unavailable);
    return switch (kernel) {
        .sse => decryptKernel(.sse, plaintext, ciphertext, tag, ad, npub, key),
        .avx2 => decryptKernel(.avx2, plaintext, ciphertext, tag, ad, npub, key),
        .avx512 => decryptKernel(.avx512, plaintext, ciphertext, tag, ad, npub, key),
        .avx512_ifma => decryptKernel(.avx512_ifma, plaintext, ciphertext, tag, ad, npub, key),
        .unavailable => unreachable,
    };
}

const Reference = crypto.aead.chacha_poly.ChaCha20Poly1305;

fn expectFailedOpenZero(
    comptime kernel: Kernel,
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
        decryptKernel(kernel, plaintext, ciphertext, tag, ad, nonce, key),
    );
    for (plaintext) |byte| try testing.expectEqual(@as(u8, 0), byte);
}

test "ChaCha20-Poly1305 x86_64 kernels differential and failure contract" {
    if (comptime !compiled) return error.SkipZigTest;
    if (!available()) return error.SkipZigTest;
    const max_message = 16 * 1024;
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
    var source: [max_message]u8 = undefined;
    var aad_bytes: [17]u8 = undefined;
    var expected_ciphertext: [max_message]u8 = undefined;
    var ciphertext: [max_message]u8 = undefined;
    var opened: [max_message]u8 = undefined;
    for (&source, 0..) |*byte, i| byte.* = @truncate(i *% 37 +% 11);
    for (&aad_bytes, 0..) |*byte, i| byte.* = @truncate(i *% 19 +% 7);

    inline for (.{ Kernel.sse, Kernel.avx2, Kernel.avx512, Kernel.avx512_ifma }) |kernel| {
        if (kernelAvailable(kernel)) {
            // Every length crosses the scalar, AVX2, and AVX-512 tail boundaries;
            // 4096 is included and the second pass exercises the 16 KiB main loop.
            for (0..4098) |len| {
                const aad_len = len % (aad_bytes.len + 1);
                const ad = aad_bytes[0..aad_len];
                var expected_tag: [tag_length]u8 = undefined;
                Reference.encrypt(
                    expected_ciphertext[0..len],
                    &expected_tag,
                    source[0..len],
                    ad,
                    nonce,
                    key,
                );

                var tag: [tag_length]u8 = undefined;
                encryptKernel(kernel, ciphertext[0..len], &tag, source[0..len], ad, nonce, key);
                try testing.expectEqualSlices(u8, expected_ciphertext[0..len], ciphertext[0..len]);
                try testing.expectEqualSlices(u8, &expected_tag, &tag);

                try decryptKernel(kernel, opened[0..len], ciphertext[0..len], tag, ad, nonce, key);
                try testing.expectEqualSlices(u8, source[0..len], opened[0..len]);

                var bad_tag = tag;
                bad_tag[len % tag_length] ^= 0x80;
                try expectFailedOpenZero(
                    kernel,
                    opened[0..len],
                    ciphertext[0..len],
                    bad_tag,
                    ad,
                    nonce,
                    key,
                );
            }

            const ad = &aad_bytes;
            var expected_tag: [tag_length]u8 = undefined;
            Reference.encrypt(&expected_ciphertext, &expected_tag, &source, ad, nonce, key);
            var tag: [tag_length]u8 = undefined;
            encryptKernel(kernel, &ciphertext, &tag, &source, ad, nonce, key);
            try testing.expectEqualSlices(u8, &expected_ciphertext, &ciphertext);
            try testing.expectEqualSlices(u8, &expected_tag, &tag);
            try decryptKernel(kernel, &opened, &ciphertext, tag, ad, nonce, key);
            try testing.expectEqualSlices(u8, &source, &opened);
            tag[0] ^= 1;
            try expectFailedOpenZero(kernel, &opened, &ciphertext, tag, ad, nonce, key);

            // The IFMA 4x path computes the r powers on the first call and
            // reloads them on a later call; that only happens with AAD of at
            // least four blocks followed by a multi-block ciphertext.
            var large_aad: [1000]u8 = undefined;
            for (&large_aad, 0..) |*byte, i| byte.* = @truncate(i *% 23 +% 5);
            for ([_]usize{ 64, 65, 127, 1000 }) |large_ad_len| {
                const large_ad = large_aad[0..large_ad_len];
                for ([_]usize{ 32, 33, 4096 }) |len| {
                    Reference.encrypt(
                        expected_ciphertext[0..len],
                        &expected_tag,
                        source[0..len],
                        large_ad,
                        nonce,
                        key,
                    );
                    encryptKernel(
                        kernel,
                        ciphertext[0..len],
                        &tag,
                        source[0..len],
                        large_ad,
                        nonce,
                        key,
                    );
                    try testing.expectEqualSlices(
                        u8,
                        expected_ciphertext[0..len],
                        ciphertext[0..len],
                    );
                    try testing.expectEqualSlices(u8, &expected_tag, &tag);
                    try decryptKernel(
                        kernel,
                        opened[0..len],
                        ciphertext[0..len],
                        tag,
                        large_ad,
                        nonce,
                        key,
                    );
                    try testing.expectEqualSlices(u8, source[0..len], opened[0..len]);
                }
            }
        }
    }
}

test "ChaCha20-Poly1305 x86_64 kernels support in-place operation" {
    if (comptime !compiled) return error.SkipZigTest;
    if (!available()) return error.SkipZigTest;
    const lengths = [_]usize{ 0, 1, 63, 64, 65, 295, 511, 512, 513, 576, 4096, 16 * 1024 };
    const key: [key_length]u8 = @splat(0x42);
    const nonce: [nonce_length]u8 = @splat(0x24);
    const ad = "in-place associated data";
    var original: [16 * 1024]u8 = undefined;
    var message: [16 * 1024]u8 = undefined;
    var expected: [16 * 1024]u8 = undefined;
    for (&original, 0..) |*byte, i| byte.* = @truncate(i *% 29 +% 3);

    inline for (.{ Kernel.sse, Kernel.avx2, Kernel.avx512, Kernel.avx512_ifma }) |kernel| {
        if (kernelAvailable(kernel)) {
            for (lengths) |len| {
                @memcpy(message[0..len], original[0..len]);
                var tag: [tag_length]u8 = undefined;
                encryptKernel(kernel, message[0..len], &tag, message[0..len], ad, nonce, key);
                var expected_tag: [tag_length]u8 = undefined;
                Reference.encrypt(
                    expected[0..len],
                    &expected_tag,
                    original[0..len],
                    ad,
                    nonce,
                    key,
                );
                try testing.expectEqualSlices(u8, expected[0..len], message[0..len]);
                try testing.expectEqualSlices(u8, &expected_tag, &tag);

                try decryptKernel(kernel, message[0..len], message[0..len], tag, ad, nonce, key);
                try testing.expectEqualSlices(u8, original[0..len], message[0..len]);

                // Failed in-place opens must zero the entire output, including
                // paths that authenticate before writing any plaintext.
                @memcpy(message[0..len], original[0..len]);
                encryptKernel(kernel, message[0..len], &tag, message[0..len], ad, nonce, key);
                tag[0] ^= 1;
                try testing.expectError(
                    error.AuthenticationFailed,
                    decryptKernel(kernel, message[0..len], message[0..len], tag, ad, nonce, key),
                );
                for (message[0..len]) |byte| try testing.expectEqual(@as(u8, 0), byte);
            }
        }
    }
}

test "x86_64 ChaCha20-Poly1305 kernel is available on a capable host" {
    if (comptime !compiled) return error.SkipZigTest;
    try testing.expect(available());
    print("ChaCha20-Poly1305 x86_64 kernel: {s}\n", .{kernelName()});
}

test "stitched epilogues zero the kernel frame on every exit" {
    if (comptime !compiled) return error.SkipZigTest;
    if (!kernelAvailable(.sse)) return error.SkipZigTest;

    const key: [key_length]u8 = @splat(0x5c);
    const nonce: [nonce_length]u8 = @splat(0x24);
    const ad = "stitched scrub probe associated data";
    var source: [1024]u8 = undefined;
    for (&source, 0..) |*byte, i| byte.* = @truncate(i *% 7 +% 3);

    inline for (.{ Kernel.sse, Kernel.avx2 }) |kernel| {
        if (kernelAvailable(kernel)) {
            // The lengths straddle the <=128 early entries, the SSE 256-byte
            // main loop, and the AVX2 192/320/384/512 tail selectors.
            const lengths = [_]usize{ 0, 1, 127, 128, 129, 193, 256, 320, 321, 512, 513, 1024 };
            for (lengths) |len| {
                var expected: [1024]u8 = undefined;
                var expected_tag: [tag_length]u8 = undefined;
                Reference.encrypt(
                    expected[0..len],
                    &expected_tag,
                    source[0..len],
                    ad,
                    nonce,
                    key,
                );

                var ciphertext: [1024]u8 = undefined;
                var seal_data: SealData = .{ .in = .{
                    .key = key,
                    .counter = 0,
                    .nonce = nonce,
                    .extra_ciphertext = &expected_tag,
                    .extra_ciphertext_len = 0,
                } };
                defer crypto.secureZero(u8, mem.asBytes(&seal_data));
                const seal_result = if (comptime kernel == .avx2)
                    baskingspot_chacha20_poly1305_scrub_probe_seal_avx2(
                        &ciphertext,
                        &source,
                        len,
                        ad.ptr,
                        ad.len,
                        &seal_data,
                    )
                else
                    baskingspot_chacha20_poly1305_scrub_probe_seal_sse(
                        &ciphertext,
                        &source,
                        len,
                        ad.ptr,
                        ad.len,
                        &seal_data,
                    );
                try testing.expectEqual(@as(i64, -1), seal_result);
                // The probe stacks must not change the AEAD output.
                try testing.expectEqualSlices(u8, expected[0..len], ciphertext[0..len]);
                try testing.expectEqualSlices(u8, &expected_tag, &seal_data.out.tag);

                var opened: [1024]u8 = undefined;
                var open_data: OpenData = .{ .in = .{
                    .key = key,
                    .counter = 0,
                    .nonce = nonce,
                } };
                defer crypto.secureZero(u8, mem.asBytes(&open_data));
                const open_result = if (comptime kernel == .avx2)
                    baskingspot_chacha20_poly1305_scrub_probe_open_avx2(
                        &opened,
                        &ciphertext,
                        len,
                        ad.ptr,
                        ad.len,
                        &open_data,
                    )
                else
                    baskingspot_chacha20_poly1305_scrub_probe_open_sse(
                        &opened,
                        &ciphertext,
                        len,
                        ad.ptr,
                        ad.len,
                        &open_data,
                    );
                try testing.expectEqual(@as(i64, -1), open_result);
                try testing.expectEqualSlices(u8, source[0..len], opened[0..len]);
                try testing.expectEqualSlices(u8, &expected_tag, &open_data.out.tag);
            }
        }
    }
}
