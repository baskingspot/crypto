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
const builtin = @import("builtin");
const crypto = std.crypto;
const assert = std.debug.assert;

pub const compiled = builtin.cpu.arch == .x86_64 and builtin.os.tag == .linux;

pub const tag_length = 16;
pub const nonce_length = 12;
pub const key_length = 32;

const OpenInput = extern struct {
    key: [key_length]u8 align(16),
    counter: u32,
    nonce: [nonce_length]u8,
};
const OpenOutput = extern struct { tag: [tag_length]u8 };
const OpenData = extern union { in: OpenInput, out: OpenOutput };

const SealInput = extern struct {
    key: [key_length]u8 align(16),
    counter: u32,
    nonce: [nonce_length]u8,
    extra_ciphertext: [*]const u8,
    extra_ciphertext_len: usize,
};
const SealOutput = extern struct { tag: [tag_length]u8 };
const SealData = extern union { in: SealInput, out: SealOutput };

comptime {
    assert(@sizeOf(OpenInput) == 48);
    assert(@sizeOf(OpenData) == 48);
    assert(@alignOf(OpenData) == 16);
    assert(@offsetOf(OpenInput, "key") == 0);
    assert(@offsetOf(OpenInput, "counter") == 32);
    assert(@offsetOf(OpenInput, "nonce") == 36);
    assert(@offsetOf(OpenOutput, "tag") == 0);
    assert(@sizeOf(SealInput) == 64);
    assert(@sizeOf(SealData) == 64);
    assert(@alignOf(SealData) == 16);
    assert(@offsetOf(SealInput, "key") == 0);
    assert(@offsetOf(SealInput, "counter") == 32);
    assert(@offsetOf(SealInput, "nonce") == 36);
    assert(@offsetOf(SealInput, "extra_ciphertext") == 48);
    assert(@offsetOf(SealInput, "extra_ciphertext_len") == 56);
    assert(@offsetOf(SealOutput, "tag") == 0);
}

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

fn nonceCounter(npub: [nonce_length]u8, initial: u32) [4]u32 {
    return .{
        initial,
        std.mem.readInt(u32, npub[0..4], .little),
        std.mem.readInt(u32, npub[4..8], .little),
        std.mem.readInt(u32, npub[8..12], .little),
    };
}

fn chacha20Avx512(
    out: []u8,
    in: []const u8,
    npub: [nonce_length]u8,
    key: [key_length]u8,
    initial_counter: u32,
) void {
    assert(out.len == in.len);
    // OpenSSL's direct AVX-512 entry point expects a non-empty input. Its
    // generic entry point handles the empty case before dispatching here.
    if (in.len == 0) return;
    var counter = nonceCounter(npub, initial_counter);
    defer crypto.secureZero(u8, std.mem.asBytes(&counter));
    baskingspot_chacha20_avx512(out.ptr, in.ptr, in.len, &key, &counter);
}

const Poly1305Avx512 = struct {
    // OpenSSL's opaque poly1305_context storage is 24 eight-byte words.
    state: [192]u8 align(64) = undefined,
    key: [key_length]u8,

    fn init(npub: [nonce_length]u8, key: [key_length]u8) Poly1305Avx512 {
        const zero_block: [64]u8 = @splat(0);
        var first_block: [64]u8 = undefined;
        defer crypto.secureZero(u8, &first_block);
        chacha20Avx512(&first_block, &zero_block, npub, key, 0);

        var self: Poly1305Avx512 = .{ .key = first_block[0..key_length].* };
        baskingspot_poly1305_init_avx512(&self.state, &self.key);
        return self;
    }

    fn update(self: *Poly1305Avx512, data: []const u8) void {
        const full_len = data.len & ~@as(usize, 15);
        if (full_len != 0) {
            baskingspot_poly1305_blocks_avx512(&self.state, data.ptr, full_len, 1);
        }
        if (full_len != data.len) {
            // RFC 8439 pad16 bytes are explicit Poly1305 input, not a final
            // standalone partial block. The zero-filled block therefore keeps
            // the usual implicit 2^128 bit before the following input.
            var tail: [tag_length]u8 = @splat(0);
            defer crypto.secureZero(u8, &tail);
            @memcpy(tail[0 .. data.len - full_len], data[full_len..]);
            baskingspot_poly1305_blocks_avx512(&self.state, &tail, tail.len, 1);
        }
    }

    fn final(self: *Poly1305Avx512, ad_len: usize, text_len: usize) [tag_length]u8 {
        var lengths: [tag_length]u8 = undefined;
        defer crypto.secureZero(u8, &lengths);
        std.mem.writeInt(u64, lengths[0..8], ad_len, .little);
        std.mem.writeInt(u64, lengths[8..16], text_len, .little);
        baskingspot_poly1305_blocks_avx512(&self.state, &lengths, lengths.len, 1);
        var tag: [tag_length]u8 = undefined;
        baskingspot_poly1305_emit_avx512(&self.state, &tag, self.key[tag_length..].ptr);
        return tag;
    }
};

