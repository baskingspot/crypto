const std = @import("std");
const testing = std.testing;

const crypto = @import("crypto");

test "derive an X25519 shared secret" {
    if (!crypto.supportsCurve(.x25519)) return error.SkipZigTest;

    const alice_secret: crypto.x25519.SecretKey = @splat(0x11);
    const bob_secret: crypto.x25519.SecretKey = @splat(0x22);

    var alice = try crypto.x25519.privateKeyFromSecret(&alice_secret);
    defer crypto.x25519.freeKey(&alice);
    const alice_public = try crypto.x25519.rawPublicKeyFromPrivate(&alice);

    var bob = try crypto.x25519.privateKeyFromSecret(&bob_secret);
    defer crypto.x25519.freeKey(&bob);
    const bob_public = try crypto.x25519.rawPublicKeyFromPrivate(&bob);

    var alice_peer = try crypto.x25519.publicKeyFromRaw(&bob_public);
    defer crypto.x25519.freeKey(&alice_peer);
    var alice_shared: crypto.x25519.SharedSecret = undefined;
    try crypto.x25519.sharedSecretDerive(&alice, &alice_peer, &alice_shared);

    var bob_peer = try crypto.x25519.publicKeyFromRaw(&alice_public);
    defer crypto.x25519.freeKey(&bob_peer);
    var bob_shared: crypto.x25519.SharedSecret = undefined;
    try crypto.x25519.sharedSecretDerive(&bob, &bob_peer, &bob_shared);

    try testing.expectEqualSlices(u8, &alice_shared, &bob_shared);
}

test "derive a P-256 shared secret" {
    var alice_secret: crypto.p256.Scalar = @splat(0);
    alice_secret[31] = 1;
    var bob_secret: crypto.p256.Scalar = @splat(0);
    bob_secret[31] = 2;

    const alice_public = try crypto.p256.publicFromSecret(&alice_secret);
    const bob_public = try crypto.p256.publicFromSecret(&bob_secret);

    var alice = try crypto.p256.ecdhKeyFromSecret(&alice_secret);
    defer crypto.p256.freeKey(&alice);
    var alice_peer = try crypto.p256.publicKeyFromRaw(&bob_public);
    defer crypto.p256.freeKey(&alice_peer);
    var alice_shared: crypto.p256.SharedSecret = undefined;
    try crypto.p256.sharedSecretDerive(&alice, &alice_peer, &alice_shared);

    var bob = try crypto.p256.ecdhKeyFromSecret(&bob_secret);
    defer crypto.p256.freeKey(&bob);
    var bob_peer = try crypto.p256.publicKeyFromRaw(&alice_public);
    defer crypto.p256.freeKey(&bob_peer);
    var bob_shared: crypto.p256.SharedSecret = undefined;
    try crypto.p256.sharedSecretDerive(&bob, &bob_peer, &bob_shared);

    try testing.expectEqualSlices(u8, &alice_shared, &bob_shared);
}
