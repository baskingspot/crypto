//! Backend primitive contract tests for native and linked libcrypto lanes.
//!
//! The same facade-direct known vectors run on every backend. Unsupported
//! P-curve, RSA, and libcrypto error-queue coverage lives in the companion
//! `libcrypto_primitive_tests.zig` file. Selected Wycheproof vectors are
//! included here, but this is not a full Wycheproof harness.
const std = @import("std");
const testing = std.testing;
const assert = std.debug.assert;

const backend = @import("../backend.zig");
const backend_native = @import("native.zig");
const types = @import("../types.zig");
const MldsaParameterSet = @import("../mldsa_parameters.zig").ParameterSet;
const fixtures = @import("fixtures");
const P256 = std.crypto.ecc.P256;
const P384 = std.crypto.ecc.P384;

const hex = fixtures.hex;

// ---------------------------------------------------------------------------
// X25519 — direct backend.x25519 facade
// ---------------------------------------------------------------------------

// RFC 7748 §5.2 — X25519 scalar multiplication test vector.
test "backend.x25519: RFC 7748 §5.2 shared secret" {
    const scalar: [32]u8 = hex(
        "a546e36bf0527c9d3b16154b82465edd62144c0ac1fc5a18506a2244ba449ac4",
    );
    const peer_pub: [32]u8 = hex(
        "e6db6867583030db3594c1a424b15f7c726624ec26b3353b10a903a6d0ab1c4c",
    );
    const want: [32]u8 = hex(
        "c3da55379de9c6908e94ea4df28d084f32eccf03491c71f754b4075577a28552",
    );

    var priv = try backend.x25519.privateKeyFromSecret(&scalar);
    defer backend.x25519.freeKey(&priv);
    var peer = try backend.x25519.publicKeyFromRaw(&peer_pub);
    defer backend.x25519.freeKey(&peer);

    var shared: [32]u8 = undefined;
    try backend.x25519.sharedSecretDerive(&priv, &peer, &shared);
    try testing.expectEqualSlices(u8, &want, &shared);
}

// RFC 7748 §6.1 — two parties derive the same shared secret.
test "backend.x25519: RFC 7748 §6.1 mutual key agreement" {
    const alice_secret: [32]u8 = hex(
        "77076d0a7318a57d3c16c17251b26645df4c2f87ebc0992ab177fba51db92c2a",
    );
    const bob_secret: [32]u8 = hex(
        "5dab087e624a8a4b79e17f8b83800ee66f3bb1292618b6fd1c2f8b27ff88e0eb",
    );
    const alice_expected_pub: [32]u8 = hex(
        "8520f0098930a754748b7ddcb43ef75a0dbf3a0d26381af4eba4a98eaa9b4e6a",
    );
    const bob_expected_pub: [32]u8 = hex(
        "de9edb7d7b7dc1b4d35b61c2ece435373f8343c85b78674dadfc7e146f882b4f",
    );
    const expected_shared: [32]u8 = hex(
        "4a5d9d5ba4ce2de1728e3bf480350f25e07e21c947d19e3376f09b3c1e161742",
    );

    var alice_priv = try backend.x25519.privateKeyFromSecret(&alice_secret);
    defer backend.x25519.freeKey(&alice_priv);
    const alice_pub = try backend.x25519.rawPublicKeyFromPrivate(&alice_priv);

    var bob_priv = try backend.x25519.privateKeyFromSecret(&bob_secret);
    defer backend.x25519.freeKey(&bob_priv);
    const bob_pub = try backend.x25519.rawPublicKeyFromPrivate(&bob_priv);

    try testing.expectEqualSlices(u8, &alice_expected_pub, &alice_pub);
    try testing.expectEqualSlices(u8, &bob_expected_pub, &bob_pub);

    var alice_peer = try backend.x25519.publicKeyFromRaw(&bob_pub);
    defer backend.x25519.freeKey(&alice_peer);
    var alice_shared: [32]u8 = undefined;
    try backend.x25519.sharedSecretDerive(&alice_priv, &alice_peer, &alice_shared);

    var bob_peer = try backend.x25519.publicKeyFromRaw(&alice_pub);
    defer backend.x25519.freeKey(&bob_peer);
    var bob_shared: [32]u8 = undefined;
    try backend.x25519.sharedSecretDerive(&bob_priv, &bob_peer, &bob_shared);

    try testing.expectEqualSlices(u8, &expected_shared, &alice_shared);
    try testing.expectEqualSlices(u8, &expected_shared, &bob_shared);
}

// ---------------------------------------------------------------------------
// Ed25519 — direct backend.sign facade
// ---------------------------------------------------------------------------

// RFC 8032 §7.1 TEST 1 — empty-message PureEdDSA known-answer vector.
test "backend.sign: Ed25519 matches RFC 8032 TEST 1" {
    if (!backend.supportsScheme(.ed25519)) return error.SkipZigTest;
    const seed: backend.sign.Ed25519Seed = hex(
        "9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60",
    );
    const expected_public: backend.sign.Ed25519PublicKey = hex(
        "d75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a",
    );
    const expected_signature: backend.sign.Ed25519SignatureBuffer = hex(
        "e5564300c360ac729086e2cc806e828a84877f1eb8e5d974d873e06522490155" ++
            "5fb8821590a33bacc61e39701cf9b46bd25bf5f0595bbe24655141438e7a100b",
    );

    var private_key = try backend.sign.privateKeyFromEd25519Seed(&seed);
    defer backend.sign.freeKey(&private_key);
    try testing.expectEqual(types.SignatureAlgorithm.ed25519, try backend.sign.keyScheme(private_key));
    const public_bytes = try backend.sign.ed25519RawPublicKeyFromPrivate(private_key);
    try testing.expectEqualSlices(u8, &expected_public, &public_bytes);

    var public_key = try backend.sign.publicKeyFromEd25519Raw(&public_bytes);
    defer backend.sign.freeKey(&public_key);
    // The general-purpose buffer is larger than Ed25519's fixed 64 bytes.
    var signature: backend.sign.SignatureBuffer = undefined;
    const signed = try backend.sign.sign(private_key, .ed25519, "", &signature, .random);
    try testing.expectEqualSlices(u8, &expected_signature, signed);
    try backend.sign.verify(private_key, .ed25519, "", signed);
    try backend.sign.verify(public_key, .ed25519, "", signed);

    var short: [backend.sign.ed25519_signature_len - 1]u8 = undefined;
    try testing.expectError(
        error.BufferTooShort,
        backend.sign.sign(private_key, .ed25519, "", &short, .random),
    );
    try testing.expectError(
        error.InvalidEncoding,
        backend.sign.verify(public_key, .ed25519, "", &short),
    );
}

// PureEdDSA is deterministic regardless of the ECDSA nonce-mode argument.
// Verification rejects both a changed message and a different valid key.
test "backend.sign: Ed25519 deterministic round-trip and rejection" {
    if (!backend.supportsScheme(.ed25519)) return error.SkipZigTest;
    const seed: backend.sign.Ed25519Seed = @splat(0x42);
    const other_seed: backend.sign.Ed25519Seed = @splat(0x24);
    const message = "deterministic Ed25519 facade round-trip";

    var private_key = try backend.sign.privateKeyFromEd25519Seed(&seed);
    defer backend.sign.freeKey(&private_key);
    const public_bytes = try backend.sign.ed25519RawPublicKeyFromPrivate(private_key);
    var public_key = try backend.sign.publicKeyFromEd25519Raw(&public_bytes);
    defer backend.sign.freeKey(&public_key);

    var first_buf: backend.sign.Ed25519SignatureBuffer = undefined;
    var second_buf: backend.sign.Ed25519SignatureBuffer = undefined;
    const first = try backend.sign.sign(private_key, .ed25519, message, &first_buf, .random);
    const second = try backend.sign.sign(
        private_key,
        .ed25519,
        message,
        &second_buf,
        .deterministic,
    );
    try testing.expectEqualSlices(u8, first, second);
    try backend.sign.verify(public_key, .ed25519, message, first);
    try testing.expectError(
        error.SignatureVerificationFailed,
        backend.sign.verify(public_key, .ed25519, "wrong message", first),
    );

    var other_private = try backend.sign.privateKeyFromEd25519Seed(&other_seed);
    defer backend.sign.freeKey(&other_private);
    const other_bytes = try backend.sign.ed25519RawPublicKeyFromPrivate(other_private);
    var other_public = try backend.sign.publicKeyFromEd25519Raw(&other_bytes);
    defer backend.sign.freeKey(&other_public);
    try testing.expectError(
        error.SignatureVerificationFailed,
        backend.sign.verify(other_public, .ed25519, message, first),
    );
}

