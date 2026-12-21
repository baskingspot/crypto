//! scrypt RFC 7914 vectors and parameter contracts across the active backend.

const std = @import("std");
const testing = std.testing;

const backend = @import("backend.zig");
const scrypt = backend.scrypt;

const Vector = struct {
    password: []const u8,
    salt: []const u8,
    params: scrypt.Params,
    expected_hex: []const u8,
};

// RFC 7914 §12 vectors 1-3. Vector 4 uses N = 2^20, r = 8, p = 1 and needs
// 1 GiB of scratch; it is not part of the routine suite.
const vectors = [_]Vector{
    .{
        .password = "",
        .salt = "",
        .params = .{ .log2_n = 4, .r = 1, .p = 1 },
        .expected_hex = "77d6576238657b203b19ca42c18a0497" ++
            "f16b4844e3074ae8dfdffa3fede21442" ++
            "fcd0069ded0948f8326a753a0fc81f17" ++
            "e8d3e0fb2e0d3628cf35e20c38d18906",
    },
    .{
        .password = "password",
        .salt = "NaCl",
        .params = .{ .log2_n = 10, .r = 8, .p = 16 },
        .expected_hex = "fdbabe1c9d3472007856e7190d01e9fe" ++
            "7c6ad7cbc8237830e77376634b373162" ++
            "2eaf30d92e22a3886ff109279d9830da" ++
            "c727afb94a83ee6d8360cbdfa2cc0640",
    },
    .{
        .password = "pleaseletmein",
        .salt = "SodiumChloride",
        .params = .{ .log2_n = 14, .r = 8, .p = 1 },
        .expected_hex = "7023bdcb3afd7348461c06cd81fd38eb" ++
            "fda8fbba904f8e3ea9b543f6545da1f2" ++
            "d5432955613f0fcf62d49705242a9af9" ++
            "e61e85dc0d651e40dfcf017b45575887",
    },
};

test "scrypt RFC 7914 vectors" {
    for (vectors) |vector| {
        var derived: [64]u8 = undefined;
        try scrypt.kdf(
            testing.allocator,
            &derived,
            vector.password,
            vector.salt,
            vector.params,
            18,
        );
        var expected: [64]u8 = undefined;
        _ = try std.fmt.hexToBytes(&expected, vector.expected_hex);
        try testing.expectEqualSlices(u8, &expected, &derived);
    }
}

test "scrypt parameter bounds fail before allocation" {
    var derived: [32]u8 = @splat(0);
    const age: scrypt.Params = .{ .log2_n = 18, .r = 8, .p = 1 };
    try testing.expectError(
        error.WorkFactorTooHigh,
        scrypt.kdf(testing.allocator, &derived, "pw", "salt", age, 17),
    );
    try testing.expectError(
        error.WeakParameters,
        scrypt.kdf(
            testing.allocator,
            &derived,
            "pw",
            "salt",
            .{ .log2_n = 0, .r = 8, .p = 1 },
            18,
        ),
    );
    try testing.expectError(
        error.WeakParameters,
        scrypt.kdf(
            testing.allocator,
            &derived,
            "pw",
            "salt",
            .{ .log2_n = 33, .r = 8, .p = 1 },
            255,
        ),
    );
    try testing.expectError(
        error.WeakParameters,
        scrypt.kdf(
            testing.allocator,
            &derived,
            "pw",
            "salt",
            .{ .log2_n = 16, .r = 1, .p = 1 },
            18,
        ),
    );
    try testing.expectError(
        error.WeakParameters,
        scrypt.kdf(
            testing.allocator,
            &derived,
            "pw",
            "salt",
            .{ .log2_n = 4, .r = 1 << 20, .p = 1 << 10 },
            18,
        ),
    );
    try testing.expectError(
        error.WorkFactorTooHigh,
        scrypt.kdf(
            testing.allocator,
            &derived,
            "pw",
            "salt",
            .{ .log2_n = 4, .r = 1, .p = 1 },
            0,
        ),
    );
    var empty: [0]u8 = .{};
    try testing.expectError(
        error.WeakParameters,
        scrypt.kdf(testing.allocator, &empty, "pw", "salt", .{ .log2_n = 4, .r = 1, .p = 1 }, 18),
    );

    if (backend.active == .native) {
        var no_space: [0]u8 = .{};
        var fixed: std.heap.FixedBufferAllocator = .init(&no_space);
        try testing.expectError(
            error.OutOfMemory,
            scrypt.kdf(
                fixed.allocator(),
                &derived,
                "pw",
                "salt",
                .{ .log2_n = 4, .r = 1, .p = 1 },
                18,
            ),
        );
    }
}
