const std = @import("std");
const testing = std.testing;

const crypto = @import("crypto");

test "encode a P-256 private key as PKCS#8 PEM" {
    var scalar: crypto.p256.Scalar = @splat(0);
    scalar[31] = 7;

    var pem_buf: crypto.key_encode.Pkcs8PemBuffer = undefined;
    const pem = try crypto.key_encode.p256Pkcs8Pem(&scalar, &pem_buf);
    try testing.expectStringStartsWith(pem, "-----BEGIN PRIVATE KEY-----\n");

    var key = try crypto.sign.privateKeyFromPem(pem);
    defer crypto.sign.freeKey(&key);
}
