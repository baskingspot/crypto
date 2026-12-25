//! Backend X25519, EC, ECDSA, Ed25519, and key-loading contract tests.
const std = @import("std");
const builtin = @import("builtin");
const testing = std.testing;
const print = std.debug.print;

const backend = @import("../backend.zig");
const backend_native = @import("native.zig");
const encrypted_key = @import("encrypted_key.zig");
const fastp = @import("../fastp.zig");
const types = @import("../types.zig");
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
    try testing.expectEqual(
        types.SignatureAlgorithm.ed25519,
        try backend.sign.keyScheme(&private_key),
    );
    const public_bytes = try backend.sign.ed25519RawPublicKeyFromPrivate(&private_key);
    try testing.expectEqualSlices(u8, &expected_public, &public_bytes);

    var public_key = try backend.sign.publicKeyFromEd25519Raw(&public_bytes);
    defer backend.sign.freeKey(&public_key);
    // The general-purpose buffer is larger than Ed25519's fixed 64 bytes.
    var signature: backend.sign.SignatureBuffer = undefined;
    const signed = try backend.sign.sign(&private_key, .ed25519, "", &signature, .random);
    try testing.expectEqualSlices(u8, &expected_signature, signed);
    try backend.sign.verify(&private_key, .ed25519, "", signed);
    try backend.sign.verify(&public_key, .ed25519, "", signed);

    var short: [backend.sign.ed25519_signature_len - 1]u8 = undefined;
    try testing.expectError(
        error.BufferTooShort,
        backend.sign.sign(&private_key, .ed25519, "", &short, .random),
    );
    try testing.expectError(
        error.InvalidEncoding,
        backend.sign.verify(&public_key, .ed25519, "", &short),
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
    const public_bytes = try backend.sign.ed25519RawPublicKeyFromPrivate(&private_key);
    var public_key = try backend.sign.publicKeyFromEd25519Raw(&public_bytes);
    defer backend.sign.freeKey(&public_key);

    var first_buf: backend.sign.Ed25519SignatureBuffer = undefined;
    var second_buf: backend.sign.Ed25519SignatureBuffer = undefined;
    const first = try backend.sign.sign(&private_key, .ed25519, message, &first_buf, .random);
    const second = try backend.sign.sign(
        &private_key,
        .ed25519,
        message,
        &second_buf,
        .deterministic,
    );
    try testing.expectEqualSlices(u8, first, second);
    try backend.sign.verify(&public_key, .ed25519, message, first);
    try testing.expectError(
        error.SignatureVerificationFailed,
        backend.sign.verify(&public_key, .ed25519, "wrong message", first),
    );

    var other_private = try backend.sign.privateKeyFromEd25519Seed(&other_seed);
    defer backend.sign.freeKey(&other_private);
    const other_bytes = try backend.sign.ed25519RawPublicKeyFromPrivate(&other_private);
    var other_public = try backend.sign.publicKeyFromEd25519Raw(&other_bytes);
    defer backend.sign.freeKey(&other_public);
    try testing.expectError(
        error.SignatureVerificationFailed,
        backend.sign.verify(&other_public, .ed25519, message, first),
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
    try testing.expectEqual(types.SignatureAlgorithm.ed25519, try backend.sign.keyScheme(&pem_key));
    try testing.expectEqual(types.SignatureAlgorithm.ed25519, try backend.sign.keyScheme(&der_key));

    const pem_public = try backend.sign.ed25519RawPublicKeyFromPrivate(&pem_key);
    const der_public = try backend.sign.ed25519RawPublicKeyFromPrivate(&der_key);
    try testing.expectEqualSlices(u8, &pem_public, &der_public);
    var public_key = try backend.sign.publicKeyFromEd25519Raw(&der_public);
    defer backend.sign.freeKey(&public_key);

    const message = "Ed25519 PKCS8 loader";
    var signature: backend.sign.Ed25519SignatureBuffer = undefined;
    const signed = try backend.sign.sign(&pem_key, .ed25519, message, &signature, .random);
    try backend.sign.verify(&der_key, .ed25519, message, signed);
    try backend.sign.verify(&public_key, .ed25519, message, signed);
}

fn expectEcdsaFacadeRoundTrip(
    comptime Curve: type,
    scheme: types.SignatureAlgorithm,
    scalar: *const [Curve.scalar.encoded_length]u8,
) !void {
    var private_key: backend.sign.pkey = if (comptime Curve == P256)
        try backend.sign.privateKeyFromP256Scalar(scalar)
    else
        try backend.p384.privateKeyFromSecret(scalar);
    defer backend.sign.freeKey(&private_key);
    const public_bytes = if (comptime Curve == P256)
        try backend.p256.rawPublicKeyFromPrivate(&private_key)
    else
        try backend.p384.rawPublicKeyFromPrivate(&private_key);
    var public_key: backend.sign.pkey = if (comptime Curve == P256)
        try backend.p256.publicKeyFromRaw(&public_bytes)
    else
        try backend.p384.publicKeyFromRaw(&public_bytes);
    defer backend.sign.freeKey(&public_key);

    const other_scalar: [Curve.scalar.encoded_length]u8 = @splat(0x42);
    var other_private: backend.sign.pkey = if (comptime Curve == P256)
        try backend.sign.privateKeyFromP256Scalar(&other_scalar)
    else
        try backend.p384.privateKeyFromSecret(&other_scalar);
    defer backend.sign.freeKey(&other_private);
    const other_bytes = if (comptime Curve == P256)
        try backend.p256.rawPublicKeyFromPrivate(&other_private)
    else
        try backend.p384.rawPublicKeyFromPrivate(&other_private);
    var other_public: backend.sign.pkey = if (comptime Curve == P256)
        try backend.p256.publicKeyFromRaw(&other_bytes)
    else
        try backend.p384.publicKeyFromRaw(&other_bytes);
    defer backend.sign.freeKey(&other_public);

    const message = "ECDSA facade round-trip";
    var signature_buf: [160]u8 = undefined;
    const signature = try backend.sign.sign(
        &private_key,
        scheme,
        message,
        &signature_buf,
        .deterministic,
    );
    try backend.sign.verify(&public_key, scheme, message, signature);
    try testing.expectError(
        error.SignatureVerificationFailed,
        backend.sign.verify(&public_key, scheme, "wrong message", signature),
    );
    try testing.expectError(
        error.SignatureVerificationFailed,
        backend.sign.verify(&other_public, scheme, message, signature),
    );
    try testing.expectError(
        error.InvalidEncoding,
        backend.sign.verify(&public_key, scheme, message, "not DER"),
    );
}

test "backend.sign: ECDSA P-256 facade round-trip and rejection" {
    const scalar: [32]u8 = hex(
        "000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f",
    );
    try expectEcdsaFacadeRoundTrip(P256, .ecdsa_p256_sha256, &scalar);
}

test "backend.sign: ECDSA P-384 facade round-trip and rejection" {
    const scalar: [48]u8 = hex(
        "000102030405060708090a0b0c0d0e0f" ++
            "101112131415161718191a1b1c1d1e1f" ++
            "202122232425262728292a2b2c2d2e2f",
    );
    try expectEcdsaFacadeRoundTrip(P384, .ecdsa_p384_sha384, &scalar);
}

test "backend.sign: RSA-PSS SHA-256 facade round-trip and rejection" {
    var private_key = try backend.sign.privateKeyFromPem(fixtures.rsa_pss_key_pem);
    defer backend.sign.freeKey(&private_key);
    var other_key = try backend.sign.privateKeyFromPem(fixtures.rsa_pss_other_key_pem);
    defer backend.sign.freeKey(&other_key);

    const message = "RSA-PSS facade round-trip";
    var signature_buf: [512]u8 = undefined;
    const signature = try backend.sign.sign(
        &private_key,
        .rsa_pss_sha256,
        message,
        &signature_buf,
        .random,
    );
    try backend.sign.verify(&private_key, .rsa_pss_sha256, message, signature);
    try testing.expectError(
        error.SignatureVerificationFailed,
        backend.sign.verify(&private_key, .rsa_pss_sha256, "wrong message", signature),
    );
    try testing.expectError(
        error.SignatureVerificationFailed,
        backend.sign.verify(&other_key, .rsa_pss_sha256, message, signature),
    );
    try testing.expectError(
        error.InvalidEncoding,
        backend.sign.verify(&private_key, .rsa_pss_sha256, message, signature[1..]),
    );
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

    const public_key: [65]u8 = hex(
        "0460fed4ba255a9d31c961eb74c6356d68c049b8923b61fa6ce669622e60f29fb6" ++
            "7903fe1008b8bc99a41ae9e95628bc64f2f1b20c2d7e9f5177a3c294d4462299",
    );
    try E.verify(&public_key, "sample", der);
}

test "backend.ecdsa: verify rejects non-canonical DER INTEGER encodings" {
    const E = @import("../ecdsa.zig").Ecdsa(P256, std.crypto.hash.sha2.Sha256);
    const secret: [32]u8 = hex(
        "c9afa9d845ba75166b5c215767b1d6934e50c3db36e89b127b8a622b120f6721",
    );
    const public_key = (try P256.basePoint.mul(secret, .big)).toUncompressedSec1();
    // Canonical r=1, s=1 is well formed; it fails verification, not encoding.
    try testing.expectError(
        error.SignatureVerificationFailed,
        E.verify(&public_key, "sample", "\x30\x06\x02\x01\x01\x02\x01\x01"),
    );
    // Extra leading zero: non-minimal INTEGER.
    try testing.expectError(
        error.InvalidEncoding,
        E.verify(&public_key, "sample", "\x30\x07\x02\x02\x00\x01\x02\x01\x01"),
    );
    // 0x80 without the DER sign pad: negative INTEGER.
    try testing.expectError(
        error.InvalidEncoding,
        E.verify(&public_key, "sample", "\x30\x06\x02\x01\x80\x02\x01\x01"),
    );
}

test "backend.sign: oversized encrypted PEM fails closed before provider dispatch" {
    var raw: [9000]u8 = @splat(0);
    var encoded: [std.base64.standard.Encoder.calcSize(raw.len)]u8 = undefined;
    const body = std.base64.standard.Encoder.encode(&encoded, &raw);
    var pem_buf: [13000]u8 = undefined;
    const pem = try std.mem.print(
        &pem_buf,
        "-----BEGIN ENCRYPTED PRIVATE KEY-----\n{s}\n-----END ENCRYPTED PRIVATE KEY-----\n",
        .{body},
    );
    if (backend.sign.privateKeyFromPemWithPassword(pem, "x")) |_| {
        return error.AcceptedOversizedKey;
    } else |err| {
        const expected = if (comptime backend.native_selected)
            "PrivateKeyTooLarge"
        else
            "InvalidDer";
        if (!std.mem.eql(u8, @errorName(err), expected)) return err;
    }
}

test "backend.ecdsa: P-256 verify rejects malformed DER and out-of-range scalars" {
    const E = @import("../ecdsa.zig").Ecdsa(P256, std.crypto.hash.sha2.Sha256);
    const Scheme = std.crypto.sign.ecdsa.Ecdsa(P256, std.crypto.hash.sha2.Sha256);
    const secret: [32]u8 = hex(
        "c9afa9d845ba75166b5c215767b1d6934e50c3db36e89b127b8a622b120f6721",
    );
    const public_key = (try P256.basePoint.mul(secret, .big)).toUncompressedSec1();
    try testing.expectError(
        error.InvalidEncoding,
        E.verify(&public_key, "sample", "not DER"),
    );

    const zero_r = [_]u8{ 0x30, 0x06, 0x02, 0x01, 0x00, 0x02, 0x01, 0x01 };
    const zero_s = [_]u8{ 0x30, 0x06, 0x02, 0x01, 0x01, 0x02, 0x01, 0x00 };
    for ([_][]const u8{ &zero_r, &zero_s }) |der| {
        try testing.expectError(
            error.SignatureVerificationFailed,
            E.verify(&public_key, "sample", der),
        );
    }

    const order: [32]u8 = hex(
        "ffffffff00000000ffffffffffffffffbce6faada7179e84f3b9cac2fc632551",
    );
    var one: [32]u8 = @splat(0);
    one[31] = 1;
    for ([_]Scheme.Signature{
        .{ .r = order, .s = one },
        .{ .r = one, .s = order },
    }) |invalid| {
        var der_buf: [Scheme.Signature.der_encoded_length_max]u8 = undefined;
        const der = invalid.toDer(&der_buf);
        try testing.expectError(
            error.SignatureVerificationFailed,
            E.verify(&public_key, "sample", der),
        );
    }
}

// SEC 1 §2.3.3 — P-384 verification accepts compressed (49-byte) and
// uncompressed (97-byte) SEC1 encoded public keys on every lane, including
// the native fastp verifier.
test "backend.ecdsa: P-384 verify accepts compressed and uncompressed SEC1 keys" {
    const E = @import("../ecdsa.zig").Ecdsa(P384, std.crypto.hash.sha2.Sha384);
    const scalar: [48]u8 = hex(
        "000102030405060708090a0b0c0d0e0f" ++
            "101112131415161718191a1b1c1d1e1f" ++
            "202122232425262728292a2b2c2d2e2f",
    );
    const message = "P-384 compressed SEC1 verification";
    var der_buf: [E.der_length_max]u8 = undefined;
    const der = try E.sign(&scalar, message, &der_buf, .deterministic);

    const uncompressed = (try P384.basePoint.mul(scalar, .big)).toUncompressedSec1();
    var compressed: [49]u8 = undefined;
    compressed[0] = 0x02 | (uncompressed[uncompressed.len - 1] & 1);
    @memcpy(compressed[1..], uncompressed[1..49]);

    try E.verify(&uncompressed, message, der);
    try E.verify(&compressed, message, der);
    try testing.expectError(
        error.SignatureVerificationFailed,
        E.verify(&compressed, "wrong message", der),
    );
    var wrong_parity = compressed;
    wrong_parity[0] ^= 1;
    try testing.expectError(
        error.SignatureVerificationFailed,
        E.verify(&wrong_parity, message, der),
    );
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
        &key,
        &fixtures.server_ecdsa_cert_der,
    ));
    try testing.expect(!try backend_native.privateKeyPairsWithCertificate(
        &key,
        &fixtures.client_ecdsa_cert_der,
    ));
    try testing.expect(!try backend_native.privateKeyPairsWithCertificate(
        &key,
        &fixtures.rsa_pss_cert_der,
    ));
    try testing.expectError(
        error.InvalidEncoding,
        backend_native.privateKeyPairsWithCertificate(&key, "garbage"),
    );
    const trailing = fixtures.server_ecdsa_cert_der ++ [_]u8{0};
    try testing.expectError(
        error.InvalidEncoding,
        backend_native.privateKeyPairsWithCertificate(&key, &trailing),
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
            backend_native.privateKeyPairsWithCertificate(&key, der),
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
    try testing.expect(try backend_native.privateKeyPairsWithCertificate(&p384, &p384_cert));
    try testing.expect(!try backend_native.privateKeyPairsWithCertificate(&p384, &ed25519_cert));

    var ed25519 = try backend_native.privateKeyFromDer(&fixtures.native_ed25519_pkcs8_der);
    defer backend_native.freeEcKey(&ed25519);
    try testing.expect(try backend_native.privateKeyPairsWithCertificate(&ed25519, &ed25519_cert));
    try testing.expect(!try backend_native.privateKeyPairsWithCertificate(&ed25519, &p384_cert));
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
        try backend_native.p256SharedSecretDerive(&ours, &peer, &shared);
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
            backend_native.p256SharedSecretDerive(&ours, &peer, &shared),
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
    return backend_native.p384RawPublicKeyFromPrivate(&key);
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
        backend_native.p256SharedSecretDerive(&ours, &peer, out)
    else
        backend_native.p384SharedSecretDerive(&ours, &peer, out);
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
    const linked_a_public = try Linked.rawPublicKeyFromPrivate(&linked_a);
    const linked_b_public = try Linked.rawPublicKeyFromPrivate(&linked_b);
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
    try Linked.sharedSecretDerive(&linked_a, &linked_a_peer, &linked_ab);
    try Linked.sharedSecretDerive(&linked_b, &linked_b_peer, &linked_ba);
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
        try backend.sign.keyScheme(&key),
    );

    var out: [72]u8 = undefined;
    _ = try backend.sign.sign(
        &key,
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

// The facade parses PBES2 before dispatch, so a hostile work factor or KDF
// cannot reach native PBKDF2 or any libcrypto family. These fixtures use the
// same password as the valid encrypted key above and reject without deriving it.
test "backend.sign: PBES2 work factor, KDF, and parameters are bounded on every lane" {
    try testing.expectError(
        error.InvalidDer,
        backend.sign.privateKeyFromPemWithPassword(
            fixtures.ec_p256_key_encrypted_high_iteration_pem, // 1,000,001
            "crypto-test",
        ),
    );
    try testing.expectError(
        error.InvalidDer,
        backend.sign.privateKeyFromPemWithPassword(
            fixtures.ec_p256_key_encrypted_malformed_params_pem,
            "crypto-test",
        ),
    );
    try testing.expectError(
        error.InvalidDer,
        backend.sign.privateKeyFromPemWithPassword(
            fixtures.ec_p256_key_encrypted_scrypt_pem,
            "crypto-test",
        ),
    );
}

// Neither privateKeyFromDer implementation accepts EncryptedPrivateKeyInfo:
// there is no password argument. It therefore cannot reach PBKDF2 at all.
test "backend.sign: encrypted PKCS8 DER is rejected without a password" {
    const pem = fixtures.ec_p256_key_encrypted_high_iteration_pem;
    const block = (try encrypted_key.parsePemBlock(pem, 0)).?;
    var der: [encrypted_key.max_private_key_der_len]u8 = undefined;
    const der_len = try encrypted_key.decodeBase64(&der, block.body);
    if (backend.sign.privateKeyFromDer(der[0..der_len])) |loaded| {
        var key = loaded;
        backend.sign.freeKey(&key);
        return error.AcceptedEncryptedDer;
    } else |_| {}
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

test "backend.sign: Ed25519 scheme rejects a non-Ed25519 key" {
    if (!backend.supportsScheme(.ed25519)) return error.SkipZigTest;
    if (!backend.supportsScheme(.ecdsa_p256_sha256)) return error.SkipZigTest;
    const scalar: [32]u8 = @splat(1);
    var key = backend.sign.privateKeyFromP256Scalar(&scalar) catch return error.SkipZigTest;
    defer backend.sign.freeKey(&key);
    var out: [backend.sign.ed25519_signature_len]u8 = undefined;
    try testing.expectError(
        error.LibcryptoFailed,
        backend.sign.sign(&key, .ed25519, "msg", &out, .random),
    );
}

test "backend.sign: Ed25519 rejects the identity public key" {
    if (!backend.supportsScheme(.ed25519)) return error.SkipZigTest;
    var raw_public: backend.sign.Ed25519PublicKey = @splat(0);
    raw_public[0] = 1;
    var public = backend.sign.publicKeyFromEd25519Raw(&raw_public) catch return error.SkipZigTest;
    defer backend.sign.freeKey(&public);
    var signature: backend.sign.Ed25519SignatureBuffer = @splat(0);
    signature[0] = 1; // R = identity, S = 0
    try testing.expectError(
        error.SignatureVerificationFailed,
        backend.sign.verify(&public, .ed25519, "msg", &signature),
    );
}

test "backend.sign: Ed25519 raw public from a public handle" {
    if (!backend.supportsScheme(.ed25519)) return error.SkipZigTest;
    var raw_public: backend.sign.Ed25519PublicKey = @splat(0);
    raw_public[0] = 1;
    var public = backend.sign.publicKeyFromEd25519Raw(&raw_public) catch return error.SkipZigTest;
    defer backend.sign.freeKey(&public);
    const got = backend.sign.ed25519RawPublicKeyFromPrivate(&public) catch
        return error.LibcryptoFailed;
    try testing.expectEqualSlices(u8, &raw_public, &got);
}

test "backend.sign: privateKeyFromP384Scalar signs and verifies" {
    if (!backend.supportsScheme(.ecdsa_p384_sha384)) return error.SkipZigTest;
    const scalar: backend.p384.Scalar = @splat(0x2a);
    var key = try backend.sign.privateKeyFromP384Scalar(&scalar);
    defer backend.sign.freeKey(&key);
    try testing.expectEqual(
        backend.SignatureAlgorithm.ecdsa_p384_sha384,
        try backend.sign.keyScheme(&key),
    );

    var sig_buf: backend.sign.EcdsaP384SignatureBuffer = undefined;
    const sig = try backend.sign.sign(
        &key,
        .ecdsa_p384_sha384,
        "p384 scalar test",
        &sig_buf,
        .random,
    );

    const raw_pub = try backend.p384.rawPublicKeyFromPrivate(&key);
    var pub_key = try backend.p384.publicKeyFromRaw(&raw_pub);
    defer backend.p384.freeKey(&pub_key);
    try backend.sign.verify(&pub_key, .ecdsa_p384_sha384, "p384 scalar test", sig);

    const zero: backend.p384.Scalar = @splat(0);
    if (backend.sign.privateKeyFromP384Scalar(&zero)) |_| {
        return error.AcceptedZeroScalar;
    } else |_| {}
}

test "backend.sign: publicKeyFromSpkiDer and publicKeyFromPem verify P-384, Ed25519, and RSA" {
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
    const ed25519_spki = [_]u8{
        0x30, 0x2a, 0x30, 0x05, 0x06, 0x03, 0x2b, 0x65, 0x70, 0x03, 0x21, 0x00,
        0xa4, 0xe2, 0x4c, 0x39, 0x20, 0x41, 0x5f, 0x0d, 0x0f, 0x86, 0xd2, 0x09,
        0x14, 0xd4, 0x5a, 0x55, 0x3f, 0xca, 0x73, 0xb6, 0x8d, 0xe5, 0x38, 0xb0,
        0x52, 0x88, 0xcd, 0x43, 0xdc, 0x33, 0x8c, 0x54,
    };

    // P-384 SPKI DER + PEM round-trip with matching private key
    if (backend.supportsScheme(.ecdsa_p384_sha384)) {
        var priv = try backend.sign.privateKeyFromDer(&fixtures.native_p384_pkcs8_der);
        defer backend.sign.freeKey(&priv);
        var sig_buf: backend.sign.EcdsaP384SignatureBuffer = undefined;
        const sig = try backend.sign.sign(
            &priv,
            .ecdsa_p384_sha384,
            "spki p384",
            &sig_buf,
            .random,
        );

        var pub_der = try backend.sign.publicKeyFromSpkiDer(&p384_spki);
        defer backend.sign.freeKey(&pub_der);
        try testing.expectEqual(
            backend.SignatureAlgorithm.ecdsa_p384_sha384,
            try backend.sign.keyScheme(&pub_der),
        );
        try backend.sign.verify(&pub_der, .ecdsa_p384_sha384, "spki p384", sig);

        var b64_buf: [256]u8 = undefined;
        const b64 = std.base64.standard.Encoder.encode(&b64_buf, &p384_spki);
        var pem_buf: [384]u8 = undefined;
        const pem = try std.mem.print(
            &pem_buf,
            "-----BEGIN PUBLIC KEY-----\n{s}\n-----END PUBLIC KEY-----\n",
            .{b64},
        );
        var pub_pem = try backend.sign.publicKeyFromPem(pem);
        defer backend.sign.freeKey(&pub_pem);
        try backend.sign.verify(&pub_pem, .ecdsa_p384_sha384, "spki p384", sig);
    }

    // Ed25519 SPKI DER round-trip
    if (backend.supportsScheme(.ed25519)) {
        var priv = try backend.sign.privateKeyFromDer(&fixtures.native_ed25519_pkcs8_der);
        defer backend.sign.freeKey(&priv);
        var sig_buf: backend.sign.Ed25519SignatureBuffer = undefined;
        const sig = try backend.sign.sign(
            &priv,
            .ed25519,
            "spki ed25519",
            &sig_buf,
            .deterministic,
        );

        var pub_der = try backend.sign.publicKeyFromSpkiDer(&ed25519_spki);
        defer backend.sign.freeKey(&pub_der);
        try testing.expectEqual(
            backend.SignatureAlgorithm.ed25519,
            try backend.sign.keyScheme(&pub_der),
        );
        try backend.sign.verify(&pub_der, .ed25519, "spki ed25519", sig);
    }

    // Trailing bytes on SPKI DER must be rejected on every backend.
    const trailing = ed25519_spki ++ [_]u8{0x00};
    if (backend.sign.publicKeyFromSpkiDer(&trailing)) |k| {
        var mut_k = k;
        backend.sign.freeKey(&mut_k);
        return error.AcceptedTrailingBytes;
    } else |_| {}

    // Non-PUBLIC-KEY PEM must be rejected.
    if (backend.sign.publicKeyFromPem(fixtures.ec_p256_key_pem)) |k| {
        var mut_k = k;
        backend.sign.freeKey(&mut_k);
        return error.AcceptedPrivateKeyAsPublic;
    } else |_| {}
}

// SEC 1 §3.2.2 — P-384 public key derivation must match std's scalar
// multiplication on the fastp path and the std fallback.
test "backend.native: P-384 public key matches std" {
    const scalar: [48]u8 = hex(
        "000102030405060708090a0b0c0d0e0f" ++
            "101112131415161718191a1b1c1d1e1f" ++
            "202122232425262728292a2b2c2d2e2f",
    );
    const expected = (P384.basePoint.mul(scalar, .big) catch unreachable).toUncompressedSec1();
    var key = try backend_native.p384PrivateKeyFromSecret(&scalar);
    defer backend_native.freeEcKey(&key);
    const actual = try backend_native.p384RawPublicKeyFromPrivate(&key);
    try testing.expectEqualSlices(u8, &expected, &actual);
}

// Wycheproof ecdh_secp384r1_test.json tcId 1, on the native backend directly.
test "backend.native: P-384 Wycheproof tcId 1 shared secret" {
    const scalar: [48]u8 = hex(
        "766e61425b2da9f846c09fc3564b93a6f8603b7392c785165bf20da948c49fd1" ++
            "fb1dee4edd64356b9f21c588b75dfd81",
    );
    const peer_pub: [97]u8 = hex(
        "04790a6e059ef9a5940163183d4a7809135d29791643fc43a2f17ee8bf677ab84f" ++
            "791b64a6be15969ffa012dd9185d8796d9b954baa8a75e82df711b3b56eadff6b" ++
            "0f668c3b26b4b1aeb308a1fcc1c680d329a6705025f1c98a0b5e5bfcb163caa",
    );
    const want: [48]u8 = hex(
        "6461defb95d996b24296f5a1832b34db05ed031114fbe7d98d098f93859866e4" ++
            "de1e229da71fef0c77fe49b249190135",
    );
    var priv = try backend_native.p384PrivateKeyFromSecret(&scalar);
    defer backend_native.freeEcKey(&priv);
    var peer = try backend_native.p384PublicKeyFromRaw(&peer_pub);
    defer backend_native.freeEcKey(&peer);
    var shared: [48]u8 = undefined;
    try backend_native.p384SharedSecretDerive(&priv, &peer, &shared);
    try testing.expectEqualSlices(u8, &want, &shared);
}

// RFC 8446 §4.4.3 — native P-384 signing and verification interoperate with
// std's independent ECDSA implementation in both directions.
test "backend.native: P-384 ECDSA interoperates with std" {
    const Scheme = std.crypto.sign.ecdsa.EcdsaP384Sha384;
    const scalar: [48]u8 = hex(
        "000102030405060708090a0b0c0d0e0f" ++
            "101112131415161718191a1b1c1d1e1f" ++
            "202122232425262728292a2b2c2d2e2f",
    );
    const message = "P-384 native/std interop";

    var private_key = try backend_native.p384PrivateKeyFromSecret(&scalar);
    defer backend_native.freeEcKey(&private_key);
    const public_bytes = try backend_native.p384RawPublicKeyFromPrivate(&private_key);
    var public_key = try backend_native.p384PublicKeyFromRaw(&public_bytes);
    defer backend_native.freeEcKey(&public_key);

    var native_buf: [160]u8 = undefined;
    const native_sig = try backend_native.signatureSign(
        &private_key,
        .ecdsa_p384_sha384,
        message,
        &native_buf,
        .deterministic,
    );
    const std_public = try Scheme.PublicKey.fromSec1(&public_bytes);
    const std_native_sig = try Scheme.Signature.fromDer(native_sig);
    try std_native_sig.verify(message, std_public);

    const key_pair = try Scheme.KeyPair.fromSecretKey(
        try Scheme.SecretKey.fromBytes(scalar),
    );
    const std_sig = try key_pair.sign(message, null);
    var std_der_buf: [Scheme.Signature.der_encoded_length_max]u8 = undefined;
    const std_der = std_sig.toDer(&std_der_buf);
    try backend_native.signatureVerify(
        &public_key,
        .ecdsa_p384_sha384,
        message,
        std_der,
    );
}

// RFC 6979 A.2.7 / Wycheproof ecdh_secp521r1_test.json — P-521 ECDH through
// the native backend.
test "backend.native: P-521 Wycheproof ECDH vector" {
    if (!backend_native.supportsCurve(.p521)) return error.SkipZigTest;
    const scalar: [66]u8 = hex(
        "01939982b529596ce77a94bc6efd03e92c21a849eb4f87b8f619d506efc9bb22" ++
            "e7c61640c90d598f795b64566dc6df43992ae34a1341d458574440a7371f611c7dcd",
    );
    const peer_pub: [133]u8 = hex(
        "040064da3e94733db536a74a0d8a5cb2265a31c54a1da6529a198377fbd38575d9" ++
            "d79769ca2bdf2d4c972642926d444891a652e7f492337251adf1613cf3077999b5" ++
            "ce00e04ad19cf9fd4722b0c824c069f70c3c0e7ebc5288940dfa92422152ae4a4f" ++
            "79183ced375afb54db1409ddf338b85bb6dbfc5950163346bb63a90a70c5aba098f7",
    );
    const want: [66]u8 = hex(
        "01f1e410f2c6262bce6879a3f46dfb7dd11d30eeee9ab49852102e1892201dd10f" ++
            "27266c2cf7cbccc7f6885099043dad80ff57f0df96acf283fb090de53df95f7d87",
    );
    var priv = try backend_native.p521PrivateKeyFromSecret(&scalar);
    defer backend_native.freeEcKey(&priv);
    var peer = try backend_native.p521PublicKeyFromRaw(&peer_pub);
    defer backend_native.freeEcKey(&peer);
    var shared: [66]u8 = undefined;
    try backend_native.p521SharedSecretDerive(&priv, &peer, &shared);
    try testing.expectEqualSlices(u8, &want, &shared);
}

fn expectEcdsaP521FacadeRoundTrip(scalar: *const [66]u8) !void {
    var private_key = try backend.sign.privateKeyFromP521Scalar(scalar);
    defer backend.sign.freeKey(&private_key);
    const public_bytes = try backend.p521.rawPublicKeyFromPrivate(&private_key);
    var public_key = try backend.p521.publicKeyFromRaw(&public_bytes);
    defer backend.sign.freeKey(&public_key);

    var other_scalar: [66]u8 = @splat(0);
    other_scalar[65] = 0x42;
    var other_private = try backend.sign.privateKeyFromP521Scalar(&other_scalar);
    defer backend.sign.freeKey(&other_private);
    const other_bytes = try backend.p521.rawPublicKeyFromPrivate(&other_private);
    var other_public = try backend.p521.publicKeyFromRaw(&other_bytes);
    defer backend.sign.freeKey(&other_public);

    const message = "ECDSA P-521 facade round-trip";
    var signature_buf: backend.sign.EcdsaP521SignatureBuffer = undefined;
    const signature = try backend.sign.sign(
        &private_key,
        .ecdsa_p521_sha512,
        message,
        &signature_buf,
        .deterministic,
    );
    try backend.sign.verify(&public_key, .ecdsa_p521_sha512, message, signature);
    try testing.expectError(
        error.SignatureVerificationFailed,
        backend.sign.verify(&public_key, .ecdsa_p521_sha512, "wrong message", signature),
    );
    try testing.expectError(
        error.SignatureVerificationFailed,
        backend.sign.verify(&other_public, .ecdsa_p521_sha512, message, signature),
    );
    try testing.expectError(
        error.InvalidEncoding,
        backend.sign.verify(&public_key, .ecdsa_p521_sha512, message, "not DER"),
    );
}

test "backend.sign: ECDSA P-521 facade round-trip and rejection" {
    const scalar: [66]u8 = hex(
        "000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f" ++
            "202122232425262728292a2b2c2d2e2f303132333435363738393a3b3c3d3e3f" ++
            "4041",
    );
    if (!backend.supportsScheme(.ecdsa_p521_sha512)) return error.SkipZigTest;
    try expectEcdsaP521FacadeRoundTrip(&scalar);

    const zero: [66]u8 = @splat(0);
    if (backend.sign.privateKeyFromP521Scalar(&zero)) |_| {
        return error.AcceptedZeroScalar;
    } else |_| {}
}

test "backend.sign: P-521 privateKeyFromP521Scalar signs and verifies" {
    if (!backend.supportsScheme(.ecdsa_p521_sha512)) return error.SkipZigTest;
    var scalar: [66]u8 = @splat(0);
    scalar[65] = 0x2a;
    var key = try backend.sign.privateKeyFromP521Scalar(&scalar);
    defer backend.sign.freeKey(&key);
    try testing.expectEqual(
        backend.SignatureAlgorithm.ecdsa_p521_sha512,
        try backend.sign.keyScheme(&key),
    );
}

// Native/libcrypto differential for P-521: both implementations derive the
// same public key and shared secret, and each verifies the other's ECDSA
// signature.
test "backend.native differential: P-521 ECDH and ECDSA match libcrypto" {
    if (comptime backend.native_selected) return error.SkipZigTest;
    if (!backend_native.supportsCurve(.p521)) return error.SkipZigTest;

    var a: [66]u8 = @splat(0);
    var b: [66]u8 = @splat(0);
    a[65] = 0x11;
    b[65] = 0x22;

    var linked_a = try backend.p521.privateKeyFromSecret(&a);
    defer backend.p521.freeKey(&linked_a);
    var linked_b = try backend.p521.privateKeyFromSecret(&b);
    defer backend.p521.freeKey(&linked_b);
    const linked_a_pub = try backend.p521.rawPublicKeyFromPrivate(&linked_a);
    const linked_b_pub = try backend.p521.rawPublicKeyFromPrivate(&linked_b);

    var native_a = try backend_native.p521PrivateKeyFromSecret(&a);
    defer backend_native.freeEcKey(&native_a);
    var native_b = try backend_native.p521PrivateKeyFromSecret(&b);
    defer backend_native.freeEcKey(&native_b);
    const native_a_pub = try backend_native.p521RawPublicKeyFromPrivate(&native_a);
    const native_b_pub = try backend_native.p521RawPublicKeyFromPrivate(&native_b);
    try testing.expectEqualSlices(u8, &linked_a_pub, &native_a_pub);
    try testing.expectEqualSlices(u8, &linked_b_pub, &native_b_pub);

    var linked_a_peer = try backend.p521.publicKeyFromRaw(&linked_b_pub);
    defer backend.p521.freeKey(&linked_a_peer);
    var native_b_peer = try backend_native.p521PublicKeyFromRaw(&native_a_pub);
    defer backend_native.freeEcKey(&native_b_peer);
    var linked_shared: [66]u8 = undefined;
    var native_shared: [66]u8 = undefined;
    try backend.p521.sharedSecretDerive(&linked_a, &linked_a_peer, &linked_shared);
    try backend_native.p521SharedSecretDerive(&native_b, &native_b_peer, &native_shared);
    try testing.expectEqualSlices(u8, &linked_shared, &native_shared);

    const message = "P-521 native/libcrypto differential";
    var native_buf: [160]u8 = undefined;
    const native_sig = try backend_native.signatureSign(
        &native_a,
        .ecdsa_p521_sha512,
        message,
        &native_buf,
        .deterministic,
    );
    var linked_pub = try backend.p521.publicKeyFromRaw(&linked_a_pub);
    defer backend.p521.freeKey(&linked_pub);
    try backend.sign.verify(&linked_pub, .ecdsa_p521_sha512, message, native_sig);

    var linked_buf: [160]u8 = undefined;
    const linked_sig = try backend.sign.sign(
        &linked_a,
        .ecdsa_p521_sha512,
        message,
        &linked_buf,
        .deterministic,
    );
    var native_pub = try backend_native.p521PublicKeyFromRaw(&native_a_pub);
    defer backend_native.freeEcKey(&native_pub);
    try backend_native.signatureVerify(
        &native_pub,
        .ecdsa_p521_sha512,
        message,
        linked_sig,
    );
}

// SEC 1 §2.3.3/§2.3.4 — P-521 rejects malformed and non-canonical public points.
test "backend.native: P-521 rejects malformed public points" {
    if (!backend_native.supportsCurve(.p521)) return error.SkipZigTest;
    var scalar: [66]u8 = @splat(0);
    scalar[65] = 0x42;
    var valid = try backend_native.p521PrivateKeyFromSecret(&scalar);
    defer backend_native.freeEcKey(&valid);
    const valid_public = try backend_native.p521RawPublicKeyFromPrivate(&valid);

    var off_curve: [133]u8 = @splat(0);
    off_curve[0] = 0x04;
    off_curve[66] = 1; // x = 1, y = 0
    const zero_point: [133]u8 = @splat(0);
    var non_canonical: [133]u8 = @splat(0xff);
    non_canonical[0] = 0x04;

    for ([_]*const [133]u8{ &off_curve, &zero_point, &non_canonical }) |invalid| {
        try testing.expectError(
            error.IdentityElement,
            backend_native.p521PublicKeyFromRaw(invalid),
        );
    }
    try testing.expectEqual(@as(u8, 0x04), valid_public[0]);
}

// ---------------------------------------------------------------------------
// SPKI policy, strict DER verification, compressed-key export, and EC residue
// ---------------------------------------------------------------------------

const oid_ec_public_key = [_]u8{ 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x02, 0x01 };
const oid_p256 = [_]u8{ 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x03, 0x01, 0x07 };
const oid_p384 = [_]u8{ 0x2b, 0x81, 0x04, 0x00, 0x22 };
const oid_p521 = [_]u8{ 0x2b, 0x81, 0x04, 0x00, 0x23 };

fn ecTestWriteDerTlv(out: []u8, pos: *usize, tag: u8, body: []const u8) void {
    out[pos.*] = tag;
    pos.* += 1;
    if (body.len < 128) {
        out[pos.*] = @intCast(body.len);
        pos.* += 1;
    } else {
        out[pos.*] = 0x81;
        out[pos.* + 1] = @intCast(body.len);
        pos.* += 2;
    }
    @memcpy(out[pos.*..][0..body.len], body);
    pos.* += body.len;
}

fn ecTestSpkiDer(oid: []const u8, point: []const u8, out: *[180]u8) []const u8 {
    var alg_body: [32]u8 = undefined;
    var alg_len: usize = 0;
    ecTestWriteDerTlv(&alg_body, &alg_len, 0x06, &oid_ec_public_key);
    ecTestWriteDerTlv(&alg_body, &alg_len, 0x06, oid);
    var bit_body: [140]u8 = undefined;
    bit_body[0] = 0;
    @memcpy(bit_body[1..][0..point.len], point);
    var content: [170]u8 = undefined;
    var content_len: usize = 0;
    ecTestWriteDerTlv(&content, &content_len, 0x30, alg_body[0..alg_len]);
    ecTestWriteDerTlv(&content, &content_len, 0x03, bit_body[0 .. 1 + point.len]);
    var out_len: usize = 0;
    ecTestWriteDerTlv(out, &out_len, 0x30, content[0..content_len]);
    return out[0..out_len];
}

fn ecTestSpkiPem(der: []const u8, out: []u8) ![]const u8 {
    var b64: [1024]u8 = undefined;
    const body = std.base64.standard.Encoder.encode(&b64, der);
    return std.mem.print(
        out,
        "-----BEGIN PUBLIC KEY-----\n{s}\n-----END PUBLIC KEY-----\n",
        .{body},
    );
}

fn ecTestExpectSpkiRejected(der: []const u8) !void {
    const expected = if (comptime backend.native_selected) "InvalidDer" else "InvalidEncoding";
    if (backend.sign.publicKeyFromSpkiDer(der)) |key| {
        var mut = key;
        backend.sign.freeKey(&mut);
        return error.AcceptedRejectedSpki;
    } else |err| try testing.expectEqualStrings(expected, @errorName(err));

    var pem_buf: [1024]u8 = undefined;
    const pem = try ecTestSpkiPem(der, &pem_buf);
    if (backend.sign.publicKeyFromPem(pem)) |key| {
        var mut = key;
        backend.sign.freeKey(&mut);
        return error.AcceptedRejectedSpki;
    } else |err| try testing.expectEqualStrings(expected, @errorName(err));
}

// RSA-1024, X25519, and P-224 SPKIs are well formed but outside the key
// policy. A policy rejection must free the loaded EVP_PKEY once (F1).
test "backend.sign: policy-rejected SPKI keys are refused without crashing" {
    inline for (.{
        .{ &fixtures.spki_rsa1024_der, "UnsupportedModulusLength" },
        .{ &fixtures.spki_x25519_der, "UnsupportedKeyAlgorithm" },
        .{ &fixtures.spki_p224_der, "UnsupportedCurve" },
    }) |case| {
        const der: []const u8 = case[0];
        const expected = if (comptime backend.native_selected) case[1] else "InvalidEncoding";
        if (backend.sign.publicKeyFromSpkiDer(der)) |key| {
            var mut = key;
            backend.sign.freeKey(&mut);
            return error.AcceptedPolicyRejectedKey;
        } else |err| try testing.expectEqualStrings(expected, @errorName(err));

        var pem_buf: [1024]u8 = undefined;
        const pem = try ecTestSpkiPem(der, &pem_buf);
        if (backend.sign.publicKeyFromPem(pem)) |key| {
            var mut = key;
            backend.sign.freeKey(&mut);
            return error.AcceptedPolicyRejectedKey;
        } else |err| try testing.expectEqualStrings(expected, @errorName(err));
    }
}

fn ecTestCompressedPoint(point: []const u8, out: *[67]u8) []const u8 {
    const coord_len = (point.len - 1) / 2;
    out[0] = 0x02 | (point[point.len - 1] & 1);
    @memcpy(out[1..][0..coord_len], point[1..][0..coord_len]);
    return out[0 .. 1 + coord_len];
}

fn ecTestHybridPoint(point: []const u8, out: *[133]u8) []const u8 {
    @memcpy(out[0..point.len], point);
    out[0] = 0x06 | (point[point.len - 1] & 1);
    return out[0..point.len];
}

// RFC 5480 §2.1.1.1 — every lane accepts the named-curve uncompressed SPKI and
// rejects compressed, hybrid, and explicit-parameter encodings of the same key.
test "backend.sign: EC SPKI rejects compressed, hybrid, and explicit-parameter keys" {
    inline for (.{
        .{
            &fixtures.p256_public_sec1,
            &oid_p256,
            &fixtures.spki_p256_explicit_der,
            types.SignatureAlgorithm.ecdsa_p256_sha256,
            fixtures.ec_p256_key_pem,
        },
        .{
            &fixtures.p384_public_sec1,
            &oid_p384,
            &fixtures.spki_p384_explicit_der,
            types.SignatureAlgorithm.ecdsa_p384_sha384,
            fixtures.ec_p384_key_pem,
        },
        .{
            &fixtures.p521_public_sec1,
            &oid_p521,
            &fixtures.spki_p521_explicit_der,
            types.SignatureAlgorithm.ecdsa_p521_sha512,
            fixtures.ec_p521_key_pem,
        },
    }) |case| {
        const point: []const u8 = case[0];
        const oid: []const u8 = case[1];
        const explicit_der: []const u8 = case[2];
        const scheme: types.SignatureAlgorithm = case[3];
        const private_pem: []const u8 = case[4];
        if (comptime !backend.supportsScheme(scheme)) continue;

        var spki_buf: [180]u8 = undefined;
        const uncompressed = ecTestSpkiDer(oid, point, &spki_buf);
        var pub_der = try backend.sign.publicKeyFromSpkiDer(uncompressed);
        defer backend.sign.freeKey(&pub_der);
        try testing.expectEqual(scheme, try backend.sign.keyScheme(&pub_der));
        var pem_buf: [1024]u8 = undefined;
        var pub_pem = try backend.sign.publicKeyFromPem(
            try ecTestSpkiPem(uncompressed, &pem_buf),
        );
        defer backend.sign.freeKey(&pub_pem);
        try testing.expectEqual(scheme, try backend.sign.keyScheme(&pub_pem));

        var priv = try backend.sign.privateKeyFromPem(private_pem);
        defer backend.sign.freeKey(&priv);
        var sig_buf: [160]u8 = undefined;
        const sig = try backend.sign.sign(
            &priv,
            scheme,
            "ec spki policy",
            &sig_buf,
            .deterministic,
        );
        try backend.sign.verify(&pub_der, scheme, "ec spki policy", sig);
        try backend.sign.verify(&pub_pem, scheme, "ec spki policy", sig);

        var compressed_buf: [67]u8 = undefined;
        const compressed_point = ecTestCompressedPoint(point, &compressed_buf);
        try ecTestExpectSpkiRejected(ecTestSpkiDer(oid, compressed_point, &spki_buf));

        var hybrid_buf: [133]u8 = undefined;
        const hybrid_point = ecTestHybridPoint(point, &hybrid_buf);
        try ecTestExpectSpkiRejected(ecTestSpkiDer(oid, hybrid_point, &spki_buf));

        try ecTestExpectSpkiRejected(explicit_der);
    }
}

// RFC 3279 §2.2.3 — a non-canonical DER encoding is InvalidEncoding on every
// lane, and a canonical signature that fails the equation is
// SignatureVerificationFailed, never LibcryptoFailed (F6).
fn ecTestExpectStrictEcdsaDer(
    pub_key: backend.sign.pkey,
    scheme: types.SignatureAlgorithm,
) !void {
    const canonical = [_]u8{ 0x30, 0x06, 0x02, 0x01, 0x01, 0x02, 0x01, 0x01 };
    try testing.expectError(
        error.SignatureVerificationFailed,
        backend.sign.verify(&pub_key, scheme, "strict DER", &canonical),
    );
    const zero_r = [_]u8{ 0x30, 0x06, 0x02, 0x01, 0x00, 0x02, 0x01, 0x01 };
    try testing.expectError(
        error.SignatureVerificationFailed,
        backend.sign.verify(&pub_key, scheme, "strict DER", &zero_r),
    );
    const zero_s = [_]u8{ 0x30, 0x06, 0x02, 0x01, 0x01, 0x02, 0x01, 0x00 };
    try testing.expectError(
        error.SignatureVerificationFailed,
        backend.sign.verify(&pub_key, scheme, "strict DER", &zero_s),
    );
    const non_canonical = [_][]const u8{
        "\x30\x07\x02\x02\x00\x01\x02\x01\x01",
        "\x30\x06\x02\x01\x80\x02\x01\x01",
        "\x30\x06\x02\x01\x01\x02\x01\x80",
        "\x30\x06\x02\x01\x01\x02\x01\x01\x00",
        "not DER",
    };
    for (non_canonical) |sig| {
        try testing.expectError(
            error.InvalidEncoding,
            backend.sign.verify(&pub_key, scheme, "strict DER", sig),
        );
    }
}

test "backend.sign: ECDSA verification rejects non-canonical DER on every lane" {
    {
        const scalar: [32]u8 = hex(
            "000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f",
        );
        var priv = try backend.sign.privateKeyFromP256Scalar(&scalar);
        defer backend.sign.freeKey(&priv);
        const raw = try backend.p256.rawPublicKeyFromPrivate(&priv);
        var pub_key = try backend.p256.publicKeyFromRaw(&raw);
        defer backend.sign.freeKey(&pub_key);
        try ecTestExpectStrictEcdsaDer(pub_key, .ecdsa_p256_sha256);
    }
    {
        const scalar: [48]u8 = hex(
            "000102030405060708090a0b0c0d0e0f" ++
                "101112131415161718191a1b1c1d1e1f" ++
                "202122232425262728292a2b2c2d2e2f",
        );
        var priv = try backend.sign.privateKeyFromP384Scalar(&scalar);
        defer backend.sign.freeKey(&priv);
        const raw = try backend.p384.rawPublicKeyFromPrivate(&priv);
        var pub_key = try backend.p384.publicKeyFromRaw(&raw);
        defer backend.sign.freeKey(&pub_key);
        try ecTestExpectStrictEcdsaDer(pub_key, .ecdsa_p384_sha384);
    }
    if (backend.supportsScheme(.ecdsa_p521_sha512)) {
        const scalar: [66]u8 = hex(
            "000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f" ++
                "202122232425262728292a2b2c2d2e2f303132333435363738393a3b3c3d3e3f" ++
                "4041",
        );
        var priv = try backend.sign.privateKeyFromP521Scalar(&scalar);
        defer backend.sign.freeKey(&priv);
        const raw = try backend.p521.rawPublicKeyFromPrivate(&priv);
        var pub_key = try backend.p521.publicKeyFromRaw(&raw);
        defer backend.sign.freeKey(&pub_key);
        try ecTestExpectStrictEcdsaDer(pub_key, .ecdsa_p521_sha512);
    }
}

// SEC 1 §2.3.3 — a P-521 private key may embed a compressed public point.
// Exporting it must produce the 133-byte uncompressed SEC1 point on every
// lane, including OpenSSL 4.1, AWS-LC, and BoringSSL (curves-mythos F3).
test "backend.sign: compressed P-521 private-key fixture exports uncompressed public key" {
    if (!backend.supportsScheme(.ecdsa_p521_sha512)) return error.SkipZigTest;
    var compressed = try backend.sign.privateKeyFromPem(fixtures.ec_p521_key_compressed_pem);
    defer backend.sign.freeKey(&compressed);
    var normal = try backend.sign.privateKeyFromPem(fixtures.ec_p521_key_pem);
    defer backend.sign.freeKey(&normal);

    const compressed_public = try backend.p521.rawPublicKeyFromPrivate(&compressed);
    const normal_public = try backend.p521.rawPublicKeyFromPrivate(&normal);
    try testing.expectEqual(@as(u8, 0x04), compressed_public[0]);
    try testing.expectEqualSlices(u8, &normal_public, &compressed_public);
    try testing.expectEqual(
        types.SignatureAlgorithm.ecdsa_p521_sha512,
        try backend.sign.keyScheme(&compressed),
    );

    var sig_buf: backend.sign.EcdsaP521SignatureBuffer = undefined;
    const sig = try backend.sign.sign(
        &compressed,
        .ecdsa_p521_sha512,
        "compressed p521",
        &sig_buf,
        .deterministic,
    );
    var pub_key = try backend.p521.publicKeyFromRaw(&normal_public);
    defer backend.sign.freeKey(&pub_key);
    try backend.sign.verify(&pub_key, .ecdsa_p521_sha512, "compressed p521", sig);
}

fn residueStackPointer() usize {
    if (comptime builtin.target.cpu.arch == .x86_64) {
        return asm volatile ("mov %%rsp, %[ret]"
            : [ret] "=r" (-> usize),
        );
    }
    if (comptime builtin.target.cpu.arch == .aarch64) {
        return asm volatile ("mov %[ret], sp"
            : [ret] "=r" (-> usize),
        );
    }
    unreachable;
}

fn expectResidueAbsent(snapshot: []const u8, label: []const u8, secret: []const u8) !void {
    if (std.mem.find(u8, snapshot, secret)) |offset| {
        print("EC facade stack residue {s} at {d}\n", .{ label, offset });
        return error.SecretResidue;
    }
}

fn expectKeyPointerParam(comptime function: anytype, comptime index: usize) !void {
    const fn_info = @typeInfo(@TypeOf(function)).@"fn";
    try testing.expectEqual(*const backend_native.pkey, fn_info.param_types[index].?);
}

fn expectFacadeKeyPointerParam(
    comptime Key: type,
    comptime function: anytype,
    comptime index: usize,
) !void {
    const fn_info = @typeInfo(@TypeOf(function)).@"fn";
    try testing.expectEqual(*const Key, fn_info.param_types[index].?);
}

// The native EC private-key entry points and the public facade take
// *const pkey; a by-value pkey parameter copies the whole union
// (F7 / curves-mythos F2).
test "native EC private-key entry points take pkey pointers" {
    if (comptime !backend.native_selected) return error.SkipZigTest;
    try expectKeyPointerParam(backend_native.signatureSign, 0);
    try expectKeyPointerParam(backend_native.p256SharedSecretDerive, 0);
    try expectKeyPointerParam(backend_native.p256SharedSecretDerive, 1);
    try expectKeyPointerParam(backend_native.p384SharedSecretDerive, 0);
    try expectKeyPointerParam(backend_native.p384SharedSecretDerive, 1);
    try expectKeyPointerParam(backend_native.p521SharedSecretDerive, 0);
    try expectKeyPointerParam(backend_native.p521SharedSecretDerive, 1);
    try expectKeyPointerParam(backend_native.p256RawPublicKeyFromPrivate, 0);
    try expectKeyPointerParam(backend_native.p384RawPublicKeyFromPrivate, 0);
    try expectKeyPointerParam(backend_native.p521RawPublicKeyFromPrivate, 0);
    try expectKeyPointerParam(backend_native.ed25519RawPublicKeyFromPrivate, 0);
    try expectKeyPointerParam(backend_native.keyScheme, 0);
    try expectKeyPointerParam(backend_native.signatureVerify, 0);
    try expectKeyPointerParam(backend_native.privateKeyPairsWithCertificate, 0);

    inline for (.{ backend.p256, backend.p384, backend.p521 }) |Curve| {
        try expectFacadeKeyPointerParam(Curve.pkey, Curve.rawPublicKeyFromPrivate, 0);
        try expectFacadeKeyPointerParam(Curve.pkey, Curve.sharedSecretDerive, 0);
        try expectFacadeKeyPointerParam(Curve.pkey, Curve.sharedSecretDerive, 1);
    }
    try expectFacadeKeyPointerParam(backend.sign.pkey, backend.sign.keyScheme, 0);
    try expectFacadeKeyPointerParam(
        backend.sign.pkey,
        backend.sign.privateKeyPairsWithCertificate,
        0,
    );
    try expectFacadeKeyPointerParam(
        backend.sign.pkey,
        backend.sign.ed25519RawPublicKeyFromPrivate,
        0,
    );
    try expectFacadeKeyPointerParam(backend.sign.pkey, backend.sign.sign, 0);
    try expectFacadeKeyPointerParam(backend.sign.pkey, backend.sign.verify, 0);
}

// The native EC private-key facade passes the key handle by pointer; a
// by-value pkey argument leaves the whole scalar below the stack pointer
// (F7 / curves-mythos F2). Debug builds copy the tagged union for any
// `key.*` access, so the residue probe runs in the optimized modes.
//
// The helpers are `noinline` so their frames live below the test's snapshot
// stack pointer: a by-value facade parameter (or another un-wiped local copy)
// in the helper would be visible after it returns. Each helper builds a local
// key, wipes it with `freeKey`, and exercises the public facade.
noinline fn residueFacadeP256(
    key: *const backend.p256.pkey,
    peer: *const backend.p256.pkey,
) void {
    _ = backend.p256.rawPublicKeyFromPrivate(key) catch unreachable;
    var shared: [32]u8 = undefined;
    backend.p256.sharedSecretDerive(key, peer, &shared) catch unreachable;
    var sig: [160]u8 = undefined;
    const signature = backend.sign.sign(
        key,
        .ecdsa_p256_sha256,
        "residue",
        &sig,
        .deterministic,
    ) catch unreachable;
    _ = backend.sign.keyScheme(key) catch unreachable;
    _ = backend.sign.privateKeyPairsWithCertificate(
        key,
        &fixtures.server_ecdsa_cert_der,
    ) catch unreachable;
    // Native ECDSA verification takes a public key, but the facade still
    // accepts any key handle; exercise the rejected-private-key path because
    // a by-value facade would copy the private union before returning.
    backend.sign.verify(key, .ecdsa_p256_sha256, "residue", signature) catch return;
}

noinline fn residueFacadeP384(
    key: *const backend.p384.pkey,
    peer: *const backend.p384.pkey,
) void {
    _ = backend.p384.rawPublicKeyFromPrivate(key) catch unreachable;
    var shared: [48]u8 = undefined;
    backend.p384.sharedSecretDerive(key, peer, &shared) catch unreachable;
    var sig: [160]u8 = undefined;
    const signature = backend.sign.sign(
        key,
        .ecdsa_p384_sha384,
        "residue",
        &sig,
        .deterministic,
    ) catch unreachable;
    backend.sign.verify(key, .ecdsa_p384_sha384, "residue", signature) catch return;
}

noinline fn residueFacadeP521(
    key: *const backend.p521.pkey,
    peer: *const backend.p521.pkey,
) void {
    _ = backend.p521.rawPublicKeyFromPrivate(key) catch unreachable;
    var shared: [66]u8 = undefined;
    backend.p521.sharedSecretDerive(key, peer, &shared) catch unreachable;
    var sig: [160]u8 = undefined;
    const signature = backend.sign.sign(
        key,
        .ecdsa_p521_sha512,
        "residue",
        &sig,
        .deterministic,
    ) catch unreachable;
    backend.sign.verify(key, .ecdsa_p521_sha512, "residue", signature) catch return;
}

test "backend facade: EC private-key operations leave no scalar on the stack" {
    if (comptime !backend.native_selected) return error.SkipZigTest;
    if (comptime builtin.mode == .debug) return error.SkipZigTest;
    if (comptime builtin.target.cpu.arch != .x86_64 and
        builtin.target.cpu.arch != .aarch64) return error.SkipZigTest;
    if (comptime !fastp.compiled) return error.SkipZigTest;

    const region_len = 256 * 1024;
    const snapshot = try testing.allocator.alloc(u8, region_len);
    defer testing.allocator.free(snapshot);
    const sp = residueStackPointer();
    const region: [*]volatile u8 = @ptrFromInt(sp - 128 - region_len);

    var p256_scalar: [32]u8 = undefined;
    var p256_peer_scalar: [32]u8 = undefined;
    for (&p256_scalar, 0..) |*byte, i| byte.* = @truncate(0x40 + i);
    for (&p256_peer_scalar, 0..) |*byte, i| byte.* = @truncate(0x80 + i);
    var p256_priv = try backend.p256.privateKeyFromSecret(&p256_scalar);
    defer backend.p256.freeKey(&p256_priv);
    var p256_peer_priv = try backend.p256.privateKeyFromSecret(&p256_peer_scalar);
    defer backend.p256.freeKey(&p256_peer_priv);
    const p256_peer_raw = try backend.p256.rawPublicKeyFromPrivate(&p256_peer_priv);
    var p256_peer = try backend.p256.publicKeyFromRaw(&p256_peer_raw);
    defer backend.p256.freeKey(&p256_peer);

    for (0..region_len) |i| region[i] = 0xa5;
    residueFacadeP256(&p256_priv, &p256_peer);
    for (snapshot, 0..) |*byte, i| byte.* = region[i];
    try expectResidueAbsent(snapshot, "p256 facade", &p256_scalar);

    var p384_scalar: [48]u8 = undefined;
    var p384_peer_scalar: [48]u8 = undefined;
    for (&p384_scalar, 0..) |*byte, i| byte.* = @truncate(0x40 + i);
    for (&p384_peer_scalar, 0..) |*byte, i| byte.* = @truncate(0x80 + i);
    var p384_priv = try backend.p384.privateKeyFromSecret(&p384_scalar);
    defer backend.p384.freeKey(&p384_priv);
    var p384_peer_priv = try backend.p384.privateKeyFromSecret(&p384_peer_scalar);
    defer backend.p384.freeKey(&p384_peer_priv);
    const p384_peer_raw = try backend.p384.rawPublicKeyFromPrivate(&p384_peer_priv);
    var p384_peer = try backend.p384.publicKeyFromRaw(&p384_peer_raw);
    defer backend.p384.freeKey(&p384_peer);

    for (0..region_len) |i| region[i] = 0xa5;
    residueFacadeP384(&p384_priv, &p384_peer);
    for (snapshot, 0..) |*byte, i| byte.* = region[i];
    try expectResidueAbsent(snapshot, "p384 facade", &p384_scalar);

    if (backend.supportsScheme(.ecdsa_p521_sha512)) {
        var p521_scalar: [66]u8 = @splat(0x40);
        var p521_peer_scalar: [66]u8 = @splat(0x80);
        p521_scalar[0] = 0;
        p521_peer_scalar[0] = 0;
        for (p521_scalar[1..], 0..) |*byte, i| byte.* = @truncate(0x20 + i * 3);
        for (p521_peer_scalar[1..], 0..) |*byte, i| byte.* = @truncate(0x60 + i * 5);
        var p521_priv = try backend.p521.privateKeyFromSecret(&p521_scalar);
        defer backend.p521.freeKey(&p521_priv);
        var p521_peer_priv = try backend.p521.privateKeyFromSecret(&p521_peer_scalar);
        defer backend.p521.freeKey(&p521_peer_priv);
        const p521_peer_raw = try backend.p521.rawPublicKeyFromPrivate(&p521_peer_priv);
        var p521_peer = try backend.p521.publicKeyFromRaw(&p521_peer_raw);
        defer backend.p521.freeKey(&p521_peer);

        for (0..region_len) |i| region[i] = 0xa5;
        residueFacadeP521(&p521_priv, &p521_peer);
        for (snapshot, 0..) |*byte, i| byte.* = region[i];
        try expectResidueAbsent(snapshot, "p521 facade", &p521_scalar);
    }
}
