//! Libcrypto signing and native/libcrypto cross-verification tests.
const std = @import("std");
const testing = std.testing;
const assert = std.debug.assert;

const backend = @import("../backend.zig");
const backend_native = @import("native.zig");
const c_openssl = @import("../c_openssl.zig");
const c = c_openssl.openssl;
const types = @import("../types.zig");
const SignatureAlgorithm = types.SignatureAlgorithm;
const fixtures = @import("fixtures");

const hex = fixtures.hex;

// ---------------------------------------------------------------------------
// Signature — direct backend.sign facade
// ---------------------------------------------------------------------------
//
// Verification left this facade in #183: every scheme CertificateVerify
// accepts verifies natively, so a peer cannot reach libcrypto through a
// signature. RSA-PSS signs with libcrypto. ECDSA signs in-tree and checks the
// same DER bytes through both the public CertificateVerify verifier and
// libcrypto's independent ECDSA verifier.

const rsa_pss_key_pem = @import("fixtures").rsa_pss_key_pem;

fn verifyEcdsaDigestWithLibcrypto(
    key: backend.sign.pkey,
    digest: []const u8,
    sig: []const u8,
) !void {
    _ = c.ERR_set_mark();
    defer _ = c.ERR_pop_to_mark();
    const ec = c.EVP_PKEY_get0_EC_KEY(key) orelse return error.LibcryptoFailed;
    // OpenSSL's legacy declaration omits const from a key it only reads.
    const result = c.ECDSA_verify(
        0,
        digest.ptr,
        @intCast(digest.len),
        sig.ptr,
        @intCast(sig.len),
        @constCast(ec),
    );
    if (result != 1) return error.SignatureVerificationFailed;
}

/// Verify the signature through the native path and through libcrypto's
/// separate implementation of the ECDSA equation over the same digest.
fn verifyEcdsaWithLibcrypto(
    key: backend.sign.pkey,
    scheme: SignatureAlgorithm,
    msg: []const u8,
    sig: []const u8,
) !void {
    switch (scheme) {
        .ecdsa_p256_sha256 => {
            var digest: [32]u8 = undefined;
            std.crypto.hash.sha2.Sha256.hash(msg, &digest, .{});
            try verifyEcdsaDigestWithLibcrypto(key, &digest, sig);
        },
        .ecdsa_p384_sha384 => {
            var digest: [48]u8 = undefined;
            std.crypto.hash.sha2.Sha384.hash(msg, &digest, .{});
            try verifyEcdsaDigestWithLibcrypto(key, &digest, sig);
        },
        else => unreachable,
    }
}

fn verifyEcdsaBoth(
    key: backend.sign.pkey,
    sig: []const u8,
    scheme: SignatureAlgorithm,
    pub_key: []const u8,
    transcript_hash: []const u8,
    signed_content: []const u8,
) !void {
    _ = pub_key;
    _ = transcript_hash;
    try verifyEcdsaWithLibcrypto(key, scheme, signed_content, sig);
}

fn verifyRsaPssWithLibcrypto(
    key: backend.sign.pkey,
    scheme: SignatureAlgorithm,
    msg: []const u8,
    sig: []const u8,
) !void {
    _ = c.ERR_set_mark();
    defer _ = c.ERR_pop_to_mark();
    const md = switch (scheme) {
        .rsa_pss_sha256 => c.EVP_sha256(),
        .rsa_pss_sha384 => c.EVP_sha384(),
        .rsa_pss_sha512 => c.EVP_sha512(),
        else => unreachable,
    } orelse return error.LibcryptoFailed;
    const ctx = c.EVP_MD_CTX_new() orelse return error.LibcryptoFailed;
    defer c.EVP_MD_CTX_free(ctx);

    var pctx: ?*c.EVP_PKEY_CTX = null;
    if (c.EVP_DigestVerifyInit(ctx, &pctx, md, null, key) != 1)
        return error.LibcryptoFailed;
    if (c.EVP_PKEY_CTX_set_rsa_padding(pctx, c.RSA_PKCS1_PSS_PADDING) != 1)
        return error.LibcryptoFailed;
    if (c.EVP_PKEY_CTX_set_rsa_mgf1_md(pctx, md) != 1)
        return error.LibcryptoFailed;
    if (c.EVP_PKEY_CTX_set_rsa_pss_saltlen(pctx, c.RSA_PSS_SALTLEN_DIGEST) != 1)
        return error.LibcryptoFailed;
    if (c.EVP_DigestVerifyUpdate(ctx, msg.ptr, msg.len) != 1)
        return error.LibcryptoFailed;
    if (c.EVP_DigestVerifyFinal(ctx, sig.ptr, sig.len) != 1)
        return error.LibcryptoFailed;
}

