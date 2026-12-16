const std = @import("std");
const testing = std.testing;

const crypto = @import("crypto");

test "seal and open one record" {
    const key: [16]u8 = @splat(0x42);
    const nonce: crypto.aead.Nonce = @splat(0x24);
    const plaintext = "the quick brown fox";

    var ciphertext: [plaintext.len]u8 = undefined;
    var tag: crypto.aead.Tag = undefined;
    var ctx = try crypto.aead.init(.aes_128_gcm, &key);
    defer crypto.aead.deinit(&ctx);

    try crypto.aead.encrypt(&ctx, &ciphertext, &tag, plaintext, "header", &nonce);

    var opened: [plaintext.len]u8 = undefined;
    try crypto.aead.decrypt(&ctx, &opened, &ciphertext, &tag, "header", &nonce);
    try testing.expectEqualStrings(plaintext, &opened);
}
