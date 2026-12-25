//! Constant-time verification under Valgrind memcheck (`just memcheck`).
//!
//! `stdx.ct.classify` marks secret bytes as undefined in Valgrind's shadow
//! memory; any conditional branch or secret-indexed memory load fails the run.
//! Declassify outputs only after the constant-time operation finishes, before
//! asserting correctness.

const std = @import("std");
const crypto = std.crypto;
const mem = std.mem;
const testing = std.testing;
const builtin = @import("builtin");

const fixtures = @import("fixtures");
const stdx = @import("stdx");
const classify = stdx.ct.classify;
const declassify = stdx.ct.declassify;

const aes_ct = @import("aes_ct.zig");
const aes_gcm = @import("aes_gcm_native.zig");
const native = @import("backend/native.zig");
const native_key_loader = @import("backend/native_key_loader.zig");
const chacha20_poly1305 = @import("chacha20_poly1305_native.zig");
const ecdsa = @import("ecdsa.zig");
const fastp = @import("fastp.zig");
const mldsa_native = @import("mldsa_native.zig");
const mlkem_native = @import("mlkem_native.zig");
const p256_nistz = @import("p256_nistz.zig");
const p256_nistz_table = @import("p256_nistz_table.zig");
const p521 = @import("p521.zig");
const rsa = @import("rsa.zig");
const x25519_s2n = @import("x25519_s2n_bignum.zig");

test "ct memcheck: native AES-128-GCM and AES-256-GCM seal and open" {
    var key128: [16]u8 = @splat(0x42);
    var key256: [32]u8 = @splat(0x24);
    var plaintext: [256]u8 = undefined;
    for (&plaintext, 0..) |*byte, i| byte.* = @truncate(i *% 31 +% 7);
    const ad = "memcheck aead ad";
    const nonce: [12]u8 = @splat(0x11);

    classify(&key128);
    classify(&key256);
    classify(&plaintext);

    var ct128: [256]u8 = undefined;
    var tag128: [16]u8 = undefined;
    aes_gcm.Aes128Gcm.encrypt(&ct128, &tag128, &plaintext, ad, nonce, &key128);
    declassify(&ct128);
    declassify(&tag128);

    var pt128: [256]u8 = undefined;
    try aes_gcm.Aes128Gcm.decrypt(&pt128, &ct128, tag128, ad, nonce, &key128);
    declassify(&pt128);

    var bad_tag128 = tag128;
    bad_tag128[0] ^= 1;
    var bad_pt128: [256]u8 = @splat(0xaa);
    try testing.expectError(
        error.AuthenticationFailed,
        aes_gcm.Aes128Gcm.decrypt(&bad_pt128, &ct128, bad_tag128, ad, nonce, &key128),
    );

    var ct256: [256]u8 = undefined;
    var tag256: [16]u8 = undefined;
    aes_gcm.Aes256Gcm.encrypt(&ct256, &tag256, &plaintext, ad, nonce, &key256);
    declassify(&ct256);
    declassify(&tag256);

    var pt256: [256]u8 = undefined;
    try aes_gcm.Aes256Gcm.decrypt(&pt256, &ct256, tag256, ad, nonce, &key256);
    declassify(&pt256);

    declassify(&plaintext);
    try testing.expectEqualSlices(u8, &plaintext, &pt128);
    try testing.expectEqualSlices(u8, &plaintext, &pt256);
}

test "ct memcheck: native ChaCha20-Poly1305 seal and open" {
    var key: [32]u8 = @splat(0x5a);
    var plaintext: [300]u8 = undefined;
    for (&plaintext, 0..) |*byte, i| byte.* = @truncate(i *% 19 +% 3);
    const ad = "memcheck chacha ad";
    const nonce: [12]u8 = @splat(0x33);

    classify(&key);
    classify(&plaintext);

    var ct: [300]u8 = undefined;
    var tag: [16]u8 = undefined;
    chacha20_poly1305.encrypt(&ct, &tag, &plaintext, ad, nonce, &key);
    declassify(&ct);
    declassify(&tag);

    var pt: [300]u8 = undefined;
    try chacha20_poly1305.decrypt(&pt, &ct, tag, ad, nonce, &key);
    declassify(&pt);

    var bad_tag = tag;
    bad_tag[0] ^= 1;
    var bad_pt: [300]u8 = @splat(0xaa);
    try testing.expectError(
        error.AuthenticationFailed,
        chacha20_poly1305.decrypt(&bad_pt, &ct, bad_tag, ad, nonce, &key),
    );

    declassify(&plaintext);
    try testing.expectEqualSlices(u8, &plaintext, &pt);
}