// RFC 8410 §3 and §7 — the existing PKCS#8 loaders remain valid signing-key
// entry points, and PEM and DER produce the same raw public key.
test "backend.sign: Ed25519 PKCS8 PEM and DER sign and verify" {
    if (!backend.supportsScheme(.ed25519)) return error.SkipZigTest;
    var pem_key = try backend.sign.privateKeyFromPem(fixtures.ed25519_key_pem);
    defer backend.sign.freeKey(&pem_key);
    var der_key = try backend.sign.privateKeyFromDer(&fixtures.native_ed25519_pkcs8_der);
    defer backend.sign.freeKey(&der_key);
    try testing.expectEqual(types.SignatureAlgorithm.ed25519, try backend.sign.keyScheme(pem_key));
    try testing.expectEqual(types.SignatureAlgorithm.ed25519, try backend.sign.keyScheme(der_key));

    const pem_public = try backend.sign.ed25519RawPublicKeyFromPrivate(pem_key);
    const der_public = try backend.sign.ed25519RawPublicKeyFromPrivate(der_key);
    try testing.expectEqualSlices(u8, &pem_public, &der_public);
    var public_key = try backend.sign.publicKeyFromEd25519Raw(&der_public);
    defer backend.sign.freeKey(&public_key);

    const message = "Ed25519 PKCS8 loader";
    var signature: backend.sign.Ed25519SignatureBuffer = undefined;
    const signed = try backend.sign.sign(pem_key, .ed25519, message, &signature, .random);
    try backend.sign.verify(der_key, .ed25519, message, signed);
    try backend.sign.verify(public_key, .ed25519, message, signed);
}

// RFC 6979 A.2.5 — P-256/SHA-256, message "sample". The in-tree
// deterministic signer must reproduce the RFC's r and s.
test "backend.ecdsa: RFC 6979 A.2.5 P-256/SHA-256 deterministic signature" {
    const E = @import("../ecdsa.zig").Ecdsa(P256, std.crypto.hash.sha2.Sha256);
    const Scheme = std.crypto.sign.ecdsa.Ecdsa(P256, std.crypto.hash.sha2.Sha256);
    const secret: [32]u8 = hex(
        "c9afa9d845ba75166b5c215767b1d6934e50c3db36e89b127b8a622b120f6721",
    );
    const expected_r: [32]u8 = hex(
        "efd48b2aacb6a8fd1140dd9cd45e81d69d2c877b56aaf991c34d0ea84eaf3716",
    );
    const expected_s: [32]u8 = hex(
        "f7cb1c942d657c41d436c7a1b6e29f65f3e900dbb9aff4064dc4ab2f843acda8",
    );

    var out: [Scheme.Signature.der_encoded_length_max]u8 = undefined;
    const der = try E.sign(&secret, "sample", &out, .deterministic);
    const signature = try Scheme.Signature.fromDer(der);
    try testing.expectEqualSlices(u8, &expected_r, &signature.r);
    try testing.expectEqualSlices(u8, &expected_s, &signature.s);
}

// Wycheproof v1 (google-wycheproof 0.9rc5) — X25519 tcId 1, normal case,
// exercised directly through the backend facade.
test "backend.x25519: Wycheproof tcId 1 shared secret" {
    const scalar: [32]u8 = hex(
        "c8a9d5a91091ad851c668b0736c1c9a02936c0d3ad62670858088047ba057475",
    );
    const peer_pub: [32]u8 = hex(
        "504a36999f489cd2fdbc08baff3d88fa00569ba986cba22548ffde80f9806829",
    );
    const want: [32]u8 = hex(
        "436a2c040cf45fea9b29a0cb81b1f41458f863d0d61b453d0a982720d6d61320",
    );

    var priv = try backend.x25519.privateKeyFromSecret(&scalar);
    defer backend.x25519.freeKey(&priv);
    var peer = try backend.x25519.publicKeyFromRaw(&peer_pub);
    defer backend.x25519.freeKey(&peer);

    var shared: [32]u8 = undefined;
    try backend.x25519.sharedSecretDerive(&priv, &peer, &shared);
    try testing.expectEqualSlices(u8, &want, &shared);
}

// RFC 7748 §6.1 / Wycheproof low-order public keys — all-zero shared secret
// indicates a low-order peer public key and must be rejected by the backend facade.
test "backend.x25519: all-zero public key is rejected (IdentityElement)" {
    const scalar: [32]u8 = hex(
        "a546e36bf0527c9d3b16154b82465edd62144c0ac1fc5a18506a2244ba449ac4",
    );
    const zero_pub: [32]u8 = @splat(0);

    var priv = try backend.x25519.privateKeyFromSecret(&scalar);
    defer backend.x25519.freeKey(&priv);
    var peer = try backend.x25519.publicKeyFromRaw(&zero_pub);
    defer backend.x25519.freeKey(&peer);

    var shared: [32]u8 = undefined;
    try testing.expectError(
        error.IdentityElement,
        backend.x25519.sharedSecretDerive(&priv, &peer, &shared),
    );
}

// RFC 7748 §6.1 — a small-order twist public key produces all-zero output.
test "backend.x25519: small-order public key is rejected (IdentityElement)" {
    const scalar: [32]u8 = hex(
        "a546e36bf0527c9d3b16154b82465edd62144c0ac1fc5a18506a2244ba449ac4",
    );
    const small_order_pub: [32]u8 = hex(
        "0100000000000000000000000000000000000000000000000000000000000000",
    );

    var priv = try backend.x25519.privateKeyFromSecret(&scalar);
    defer backend.x25519.freeKey(&priv);
    var peer = try backend.x25519.publicKeyFromRaw(&small_order_pub);
    defer backend.x25519.freeKey(&peer);

    var shared: [32]u8 = undefined;
    try testing.expectError(
        error.IdentityElement,
        backend.x25519.sharedSecretDerive(&priv, &peer, &shared),
    );
}

// RFC 8446 §4.4.2 and §4.4.3 — a native P-256 scalar pairs only with the
// certificate carrying its SEC1 public key. Mismatches are independent of DER
// validity, and trailing bytes do not describe one CertificateEntry.
test "backend.native: P-256 certificate key pairing accepts a match and rejects a mismatch" {
    var key = try backend_native.privateKeyFromP256Scalar(&fixtures.server_ecdsa_scalar);
    defer backend_native.freeEcKey(&key);
    try testing.expect(try backend_native.privateKeyPairsWithCertificate(
        key,
        &fixtures.server_ecdsa_cert_der,
    ));
    try testing.expect(!try backend_native.privateKeyPairsWithCertificate(
        key,
        &fixtures.client_ecdsa_cert_der,
    ));
    try testing.expect(!try backend_native.privateKeyPairsWithCertificate(
        key,
        &fixtures.rsa_pss_cert_der,
    ));
    try testing.expectError(
        error.InvalidEncoding,
        backend_native.privateKeyPairsWithCertificate(key, "garbage"),
    );
    const trailing = fixtures.server_ecdsa_cert_der ++ [_]u8{0};
    try testing.expectError(
        error.InvalidEncoding,
        backend_native.privateKeyPairsWithCertificate(key, &trailing),
    );
}

test "backend.native: malformed certificate DER is rejected without a panic" {
    var key = try backend_native.privateKeyFromP256Scalar(&fixtures.server_ecdsa_scalar);
    defer backend_native.freeEcKey(&key);

    const malformed = [_][]const u8{
        "", // Missing the outer identifier and length.
        "\x30", // Missing the outer length.
        "\x30\x84", // Truncated four-octet long-form length.
        "\x30\x02\x30\x00", // Empty tbsCertificate and missing outer fields.
        "\x30\x0a\x30\x03\x02\x02\x01\x30\x00\x03\x01\x00", // Truncated serial.
        "\x30\x80", // Indefinite length is not DER.
    };
    for (malformed) |der| {
        try testing.expectError(
            error.InvalidEncoding,
            backend_native.privateKeyPairsWithCertificate(key, der),
        );
    }
}

