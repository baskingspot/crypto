const std = @import("std");
const testing = std.testing;

const crypto = @import("crypto");

test "hash with SHA-256 and prekeyed HMAC" {
    var digest: [crypto.sha2.Sha256.digest_length]u8 = undefined;
    crypto.sha2.Sha256.hash("hello", &digest, .{});
    try testing.expectEqual(@as(u8, 0x2c), digest[0]);

    const Hmac = crypto.hmac.HmacSha256;
    const key: [20]u8 = @splat(0x0b);
    var keyed: Hmac = .init(&key);
    defer keyed.secureZero();
    var mac: [Hmac.mac_length]u8 = undefined;
    keyed.mac(&mac, .{ "Hi ", "There" });
    try testing.expectEqual(@as(u8, 0xb0), mac[0]);

    var one_shot: [Hmac.mac_length]u8 = undefined;
    Hmac.create(&one_shot, "Hi There", &key);
    try testing.expectEqualSlices(u8, &one_shot, &mac);
}
