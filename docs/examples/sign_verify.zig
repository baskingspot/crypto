const std = @import("std");
const testing = std.testing;

const crypto = @import("crypto");

test "sign and verify with ECDSA P-256" {
    var scalar: crypto.p256.Scalar = @splat(0);
    scalar[31] = 7;

    var private_key = try crypto.sign.privateKeyFromP256Scalar(&scalar);
    defer crypto.sign.freeKey(&private_key);
    const public_bytes = try crypto.p256.publicFromSecret(&scalar);
    var public_key = try crypto.p256.publicKeyFromRaw(&public_bytes);
    defer crypto.p256.freeKey(&public_key);

    var signature_buf: crypto.sign.EcdsaP256SignatureBuffer = undefined;
    const signature = try crypto.sign.sign(
        &private_key,
        .ecdsa_p256_sha256,
        "message",
        &signature_buf,
        .deterministic,
    );
    try crypto.sign.verify(&public_key, .ecdsa_p256_sha256, "message", signature);
}