test "backend.native: P-384 and Ed25519 certificate key pairing" {
    const p384_spki = [_]u8{
        0x30, 0x76, 0x30, 0x10, 0x06, 0x07, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x02,
        0x01, 0x06, 0x05, 0x2b, 0x81, 0x04, 0x00, 0x22, 0x03, 0x62, 0x00, 0x04,
        0xff, 0x26, 0x3d, 0xb6, 0x34, 0xfe, 0xe3, 0x5e, 0x17, 0xd3, 0xfc, 0x7c,
        0xb0, 0x74, 0xf3, 0xd0, 0x89, 0x58, 0x02, 0x14, 0xba, 0xe5, 0x2c, 0x7c,
        0xaa, 0x5a, 0x4e, 0xb6, 0x1e, 0x53, 0x08, 0x16, 0x17, 0xe6, 0x9a, 0x2c,
        0x21, 0x27, 0x8d, 0x6b, 0xba, 0x5b, 0x87, 0xb2, 0x32, 0x6a, 0xfa, 0x8e,
        0xfb, 0x66, 0x46, 0xf9, 0xb7, 0x8b, 0x34, 0x01, 0xcd, 0x30, 0x3a, 0xe9,
        0xfe, 0x92, 0xbf, 0x0b, 0x5a, 0xc5, 0x55, 0x45, 0x24, 0x19, 0x55, 0x2f,
        0x4e, 0x79, 0xc9, 0xcd, 0x33, 0x5e, 0x41, 0x10, 0x91, 0x6c, 0xba, 0xac,
        0xf1, 0xca, 0x96, 0x17, 0xd9, 0x29, 0x7e, 0xea, 0x5f, 0x9c, 0x5c, 0x28,
    };
    const p384_cert = [_]u8{
        0x30, 0x81, 0xc2, 0x30, 0x81, 0xb0, 0xa0, 0x03, 0x02, 0x01, 0x02, 0x02,
        0x01, 0x01, 0x30, 0x0a, 0x06, 0x08, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x04,
        0x03, 0x03, 0x30, 0x00, 0x30, 0x1e, 0x17, 0x0d, 0x32, 0x36, 0x30, 0x31,
        0x30, 0x31, 0x30, 0x30, 0x30, 0x30, 0x30, 0x30, 0x5a, 0x17, 0x0d, 0x33,
        0x36, 0x30, 0x31, 0x30, 0x31, 0x30, 0x30, 0x30, 0x30, 0x30, 0x30, 0x5a,
        0x30, 0x00,
    } ++ p384_spki ++ [_]u8{
        0x30, 0x0a, 0x06, 0x08, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x04, 0x03, 0x03,
        0x03, 0x01, 0x00,
    };
    const ed25519_spki = [_]u8{
        0x30, 0x2a, 0x30, 0x05, 0x06, 0x03, 0x2b, 0x65, 0x70, 0x03, 0x21, 0x00,
        0xa4, 0xe2, 0x4c, 0x39, 0x20, 0x41, 0x5f, 0x0d, 0x0f, 0x86, 0xd2, 0x09,
        0x14, 0xd4, 0x5a, 0x55, 0x3f, 0xca, 0x73, 0xb6, 0x8d, 0xe5, 0x38, 0xb0,
        0x52, 0x88, 0xcd, 0x43, 0xdc, 0x33, 0x8c, 0x54,
    };
    const ed25519_cert = [_]u8{
        0x30, 0x6b, 0x30, 0x5f, 0xa0, 0x03, 0x02, 0x01, 0x02, 0x02, 0x01, 0x01,
        0x30, 0x05, 0x06, 0x03, 0x2b, 0x65, 0x70, 0x30, 0x00, 0x30, 0x1e, 0x17,
        0x0d, 0x32, 0x36, 0x30, 0x31, 0x30, 0x31, 0x30, 0x30, 0x30, 0x30, 0x30,
        0x30, 0x5a, 0x17, 0x0d, 0x33, 0x36, 0x30, 0x31, 0x30, 0x31, 0x30, 0x30,
        0x30, 0x30, 0x30, 0x30, 0x5a, 0x30, 0x00,
    } ++ ed25519_spki ++ [_]u8{
        0x30, 0x05, 0x06, 0x03, 0x2b, 0x65, 0x70, 0x03, 0x01, 0x00,
    };

    var p384 = try backend_native.privateKeyFromDer(&fixtures.native_p384_pkcs8_der);
    defer backend_native.freeEcKey(&p384);
    try testing.expect(try backend_native.privateKeyPairsWithCertificate(p384, &p384_cert));
    try testing.expect(!try backend_native.privateKeyPairsWithCertificate(p384, &ed25519_cert));

    var ed25519 = try backend_native.privateKeyFromDer(&fixtures.native_ed25519_pkcs8_der);
    defer backend_native.freeEcKey(&ed25519);
    try testing.expect(try backend_native.privateKeyPairsWithCertificate(ed25519, &ed25519_cert));
    try testing.expect(!try backend_native.privateKeyPairsWithCertificate(ed25519, &p384_cert));
}

// ---------------------------------------------------------------------------
// AEAD — direct backend.aead facade for every advertised cipher suite
// ---------------------------------------------------------------------------

// RFC 8446 §5.2 — TLS 1.3 record protection uses AEAD with a 16-byte tag and
// 12-byte nonce. The backend must encrypt/decrypt consistently for every
// AEAD algorithm available through `backend.supportsAlg`.
test "backend.aead: round-trip for every advertised cipher suite" {
    inline for (types.aead_algorithms) |suite| {
        if (comptime !backend.supportsAlg(suite)) continue;
        const key_bytes: [suite.keyLen()]u8 = @splat(0xab);
        const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
        const ad = "tls-record-header";
        const plaintext = "backend-aead-contract";

        var ctx: backend.aead.Context = try backend.aead.init(suite, &key_bytes);
        defer backend.aead.deinit(&ctx);

        var ciphertext: [plaintext.len]u8 = undefined;
        var tag: [backend.aead.tag_len]u8 = undefined;
        try backend.aead.encrypt(&ctx, &ciphertext, &tag, plaintext, ad, &nonce);

        var decrypted: [plaintext.len]u8 = undefined;
        try backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, ad, &nonce);
        try testing.expectEqualSlices(u8, plaintext, &decrypted);
    }
}

// RFC 8446 §5.2 — AEAD must reject tag corruption for every advertised suite.
test "backend.aead: tag corruption is rejected for every advertised cipher suite" {
    inline for (types.aead_algorithms) |suite| {
        if (comptime !backend.supportsAlg(suite)) continue;
        const key_bytes: [suite.keyLen()]u8 = @splat(0xab);
        const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
        const ad = "tls-record-header";
        const plaintext = "backend-aead-contract";

        var ctx: backend.aead.Context = try backend.aead.init(suite, &key_bytes);
        defer backend.aead.deinit(&ctx);

        var ciphertext: [plaintext.len]u8 = undefined;
        var tag: [backend.aead.tag_len]u8 = undefined;
        try backend.aead.encrypt(&ctx, &ciphertext, &tag, plaintext, ad, &nonce);

        tag[0] ^= 0xff;
        var decrypted: [plaintext.len]u8 = undefined;
        try testing.expectError(
            error.AuthenticationFailed,
            backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, ad, &nonce),
        );
    }
}

// RFC 8446 §5.2 — AEAD must reject ciphertext corruption for every advertised suite.
test "backend.aead: ciphertext corruption is rejected for every advertised cipher suite" {
    inline for (types.aead_algorithms) |suite| {
        if (comptime !backend.supportsAlg(suite)) continue;
        const key_bytes: [suite.keyLen()]u8 = @splat(0xab);
        const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
        const ad = "tls-record-header";
        const plaintext = "backend-aead-contract";

        var ctx: backend.aead.Context = try backend.aead.init(suite, &key_bytes);
        defer backend.aead.deinit(&ctx);

        var ciphertext: [plaintext.len]u8 = undefined;
        var tag: [backend.aead.tag_len]u8 = undefined;
        try backend.aead.encrypt(&ctx, &ciphertext, &tag, plaintext, ad, &nonce);

        ciphertext[0] ^= 0xff;
        var decrypted: [plaintext.len]u8 = undefined;
        try testing.expectError(
            error.AuthenticationFailed,
            backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, ad, &nonce),
        );
    }
}

const aead_test_key: [16]u8 = @splat(0xab);
const aead_test_ad = "tls-record-header";

fn aeadTestContext(key: *const [16]u8) backend.aead.Error!backend.aead.Context {
    return backend.aead.init(.aes_128_gcm, key);
}

fn aeadTestEncrypt(
    ciphertext: []u8,
    tag: *[backend.aead.tag_len]u8,
    plaintext: []const u8,
) !void {
    const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
    var ctx = try aeadTestContext(&aead_test_key);
    defer backend.aead.deinit(&ctx);
    try backend.aead.encrypt(&ctx, ciphertext, tag, plaintext, aead_test_ad, &nonce);
}

fn expectZeroBytes(bytes: []const u8) !void {
    for (bytes) |byte| try testing.expectEqual(@as(u8, 0), byte);
}

// RFC 8446 §5.2 — exact in-place decryption is a supported record-buffer shape.
test "backend.aead: in-place decrypt succeeds" {
    const source = "backend-aead-in-place";
    const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
    var buf: [source.len]u8 = undefined;
    var tag: [backend.aead.tag_len]u8 = undefined;
    try aeadTestEncrypt(&buf, &tag, source);

    var ctx = try aeadTestContext(&aead_test_key);
    defer backend.aead.deinit(&ctx);
    try backend.aead.decrypt(&ctx, &buf, &buf, &tag, aead_test_ad, &nonce);
    try testing.expectEqualSlices(u8, source, &buf);
}