test "ct memcheck: native ChaCha20-Poly1305 two-pass seal and open" {
    var key: [32]u8 = @splat(0x6b);
    var plaintext: [8193]u8 = undefined;
    for (&plaintext, 0..) |*byte, i| byte.* = @truncate(i *% 23 +% 5);
    const ad = "memcheck chacha two-pass ad";
    const nonce: [12]u8 = @splat(0x44);

    classify(&key);
    classify(&plaintext);

    var ct: [8193]u8 = undefined;
    var tag: [16]u8 = undefined;
    chacha20_poly1305.encrypt(&ct, &tag, &plaintext, ad, nonce, &key);
    declassify(&ct);
    declassify(&tag);

    var pt: [8193]u8 = undefined;
    try chacha20_poly1305.decrypt(&pt, &ct, tag, ad, nonce, &key);
    declassify(&pt);

    var bad_tag = tag;
    bad_tag[0] ^= 1;
    var bad_pt: [8193]u8 = @splat(0xaa);
    try testing.expectError(
        error.AuthenticationFailed,
        chacha20_poly1305.decrypt(&bad_pt, &ct, bad_tag, ad, nonce, &key),
    );

    declassify(&plaintext);
    try testing.expectEqualSlices(u8, &plaintext, &pt);
}

// `encrypt2` and the directional handles share the native context and the
// same cached-key paths. Valgrind masks SHA3 out of HWCAP, so on aarch64 this
// reaches the 4x GCM kernel, not unroll8.
test "ct memcheck: native AEAD encrypt2 and directional contexts" {
    const types = @import("types.zig");
    var key: [32]u8 = @splat(0x42);
    var expected_plain: [96]u8 = undefined;
    for (&expected_plain, 0..) |*byte, i| byte.* = @truncate(i *% 29 +% 5);
    var plaintext = expected_plain;
    const ad = "memcheck encrypt2 ad";
    const nonce: [12]u8 = @splat(0x21);

    classify(&key);
    classify(&plaintext);

    inline for (.{
        types.AeadAlgorithm.aes_128_gcm,
        types.AeadAlgorithm.aes_256_gcm,
        types.AeadAlgorithm.chacha20_poly1305,
    }) |suite| {
        const key_bytes = key[0..suite.keyLen()];

        var ctx: native.AeadContext = undefined;
        try native.aeadInitInto(&ctx, suite, key_bytes);
        defer native.aeadDeinit(&ctx);
        var ciphertext: [plaintext.len]u8 = undefined;
        var tag: [16]u8 = undefined;
        native.aeadEncrypt2(
            &ctx,
            &ciphertext,
            &tag,
            plaintext[0..24],
            plaintext[24..],
            ad,
            &nonce,
        ) catch unreachable;
        declassify(&ciphertext);
        declassify(&tag);
        var opened: [plaintext.len]u8 = undefined;
        native.aeadDecrypt(&ctx, &opened, &ciphertext, &tag, ad, &nonce) catch unreachable;
        declassify(&opened);
        try testing.expectEqualSlices(u8, &expected_plain, &opened);

        var enc: native.AeadEncryptContext = undefined;
        try native.aeadEncryptInitInto(&enc, suite, key_bytes);
        defer native.aeadEncryptDeinit(&enc);
        var dec: native.AeadDecryptContext = undefined;
        try native.aeadDecryptInitInto(&dec, suite, key_bytes);
        defer native.aeadDecryptDeinit(&dec);
        native.aeadEncryptOnly2(
            &enc,
            &ciphertext,
            &tag,
            plaintext[0..24],
            plaintext[24..],
            ad,
            &nonce,
        ) catch unreachable;
        declassify(&ciphertext);
        declassify(&tag);
        native.aeadDecryptOnly(&dec, &opened, &ciphertext, &tag, ad, &nonce) catch unreachable;
        declassify(&opened);
        try testing.expectEqualSlices(u8, &expected_plain, &opened);

        native.aeadEncryptOnly(&enc, &ciphertext, &tag, &plaintext, ad, &nonce) catch unreachable;
        declassify(&ciphertext);
        declassify(&tag);
        native.aeadDecryptOnly(&dec, &opened, &ciphertext, &tag, ad, &nonce) catch unreachable;
        declassify(&opened);
        try testing.expectEqualSlices(u8, &expected_plain, &opened);
    }
    declassify(&plaintext);
}

