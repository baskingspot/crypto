const std = @import("std");
const testing = std.testing;

const crypto = @import("crypto");

test "hash with SHA-256 and HMAC" {
    var digest: [crypto.sha2.Sha256.digest_length]u8 = undefined;
    crypto.sha2.Sha256.hash("hello", &digest, .{});
    try testing.expectEqual(@as(u8, 0x2c), digest[0]);

    const Hmac = std.crypto.auth.hmac.Hmac(crypto.sha2.Sha256);
    var mac: [Hmac.mac_length]u8 = undefined;
    const key: [20]u8 = @splat(0x0b);
    Hmac.create(&mac, "Hi There", &key);
    try testing.expectEqual(@as(u8, 0xb0), mac[0]);
}