// RFC 8446 §5.2 — ciphertext corruption fails and clears the whole output.
test "backend.aead: flipped ciphertext byte fails and zeros the output" {
    const source = "backend-aead-ciphertext";
    const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
    var ciphertext: [source.len]u8 = undefined;
    var tag: [backend.aead.tag_len]u8 = undefined;
    try aeadTestEncrypt(&ciphertext, &tag, source);
    ciphertext[source.len - 1] ^= 0x80;

    var ctx = try aeadTestContext(&aead_test_key);
    defer backend.aead.deinit(&ctx);
    var decrypted: [source.len]u8 = @splat(0xa5);
    try testing.expectError(
        error.AuthenticationFailed,
        backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, aead_test_ad, &nonce),
    );
    try expectZeroBytes(&decrypted);
}

// RFC 8446 §5.2 — associated data is authenticated and failure clears the output.
test "backend.aead: wrong AAD fails and zeros the output" {
    const source = "backend-aead-wrong-aad";
    const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
    var ciphertext: [source.len]u8 = undefined;
    var tag: [backend.aead.tag_len]u8 = undefined;
    try aeadTestEncrypt(&ciphertext, &tag, source);

    var ctx = try aeadTestContext(&aead_test_key);
    defer backend.aead.deinit(&ctx);
    var decrypted: [source.len]u8 = @splat(0xa5);
    try testing.expectError(
        error.AuthenticationFailed,
        backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, "TLS-RECORD-HEADER", &nonce),
    );
    try expectZeroBytes(&decrypted);
}

// RFC 8446 §5.2 — the traffic key authenticates the record and failure clears output.
test "backend.aead: wrong key fails and zeros the output" {
    const source = "backend-aead-wrong-key";
    const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
    const wrong_key: [16]u8 = @splat(0xac);
    var ciphertext: [source.len]u8 = undefined;
    var tag: [backend.aead.tag_len]u8 = undefined;
    try aeadTestEncrypt(&ciphertext, &tag, source);

    var ctx = try aeadTestContext(&wrong_key);
    defer backend.aead.deinit(&ctx);
    var decrypted: [source.len]u8 = @splat(0xa5);
    try testing.expectError(
        error.AuthenticationFailed,
        backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, aead_test_ad, &nonce),
    );
    try expectZeroBytes(&decrypted);
}

// Exact in-place operation is valid, but a shifted overlapping slice is an argument error.
test "backend.aead: partial input and output overlap is rejected" {
    const source = "backend-aead-overlap";
    const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
    var storage: [source.len + 1]u8 = @splat(0xa5);
    var tag: [backend.aead.tag_len]u8 = undefined;
    try aeadTestEncrypt(storage[0..source.len], &tag, source);
    const before = storage;

    var ctx = try aeadTestContext(&aead_test_key);
    defer backend.aead.deinit(&ctx);
    try testing.expectError(
        error.InputAliasesOutput,
        backend.aead.decrypt(
            &ctx,
            storage[1..],
            storage[0..source.len],
            &tag,
            aead_test_ad,
            &nonce,
        ),
    );
    try testing.expectEqualSlices(u8, &before, &storage);
}

// Wycheproof v1 (google-wycheproof 0.9rc5) — AES-128-GCM tcId 2, exercised
// directly through the backend facade with tag corruption rejection.
test "backend.aead: Wycheproof AES-128-GCM tcId 2" {
    const key: [16]u8 = hex("5b9604fe14eadba931b0ccf34843dab9");
    const nonce: [12]u8 = hex("921d2507fa8007b7bd067d34");
    const ad = hex("00112233445566778899aabbccddeeff");
    const plaintext = hex("001d0c231287c1182784554ca3a21908");
    const expected_ct = hex("49d8b9783e911913d87094d1f63cc765");
    const expected_tag = hex("1e348ba07cca2cf04c618cb4d43a5b92");

    var ctx: backend.aead.Context = try backend.aead.init(.aes_128_gcm, &key);
    defer backend.aead.deinit(&ctx);

    var ciphertext: [plaintext.len]u8 = undefined;
    var tag: [backend.aead.tag_len]u8 = undefined;
    try backend.aead.encrypt(&ctx, &ciphertext, &tag, &plaintext, &ad, &nonce);
    try testing.expectEqualSlices(u8, &expected_ct, &ciphertext);
    try testing.expectEqualSlices(u8, &expected_tag, &tag);

    var decrypted: [plaintext.len]u8 = undefined;
    try backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, &ad, &nonce);
    try testing.expectEqualSlices(u8, &plaintext, &decrypted);

    tag[0] ^= 1;
    try testing.expectError(
        error.AuthenticationFailed,
        backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, &ad, &nonce),
    );
}

// Wycheproof v1 (google-wycheproof 0.9rc5) — AES-256-GCM non-empty AAD
// boundary vector, exercised directly through the backend facade.
test "backend.aead: Wycheproof AES-256-GCM AAD boundary" {
    const key: [32]u8 = hex(
        "000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f",
    );
    const nonce: [12]u8 = hex("000102030405060708090a0b");
    const ad = hex("00112233445566778899aabbccddeeff");
    const plaintext = hex("001d0c231287c1182784554ca3a21908");
    const expected_ct = hex("471fda38d7620303aac5c2c7124b6165");
    const expected_tag = hex("01af015e2daf8b415dc2027e8d51aa80");

    var ctx: backend.aead.Context = try backend.aead.init(.aes_256_gcm, &key);
    defer backend.aead.deinit(&ctx);

    var ciphertext: [plaintext.len]u8 = undefined;
    var tag: [backend.aead.tag_len]u8 = undefined;
    try backend.aead.encrypt(&ctx, &ciphertext, &tag, &plaintext, &ad, &nonce);
    try testing.expectEqualSlices(u8, &expected_ct, &ciphertext);
    try testing.expectEqualSlices(u8, &expected_tag, &tag);

    var decrypted: [plaintext.len]u8 = undefined;
    try backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, &ad, &nonce);
    try testing.expectEqualSlices(u8, &plaintext, &decrypted);

    tag[0] ^= 1;
    try testing.expectError(
        error.AuthenticationFailed,
        backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, &ad, &nonce),
    );
}

// Wycheproof v1 (google-wycheproof 0.9rc5) — ChaCha20-Poly1305 non-empty AAD
// boundary vector, exercised directly through the backend facade.
test "backend.aead: Wycheproof ChaCha20-Poly1305 AAD boundary" {
    const key: [32]u8 = hex(
        "cc56b680552eb75008f5484b4cb803fa5063ebd6eab91f6ab6aef4916a766273",
    );
    const nonce: [12]u8 = hex("99e23ec48985bccdeeab60f1");
    const ad = hex("00112233445566778899aabbccddeeff");
    const plaintext = hex("2a");
    const expected_ct = hex("3a");
    const expected_tag = hex("d7d9204f3da54c5438a2454128a7438e");

    var ctx: backend.aead.Context = try backend.aead.init(.chacha20_poly1305, &key);
    defer backend.aead.deinit(&ctx);

    var ciphertext: [plaintext.len]u8 = undefined;
    var tag: [backend.aead.tag_len]u8 = undefined;
    try backend.aead.encrypt(&ctx, &ciphertext, &tag, &plaintext, &ad, &nonce);
    try testing.expectEqualSlices(u8, &expected_ct, &ciphertext);
    try testing.expectEqualSlices(u8, &expected_tag, &tag);

    var decrypted: [plaintext.len]u8 = undefined;
    try backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, &ad, &nonce);
    try testing.expectEqualSlices(u8, &plaintext, &decrypted);

    tag[15] ^= 1;
    try testing.expectError(
        error.AuthenticationFailed,
        backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, &ad, &nonce),
    );
}

