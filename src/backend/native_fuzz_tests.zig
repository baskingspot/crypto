//! Fuzz target for the native key, certificate, and RSA DER/PEM parsers.
//!
//! Each parser reads attacker-shaped bytes and must return a value or an error,
//! never panic or read out of bounds. Every parser runs inside one fuzz entry
//! because Zig's built-in `--fuzz` runner executes one fuzz test per
//! invocation; combining them guarantees `just fuzz` exercises every native
//! parser on every run. The 8192-byte buffer matches the PEM decoder's DER
//! capacity. Certificate DER has no smaller parser-specific limit than the
//! reader's u32 offset bound, so 8192 bytes is its documented practical fuzz
//! bound. A second password-loader call armors the raw bytes as encrypted
//! PKCS#8, reaching PBES2 nesting and the full decode capacity with PEM inputs
//! up to 10999 bytes.

const std = @import("std");
const testing = std.testing;

const fixtures = @import("fixtures");

const rsa = @import("../rsa.zig");
const encrypted_key = @import("encrypted_key.zig");
const max_len = encrypted_key.max_private_key_der_len;
const native = @import("native.zig");

const max_input: [max_len]u8 = @splat(0);

const encrypted_pem_prefix = "-----BEGIN ENCRYPTED PRIVATE KEY-----\n";
const encrypted_pem_suffix = "\n-----END ENCRYPTED PRIVATE KEY-----\n";
const max_base64_len = std.base64.standard.Encoder.calcSize(max_len);
const max_pem_len = encrypted_pem_prefix.len + max_base64_len + encrypted_pem_suffix.len;

// Structurally valid PBES2/PBKDF2-HMAC-SHA256/AES-256-CBC parameters with an
// explicit key length and one iteration. The ciphertext need not decrypt to a
// key: this seed reaches the nested parser and decrypt path without making the
// corpus spend thousands of PBKDF2 rounds per execution.
const fast_pbes2_der = fixtures.hex(
    "3075306106092a864886f70d01050d3054303306092a864886f70d01050c3026" ++
        "0410000102030405060708090a0b0c0d0e0f020101020120300c06082a864886" ++
        "f70d02090500301d060960864801650304012a0410101112131415161718191a1b" ++
        "1c1d1e1f041000000000000000000000000000000000",
);

test "fuzz PBES2 seed has valid nested parameters and bounded work" {
    const pbes2 = try encrypted_key.parseEncryptedPkcs8(&fast_pbes2_der);
    try testing.expectEqual(1, pbes2.iterations);
    try testing.expectEqual(.sha256, pbes2.prf);
    try testing.expectEqual(.aes256, pbes2.cipher);
}

const FuzzCtx = struct {
    ec: native.pkey,
    p384: native.pkey,
    p521: ?native.pkey,
    ed25519: native.pkey,
    rsa: native.pkey,
};