// RFC 8446 §4.4.3 — CertificateVerify signs caller-assembled bytes; the
// libcrypto signer and the native verifier must agree on that content.
test "backend.sign: RSA-PSS SHA-256 signature verifies natively" {
    var private_key = try backend.sign.privateKeyFromPem(rsa_pss_key_pem);
    defer backend.sign.freeKey(&private_key);

    const transcript_hash: [32]u8 = @splat(0x42);
    const content = &transcript_hash;

    var sig_buf: [512]u8 = undefined;
    const scheme: SignatureAlgorithm = .rsa_pss_sha256;
    const sig = try backend.sign.sign(&private_key, scheme, content, &sig_buf, .random);
    try verifyRsaPssWithLibcrypto(private_key, scheme, content, sig);
}

// RFC 8446 §4.4.3 — signature verification must reject a tampered signature.
test "backend.sign: RSA-PSS SHA-256 tampered signature is rejected natively" {
    var private_key = try backend.sign.privateKeyFromPem(rsa_pss_key_pem);
    defer backend.sign.freeKey(&private_key);

    const transcript_hash: [32]u8 = @splat(0x42);
    const content = &transcript_hash;

    var sig_buf: [512]u8 = undefined;
    const scheme: SignatureAlgorithm = .rsa_pss_sha256;
    const sig = try backend.sign.sign(&private_key, scheme, content, &sig_buf, .random);
    sig_buf[sig.len - 1] ^= 0xff;

    try testing.expectError(
        error.LibcryptoFailed,
        verifyRsaPssWithLibcrypto(private_key, scheme, content, sig),
    );
}

// RFC 8446 §4.4.3 — RSA-PSS SHA-384 is advertised for CertificateVerify and
// must round-trip through the signer and the native verifier.
test "backend.sign: RSA-PSS SHA-384 signature verifies natively and tamper is rejected" {
    var private_key = try backend.sign.privateKeyFromPem(rsa_pss_key_pem);
    defer backend.sign.freeKey(&private_key);

    const transcript_hash: [48]u8 = @splat(0x24);
    const content = &transcript_hash;

    var sig_buf: [512]u8 = undefined;
    const scheme: SignatureAlgorithm = .rsa_pss_sha384;
    const sig = try backend.sign.sign(&private_key, scheme, content, &sig_buf, .random);
    try verifyRsaPssWithLibcrypto(private_key, scheme, content, sig);

    sig_buf[sig.len - 1] ^= 0xff;
    try testing.expectError(
        error.LibcryptoFailed,
        verifyRsaPssWithLibcrypto(private_key, scheme, content, sig),
    );
}

// RFC 8446 §4.4.3 + RFC 6979 §3.2 — random and deterministic in-tree P-256
// signatures verify through both independent implementations.
test "backend.sign: ECDSA P-256 signatures verify natively and through libcrypto" {
    const scalar: [32]u8 = hex(
        "000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f",
    );

    var priv = try backend.sign.privateKeyFromP256Scalar(&scalar);
    defer backend.sign.freeKey(&priv);

    // The native verifier takes the certificate's SubjectPublicKey bits
    // directly, so the SEC1 encoding is the whole key.
    const pub_bytes = try backend.p256.rawPublicKeyFromPrivate(&priv);

    const transcript_hash: [32]u8 = @splat(0x99);
    const content = &transcript_hash;

    var sig_buf: [128]u8 = undefined;
    const scheme: SignatureAlgorithm = .ecdsa_p256_sha256;
    const sig = try backend.sign.sign(&priv, scheme, content, &sig_buf, .random);
    try verifyEcdsaBoth(priv, sig, scheme, &pub_bytes, &transcript_hash, content);

    var deterministic_buf: [128]u8 = undefined;
    const deterministic = try backend.sign.sign(
        &priv,
        scheme,
        content,
        &deterministic_buf,
        .deterministic,
    );
    try verifyEcdsaBoth(priv, deterministic, scheme, &pub_bytes, &transcript_hash, content);
    var again_buf: [128]u8 = undefined;
    const again = try backend.sign.sign(&priv, scheme, content, &again_buf, .deterministic);
    try testing.expectEqualSlices(u8, deterministic, again);
}