// RFC 8439 §2.8.2 — ChaCha20-Poly1305 known-answer vector through the backend facade.
test "backend.aead: ChaCha20-Poly1305 RFC 8439 §2.8.2 known-answer vector" {
    const key: [32]u8 = hex(
        "808182838485868788898a8b8c8d8e8f909192939495969798999a9b9c9d9e9f",
    );
    const nonce: [12]u8 = hex("070000004041424344454647");
    const ad = hex("50515253c0c1c2c3c4c5c6c7");
    const plaintext = hex(
        "4c616469657320616e642047656e746c656d656e206f662074686520636c61737320" ++
            "6f66202739393a204966204920636f756c64206f6666657220796f75206f6e6c7920" ++
            "6f6e652074697020666f7220746865206675747572652c2073756e73637265656e20" ++
            "776f756c642062652069742e",
    );
    const expected_ct = hex(
        "d31a8d34648e60db7b86afbc53ef7ec2a4aded51296e08fea9e2b5a736ee62d" ++
            "63dbea45e8ca9671282fafb69da92728b1a71de0a9e060b2905d6a5b67ecd3b" ++
            "3692ddbd7f2d778b8c9803aee328091b58fab324e4fad675945585808b4831" ++
            "d7bc3ff4def08e4b7a9de576d26586cec64b6116",
    );
    const expected_tag = hex("1ae10b594f09e26a7e902ecbd0600691");

    var ctx: backend.aead.Context = try backend.aead.init(
        .chacha20_poly1305,
        &key,
    );
    defer backend.aead.deinit(&ctx);

    var ciphertext: [plaintext.len]u8 = undefined;
    var tag: [backend.aead.tag_len]u8 = undefined;
    try backend.aead.encrypt(&ctx, &ciphertext, &tag, &plaintext, &ad, &nonce);
    try testing.expectEqualSlices(u8, &expected_ct, &ciphertext);
    try testing.expectEqualSlices(u8, &expected_tag, &tag);

    var decrypted: [plaintext.len]u8 = undefined;
    try backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, &ad, &nonce);
    try testing.expectEqualSlices(u8, &plaintext, &decrypted);
}

// RFC 7748 §5.2 — with libcrypto active, the native X25519 implementation
// derives the same shared secret through the same boundary as the linked path.
test "backend.native differential: X25519 shared secret matches libcrypto" {
    if (comptime backend.native_selected) return error.SkipZigTest;
    const scalar: [32]u8 = hex(
        "a546e36bf0527c9d3b16154b82465edd62144c0ac1fc5a18506a2244ba449ac4",
    );
    const peer_pub: [32]u8 = hex(
        "e6db6867583030db3594c1a424b15f7c726624ec26b3353b10a903a6d0ab1c4c",
    );

    var native_priv = try backend_native.privateKeyFromSecret(&scalar);
    defer backend_native.x25519FreeKey(&native_priv);
    var native_peer = try backend_native.publicKeyFromRaw(&peer_pub);
    defer backend_native.x25519FreeKey(&native_peer);
    var native_secret: [32]u8 = undefined;
    try backend_native.sharedSecretDerive(&native_priv, &native_peer, &native_secret);

    var linked_priv = try backend.x25519.privateKeyFromSecret(&scalar);
    defer backend.x25519.freeKey(&linked_priv);
    var linked_peer = try backend.x25519.publicKeyFromRaw(&peer_pub);
    defer backend.x25519.freeKey(&linked_peer);
    var linked_secret: [32]u8 = undefined;
    try backend.x25519.sharedSecretDerive(&linked_priv, &linked_peer, &linked_secret);
    try testing.expectEqualSlices(u8, &linked_secret, &native_secret);
}

// Wycheproof v1 (google-wycheproof 0.9rc5), ecdh_secp256r1_test.json.
// Exercise the native nistz path directly, including shared secrets with
// leading zero words and the field-special values in tcId 3-6.
test "backend.native: P-256 Wycheproof ECDH vectors" {
    const Vector = struct {
        private: [32]u8,
        public: [65]u8,
        shared: [32]u8,
    };
    const vectors = [_]Vector{
        .{ // tcId 1, normal case.
            .private = hex("0612465c89a023ab17855b0a6bcebfd3febb53aef84138647b5352e02c10c346"),
            .public = hex(
                "0462d5bd3372af75fe85a040715d0f502428e07046868b0bfdfa61d731afe44f26" ++
                    "ac333a93a9e70a81cd5a95b5bf8d13990eb741c8c38872b4a07d275a014e30cf",
            ),
            .shared = hex("53020d908b0219328b658b525f26780e3ae12bcd952bb25a93bc0895e1714285"),
        },
        .{ // tcId 3, all-zero shared secret.
            .private = hex("0a0d622a47e48f6bc1038ace438c6f528aa00ad2bd1da5f13ee46bf5f633d71a"),
            .public = hex(
                "0458fd4168a87795603e2b04390285bdca6e57de6027fe211dd9d25e2212d29e62" ++
                    "080d36bd224d7405509295eed02a17150e03b314f96da37445b0d1d29377d12c",
            ),
            .shared = @splat(0),
        },
        .{ // tcId 4, low half is all ones.
            .private = hex("0a0d622a47e48f6bc1038ace438c6f528aa00ad2bd1da5f13ee46bf5f633d71a"),
            .public = hex(
                "040f6d20c04261ecc3e92846acad48dc8ec5ee35ae0883f0d2ea71216906ee1c47" ++
                    "c042689a996dd12830ae459382e94aac56b717af2e2080215f9e41949b1f52be",
            ),
            .shared = hex("00000000000000000000000000000000ffffffffffffffffffffffffffffffff"),
        },
        .{ // tcId 5, field-special shared secret.
            .private = hex("0a0d622a47e48f6bc1038ace438c6f528aa00ad2bd1da5f13ee46bf5f633d71a"),
            .public = hex(
                "0400c7defeb1a16236738e9a1123ba621bc8e9a3f2485b3f8ffde7f9ce98f5a8a1" ++
                    "cb338c3912b1792f60c2b06ec5231e2d84b0e596e9b76d419ce105ece3791dbc",
            ),
            .shared = hex("0000000000000000ffffffffffffffff00000000000000010000000000000001"),
        },
        .{ // tcId 6, alternating field words.
            .private = hex("0a0d622a47e48f6bc1038ace438c6f528aa00ad2bd1da5f13ee46bf5f633d71a"),
            .public = hex(
                "04e9b98fb2c0ac045f8c76125ffd99eb8a5157be1d7db3e85d655ec1d8210288cf" ++
                    "218df24fd2c2746be59df41262ef3a97d986744b2836748a7486230a319ffec0",
            ),
            .shared = hex("00000000ffffffff00000000ffffffff00000000ffffffff0000000100000000"),
        },
    };

    for (&vectors) |*vector| {
        var ours = try backend_native.p256EcdhKeyFromSecret(&vector.private);
        defer backend_native.freeEcKey(&ours);
        var peer = try backend_native.p256PublicKeyFromRaw(&vector.public);
        defer backend_native.freeEcKey(&peer);
        var shared: [32]u8 = undefined;
        try backend_native.p256SharedSecretDerive(ours, peer, &shared);
        try testing.expectEqualSlices(u8, &vector.shared, &shared);
    }
}

// SEC 1 §2.3.3 and §2.3.4 — std retains parsing and validation in front of
// nistz. Neither an off-curve point nor the SEC1 identity encoding reaches the
// multiplication driver.
test "backend.native: P-256 ECDH rejects off-curve and identity points" {
    const scalar: [32]u8 = hex(
        "0612465c89a023ab17855b0a6bcebfd3febb53aef84138647b5352e02c10c346",
    );
    var ours = try backend_native.p256EcdhKeyFromSecret(&scalar);
    defer backend_native.freeEcKey(&ours);

    var off_curve: [65]u8 = @splat(0);
    off_curve[0] = 0x04;
    off_curve[32] = 1;
    const identity: [65]u8 = @splat(0);
    for ([_]*const [65]u8{ &off_curve, &identity }) |invalid| {
        try testing.expectError(
            error.IdentityElement,
            backend_native.p256PublicKeyFromRaw(invalid),
        );
        const peer: backend_native.pkey = .{ .p256_public = invalid.* };
        var shared: [32]u8 = undefined;
        try testing.expectError(
            error.IdentityElement,
            backend_native.p256SharedSecretDerive(ours, peer, &shared),
        );
    }
}

fn nativeEcPrivate(
    comptime Curve: type,
    secret: *const [Curve.scalar.encoded_length]u8,
) backend_native.Error!backend_native.pkey {
    return if (comptime Curve == P256)
        backend_native.p256PrivateKeyFromSecret(secret)
    else
        backend_native.p384PrivateKeyFromSecret(secret);
}

fn nativeEcPublic(
    comptime Curve: type,
    secret: *const [Curve.scalar.encoded_length]u8,
) backend_native.Error![1 + 2 * Curve.Fe.encoded_length]u8 {
    if (comptime Curve == P256) return backend_native.p256PublicFromSecret(secret);
    var key = try backend_native.p384PrivateKeyFromSecret(secret);
    defer backend_native.freeEcKey(&key);
    return backend_native.p384RawPublicKeyFromPrivate(key);
}

fn nativeEcPeer(
    comptime Curve: type,
    public_key: *const [1 + 2 * Curve.Fe.encoded_length]u8,
) backend_native.Error!backend_native.pkey {
    return if (comptime Curve == P256)
        backend_native.p256PublicKeyFromRaw(public_key)
    else
        backend_native.p384PublicKeyFromRaw(public_key);
}