const Kernel = enum(u8) {
    unavailable = 1,
    sse = 2,
    avx2 = 3,
    avx512 = 4,
};

const CpuidLeaf = struct {
    eax: u32,
    ebx: u32,
    ecx: u32,
    edx: u32,
};

fn cpuid(leaf: u32, subleaf: u32) CpuidLeaf {
    var eax: u32 = undefined;
    var ebx: u32 = undefined;
    var ecx: u32 = undefined;
    var edx: u32 = undefined;
    asm volatile ("cpuid"
        : [_] "={eax}" (eax),
          [_] "={ebx}" (ebx),
          [_] "={ecx}" (ecx),
          [_] "={edx}" (edx),
        : [_] "{eax}" (leaf),
          [_] "{ecx}" (subleaf),
    );
    return .{ .eax = eax, .ebx = ebx, .ecx = ecx, .edx = edx };
}

fn xgetbv0() u32 {
    return asm volatile (
        \\xor %%ecx, %%ecx
        \\xgetbv
        : [_] "={eax}" (-> u32),
        :
        : .{ .edx = true, .ecx = true });
}

// CPUID and XGETBV run once; every later call reads an atomic. AVX2 is used
// only when the OS saves YMM state and BMI2 is present, as required by the
// stitched kernel. OpenSSL's full-width AVX-512 paths require AVX512F and
// XCR0 XMM+YMM+ZMM state (0xe6); Poly1305's setup also uses AVX2. They do not
// use AVX512VL/BW/DQ. Other x86_64 targets retain the std implementation.
var kernel_state = std.atomic.Value(u8).init(0);