fn fuzzParsers(ctx: FuzzCtx, smith: *testing.Smith) anyerror!void {
    var bytes: [max_len]u8 = undefined;
    const input = bytes[0..smith.slice(&bytes)];

    if (native.privateKeyFromDer(input)) |key| {
        var copy = key;
        native.freeEcKey(&copy);
    } else |_| {}

    if (native.privateKeyFromPem(input)) |key| {
        var copy = key;
        native.freeEcKey(&copy);
    } else |_| {}

    if (native.privateKeyFromPemWithPassword(input, "fuzz")) |key| {
        var copy = key;
        native.freeEcKey(&copy);
    } else |_| {}

    // Feed the same attacker-shaped bytes through the raw-DER side of the
    // password loader by giving them valid encrypted-PKCS#8 PEM armor.
    var pem: [max_pem_len]u8 = undefined;
    @memcpy(pem[0..encrypted_pem_prefix.len], encrypted_pem_prefix);
    const encoded = std.base64.standard.Encoder.encode(
        pem[encrypted_pem_prefix.len..][0..max_base64_len],
        input,
    );
    const suffix_start = encrypted_pem_prefix.len + encoded.len;
    @memcpy(pem[suffix_start..][0..encrypted_pem_suffix.len], encrypted_pem_suffix);
    const wrapped = pem[0 .. suffix_start + encrypted_pem_suffix.len];
    if (native.privateKeyFromPemWithPassword(wrapped, "fuzz")) |key| {
        var copy = key;
        native.freeEcKey(&copy);
    } else |_| {}

    // Public-key SPKI/PEM loaders and the PBES2 preflight share the parser
    // surface with the private loaders.
    if (native.publicKeyFromSpkiDer(input)) |key| {
        var copy = key;
        native.freeEcKey(&copy);
    } else |_| {}
    if (native.publicKeyFromPem(input)) |key| {
        var copy = key;
        native.freeEcKey(&copy);
    } else |_| {}
    if (encrypted_key.checkPem(input)) {} else |_| {}

    // Valid fixture keys isolate the hostile input to the certificate and its
    // nested SPKI walk, including the nested RSA public-key loader.
    if (native.privateKeyPairsWithCertificate(&ctx.ec, input)) |_| {} else |_| {}
    if (native.privateKeyPairsWithCertificate(&ctx.p384, input)) |_| {} else |_| {}
    if (ctx.p521) |key| {
        var p521_key = key;
        if (native.privateKeyPairsWithCertificate(&p521_key, input)) |_| {} else |_| {}
    }
    if (native.privateKeyPairsWithCertificate(&ctx.ed25519, input)) |_| {} else |_| {}
    if (native.privateKeyPairsWithCertificate(&ctx.rsa, input)) |_| {} else |_| {}
    if (rsa.PublicKey.fromDer(input)) |_| {} else |_| {}
}

test "fuzz: native DER, PEM, PBES2, cert-pairing, and RSA parsers return or reject, never panic" {
    const p521_key: ?native.pkey = if (native.supportsCurve(.p521))
        try native.privateKeyFromDer(&fixtures.native_p521_pkcs8_der)
    else
        null;
    var ctx: FuzzCtx = .{
        .ec = try native.privateKeyFromP256Scalar(&fixtures.server_ecdsa_scalar),
        .p384 = try native.privateKeyFromDer(&fixtures.native_p384_pkcs8_der),
        .p521 = p521_key,
        .ed25519 = try native.privateKeyFromDer(&fixtures.native_ed25519_pkcs8_der),
        .rsa = try native.privateKeyFromDer(&fixtures.native_rsa_pkcs1_der),
    };
    defer native.freeEcKey(&ctx.ec);
    defer native.freeEcKey(&ctx.p384);
    defer if (ctx.p521) |*key| native.freeEcKey(key);
    defer native.freeEcKey(&ctx.ed25519);
    defer native.freeEcKey(&ctx.rsa);

    try testing.fuzz(ctx, fuzzParsers, .{
        .corpus = &.{
            &fixtures.native_p256_pkcs8_der,
            &fixtures.native_p384_pkcs8_der,
            &fixtures.native_p384_sec1_der,
            &fixtures.native_p521_pkcs8_der,
            &fixtures.native_p521_sec1_compressed_der,
            &fixtures.native_p256_sec1_der,
            &fixtures.native_p256_sec1_compressed_der,
            &fixtures.native_ed25519_pkcs8_der,
            &fixtures.native_rsa_pkcs1_der,
            fixtures.native_p256_sec1_pem,
            fixtures.native_ec_parameters_pem,
            fixtures.ec_p384_key_pem,
            fixtures.ec_p521_key_pem,
            fixtures.ec_p521_key_compressed_pem,
            fixtures.ed25519_key_pem,
            fixtures.rsa_pss_key_pem,
            fixtures.rsa_pss_3072_key_pem,
            fixtures.rsa_pkcs1_key_pem,
            fixtures.ec_p256_key_encrypted_high_iteration_pem,
            fixtures.ec_p256_key_encrypted_malformed_params_pem,
            &fast_pbes2_der,
            &fixtures.server_cert_der,
            &fixtures.server_ecdsa_cert_der,
            &fixtures.client_ecdsa_cert_der,
            &fixtures.rsa_pss_cert_der,
            &max_input,
            "\x30\x07\x02\x02\x00\x80\x02\x01\x03",
        },
    });
}