fn nativeEcShared(
    comptime Curve: type,
    ours: backend_native.pkey,
    peer: backend_native.pkey,
    out: *[Curve.Fe.encoded_length]u8,
) backend_native.Error!void {
    return if (comptime Curve == P256)
        backend_native.p256SharedSecretDerive(ours, peer, out)
    else
        backend_native.p384SharedSecretDerive(ours, peer, out);
}

fn expectNativeEcdhPair(
    comptime Curve: type,
    a_secret: *const [Curve.scalar.encoded_length]u8,
    b_secret: *const [Curve.scalar.encoded_length]u8,
) !void {
    const Linked = if (comptime Curve == P256) backend.p256 else backend.p384;
    var linked_a = try Linked.privateKeyFromSecret(a_secret);
    defer Linked.freeKey(&linked_a);
    var linked_b = try Linked.privateKeyFromSecret(b_secret);
    defer Linked.freeKey(&linked_b);
    const linked_a_public = try Linked.rawPublicKeyFromPrivate(linked_a);
    const linked_b_public = try Linked.rawPublicKeyFromPrivate(linked_b);
    const native_a_public = try nativeEcPublic(Curve, a_secret);
    const native_b_public = try nativeEcPublic(Curve, b_secret);
    try testing.expectEqualSlices(u8, &linked_a_public, &native_a_public);
    try testing.expectEqualSlices(u8, &linked_b_public, &native_b_public);

    var native_a = try nativeEcPrivate(Curve, a_secret);
    defer backend_native.freeEcKey(&native_a);
    var native_b = try nativeEcPrivate(Curve, b_secret);
    defer backend_native.freeEcKey(&native_b);
    var native_a_peer = try nativeEcPeer(Curve, &linked_b_public);
    defer backend_native.freeEcKey(&native_a_peer);
    var native_b_peer = try nativeEcPeer(Curve, &linked_a_public);
    defer backend_native.freeEcKey(&native_b_peer);
    var linked_a_peer = try Linked.publicKeyFromRaw(&native_b_public);
    defer Linked.freeKey(&linked_a_peer);
    var linked_b_peer = try Linked.publicKeyFromRaw(&native_a_public);
    defer Linked.freeKey(&linked_b_peer);

    var native_ab: [Curve.Fe.encoded_length]u8 = undefined;
    var native_ba: [Curve.Fe.encoded_length]u8 = undefined;
    var linked_ab: [Curve.Fe.encoded_length]u8 = undefined;
    var linked_ba: [Curve.Fe.encoded_length]u8 = undefined;
    try nativeEcShared(Curve, native_a, native_a_peer, &native_ab);
    try nativeEcShared(Curve, native_b, native_b_peer, &native_ba);
    try Linked.sharedSecretDerive(linked_a, linked_a_peer, &linked_ab);
    try Linked.sharedSecretDerive(linked_b, linked_b_peer, &linked_ba);
    try testing.expectEqualSlices(u8, &linked_ab, &native_ab);
    try testing.expectEqualSlices(u8, &linked_ba, &native_ba);
    try testing.expectEqualSlices(u8, &native_ab, &native_ba);
}

// SEC 1 §3.2.2 and RFC 8446 §7.4.2 — native and libcrypto derive identical
// SEC1 public keys and ECDH x-coordinates. Four pairs per curve cross both
// public-key producers and both directions of the shared-secret operation.
test "backend.native differential: P-256 and P-384 ECDH match libcrypto" {
    if (comptime backend.native_selected) return error.SkipZigTest;
    var prng: std.Random.DefaultPrng = .init(0x199200);
    const random = prng.random();
    inline for (.{ P256, P384 }) |Curve| {
        for (0..4) |_| {
            var a: [Curve.scalar.encoded_length]u8 = undefined;
            var b: [Curve.scalar.encoded_length]u8 = undefined;
            random.bytes(&a);
            random.bytes(&b);
            try expectNativeEcdhPair(Curve, &a, &b);
        }
    }
}

// RFC 8446 §5.2 — native and libcrypto agree on ciphertext bytes and tags for
// all three TLS 1.3 AEAD suites, not just on decrypting their own output.
test "backend.native differential: AEAD ciphertext and tags match libcrypto" {
    if (comptime backend.native_selected) return error.SkipZigTest;
    const lengths = [_]usize{ 0, 1, 15, 16, 17, 127, 128, 129, 255, 256, 300 };
    var source: [300]u8 = undefined;
    for (&source, 0..) |*byte, i| byte.* = @truncate(i);

    inline for (types.aead_algorithms) |suite| {
        if (comptime !backend.supportsAlg(suite)) continue;
        inline for (lengths) |len| {
            const key: [suite.keyLen()]u8 = @splat(0xa5);
            const nonce: [backend.aead.nonce_len]u8 = @splat(0x5a);
            const plaintext = source[0..len];
            const ad = source[300 - len ..];

            var native_ctx = try backend_native.aeadInit(suite, &key);
            defer backend_native.aeadDeinit(&native_ctx);
            var linked_ctx = try backend.aead.init(suite, &key);
            defer backend.aead.deinit(&linked_ctx);

            var native_ciphertext: [plaintext.len]u8 = undefined;
            var native_tag: [backend_native.aead_tag_len]u8 = undefined;
            backend_native.aeadEncrypt(
                &native_ctx,
                &native_ciphertext,
                &native_tag,
                plaintext,
                ad,
                &nonce,
            ) catch unreachable;
            var linked_ciphertext: [plaintext.len]u8 = undefined;
            var linked_tag: [backend.aead.tag_len]u8 = undefined;
            try backend.aead.encrypt(
                &linked_ctx,
                &linked_ciphertext,
                &linked_tag,
                plaintext,
                ad,
                &nonce,
            );
            try testing.expectEqualSlices(u8, &linked_ciphertext, &native_ciphertext);
            try testing.expectEqualSlices(u8, &linked_tag, &native_tag);
        }
    }
}

// ---------------------------------------------------------------------------
// SHA-2 — backend.sha2 against std.crypto.hash.sha2 (#138)
// ---------------------------------------------------------------------------

const sha2_pairs = .{
    .{ backend.sha2.Sha256, std.crypto.hash.sha2.Sha256 },
    .{ backend.sha2.Sha384, std.crypto.hash.sha2.Sha384 },
    .{ backend_native.sha2.Sha512, std.crypto.hash.sha2.Sha512 },
};

fn sha2Input(buf: []u8, seed: u64) []u8 {
    var prng: std.Random.DefaultPrng = .init(seed);
    prng.random().bytes(buf);
    return buf;
}

// FIPS 180-4 §6.2, §6.5 — SHA-256 and SHA-384 digests. The backend types
// match std for every length 0..300, which crosses one and two block
// boundaries and every padding case for both block sizes.
test "backend.sha2: one-shot hash matches std for lengths 0..300" {
    var buf: [300]u8 = undefined;
    const input = sha2Input(&buf, 0x138);
    inline for (sha2_pairs) |pair| {
        const B, const S = pair;
        comptime assert(B.digest_length == S.digest_length);
        comptime assert(B.block_length == S.block_length);
        for (0..input.len + 1) |len| {
            var got: [B.digest_length]u8 = undefined;
            var want: [S.digest_length]u8 = undefined;
            B.hash(input[0..len], &got, .{});
            S.hash(input[0..len], &want, .{});
            try testing.expectEqualSlices(u8, &want, &got);
        }
    }
}

// FIPS 180-4 §6.2, §6.5 — multi-block inputs, including lengths that end one
// byte past a block boundary.
test "backend.sha2: large inputs match std" {
    var buf: [(1 << 16) + 129]u8 = undefined;
    const input = sha2Input(&buf, 0x1380);
    const lengths = [_]usize{ 4096, 4097, 1 << 16, (1 << 16) + 1, input.len };
    inline for (sha2_pairs) |pair| {
        const B, const S = pair;
        for (lengths) |len| {
            var got: [B.digest_length]u8 = undefined;
            var want: [S.digest_length]u8 = undefined;
            B.hash(input[0..len], &got, .{});
            S.hash(input[0..len], &want, .{});
            try testing.expectEqualSlices(u8, &want, &got);
        }
    }
}

// RFC 8446 §4.4.1 — the transcript hash absorbs messages at arbitrary
// boundaries and takes Transcript-Hash snapshots by copying the running
// context. Random split points and a snapshot after every update must match
// std, and the snapshot must not disturb the running hash.
test "backend.sha2: random update splits and copy-then-continue snapshots match std" {
    var buf: [2048]u8 = undefined;
    const input = sha2Input(&buf, 0x13800);
    var prng: std.Random.DefaultPrng = .init(0x138000);
    const random = prng.random();
    inline for (sha2_pairs) |pair| {
        const B, const S = pair;
        for (0..200) |_| {
            const len = random.uintAtMost(usize, input.len);
            var b: B = .init(.{});
            var s: S = .init(.{});
            var pos: usize = 0;
            while (pos < len) {
                const n = random.uintAtMost(usize, @min(len - pos, 300));
                b.update(input[pos..][0..n]);
                s.update(input[pos..][0..n]);
                pos += n;

                var snapshot = b;
                try testing.expectEqualSlices(u8, &s.peek(), &snapshot.finalResult());
                try testing.expectEqualSlices(u8, &s.peek(), &b.peek());
            }
            var got: [B.digest_length]u8 = undefined;
            b.final(&got);
            try testing.expectEqualSlices(u8, &s.finalResult(), &got);
        }
    }
}