test "ct memcheck: native X25519 public recovery and shared secret" {
    var secret: [32]u8 = @splat(0x77);
    const peer_secret: [32]u8 = @splat(0x55);
    const peer_public = crypto.dh.X25519.recoverPublicKey(peer_secret);
    const expected_pub = crypto.dh.X25519.recoverPublicKey(secret);
    const expected_shared = try crypto.dh.X25519.scalarmult(secret, peer_public);

    classify(&secret);
    var actual_pub = if (comptime x25519_s2n.compiled)
        x25519_s2n.publicFromPrivate(&secret)
    else
        crypto.dh.X25519.recoverPublicKey(secret);
    declassify(&actual_pub);
    try testing.expectEqualSlices(u8, &expected_pub, &actual_pub);

    var actual_shared: [32]u8 = undefined;
    if (comptime x25519_s2n.compiled) {
        try x25519_s2n.sharedSecret(&actual_shared, &secret, &peer_public);
    } else {
        actual_shared = try crypto.dh.X25519.scalarmult(secret, peer_public);
    }
    declassify(&actual_shared);
    try testing.expectEqualSlices(u8, &expected_shared, &actual_shared);
}

test "ct memcheck: native Ed25519 key generation and signing" {
    var seed: [32]u8 = @splat(0x42);
    const msg = "memcheck ed25519";
    const expected_kp = try crypto.sign.Ed25519.KeyPair.generateDeterministic(seed);
    const expected_sig = try expected_kp.sign(msg, null);

    classify(&seed);
    var kp = try native.ed25519.keyPairFromSeed(&seed);
    // The public key is stored in both halves of std's key pair. Signing
    // compares those public copies before deriving the nonce.
    declassify(&kp.public_key.bytes);
    declassify(kp.secret_key.bytes[32..]);
    var sig: [64]u8 = undefined;
    _ = try native.ed25519.sign(&kp, msg, &sig);
    // R is a public output point; S is public signature data as well.
    declassify(sig[0..32]);
    declassify(sig[32..]);

    try testing.expectEqualSlices(u8, &expected_kp.public_key.toBytes(), &kp.public_key.toBytes());
    try testing.expectEqualSlices(u8, &expected_sig.toBytes(), &sig);
}

test "ct memcheck: native ML-KEM-768 and ML-KEM-1024 decapsulation" {
    inline for (.{ mlkem_native.nist.MLKem768, mlkem_native.nist.MLKem1024 }) |Kem| {
        const seed: [64]u8 = @splat(0x31);
        const m: [32]u8 = @splat(0x52);
        const kp = try Kem.KeyPair.generateDeterministic(seed);
        const enc = kp.public_key.encapsDeterministic(&m);

        var sk = kp.secret_key;
        classify(&sk);

        var valid_ss = try sk.decaps(&enc.ciphertext);
        declassify(&valid_ss);
        try testing.expectEqualSlices(u8, &enc.shared_secret, &valid_ss);

        var bad_ct = enc.ciphertext;
        bad_ct[0] ^= 0x80;
        var rejected_ss = try sk.decaps(&bad_ct);
        declassify(&rejected_ss);
        try testing.expect(!mem.eql(u8, &enc.shared_secret, &rejected_ss));
    }
}

test "ct memcheck: PKCS#7 CBC unpadding scans full block without secret branches" {
    var good_block: [16]u8 = .{ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 4, 4, 4, 4 };
    classify(&good_block);
    try testing.expectEqual(@as(usize, 28), try native_key_loader.unpadPkcs7(&good_block, 32));

    var bad_block: [16]u8 = .{ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 4, 5, 4, 4 };
    classify(&bad_block);
    try testing.expectError(error.InvalidPassword, native_key_loader.unpadPkcs7(&bad_block, 32));

    var zero_pad: [16]u8 = .{ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 0, 0, 0, 0 };
    classify(&zero_pad);
    try testing.expectError(error.InvalidPassword, native_key_loader.unpadPkcs7(&zero_pad, 32));

    var over_pad: [16]u8 = .{ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 17, 17, 17, 17 };
    classify(&over_pad);
    try testing.expectError(error.InvalidPassword, native_key_loader.unpadPkcs7(&over_pad, 32));
}