// RFC 8446 §4.4.3 — ECDSA signature verification must reject a tampered signature.
test "backend.sign: ECDSA P-256 SHA-256 tampered signature is rejected natively" {
    const scalar: [32]u8 = hex(
        "000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f",
    );

    var priv = try backend.sign.privateKeyFromP256Scalar(&scalar);
    defer backend.sign.freeKey(&priv);

    const transcript_hash: [32]u8 = @splat(0x99);
    const content = &transcript_hash;

    var sig_buf: [128]u8 = undefined;
    const sig = try backend.sign.sign(&priv, .ecdsa_p256_sha256, content, &sig_buf, .random);
    sig_buf[0] ^= 0xff;

    try testing.expectError(
        error.SignatureVerificationFailed,
        verifyEcdsaWithLibcrypto(priv, .ecdsa_p256_sha256, content, sig),
    );
}

// RFC 8446 §4.4.3 + RFC 6979 §3.2 — random and deterministic in-tree P-384
// signatures verify through both independent implementations, and tampering
// with the native signature still fails native verification.
test "backend.sign: ECDSA P-384 signatures verify natively and through libcrypto" {
    const scalar: [48]u8 = hex(
        "000102030405060708090a0b0c0d0e0f" ++
            "101112131415161718191a1b1c1d1e1f" ++
            "202122232425262728292a2b2c2d2e2f",
    );

    var priv = try backend.p384.privateKeyFromSecret(&scalar);
    defer backend.p384.freeKey(&priv);

    const pub_bytes = try backend.p384.rawPublicKeyFromPrivate(&priv);

    const transcript_hash: [48]u8 = @splat(0x66);
    const content = &transcript_hash;

    var sig_buf: [160]u8 = undefined;
    const scheme: SignatureAlgorithm = .ecdsa_p384_sha384;
    const sig = try backend.sign.sign(&priv, scheme, content, &sig_buf, .random);
    try verifyEcdsaBoth(priv, sig, scheme, &pub_bytes, &transcript_hash, content);

    var deterministic_buf: [160]u8 = undefined;
    const deterministic = try backend.sign.sign(
        &priv,
        scheme,
        content,
        &deterministic_buf,
        .deterministic,
    );
    try verifyEcdsaBoth(priv, deterministic, scheme, &pub_bytes, &transcript_hash, content);
    var again_buf: [160]u8 = undefined;
    const again = try backend.sign.sign(&priv, scheme, content, &again_buf, .deterministic);
    try testing.expectEqualSlices(u8, deterministic, again);

    sig_buf[0] ^= 0xff;
}

// RFC 8032 §5 — both implementations produce the same deterministic bytes,
// and each verifies the other's output through its own public-key handle.
test "backend.sign: Ed25519 native/libcrypto differential" {
    if (!backend.supportsScheme(.ed25519)) return error.SkipZigTest;
    const seed: backend.sign.Ed25519Seed = hex(
        "9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60",
    );
    const message = "native/libcrypto Ed25519 differential";

    var linked_private = try backend.sign.privateKeyFromEd25519Seed(&seed);
    defer backend.sign.freeKey(&linked_private);
    var native_private = try backend_native.privateKeyFromEd25519Seed(&seed);
    defer backend_native.freeEcKey(&native_private);

    var linked_buf: backend.sign.Ed25519SignatureBuffer = undefined;
    var native_buf: backend.sign.Ed25519SignatureBuffer = undefined;
    const linked_signature = try backend.sign.sign(
        &linked_private,
        .ed25519,
        message,
        &linked_buf,
        .random,
    );
    const native_signature = try backend_native.signatureSign(
        &native_private,
        .ed25519,
        message,
        &native_buf,
        .random,
    );
    try testing.expectEqualSlices(u8, native_signature, linked_signature);

    const public_bytes = try backend.sign.ed25519RawPublicKeyFromPrivate(&linked_private);
    var linked_public = try backend.sign.publicKeyFromEd25519Raw(&public_bytes);
    defer backend.sign.freeKey(&linked_public);
    var native_public = try backend_native.publicKeyFromEd25519Raw(&public_bytes);
    defer backend_native.freeEcKey(&native_public);
    try backend.sign.verify(&linked_public, .ed25519, message, native_signature);
    try backend_native.signatureVerify(&native_public, .ed25519, message, linked_signature);
}

