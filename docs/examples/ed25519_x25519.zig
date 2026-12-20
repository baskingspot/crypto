const std = @import("std");
const testing = std.testing;

const crypto = @import("crypto");

test "convert an Ed25519 seed and public key to X25519" {
    const seed: [32]u8 = @splat(0x42);
    const ed_key = try std.crypto.sign.Ed25519.KeyPair.generateDeterministic(seed);
    const ed_public = ed_key.public_key.toBytes();

    const x_secret = crypto.ed25519.secretKeyToCurve25519(seed);
    const x_public = try crypto.ed25519.publicKeyToCurve25519(ed_public);
    try testing.expectEqualSlices(
        u8,
        &std.crypto.dh.X25519.recoverPublicKey(x_secret),
        &x_public,
    );
}