// RFC 8446 §4.4.1 — a copied context is an independent value: the copy and
// the original diverge on different input without sharing state.
test "backend.sha2: copied contexts diverge independently" {
    inline for (sha2_pairs) |pair| {
        const B, const S = pair;
        var original: B = .init(.{});
        original.update("ClientHello");
        var copy = original;
        copy.update("HelloRetryRequest");
        original.update("ServerHello");

        var want_original: [S.digest_length]u8 = undefined;
        var want_copy: [S.digest_length]u8 = undefined;
        S.hash("ClientHelloServerHello", &want_original, .{});
        S.hash("ClientHelloHelloRetryRequest", &want_copy, .{});
        try testing.expectEqualSlices(u8, &want_original, &original.finalResult());
        try testing.expectEqualSlices(u8, &want_copy, &copy.finalResult());
    }
}

// RFC 2104 §2, RFC 5869 §2 — std's generic HMAC and HKDF instantiated over
// the backend types match the all-std instantiation. Key lengths cover the
// empty key, a digest-sized key, a block-sized key, and a key longer than a
// block (hashed first).
test "backend.sha2: HMAC and HKDF over backend types match std" {
    var buf: [300]u8 = undefined;
    const input = sha2Input(&buf, 0x138000);
    inline for (sha2_pairs) |pair| {
        const B, const S = pair;
        const HmacB = std.crypto.auth.hmac.Hmac(B);
        const HmacS = std.crypto.auth.hmac.Hmac(S);
        const key_lengths = [_]usize{ 0, B.digest_length, B.block_length, B.block_length + 1, 300 };
        for (key_lengths) |key_len| {
            const key = input[0..key_len];
            const msg = input[key_len / 2 ..];
            var got: [HmacB.mac_length]u8 = undefined;
            var want: [HmacS.mac_length]u8 = undefined;
            HmacB.create(&got, msg, key);
            HmacS.create(&want, msg, key);
            try testing.expectEqualSlices(u8, &want, &got);

            const HkdfB = std.crypto.kdf.hkdf.Hkdf(HmacB);
            const HkdfS = std.crypto.kdf.hkdf.Hkdf(HmacS);
            const prk_b = HkdfB.extract(key, msg);
            try testing.expectEqualSlices(u8, &HkdfS.extract(key, msg), &prk_b);
            var okm_b: [3 * B.digest_length + 5]u8 = undefined;
            var okm_s: [3 * S.digest_length + 5]u8 = undefined;
            HkdfB.expand(&okm_b, "tls13 derived", prk_b);
            HkdfS.expand(&okm_s, "tls13 derived", prk_b);
            try testing.expectEqualSlices(u8, &okm_s, &okm_b);
        }
    }
}

// ---------------------------------------------------------------------------
// ML-DSA — verify seam (FIPS 204, pure mode, empty context)
// ---------------------------------------------------------------------------

const MldsaFixture = struct {
    public_key: []const u8,
    signature: []const u8,
};

fn mldsaFixture(comptime set: backend.mldsa.ParameterSet) MldsaFixture {
    return switch (set) {
        .mldsa44 => .{
            .public_key = &fixtures.mldsa44_public_key,
            .signature = &fixtures.mldsa44_signature,
        },
        .mldsa65 => .{
            .public_key = &fixtures.mldsa65_public_key,
            .signature = &fixtures.mldsa65_signature,
        },
        .mldsa87 => .{
            .public_key = &fixtures.mldsa87_public_key,
            .signature = &fixtures.mldsa87_signature,
        },
    };
}

// FIPS 204 §4 — the encoded lengths are fixed per parameter set. The maxima
// are what a caller sizes one-set buffers with (tls uses the public-key one).
test "backend.mldsa: parameter-set lengths match FIPS 204" {
    const P = backend.mldsa.ParameterSet;
    try testing.expectEqual(@as(u16, 1312), P.mldsa44.publicKeyLen());
    try testing.expectEqual(@as(u16, 1952), P.mldsa65.publicKeyLen());
    try testing.expectEqual(@as(u16, 2592), P.mldsa87.publicKeyLen());
    try testing.expectEqual(@as(u16, 2420), P.mldsa44.signatureLen());
    try testing.expectEqual(@as(u16, 3309), P.mldsa65.signatureLen());
    try testing.expectEqual(@as(u16, 4627), P.mldsa87.signatureLen());
    try testing.expectEqual(@as(usize, 2592), P.max_public_key_len);
    try testing.expectEqual(@as(usize, 4627), P.max_signature_len);

    // `supports` must fold at comptime: tls gates its advertised schemes on
    // it and cannot read a runtime capability there.
    comptime {
        _ = backend.mldsa.supports(.mldsa44);
        _ = backend.mldsa.supports(.mldsa65);
        _ = backend.mldsa.supports(.mldsa87);
    }
}

// The fixtures are OpenSSL 3.6.5 signatures over `fixtures.mldsa_message`,
// one per set, from seed-only private keys. Every backend must verify all
// three, and `supports` must be true on every lane that actually runs one.
test "backend.mldsa: OpenSSL fixtures verify for every parameter set" {
    inline for (std.enums.values(backend.mldsa.ParameterSet)) |set| {
        if (comptime !backend.mldsa.supports(set)) return error.SkipZigTest;
        const fixture = mldsaFixture(set);
        try testing.expectEqual(
            @as(usize, set.publicKeyLen()),
            fixture.public_key.len,
        );
        try testing.expectEqual(
            @as(usize, set.signatureLen()),
            fixture.signature.len,
        );
        try backend.mldsa.verify(
            set,
            fixture.public_key,
            fixtures.mldsa_message,
            fixture.signature,
        );
    }
}

// A flipped message byte and a flipped signature byte are verification
// failures; short inputs and a key from another set are encoding failures
// that never reach the backend.
test "backend.mldsa: tampered and short inputs map to the named errors" {
    inline for (std.enums.values(backend.mldsa.ParameterSet)) |set| {
        if (comptime !backend.mldsa.supports(set)) return error.SkipZigTest;
        const fixture = mldsaFixture(set);

        var message: [fixtures.mldsa_message.len]u8 = fixtures.mldsa_message.*;
        message[0] ^= 1;
        try testing.expectError(
            error.SignatureVerificationFailed,
            backend.mldsa.verify(set, fixture.public_key, &message, fixture.signature),
        );

        var tampered: [backend.mldsa.ParameterSet.max_signature_len]u8 = undefined;
        @memcpy(tampered[0..fixture.signature.len], fixture.signature);
        tampered[0] ^= 1;
        try testing.expectError(
            error.SignatureVerificationFailed,
            backend.mldsa.verify(
                set,
                fixture.public_key,
                fixtures.mldsa_message,
                tampered[0..fixture.signature.len],
            ),
        );

        try testing.expectError(
            error.InvalidEncoding,
            backend.mldsa.verify(
                set,
                fixture.public_key[0 .. fixture.public_key.len - 1],
                fixtures.mldsa_message,
                fixture.signature,
            ),
        );
        try testing.expectError(
            error.InvalidEncoding,
            backend.mldsa.verify(
                set,
                fixture.public_key,
                fixtures.mldsa_message,
                fixture.signature[0 .. fixture.signature.len - 1],
            ),
        );

        // Sets have distinct lengths, so another set's key cannot be
        // re-labelled: the Zig length check rejects it before any loader.
        const other: backend.mldsa.ParameterSet = switch (set) {
            .mldsa44 => .mldsa65,
            .mldsa65 => .mldsa87,
            .mldsa87 => .mldsa44,
        };
        const other_fixture = mldsaFixture(other);
        try testing.expectError(
            error.InvalidEncoding,
            backend.mldsa.verify(
                set,
                other_fixture.public_key,
                fixtures.mldsa_message,
                fixture.signature,
            ),
        );
    }
}

// ---------------------------------------------------------------------------
// ML-DSA — signing seam (FIPS 204, pure mode, empty context)
// ---------------------------------------------------------------------------

const MldsaSignFixture = struct {
    seed: *const [backend.mldsa.seed_len]u8,
    public_key: []const u8,
    signature: []const u8,
};