fn detectKernel() Kernel {
    if (comptime !compiled) return .unavailable;
    switch (kernel_state.load(.acquire)) {
        1 => return .unavailable,
        2 => return .sse,
        3 => return .avx2,
        4 => return .avx512,
        else => {},
    }
    const max_leaf = cpuid(0, 0).eax;
    const basic = if (max_leaf >= 1) cpuid(1, 0) else std.mem.zeroes(CpuidLeaf);
    const sse4_1 = basic.ecx & (1 << 19) != 0;
    const osxsave = basic.ecx & (1 << 27) != 0;
    const avx = basic.ecx & (1 << 28) != 0;
    const xcr0 = if (osxsave and avx) xgetbv0() else 0;
    const ymm_saved = xcr0 & 0x6 == 0x6;
    const zmm_saved = ymm_saved and xcr0 & 0xe0 == 0xe0;
    const extended = if (max_leaf >= 7) cpuid(7, 0) else std.mem.zeroes(CpuidLeaf);
    const avx2 = extended.ebx & (1 << 5) != 0;
    const bmi2 = extended.ebx & (1 << 8) != 0;
    const avx512f = extended.ebx & (1 << 16) != 0;
    const kernel: Kernel = if (zmm_saved and avx2 and avx512f)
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

fn kernelAvailable(kernel: Kernel) bool {
    return switch (detectKernel()) {
        .unavailable => false,
        .sse => kernel == .sse,
        .avx2 => kernel == .sse or kernel == .avx2,
        .avx512 => true,
    };
}

pub fn available() bool {
    return detectKernel() != .unavailable;
}

fn assertLength(len: usize) void {
    // CRYPTO_chacha_20 has a 32-bit block counter and counter zero derives the
    // Poly1305 key, leaving 2^32-1 payload blocks.
    assert(@as(u64, len) < (@as(u64, 1) << 38) - 64);
}

fn encryptKernel(
    comptime kernel: Kernel,
    ciphertext: []u8,
    tag: *[tag_length]u8,
    plaintext: []const u8,
    ad: []const u8,
    npub: [nonce_length]u8,
    key: [key_length]u8,
) void {
    assert(ciphertext.len == plaintext.len);
    assertLength(plaintext.len);
    if (comptime kernel == .avx512) {
        var poly = Poly1305Avx512.init(npub, key);
        defer crypto.secureZero(u8, std.mem.asBytes(&poly));
        poly.update(ad);
        chacha20Avx512(ciphertext, plaintext, npub, key, 1);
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
    defer crypto.secureZero(u8, std.mem.asBytes(&data));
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
        .unavailable => unreachable,
    }
}

fn decryptKernel(
    comptime kernel: Kernel,
    plaintext: []u8,
    ciphertext: []const u8,
    tag: [tag_length]u8,
    ad: []const u8,
    npub: [nonce_length]u8,
    key: [key_length]u8,
) crypto.errors.AuthenticationError!void {
    assert(plaintext.len == ciphertext.len);
    assertLength(ciphertext.len);
    if (comptime kernel == .avx512) {
        var poly = Poly1305Avx512.init(npub, key);
        defer crypto.secureZero(u8, std.mem.asBytes(&poly));
        poly.update(ad);
        // Authenticate before decrypting so exact in-place operation cannot
        // destroy the ciphertext and failed opens never expose plaintext.
        poly.update(ciphertext);
        const expected_tag = poly.final(ad.len, ciphertext.len);
        if (!crypto.timing_safe.eql([tag_length]u8, expected_tag, tag)) {
            crypto.secureZero(u8, plaintext);
            return error.AuthenticationFailed;
        }
        chacha20Avx512(plaintext, ciphertext, npub, key, 1);
        return;
    }
    var data: OpenData = .{ .in = .{
        .key = key,
        .counter = 0,
        .nonce = npub,
    } };
    defer crypto.secureZero(u8, std.mem.asBytes(&data));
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
    if (!crypto.timing_safe.eql([tag_length]u8, data.out.tag, tag)) {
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
        .unavailable => unreachable,
    };
}

const Reference = crypto.aead.chacha_poly.ChaCha20Poly1305;

fn hex(comptime text: []const u8) [text.len / 2]u8 {
    @setEvalBranchQuota(text.len * 100 + 1000);
    var result: [text.len / 2]u8 = undefined;
    _ = std.fmt.hexToBytes(&result, text) catch unreachable;
    return result;
}

const Vector = struct {
    key: [key_length]u8,
    nonce: [nonce_length]u8,
    plaintext: []const u8,
    ad: []const u8,
    ciphertext: []const u8,
    tag: [tag_length]u8,
};

const aws_vectors = [_]Vector{
    // AWS-LC chacha20_poly1305_tests.txt: RFC 8439 padding case.
    .{
        .key = hex("808182838485868788898a8b8c8d8e8f909192939495969798999a9b9c9d9e9f"),
        .nonce = hex("070000004041424344454647"),
        .plaintext = &hex("31323334353637383961626364656630"),
        .ad = &hex("31"),
        .ciphertext = &hex("ae49da6934cb77822c83ed9852e46c9e"),
        .tag = hex("dac9c841c168379dcf8f2bb8e22d6da2"),
    },
    // AWS-LC chacha20_poly1305_tests.txt: RFC 8439 padding case.
    .{
        .key = hex("808182838485868788898a8b8c8d8e8f909192939495969798999a9b9c9d9e9f"),
        .nonce = hex("070000004041424344454647"),
        .plaintext = &hex("31"),
        .ad = &hex("31323334353637383961626364656630"),
        .ciphertext = &hex("ae"),
        .tag = hex("3ed2f824f901a8994052f852127c196a"),
    },
    // AWS-LC chacha20_poly1305_tests.txt: RFC 8439 padding case.
    .{
        .key = hex("808182838485868788898a8b8c8d8e8f909192939495969798999a9b9c9d9e9f"),
        .nonce = hex("070000004041424344454647"),
        .plaintext = &hex("31323334353637383961626364656630"),
        .ad = &hex("313233343536373839616263646566"),
        .ciphertext = &hex("ae49da6934cb77822c83ed9852e46c9e"),
        .tag = hex("2e9c9b1689adb5ec444002eb920efb66"),
    },
    // AWS-LC chacha20_poly1305_tests.txt: RFC 8439 padding case.
    .{
        .key = hex("808182838485868788898a8b8c8d8e8f909192939495969798999a9b9c9d9e9f"),
        .nonce = hex("070000004041424344454647"),
        .plaintext = &hex("313233343536373839616263646566"),
        .ad = &hex("31323334353637383961626364656630"),
        .ciphertext = &hex("ae49da6934cb77822c83ed9852e46c"),
        .tag = hex("05b2937f8bbc64fed21f0fb74cd7147c"),
    },
    // AWS-LC chacha20_poly1305_tests.txt: 0-byte record.
    .{
        .key = hex("9a97f65b9b4c721b960a672145fca8d4e32e67f9111ea979ce9c4826806aeee6"),
        .nonce = hex("000000003de9c0da2bd7f91e"),
        .plaintext = &hex(""),
        .ad = &hex(""),
        .ciphertext = &hex(""),
        .tag = hex("5a6e21f4ba6dbee57380e79e79c30def"),
    },
    // AWS-LC chacha20_poly1305_tests.txt: 130-byte record.
    .{
        .key = hex("b62fb85c1decd0faf242ce662140ad1b82975e99a3fa01666cac2385ab91da54"),
        .nonce = hex("000000002f4a5ca096a4faf8"),
        .plaintext = &hex(
            "03b14f13c0065e4a4421de62ab1d842bffb80f3da30bf47d115c09857f5bdd57" ++
                "56fd7c9ac3d9af1c9fb94f2640f7f4386cfba74db468e5288dbe4dd78bfe4f69" ++
                "e41480ca6138e8beacc6eaa3374157c713cfa900c07dd836eaecc8827fa3e70e" ++
                "052ae09e8473e2ae1a10b1bb669ef60a8dd957f6553daa8114918e17371f2ac3" ++
                "27bd",
        ),
        .ad = &hex(
            "cfe3b7ab7550b0e8e2e8235fa0dcef95647ce6814abd3dc3f5a3bd7d6d282504" ++
                "660c34ad8341e4d11402c7d46c83a494d7ddb105e1002979023e0e3dc2978c9a" ++
                "e53e10eb8567e7a02b60e51e945c7040d832ca900d132b4205a35034fed939a1" ++
                "b7965183c25654931a9b744401c4649c945710b0d9733b87451348b32ba81de3" ++
                "0ea7",
        ),
        .ciphertext = &hex(
            "8965db3d3ae4fb483208f147276e7d81b71a86e7202ffc9b1eaade009bc01683" ++
                "8dc09ca4bcf30887b2f4243fbd652cd90ebed1ceef8151ff17ea70518d03b0f2" ++
                "a24960aa7de9b30fa65c2e2d57360061aae6d9376e984e9fcd5e5dd0911a4bc8" ++
                "deca832ffb76f252bd7da523076593ba6b174f7d9fb0377e066ecbb663803624" ++
                "1e86",
        ),
        .tag = hex("28a5284696ed82714eaa94c9ebe6e815"),
    },
    // AWS-LC chacha20_poly1305_tests.txt: 195-byte record.
    .{
        .key = hex("8c602bd94c630cd00c7a9c508067a5a9f133d12f06d9f6fe2a7b68dce4786d8a"),
        .nonce = hex("00000000760de0f7b7cb67e2"),
        .plaintext = &hex(
            "c3ff559cf1d6ba6c0cc793ca09a0ba573a28359386a6ec93e1bacd8e630209e0" ++
                "b477a20aedec3c9cbf513ee6a1e3887112218d6155b9875f7e6c4bbba2c31972" ++
                "e905d19f529f4f0f9502996199f94f8728ba8d6424bb15f87fcacd88bb42c63f" ++
                "cc513759712bd0172b1e87c9da122f1993ffb7efd3a5c34b240dd3db89dddea3" ++
                "6dbeb2836d9f8648f8e7cd428c0f948097af753b35f9876059e7702027bb00dc" ++
                "69071206e785f48fcbf81b39cc0343974ac70784a2e60c0df93b40379bea4ad8" ++
                "cac625",
        ),
        .ad = &hex(
            "9e14907c3a8e96c2636db1f3d78eb1f673d6ef043cbbb349467f1fe29bf60f23" ++
                "d5d5d1c3b133a8ad72065d822347541c13d1574baf737eb3cc3382fb479e6d51" ++
                "93b9c8e7d2444c66971ef099dc7f37f6cd97b9f7959d46e2cf25e8a5b3111b4d" ++
                "9e2ef906d905f0ee2d17587f7082d7c8e9a51509bde03d3d64338e1838d71700" ++
                "f1b4fcb100b5e0402969da462f26f974b4f9e766121f8fd54be99fc10beb9a60" ++
                "6e13fbb1f960062815d19e67f80093360324013095719273c65542b0e31b1a2a" ++
                "3d928f",
        ),
        .ciphertext = &hex(
            "2794e6e133f6892f23837fff60cf7c28ee9942f8982ef8089db117903d014329" ++
                "3fdf12ea1cc014bcd8806fb83c19570eed7af522db0de489bbc87133a1343451" ++
                "8bcfb9cda4d9f6d832a69209657a447abf8afd816ae15f313c7ea95ec4bc694e" ++
                "fc2386cdd8d915dc475e8fadf3421fbb0319a3c0b3b6dfa80ca3bb22c7aab07f" ++
                "e14a3fea5f0aee17ab1302338eeac010a04e505e20096a95f3347dc2b4510f62" ++
                "d6a4c1fae6b36939503a6ac22780a62d72f2fc3849d4ef21267fffdef23196d8" ++
                "8fbb9b",
        ),
        .tag = hex("7fa630c9bcb455e89f13d7a99d5e8dbe"),
    },
    // AWS-LC chacha20_poly1305_tests.txt: 260-byte record.
    .{
        .key = hex("7d28a60810e43d3dfa32e97c07957ec069fc80cc6a50061830aa29b3aa777dfc"),
        .nonce = hex("0000000047738ac8f10f2c3a"),
        .plaintext = &hex(
            "b50278ae0f0fa2f918bb9a5ed3a0797c328e452974d33cbf26a1e213aa20c03d" ++
                "0d89490869754abf84dbbe231d7bccdced77d53fd4527356d8e02b681fc89a53" ++
                "5ae87308bf7fbc26197a5ea85bdb3aa033b8da5cd197ea6d72f96f63b03f4ecc" ++
                "7adedf399a5043776cdb32c08f30b77f34df85f8adb8e02649a04b020b03e17d" ++
                "445ca63e4ed73ae432c481392e031eba2f9d2f7f981d1e50917822bd6ff71c23" ++
                "9d33444ada3523a59dfbce5457eadec1ab926c9e6c5299c7521e3f204b96901a" ++
                "712504fcc782e8cea80ba12a7f7e71cec3d0871899b6ca059061da037715f7d1" ++
                "3fed01c9cade1e687b4fbb1f4ac4b040db3b43800f112fb900e4f772d61b921c" ++
                "bce4da6f",
        ),
        .ad = &hex(
            "324292813b7df15bc070cc5d8a4bf74ead036430be63abc43304cf653959a24a" ++
                "91c7de5a671c50fa8a87e21bb82b069999aadfb6895d8bda4c3083d17b8ca55b" ++
                "9ab1511ed8c4b39d8c28c11a22ef90c08a983e3fe2d988df9e02b16a20b24f39" ++
                "ddb28429625f511db08298c4dc321f6c268fc836a6191df6232f51c463a397a8" ++
                "d8b33374abe94e62c0f5c322387e1fc4a1c1980a04a1a3c2c31b32f183a11c32" ++
                "68c6dca521149dc16af120a78be6627210e8ddbc44472bc24d66ce3681c7579b" ++
                "3d9a425212a704a4f5105cb80f0d18ee860953d10b59c114826779bbc368d7a0" ++
                "eece9f223e47cd8e5fd453607d101d9d9c2bd9a658d6520b87d7b4263f6d845a" ++
                "524a36e4",
        ),
        .ciphertext = &hex(
            "2c217e969c04740a1acfa30117eb5b32dc573df3354f4cc3bf8f696ff905f1e6" ++
                "40f3b2c250473b376622e0c9bda13b94640521be1ef0fc660b4c10dbe2bfc093" ++
                "030753e04f6aaecf813b43b61f960455974b8bb8a9b461d1e8fd3802315e863c" ++
                "00448f24dd38deb90e135493274eb14ccbde15c50dcad734ed815a806be66224" ++
                "92a84cd062e3ba567b909a205a1d0d2bedd40169697d261c7b6c2e0b1f069853" ++
                "fd470e8f364a142c386c439a6dbe192ded5a3d0fbf73799f588c59e58c60249d" ++
                "980ddcf0d9693631cd9b3f972509c3a77123d38d9e267ecad06e1208e3f1c0a6" ++
                "9fbca7c3bb1a48fda19493d0f8f48398820057b94120f3ef97d87e9e8a1b301a" ++
                "2534c68f",
        ),
        .tag = hex("ce507bdb0c71f8e89f5078495f7995b8"),
    },
    // AWS-LC chacha20_poly1305_tests.txt: 295-byte record.
    .{
        .key = hex("55a4be2448b464c2ea52a2f2664ed6aba865c14ea1fea77f4689331fd105c8d4"),
        .nonce = hex("00000000db37c0a405b4626d"),
        .plaintext = &hex(
            "d266e66272e5d3462081b004cb42429c8b9741e9f678153754d726f6f9aa5134" ++
                "64763c5e793b482fe512fece97585f1426120d4cefb3d0a8cc0a8db4bde93fc7" ++
                "2c78f44d4fecca14650c660d3e285b327e7cdd813063e7e867b8a2d059a41bab" ++
                "70432b7f857199894da90dca3fe5272bae1ec694a1a07b60b05df275784d4975" ++
                "637e4673109f3ba846dfd1a048b202ed8e89973be608b91ee4743b1e759900f1" ++
                "443038951fe6189e806638985f3c16338c3c60695df58e621154d79bb973859c" ++
                "4558e9dca90470f77c73f004443ad5db0717abbe43266f90e57397b83ac34d1f" ++
                "ef2e897e2483d5bcdcb627abd64b0d1aef525835f25e76d6e9158232cdde6dce" ++
                "970b59f58de8a98e653be32fb58edabbcefa5065d73afdf1c9c4fbf50c1022bd22bfcb98e4b422",
        ),
        .ad = &hex(
            "fd6a3fdd879f8880843eac20ae01c1b9dc3487d270a806572088ef2ddc1f1e0d" ++
                "e495e71d4813bf5c501ad31e5d791c4b5b3a0a71b63fdddcc8de4b056064ef46" ++
                "7989ecccc5d0160d403bf3a025d4892b3b1de3e062bc3581d4410f273338311e" ++
                "b4637529e4a680a6e4a5e26e308630a5b6d49ead6d543f8f2bf9050aa94ce091" ++
                "318721e1d8b96e279f34b9759b65037bec4bf6ccda6929705aeeeebe49e327e4" ++
                "d7a916620c9faf3765120658af34c53fbb97ec07657b3f088fcbdc401aa7949d" ++
                "deda34d885018c2c23f4f0bb8218bf0d4fc90643658b4d8834f4a8c08e590c2a" ++
                "790995baa9e77627c342d283e454f84fcc05be15e9627a2d9be340c9d72f222b" ++
                "bdfc47905f56616cd9f936d49e4732f319f020513340fb8b22828db251b102b6b137c9533936d6",
        ),
        .ciphertext = &hex(
            "bd11ed07b7b4b30eeaf25d6a41a549cca0a5aee71f990ac566a37265d7af2ce3" ++
                "c03703427ee0b2755c2bdfc29f9d826aec6ee4ad28af48079ac23db16580b974" ++
                "24f3a4e35cc23625d39f95699d9ff5143e9a2bc26fcfee4f125f5aa2d968ccfc" ++
                "2faaf9db3c28850f6757f735cbc50c94c498bcde4f23bffafa8dd5f70d1a011e" ++
                "35eb26e905d4e68848fedebeb197be595c085ba33f11ba839825844505175188" ++
                "8e9bba111f800f31b37c447074ca6dce6d54b4dfad6cee5138643d4f6ac045e8" ++
                "047248924e88ea4294c7878bc22c9b41924ce301f22693c33733107bf1ba85e3" ++
                "4806c5e4366ea66fc52a5f89dd9bf213239158b3d4d2600dde696c61d76c398b" ++
                "9bf10de9118e812e891c8f3355c0ecc6405f79bc32a58905e37888a1d8395fbedc3ac54eca569f",
        ),
        .tag = hex("296a397d280d026fc3627f4718971be9"),
    },
};

test "ChaCha20-Poly1305 x86_64 kernels match AWS-LC vectors" {
    if (comptime !compiled) return error.SkipZigTest;
    if (!available()) return error.SkipZigTest;
    inline for (.{ Kernel.sse, Kernel.avx2, Kernel.avx512 }) |kernel| {
        if (kernelAvailable(kernel)) {
            for (aws_vectors) |vector| {
                var ciphertext: [295]u8 = undefined;
                var tag: [tag_length]u8 = undefined;
                encryptKernel(
                    kernel,
                    ciphertext[0..vector.plaintext.len],
                    &tag,
                    vector.plaintext,
                    vector.ad,
                    vector.nonce,
                    vector.key,
                );
                try std.testing.expectEqualSlices(u8, vector.ciphertext, ciphertext[0..vector.plaintext.len]);
                try std.testing.expectEqualSlices(u8, &vector.tag, &tag);

                var plaintext: [295]u8 = undefined;
                try decryptKernel(
                    kernel,
                    plaintext[0..vector.ciphertext.len],
                    vector.ciphertext,
                    vector.tag,
                    vector.ad,
                    vector.nonce,
                    vector.key,
                );
                try std.testing.expectEqualSlices(u8, vector.plaintext, plaintext[0..vector.ciphertext.len]);
            }
        }
    }
}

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
    try std.testing.expectError(
        error.AuthenticationFailed,
        decryptKernel(kernel, plaintext, ciphertext, tag, ad, nonce, key),
    );
    for (plaintext) |byte| try std.testing.expectEqual(@as(u8, 0), byte);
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

    inline for (.{ Kernel.sse, Kernel.avx2, Kernel.avx512 }) |kernel| {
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
                try std.testing.expectEqualSlices(u8, expected_ciphertext[0..len], ciphertext[0..len]);
                try std.testing.expectEqualSlices(u8, &expected_tag, &tag);

                try decryptKernel(kernel, opened[0..len], ciphertext[0..len], tag, ad, nonce, key);
                try std.testing.expectEqualSlices(u8, source[0..len], opened[0..len]);

                var bad_tag = tag;
                bad_tag[len % tag_length] ^= 0x80;
                try expectFailedOpenZero(kernel, opened[0..len], ciphertext[0..len], bad_tag, ad, nonce, key);
            }

            const ad = &aad_bytes;
            var expected_tag: [tag_length]u8 = undefined;
            Reference.encrypt(&expected_ciphertext, &expected_tag, &source, ad, nonce, key);
            var tag: [tag_length]u8 = undefined;
            encryptKernel(kernel, &ciphertext, &tag, &source, ad, nonce, key);
            try std.testing.expectEqualSlices(u8, &expected_ciphertext, &ciphertext);
            try std.testing.expectEqualSlices(u8, &expected_tag, &tag);
            try decryptKernel(kernel, &opened, &ciphertext, tag, ad, nonce, key);
            try std.testing.expectEqualSlices(u8, &source, &opened);
            tag[0] ^= 1;
            try expectFailedOpenZero(kernel, &opened, &ciphertext, tag, ad, nonce, key);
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

    inline for (.{ Kernel.sse, Kernel.avx2, Kernel.avx512 }) |kernel| {
        if (kernelAvailable(kernel)) {
            for (lengths) |len| {
                @memcpy(message[0..len], original[0..len]);
                var tag: [tag_length]u8 = undefined;
                encryptKernel(kernel, message[0..len], &tag, message[0..len], ad, nonce, key);
                var expected_tag: [tag_length]u8 = undefined;
                Reference.encrypt(expected[0..len], &expected_tag, original[0..len], ad, nonce, key);
                try std.testing.expectEqualSlices(u8, expected[0..len], message[0..len]);
                try std.testing.expectEqualSlices(u8, &expected_tag, &tag);

                try decryptKernel(kernel, message[0..len], message[0..len], tag, ad, nonce, key);
                try std.testing.expectEqualSlices(u8, original[0..len], message[0..len]);

                // Failed in-place opens must zero the entire output, including
                // paths that authenticate before writing any plaintext.
                @memcpy(message[0..len], original[0..len]);
                encryptKernel(kernel, message[0..len], &tag, message[0..len], ad, nonce, key);
                tag[0] ^= 1;
                try std.testing.expectError(
                    error.AuthenticationFailed,
                    decryptKernel(kernel, message[0..len], message[0..len], tag, ad, nonce, key),
                );
                for (message[0..len]) |byte| try std.testing.expectEqual(@as(u8, 0), byte);
            }
        }
    }
}

test "x86_64 ChaCha20-Poly1305 kernel is available on a capable host" {
    if (comptime builtin.cpu.arch != .x86_64 or builtin.os.tag != .linux) return error.SkipZigTest;
    try std.testing.expect(available());
}
