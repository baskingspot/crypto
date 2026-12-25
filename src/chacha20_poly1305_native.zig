//! ChaCha20-Poly1305 dispatch and shared AWS-LC stitched-kernel ABI.
//!
//! Supported aarch64 and x86_64 Linux targets dispatch to hardware kernels
//! when runtime feature detection allows them. Every other target retains
//! `std.crypto.aead.chacha_poly.ChaCha20Poly1305`.

const std = @import("std");
const crypto = std.crypto;
const assert = std.debug.assert;
const testing = std.testing;

const armv8 = @import("chacha20_poly1305_armv8.zig");
const x86_64 = @import("chacha20_poly1305_x86_64.zig");

pub const tag_length = 16;
pub const nonce_length = 12;
pub const key_length = 32;

/// Input/output union layouts shared by AWS-LC's stitched ChaCha20-Poly1305
/// assembly kernels on aarch64 and x86_64.
pub const OpenInput = extern struct {
    key: [key_length]u8 align(16),
    counter: u32,
    nonce: [nonce_length]u8,
};
pub const OpenOutput = extern struct { tag: [tag_length]u8 };
pub const OpenData = extern union { in: OpenInput, out: OpenOutput };

pub const SealInput = extern struct {
    key: [key_length]u8 align(16),
    counter: u32,
    nonce: [nonce_length]u8,
    extra_ciphertext: [*]const u8,
    extra_ciphertext_len: usize,
};
pub const SealOutput = extern struct { tag: [tag_length]u8 };
pub const SealData = extern union { in: SealInput, out: SealOutput };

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

pub fn assertLength(len: usize) void {
    // CRYPTO_chacha_20 has a 32-bit block counter and counter zero derives the
    // Poly1305 key, leaving 2^32-1 payload blocks.
    assert(@as(u64, len) < (@as(u64, 1) << 38) - 64);
}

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
        if (x86_64.available()) return x86_64.encrypt(ciphertext, tag, plaintext, ad, npub, key);
    }
    crypto.aead.chacha_poly.ChaCha20Poly1305.encrypt(ciphertext, tag, plaintext, ad, npub, key.*);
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
        if (x86_64.available()) return x86_64.decrypt(plaintext, ciphertext, tag, ad, npub, key);
    }
    return crypto.aead.chacha_poly.ChaCha20Poly1305.decrypt(
        plaintext,
        ciphertext,
        tag,
        ad,
        npub,
        key.*,
    );
}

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

fn expectAwsVectors(
    comptime enc: anytype,
    comptime dec: anytype,
) !void {
    for (aws_vectors) |vector| {
        var ciphertext: [295]u8 = undefined;
        var tag: [tag_length]u8 = undefined;
        enc(
            ciphertext[0..vector.plaintext.len],
            &tag,
            vector.plaintext,
            vector.ad,
            vector.nonce,
            &vector.key,
        );
        try testing.expectEqualSlices(u8, vector.ciphertext, ciphertext[0..vector.plaintext.len]);
        try testing.expectEqualSlices(u8, &vector.tag, &tag);

        var plaintext: [295]u8 = undefined;
        try dec(
            plaintext[0..vector.ciphertext.len],
            vector.ciphertext,
            vector.tag,
            vector.ad,
            vector.nonce,
            &vector.key,
        );
        try testing.expectEqualSlices(u8, vector.plaintext, plaintext[0..vector.ciphertext.len]);
    }
}

test "ChaCha20-Poly1305 aarch64 stitched kernels match AWS-LC vectors" {
    if (comptime !armv8.compiled) return error.SkipZigTest;
    if (!armv8.available()) return error.SkipZigTest;
    try expectAwsVectors(armv8.encrypt, armv8.decrypt);
}

test "ChaCha20-Poly1305 x86_64 kernels match AWS-LC vectors" {
    if (comptime !x86_64.compiled) return error.SkipZigTest;
    if (!x86_64.available()) return error.SkipZigTest;
    inline for (.{
        x86_64.Kernel.sse,
        x86_64.Kernel.avx2,
        x86_64.Kernel.avx512,
        x86_64.Kernel.avx512_ifma,
    }) |kernel| {
        if (x86_64.kernelAvailable(kernel)) {
            const Runner = struct {
                fn enc(
                    ct: []u8,
                    tag: *[tag_length]u8,
                    pt: []const u8,
                    ad: []const u8,
                    npub: [nonce_length]u8,
                    key: *const [key_length]u8,
                ) void {
                    x86_64.encryptKernel(kernel, ct, tag, pt, ad, npub, key);
                }
                fn dec(
                    pt: []u8,
                    ct: []const u8,
                    tag: [tag_length]u8,
                    ad: []const u8,
                    npub: [nonce_length]u8,
                    key: *const [key_length]u8,
                ) crypto.errors.AuthenticationError!void {
                    return x86_64.decryptKernel(kernel, pt, ct, tag, ad, npub, key);
                }
            };
            try expectAwsVectors(Runner.enc, Runner.dec);
        }
    }
}