test "ct memcheck: P-256 nistz Booth recoding and table selection" {
    if (comptime !p256_nistz.compiled) return error.SkipZigTest;
    if (!p256_nistz.available()) return error.SkipZigTest;

    var w5: u64 = 0x2b;
    var w7: u64 = 0xa5;
    classify(&w5);
    classify(&w7);

    const rec5 = p256_nistz.boothRecodeW5(w5);
    const rec7 = p256_nistz.boothRecodeW7(w7);

    var table5: [16]p256_nistz.Point align(64) = @splat(.{
        .x = .{ 1, 2, 3, 4 },
        .y = .{ 5, 6, 7, 8 },
        .z = .{ 9, 10, 11, 12 },
    });
    var selected5: p256_nistz.Point align(32) = undefined;
    p256_nistz.selectW5(&selected5, &table5, rec5);
    var copy_dst: p256_nistz.FieldElement = .{ 0, 0, 0, 0 };
    p256_nistz.copyConditional(&copy_dst, &selected5.x, rec5 & 1);

    var selected7: p256_nistz_table.AffinePoint align(32) = undefined;
    p256_nistz.selectW7(&selected7, &p256_nistz_table.precomputed[0], rec7);

    declassify(&selected5);
    declassify(&copy_dst);
    declassify(&selected7);
    try testing.expectEqual(@as(u64, 1), selected5.x[0]);
    try testing.expect((selected7.x[0] | selected7.x[1] | selected7.x[2] | selected7.x[3]) != 0);
}

test "ct memcheck: P-256 nistz fixed-base scalar multiplication" {
    if (comptime !p256_nistz.compiled) return error.SkipZigTest;
    if (!p256_nistz.available()) return error.SkipZigTest;

    var scalar: [32]u8 = @splat(0x42);
    const expected = (try crypto.ecc.P256.basePoint.mul(scalar, .big)).toUncompressedSec1();

    classify(&scalar);
    var actual = try p256_nistz.publicFromSecret(&scalar);
    declassify(&actual);
    try testing.expectEqualSlices(u8, &expected, &actual);
}

test "ct memcheck: P-256 nistz ECDH shared secret" {
    if (comptime !p256_nistz.compiled) return error.SkipZigTest;
    if (!p256_nistz.available()) return error.SkipZigTest;

    const P256 = crypto.ecc.P256;
    var scalar: [32]u8 = @splat(0x42);
    scalar[0] = 0x11;
    const peer_secret: [32]u8 = @splat(0x37);
    const point = try P256.basePoint.mul(peer_secret, .big);
    const expected = try point.mul(scalar, .big);
    const affine_point = try P256.fromAffineCoordinates(point.affineCoordinates());

    classify(&scalar);
    var actual: [32]u8 = undefined;
    try p256_nistz.sharedSecret(affine_point, &scalar, &actual);
    declassify(&actual);
    try testing.expectEqualSlices(
        u8,
        &expected.affineCoordinates().x.toBytes(.big),
        &actual,
    );
}

test "ct memcheck: native RSA-PSS blinded private exponentiation" {
    var loaded = try native.privateKeyFromDer(&fixtures.native_rsa_pkcs1_der);
    defer native.freeEcKey(&loaded);
    var key = loaded.rsa_private;
    const public = key.publicKey();

    classify(&key.d_bytes);
    classify(&key.phi_minus_one_bytes);
    var sig_buf: [rsa.max_modulus_len]u8 = undefined;
    const msg = "memcheck rsa-pss";
    const sig = try key.signPss(crypto.hash.sha2.Sha256, msg, &sig_buf);
    var sig_len = sig.len;
    declassify(&sig_len);
    declassify(&sig_buf);

    try testing.expectEqual(@as(usize, 256), sig_len);
    try public.verifyPss(crypto.hash.sha2.Sha256, msg, sig_buf[0..sig_len]);
}

