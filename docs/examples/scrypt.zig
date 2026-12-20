const std = @import("std");
const testing = std.testing;

const crypto = @import("crypto");

test "derive a key with scrypt" {
    // RFC 7914 section 12 vector 1: N = 16, r = 1, p = 1, dkLen = 64.
    const params: crypto.scrypt.Params = .{ .log2_n = 4, .r = 1, .p = 1 };
    var derived: [64]u8 = undefined;
    try crypto.scrypt.kdf(testing.allocator, &derived, "", "", params, 18);
    var expected: [64]u8 = undefined;
    _ = try std.fmt.hexToBytes(
        &expected,
        "77d6576238657b203b19ca42c18a0497" ++
            "f16b4844e3074ae8dfdffa3fede21442" ++
            "fcd0069ded0948f8326a753a0fc81f17" ++
            "e8d3e0fb2e0d3628cf35e20c38d18906",
    );
    try testing.expectEqualSlices(u8, &expected, &derived);
}