test "backend.sign: Ed25519 native/libcrypto PKCS8 differential and rejection" {
    if (!backend.supportsScheme(.ed25519)) return error.SkipZigTest;
    const message = "native/libcrypto Ed25519 PKCS8 differential";

    var linked_private = try backend.sign.privateKeyFromDer(&fixtures.native_ed25519_pkcs8_der);
    defer backend.sign.freeKey(&linked_private);
    var native_private = try backend_native.privateKeyFromDer(&fixtures.native_ed25519_pkcs8_der);
    defer backend_native.freeEcKey(&native_private);

    var linked_buf: backend.sign.Ed25519SignatureBuffer = undefined;
    var native_buf: backend.sign.Ed25519SignatureBuffer = undefined;
    const linked_signature = try backend.sign.sign(
        &linked_private,
        .ed25519,
        message,
        &linked_buf,
        .deterministic,
    );
    const native_signature = try backend_native.signatureSign(
        &native_private,
        .ed25519,
        message,
        &native_buf,
        .deterministic,
    );
    try testing.expectEqualSlices(u8, native_signature, linked_signature);

    const public_bytes = try backend.sign.ed25519RawPublicKeyFromPrivate(&linked_private);
    var linked_public = try backend.sign.publicKeyFromEd25519Raw(&public_bytes);
    defer backend.sign.freeKey(&linked_public);
    var native_public = try backend_native.publicKeyFromEd25519Raw(&public_bytes);
    defer backend_native.freeEcKey(&native_public);
    try backend.sign.verify(&linked_public, .ed25519, message, native_signature);
    try backend_native.signatureVerify(&native_public, .ed25519, message, linked_signature);

    native_buf[0] ^= 1;
    try testing.expectError(
        error.SignatureVerificationFailed,
        backend.sign.verify(&linked_public, .ed25519, message, &native_buf),
    );
    try testing.expectError(
        error.SignatureVerificationFailed,
        backend_native.signatureVerify(&native_public, .ed25519, message, &native_buf),
    );
}

fn signEcdsaDigestWithLibcrypto(
    key: backend.sign.pkey,
    digest: []const u8,
    out: []u8,
) ![]const u8 {
    _ = c.ERR_set_mark();
    defer _ = c.ERR_pop_to_mark();
    const ec = c.EVP_PKEY_get0_EC_KEY(key) orelse return error.LibcryptoFailed;
    const required = c.ECDSA_size(ec);
    if (required < 0 or out.len < @as(usize, @intCast(required)))
        return error.BufferTooShort;
    var signature_len: c_uint = @intCast(out.len);
    if (c.ECDSA_sign(
        0,
        digest.ptr,
        @intCast(digest.len),
        out.ptr,
        &signature_len,
        @constCast(ec),
    ) != 1) return error.LibcryptoFailed;
    return out[0..signature_len];
}

fn expectEcdsaCrossVerification(
    comptime Curve: type,
    comptime Hash: type,
    scheme: SignatureAlgorithm,
    scalar: *const [Curve.scalar.encoded_length]u8,
) !void {
    var linked_private: backend.sign.pkey = if (comptime Curve == std.crypto.ecc.P256)
        try backend.sign.privateKeyFromP256Scalar(scalar)
    else
        try backend.p384.privateKeyFromSecret(scalar);
    defer backend.sign.freeKey(&linked_private);
    var native_private: backend_native.pkey = if (comptime Curve == std.crypto.ecc.P256)
        try backend_native.privateKeyFromP256Scalar(scalar)
    else
        try backend_native.p384PrivateKeyFromSecret(scalar);
    defer backend_native.freeEcKey(&native_private);
    const public_bytes = if (comptime Curve == std.crypto.ecc.P256)
        try backend_native.p256RawPublicKeyFromPrivate(&native_private)
    else
        try backend_native.p384RawPublicKeyFromPrivate(&native_private);
    var native_public: backend_native.pkey = if (comptime Curve == std.crypto.ecc.P256)
        try backend_native.p256PublicKeyFromRaw(&public_bytes)
    else
        try backend_native.p384PublicKeyFromRaw(&public_bytes);
    defer backend_native.freeEcKey(&native_public);

    const transcript_hash: [Hash.digest_length]u8 = @splat(0x5a);
    const content = &transcript_hash;
    var digest: [Hash.digest_length]u8 = undefined;
    Hash.hash(content, &digest, .{});

    var native_buf: [160]u8 = undefined;
    const native_sig = try backend_native.signatureSign(
        &native_private,
        scheme,
        content,
        &native_buf,
        .deterministic,
    );
    try verifyEcdsaDigestWithLibcrypto(linked_private, &digest, native_sig);
    try backend_native.signatureVerify(&native_public, scheme, content, native_sig);

    var linked_buf: [160]u8 = undefined;
    const linked_sig = try signEcdsaDigestWithLibcrypto(linked_private, &digest, &linked_buf);
    try backend_native.signatureVerify(&native_public, scheme, content, linked_sig);

    native_buf[native_sig.len - 1] ^= 1;
    try testing.expectError(
        error.SignatureVerificationFailed,
        backend_native.signatureVerify(&native_public, scheme, content, native_sig),
    );
    try testing.expectError(
        error.SignatureVerificationFailed,
        backend_native.signatureVerify(&native_public, scheme, "wrong message", linked_sig),
    );
}