test "ct memcheck: native RSA-OAEP decryption and padding check" {
    var loaded = try native.privateKeyFromDer(&fixtures.native_rsa_pkcs1_der);
    defer native.freeEcKey(&loaded);
    const key = loaded.rsa_private;
    const public = key.publicKey();
    const label = "age-encryption.org/v1/ssh-rsa";
    const seed: [rsa.oaep_hash_len]u8 = @splat(0x42);
    const msg = "memcheck oaep";
    var ciphertext: [rsa.max_modulus_len]u8 = undefined;
    const ct = try public.encryptOaep(&ciphertext, msg, label, &seed);

    classify(&key.d_bytes);
    classify(&key.phi_minus_one_bytes);

    var out: [rsa.max_modulus_len]u8 = undefined;
    const plaintext = try key.decryptOaep(&out, ct, label);
    declassify(&out);
    try testing.expectEqualSlices(u8, msg, plaintext);

    var bad = ciphertext;
    bad[0] ^= 1;
    try testing.expectError(
        error.DecryptionFailed,
        key.decryptOaep(&out, bad[0..ct.len], label),
    );
}

test "ct memcheck: native ECDSA P-256 deterministic signing" {
    if (!p256_nistz.compiled or !p256_nistz.available()) return;
    const EcdsaP256 = ecdsa.Ecdsa(crypto.ecc.P256, crypto.hash.sha2.Sha256);
    var secret: [32]u8 = @splat(0x37);
    secret[0] = 0x19;
    var expected_buf: EcdsaP256.DerSignatureBuffer = undefined;
    const expected_sig = try EcdsaP256.sign(
        &secret,
        "memcheck ecdsa p256",
        &expected_buf,
        .deterministic,
    );

    classify(&secret);
    var actual_buf: EcdsaP256.DerSignatureBuffer = undefined;
    const actual_sig = try EcdsaP256.sign(
        &secret,
        "memcheck ecdsa p256",
        &actual_buf,
        .deterministic,
    );
    try testing.expectEqualSlices(u8, expected_sig, actual_sig);
}

// Fastp's generic NEON routines run under Valgrind on aarch64. The DIT and
// SVE2 variants are masked by Valgrind's HWCAP view. On x86_64 Valgrind's
// synthetic CPUID has no ADX, so the selected field is the portable C field;
// MULX, AVX2, and IFMA assembly variants are outside this memcheck lane.
test "ct memcheck: native ECDSA P-384 and P-521 deterministic signing" {
    if (comptime !fastp.compiled) return error.SkipZigTest;

    const EcdsaP384 = ecdsa.Ecdsa(crypto.ecc.P384, crypto.hash.sha2.Sha384);
    var secret384: [48]u8 = @splat(0x37);
    secret384[0] = 0x19;
    var expected384: EcdsaP384.DerSignatureBuffer = undefined;
    const sig384 = try EcdsaP384.sign(
        &secret384,
        "memcheck ecdsa p384",
        &expected384,
        .deterministic,
    );
    classify(&secret384);
    var actual384: EcdsaP384.DerSignatureBuffer = undefined;
    const actual_sig384 = try EcdsaP384.sign(
        &secret384,
        "memcheck ecdsa p384",
        &actual384,
        .deterministic,
    );
    declassify(&secret384);
    try testing.expectEqualSlices(u8, sig384, actual_sig384);

    if (!fastp.p521Available()) return error.SkipZigTest;
    var secret521: [p521.scalar_length]u8 = @splat(0);
    secret521[p521.scalar_length - 1] = 1;
    var expected521: [p521.der_length_max]u8 = undefined;
    const sig521 = try p521.sign(
        &secret521,
        "memcheck ecdsa p521",
        &expected521,
        .deterministic,
    );
    classify(&secret521);
    var actual521: [p521.der_length_max]u8 = undefined;
    const actual_sig521 = try p521.sign(
        &secret521,
        "memcheck ecdsa p521",
        &actual521,
        .deterministic,
    );
    declassify(&secret521);
    try testing.expectEqualSlices(u8, sig521, actual_sig521);
}