fn mldsaSignFixture(comptime set: backend.mldsa.ParameterSet) MldsaSignFixture {
    return switch (set) {
        .mldsa44 => .{
            .seed = &fixtures.mldsa44_sign_seed,
            .public_key = &fixtures.mldsa44_sign_public_key,
            .signature = &fixtures.mldsa44_sign_signature,
        },
        .mldsa65 => .{
            .seed = &fixtures.mldsa65_sign_seed,
            .public_key = &fixtures.mldsa65_sign_public_key,
            .signature = &fixtures.mldsa65_sign_signature,
        },
        .mldsa87 => .{
            .seed = &fixtures.mldsa87_sign_seed,
            .public_key = &fixtures.mldsa87_sign_public_key,
            .signature = &fixtures.mldsa87_sign_signature,
        },
    };
}

// `supportsSign` must fold at comptime like `supports`: tls gates its
// advertised schemes on it and cannot read a runtime capability there.
test "backend.mldsa: supportsSign folds at comptime" {
    comptime {
        _ = backend.mldsa.supportsSign(.mldsa44);
        _ = backend.mldsa.supportsSign(.mldsa65);
        _ = backend.mldsa.supportsSign(.mldsa87);
    }
}

// The seed fixtures are FIPS 204 private seeds from OpenSSL seed-only keys:
// signing with one must produce a signature that verifies against the
// independently generated public key on every lane that can sign. Native
// output is deterministic; the libcrypto lanes hedge, so only the verify
// result is compared. The committed OpenSSL signature is checked too, which
// pins the seed/public-key pairing.
test "backend.mldsa: sign with fixture seeds verifies against fixture public keys" {
    inline for (std.enums.values(backend.mldsa.ParameterSet)) |set| {
        if (comptime !backend.mldsa.supportsSign(set)) return error.SkipZigTest;
        const fixture = mldsaSignFixture(set);
        try testing.expectEqual(@as(usize, backend.mldsa.seed_len), fixture.seed.len);
        try testing.expectEqual(
            @as(usize, set.publicKeyLen()),
            fixture.public_key.len,
        );
        try testing.expectEqual(
            @as(usize, set.signatureLen()),
            fixture.signature.len,
        );

        try backend.mldsa.verify(
            set,
            fixture.public_key,
            fixtures.mldsa_message,
            fixture.signature,
        );

        var out: [backend.mldsa.ParameterSet.max_signature_len]u8 = undefined;
        const signature = try backend.mldsa.sign(
            set,
            fixture.seed,
            fixtures.mldsa_message,
            &out,
        );
        try testing.expectEqual(@as(usize, set.signatureLen()), signature.len);
        try backend.mldsa.verify(
            set,
            fixture.public_key,
            fixtures.mldsa_message,
            signature,
        );
    }
}

// A flipped byte in the produced signature is a verification failure.
test "backend.mldsa: tampered sign output fails verification" {
    inline for (std.enums.values(backend.mldsa.ParameterSet)) |set| {
        if (comptime !backend.mldsa.supportsSign(set)) return error.SkipZigTest;
        const fixture = mldsaSignFixture(set);

        var out: [backend.mldsa.ParameterSet.max_signature_len]u8 = undefined;
        const signature = try backend.mldsa.sign(
            set,
            fixture.seed,
            fixtures.mldsa_message,
            &out,
        );
        var tampered: [backend.mldsa.ParameterSet.max_signature_len]u8 = undefined;
        @memcpy(tampered[0..signature.len], signature);
        tampered[0] ^= 1;
        try testing.expectError(
            error.SignatureVerificationFailed,
            backend.mldsa.verify(
                set,
                fixture.public_key,
                fixtures.mldsa_message,
                tampered[0..signature.len],
            ),
        );
    }
}

// The facade checks `signatureLen` before any backend call: one byte short is
// BufferTooShort, exactly signatureLen succeeds and returns that length.
test "backend.mldsa: sign enforces the signatureLen buffer contract" {
    inline for (std.enums.values(backend.mldsa.ParameterSet)) |set| {
        if (comptime !backend.mldsa.supportsSign(set)) return error.SkipZigTest;
        const fixture = mldsaSignFixture(set);
        const signature_len = @as(usize, set.signatureLen());

        var out: [backend.mldsa.ParameterSet.max_signature_len]u8 = undefined;
        try testing.expectError(
            error.BufferTooShort,
            backend.mldsa.sign(
                set,
                fixture.seed,
                fixtures.mldsa_message,
                out[0 .. signature_len - 1],
            ),
        );
        const signature = try backend.mldsa.sign(
            set,
            fixture.seed,
            fixtures.mldsa_message,
            out[0..signature_len],
        );
        try testing.expectEqual(signature_len, signature.len);
    }
}

// FIPS 204 §5.2/§5.3 — the context string binds the signature. Signing and
// verification through the facade must agree on the context and reject a
// different one.
test "backend.mldsa: context-bound signing verifies" {
    const set: MldsaParameterSet = .mldsa44;
    if (!backend.mldsa.supportsSign(set)) return error.SkipZigTest;

    const seed: [32]u8 = @splat(0x42);
    var out: [4627]u8 = undefined;
    const signature = try backend.mldsa.signWithContext(set, &seed, "message", "ctx", &out);

    const Mldsa = std.crypto.sign.mldsa.MLDSA44;
    const keypair = try Mldsa.KeyPair.generateDeterministic(seed);
    const public_key = keypair.public_key.toBytes();

    try backend.mldsa.verifyWithContext(set, &public_key, "message", signature, "ctx");
    try testing.expectError(
        error.SignatureVerificationFailed,
        backend.mldsa.verifyWithContext(set, &public_key, "message", signature, "other"),
    );
}

// PKCS#8 EncryptedPrivateKeyInfo with PBES2/PBKDF2-HMAC-SHA256 and
// AES-256-CBC, the default shape `openssl pkcs8 -topk8` writes.
test "backend.sign: decrypts a PBES2 encrypted PKCS#8 PEM" {
    var key = try backend.sign.privateKeyFromPemWithPassword(
        fixtures.ec_p256_key_encrypted_pem,
        "crypto-test",
    );
    defer backend.sign.freeKey(&key);
    try testing.expectEqual(
        types.SignatureAlgorithm.ecdsa_p256_sha256,
        try backend.sign.keyScheme(key),
    );

    var out: [72]u8 = undefined;
    _ = try backend.sign.sign(
        key,
        .ecdsa_p256_sha256,
        "encrypted PEM",
        &out,
        .deterministic,
    );

    const rejected = backend.sign.privateKeyFromPemWithPassword(
        fixtures.ec_p256_key_encrypted_pem,
        "wrong-password",
    );
    // The exact error differs by backend (native padding/parse, provider
    // decrypt failure); the requirement is that the wrong password rejects.
    if (rejected) |_| return error.AcceptedWrongPassword else |_| {}
}

// A caller must not be able to size the output independently of the input.
// The backends write input.len bytes; the facade rejects the mismatch before
// any backend call, in every build mode.
test "backend.aead: mismatched input and output lengths are rejected" {
    const key: [16]u8 = @splat(0x42);
    const nonce: [12]u8 = @splat(0x24);
    const plaintext: [16]u8 = @splat(0x11);
    var ctx = try backend.aead.init(.aes_128_gcm, &key);
    defer backend.aead.deinit(&ctx);

    var short: [15]u8 = undefined;
    var tag: [16]u8 = undefined;
    try testing.expectError(
        error.InputOutputLengthMismatch,
        backend.aead.encrypt(&ctx, &short, &tag, &plaintext, "", &nonce),
    );
    try testing.expectError(
        error.InputOutputLengthMismatch,
        backend.aead.decrypt(&ctx, &short, &plaintext, &tag, "", &nonce),
    );
}

// The security audit's confirmed DER-reader payloads. Each one is 5-6 bytes;
// none may panic in any build mode.
test "backend.sign: malformed DER is rejected without a panic" {
    const cases = [_][]const u8{
        &.{ 0x30, 0x04, 0x02, 0x04, 0x41, 0x41 },
        &.{ 0x30, 0x03, 0x02, 0x01, 0x00 },
        &.{ 0x30, 0x84, 0xff, 0xff, 0xff, 0xff },
    };
    for (cases) |der| {
        const result = backend.sign.privateKeyFromDer(der);
        if (result) |_| return error.AcceptedMalformedDer else |_| {}
    }
}

test "backend.aead: partial overlap on encrypt is rejected" {
    const key: [16]u8 = @splat(0x42);
    const nonce: [12]u8 = @splat(0x24);
    var ctx = try backend.aead.init(.aes_128_gcm, &key);
    defer backend.aead.deinit(&ctx);
    var buffer: [32]u8 = @splat(0x11);
    var tag: [16]u8 = undefined;
    try testing.expectError(
        error.InputAliasesOutput,
        backend.aead.encrypt(&ctx, buffer[1..17], &tag, buffer[0..16], "", &nonce),
    );
}