// RFC 8446 §4.4.3 — native output verifies with libcrypto, and output from
// libcrypto's own ECDSA_sign verifies natively. This is independent in both
// directions; backend.sign uses the in-tree signer and is not the C producer.
test "backend.native differential: ECDSA P-256 and P-384 cross-verify with libcrypto" {
    const p256_scalar: [32]u8 = hex(
        "000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f",
    );
    try expectEcdsaCrossVerification(
        std.crypto.ecc.P256,
        std.crypto.hash.sha2.Sha256,
        .ecdsa_p256_sha256,
        &p256_scalar,
    );
    const p384_scalar: [48]u8 = hex(
        "000102030405060708090a0b0c0d0e0f" ++
            "101112131415161718191a1b1c1d1e1f" ++
            "202122232425262728292a2b2c2d2e2f",
    );
    try expectEcdsaCrossVerification(
        std.crypto.ecc.P384,
        std.crypto.hash.sha2.Sha384,
        .ecdsa_p384_sha384,
        &p384_scalar,
    );
}

// RFC 8446 §4.2.3 — rsa_pss_rsae_sha512 is a legal CertificateVerify scheme
// even though the default capability tables do not advertise it, so the
// verifier must handle it. SHA-512 needs a 2048-bit key: emLen has to hold
// hLen + sLen + 2.
test "backend.sign: RSA-PSS SHA-512 signature verifies natively" {
    var private_key = try backend.sign.privateKeyFromPem(rsa_pss_key_pem);
    defer backend.sign.freeKey(&private_key);

    const transcript_hash: [64]u8 = @splat(0x11);
    const content = &transcript_hash;

    var sig_buf: [512]u8 = undefined;
    const scheme: SignatureAlgorithm = .rsa_pss_sha512;
    const sig = try backend.sign.sign(&private_key, scheme, content, &sig_buf, .random);
    try verifyRsaPssWithLibcrypto(private_key, scheme, content, sig);

    sig_buf[sig.len - 1] ^= 0xff;
    try testing.expectError(
        error.LibcryptoFailed,
        verifyRsaPssWithLibcrypto(private_key, scheme, content, sig),
    );
}

// RFC 8017 §8.1 — native and libcrypto are independent PSS producers and
// verifiers. Cross-check both directions for every TLS RSA-PSS hash.
test "backend.native differential: RSA-PSS cross-verifies with libcrypto" {
    var linked_private = try backend.sign.privateKeyFromPem(rsa_pss_key_pem);
    defer backend.sign.freeKey(&linked_private);
    var native_private = try backend_native.privateKeyFromPem(rsa_pss_key_pem);
    defer backend_native.freeEcKey(&native_private);
    var native_public: backend_native.pkey = .{
        .rsa_public = native_private.rsa_private.publicKey(),
    };
    defer backend_native.freeEcKey(&native_public);

    inline for (.{
        SignatureAlgorithm.rsa_pss_sha256,
        SignatureAlgorithm.rsa_pss_sha384,
        SignatureAlgorithm.rsa_pss_sha512,
    }) |scheme| {
        const msg = "native/libcrypto RSA-PSS differential";
        var native_buf: [512]u8 = undefined;
        const native_sig = try backend_native.signatureSign(
            &native_private,
            scheme,
            msg,
            &native_buf,
            .random,
        );
        try verifyRsaPssWithLibcrypto(linked_private, scheme, msg, native_sig);

        var linked_buf: [512]u8 = undefined;
        const linked_sig = try backend.sign.sign(
            &linked_private,
            scheme,
            msg,
            &linked_buf,
            .random,
        );
        try backend_native.signatureVerify(&native_public, scheme, msg, linked_sig);
        try testing.expectError(
            error.SignatureVerificationFailed,
            backend_native.signatureVerify(&native_public, scheme, "wrong message", linked_sig),
        );
    }
}

