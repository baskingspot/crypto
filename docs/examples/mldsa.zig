const std = @import("std");
const testing = std.testing;

const crypto = @import("crypto");

test "sign and verify with ML-DSA-65" {
    const seed: crypto.mldsa.Seed = @splat(0x42);
    var public_buf: crypto.mldsa.PublicKeyBuffer = undefined;
    const public_key = try crypto.mldsa.publicFromSeed(.mldsa65, &seed, &public_buf);

    var signature_buf: crypto.mldsa.SignatureBuffer = undefined;
    const signature = try crypto.mldsa.signWithContext(
        .mldsa65,
        &seed,
        "message",
        "context",
        &signature_buf,
    );
    try crypto.mldsa.verifyWithContext(.mldsa65, public_key, "message", signature, "context");
}
