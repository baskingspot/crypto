//! Fuzz target for the native key, certificate, and RSA DER/PEM parsers.
//!
//! Each parser reads attacker-shaped bytes and must return a value or an error,
//! never panic or read out of bounds. Every parser runs inside one fuzz entry
//! because Zig's built-in `--fuzz` runner executes one fuzz test per
//! invocation; combining them guarantees `just fuzz` exercises every native
//! parser on every run. The 4 KiB buffer covers full 2048/3072-bit RSA DER/PEM
//! keys and X.509 certificates as well as variable-length inputs down to zero
//! bytes.

const std = @import("std");
const testing = std.testing;

const fixtures = @import("fixtures");

const rsa = @import("../rsa.zig");
const native = @import("native.zig");

const max_len = 4096;

const FuzzCtx = struct {
    ec: native.pkey,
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

    if (native.privateKeyPairsWithCertificate(ctx.ec, input)) |_| {} else |_| {}
    if (native.privateKeyPairsWithCertificate(ctx.rsa, input)) |_| {} else |_| {}
    if (rsa.PublicKey.fromDer(input)) |_| {} else |_| {}
}

test "fuzz: native DER, PEM, cert-pairing, and RSA parsers return or reject, never panic" {
    var ctx: FuzzCtx = .{
        .ec = try native.privateKeyFromP256Scalar(&fixtures.server_ecdsa_scalar),
        .rsa = try native.privateKeyFromDer(&fixtures.native_rsa_pkcs1_der),
    };
    defer native.freeEcKey(&ctx.ec);
    defer native.freeEcKey(&ctx.rsa);

    try testing.fuzz(ctx, fuzzParsers, .{
        .corpus = &.{
            &fixtures.native_p256_pkcs8_der,
            &fixtures.native_p384_pkcs8_der,
            &fixtures.native_p384_sec1_der,
            &fixtures.native_p256_sec1_der,
            &fixtures.native_p256_sec1_compressed_der,
            &fixtures.native_ed25519_pkcs8_der,
            &fixtures.native_rsa_pkcs1_der,
            fixtures.native_p256_sec1_pem,
            fixtures.native_ec_parameters_pem,
            fixtures.ed25519_key_pem,
            fixtures.rsa_pss_key_pem,
            fixtures.rsa_pss_3072_key_pem,
            fixtures.rsa_pkcs1_key_pem,
            fixtures.ec_p256_key_encrypted_pem,
            fixtures.rsa_pss_key_encrypted_pkcs8_pem,
            &fixtures.server_cert_der,
            &fixtures.server_ecdsa_cert_der,
            &fixtures.client_ecdsa_cert_der,
            &fixtures.rsa_pss_cert_der,
            "\x30\x07\x02\x02\x00\x80\x02\x01\x03",
        },
    });
}