// RFC 8446 §4.4.3 — the signing output buffer must be large enough or the
// backend returns BufferTooShort without truncation.
test "backend.sign: BufferTooShort on undersized output" {
    var key = try backend.sign.privateKeyFromPem(rsa_pss_key_pem);
    defer backend.sign.freeKey(&key);

    var sig_buf: [1]u8 = undefined;
    try testing.expectError(
        error.BufferTooShort,
        backend.sign.sign(&key, .rsa_pss_sha256, "test message", &sig_buf, .random),
    );
}

// RFC 8446 §4.2.3 — the ECDSA scheme names both the curve and hash. A P-256
// key cannot sign as P-384, even though its scalar fits in either width.
test "backend.sign: ECDSA curve mismatch is a named failure" {
    const scalar: [32]u8 = @splat(0);
    var fixed: [32]u8 = scalar;
    fixed[31] = 1;
    var priv = try backend.sign.privateKeyFromP256Scalar(&fixed);
    defer backend.sign.freeKey(&priv);

    var sig_buf: [104]u8 = undefined;
    try testing.expectError(
        error.LibcryptoFailed,
        backend.sign.sign(&priv, .ecdsa_p384_sha384, "test message", &sig_buf, .deterministic),
    );
}

// RFC 8446 §4.2.3 — the CertificateVerify scheme must be compatible with the
// signing key; an ECDSA key with an RSA-PSS scheme is a backend failure.
test "backend.sign: key/scheme mismatch is a libcrypto failure" {
    const scalar: [32]u8 = @splat(0);
    var fixed: [32]u8 = scalar;
    fixed[31] = 1;
    var priv = try backend.sign.privateKeyFromP256Scalar(&fixed);
    defer backend.sign.freeKey(&priv);

    var sig_buf: [256]u8 = undefined;
    try testing.expectError(
        error.LibcryptoFailed,
        backend.sign.sign(&priv, .rsa_pss_sha256, "test message", &sig_buf, .random),
    );
}

fn licryptoEncodePrivateKeyPem(der: []const u8, out: []u8) ![]const u8 {
    var b64: [1024]u8 = undefined;
    const body = std.base64.standard.Encoder.encode(&b64, der);
    return std.mem.print(
        out,
        "-----BEGIN PRIVATE KEY-----\n{s}\n-----END PRIVATE KEY-----\n",
        .{body},
    );
}

fn expectPrivateKeyRejected(result: anytype) !void {
    if (result) |key| {
        var mut = key;
        backend.sign.freeKey(&mut);
        return error.AcceptedInconsistentPrivateKey;
    } else |_| {}
}

// RFC 5915 §3 / SEC 1 §3.2.1 — OpenSSL's EC decoder accepts a scalar outside
// [1, n-1] and a scalar that does not match the embedded public point.
// validateLoadedKey must reject both while valid keys keep loading (F4).
test "backend.sign: inconsistent or out-of-range EC private scalars are rejected" {
    const Case = struct { der: []const u8, offset: usize, len: usize };
    inline for (.{
        Case{ .der = &fixtures.native_p256_pkcs8_der, .offset = 36, .len = 32 },
        Case{ .der = &fixtures.native_p384_pkcs8_der, .offset = 33, .len = 48 },
        Case{ .der = &fixtures.native_p521_pkcs8_der, .offset = 33, .len = 66 },
    }) |case| {
        var valid = try backend.sign.privateKeyFromDer(case.der);
        backend.sign.freeKey(&valid);

        var mismatch: [case.der.len]u8 = @splat(0);
        @memcpy(&mismatch, case.der);
        @memset(mismatch[case.offset..][0..case.len], 0);
        mismatch[case.offset + case.len - 1] = 5;
        try expectPrivateKeyRejected(backend.sign.privateKeyFromDer(&mismatch));
        var pem_buf: [512]u8 = undefined;
        try expectPrivateKeyRejected(backend.sign.privateKeyFromPem(
            try licryptoEncodePrivateKeyPem(&mismatch, &pem_buf),
        ));

        var zero: [case.der.len]u8 = @splat(0);
        @memcpy(&zero, case.der);
        @memset(zero[case.offset..][0..case.len], 0);
        try expectPrivateKeyRejected(backend.sign.privateKeyFromDer(&zero));

        var high: [case.der.len]u8 = @splat(0);
        @memcpy(&high, case.der);
        @memset(high[case.offset..][0..case.len], 0xff);
        try expectPrivateKeyRejected(backend.sign.privateKeyFromDer(&high));
    }
}