// On x86_64 Valgrind's synthetic CPUID clears ADX, so the default test
// selects fastp's portable C field. Force the MULX and MULX|AVX2 CPU bits and
// reinitialize the curve states so the same classified signing runs through
// the assembly fields as well.
test "ct memcheck: native ECDSA P-384 and P-521 fastp assembly variants" {
    if (comptime builtin.cpu.arch != .x86_64) return error.SkipZigTest;
    if (comptime !fastp.compiled) return error.SkipZigTest;
    defer {
        fastp.setTestCpuBits(null);
        fastp.resetTestCurveState();
    }

    const EcdsaP384 = ecdsa.Ecdsa(crypto.ecc.P384, crypto.hash.sha2.Sha384);
    for ([_]u32{ 2, 2 | 32 }) |bits| {
        fastp.setTestCpuBits(bits);
        fastp.resetTestCurveState();

        var secret384: [48]u8 = @splat(0x37);
        secret384[0] = 0x19;
        var expected384: EcdsaP384.DerSignatureBuffer = undefined;
        const sig384 = try EcdsaP384.sign(
            &secret384,
            "memcheck ecdsa p384 asm",
            &expected384,
            .deterministic,
        );
        classify(&secret384);
        var actual384: EcdsaP384.DerSignatureBuffer = undefined;
        const actual_sig384 = try EcdsaP384.sign(
            &secret384,
            "memcheck ecdsa p384 asm",
            &actual384,
            .deterministic,
        );
        declassify(&secret384);
        try testing.expectEqualSlices(u8, sig384, actual_sig384);

        if (!fastp.p521Available()) return error.SkipZigTest;
        var secret521: [p521.scalar_length]u8 = @splat(0);
        secret521[p521.scalar_length - 1] = 1;
        var expected521: [p521.der_length_max]u8 = undefined;
        const sig521 = try p521.sign(
            &secret521,
            "memcheck ecdsa p521 asm",
            &expected521,
            .deterministic,
        );
        classify(&secret521);
        var actual521: [p521.der_length_max]u8 = undefined;
        const actual_sig521 = try p521.sign(
            &secret521,
            "memcheck ecdsa p521 asm",
            &actual521,
            .deterministic,
        );
        declassify(&secret521);
        try testing.expectEqualSlices(u8, sig521, actual_sig521);
    }
}

test "ct memcheck: native PEM AES-128-CBC and AES-256-CBC decrypt" {
    const iv: [16]u8 = @splat(0x11);
    const pt: [16]u8 = .{ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 4, 4, 4, 4 };
    var xored = pt;
    for (&xored, iv) |*b, v| b.* ^= v;

    var key128: [16]u8 = @splat(0x44);
    var ct128: [16]u8 = undefined;
    crypto.core.aes.Aes128.initEnc(key128).encrypt(&ct128, &xored);
    classify(&key128);
    var out128: [16]u8 = undefined;
    const len128 = try native_key_loader.decryptCbc(
        aes_ct.Aes128DecryptCtx,
        16,
        &key128,
        iv,
        &ct128,
        &out128,
    );
    declassify(&out128);
    try testing.expectEqual(@as(usize, 12), len128);
    try testing.expectEqualSlices(u8, pt[0..12], out128[0..len128]);

    var key256: [32]u8 = @splat(0x55);
    var ct256: [16]u8 = undefined;
    crypto.core.aes.Aes256.initEnc(key256).encrypt(&ct256, &xored);
    classify(&key256);
    var out256: [16]u8 = undefined;
    const len256 = try native_key_loader.decryptCbc(
        aes_ct.Aes256DecryptCtx,
        32,
        &key256,
        iv,
        &ct256,
        &out256,
    );
    declassify(&out256);
    try testing.expectEqual(@as(usize, 12), len256);
    try testing.expectEqualSlices(u8, pt[0..12], out256[0..len256]);
}

test "ct memcheck: native ML-DSA-44, ML-DSA-65, and ML-DSA-87 signing" {
    inline for (.{
        mldsa_native.MLDSA44,
        mldsa_native.MLDSA65,
        mldsa_native.MLDSA87,
    }) |M| {
        var seed: [32]u8 = @splat(0x42);
        var noise: [32]u8 = @splat(0x99);
        const pk = M.publicKeyFromSeed(&seed);
        var expected_sig: [M.signature_length]u8 = undefined;
        try M.signWithContext(&seed, "memcheck mldsa", "ctx", noise, &expected_sig);

        classify(&seed);
        classify(&noise);
        var actual_sig: [M.signature_length]u8 = undefined;
        try M.signWithContext(&seed, "memcheck mldsa", "ctx", noise, &actual_sig);
        try testing.expectEqualSlices(u8, &expected_sig, &actual_sig);
        try M.verifyWithContext(&pk, "memcheck mldsa", &actual_sig, "ctx");
    }
}
