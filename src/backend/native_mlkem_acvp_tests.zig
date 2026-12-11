//! NIST ACVP ML-KEM vectors for the FIPS 203 primitives the native backend
//! calls. The facade wraps these operations; the ACVP shapes (a raw
//! decapsulation key and a fixed encapsulation seed) only exist here.
//!
//! The decapsulation runner also corrupts the first ciphertext and requires a
//! 32-byte result that differs from the valid secret. FIPS 203 §7.3 defines
//! that implicit rejection: the input is not rejected with an error.

const std = @import("std");
const testing = std.testing;
const fixtures = @import("fixtures");
const backend_native = @import("native.zig");
const ParameterSet = @import("../mlkem_parameters.zig").ParameterSet;
const ml_kem = std.crypto.kem.ml_kem;

/// The value after `name =`.
fn field(line: []const u8, comptime name: []const u8) ?[]const u8 {
    if (!std.mem.startsWith(u8, line, name)) return null;
    const rest = std.mem.trimStart(u8, line[name.len..], " ");
    if (rest.len == 0) return null;
    if (rest[0] != '=') return null;
    return std.mem.trim(u8, rest[1..], " ");
}

fn decodeField(dest: []u8, block: []const u8, comptime name: []const u8) !void {
    var lines = std.mem.splitScalar(u8, block, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, " \r");
        if (field(line, name)) |value| {
            if (value.len / 2 != dest.len) return error.InvalidLength;
            _ = try std.fmt.hexToBytes(dest, value);
            return;
        }
    }
    return error.MissingField;
}

fn runKeyGen(comptime Kem: type, text: []const u8) !usize {
    var count: usize = 0;
    var blocks = std.mem.splitSequence(u8, text, "\n\n");
    while (blocks.next()) |block| {
        if (std.mem.trim(u8, block, " \r\n").len == 0) continue;

        var d: [32]u8 = undefined;
        var z: [32]u8 = undefined;
        var ek: [Kem.PublicKey.encoded_length]u8 = undefined;
        var dk: [Kem.SecretKey.encoded_length]u8 = undefined;
        try decodeField(&d, block, "d");
        try decodeField(&z, block, "z");
        try decodeField(&ek, block, "ek");
        try decodeField(&dk, block, "dk");

        var seed: [Kem.seed_length]u8 = undefined;
        @memcpy(seed[0..32], &d);
        @memcpy(seed[32..], &z);
        const keypair = try Kem.KeyPair.generateDeterministic(seed);
        const public_bytes = keypair.public_key.toBytes();
        const secret_bytes = keypair.secret_key.toBytes();
        try testing.expectEqualSlices(u8, &ek, &public_bytes);
        try testing.expectEqualSlices(u8, &dk, &secret_bytes);
        count += 1;
    }
    return count;
}

fn runEncapsulate(comptime Kem: type, text: []const u8) !usize {
    var count: usize = 0;
    var blocks = std.mem.splitSequence(u8, text, "\n\n");
    while (blocks.next()) |block| {
        if (std.mem.trim(u8, block, " \r\n").len == 0) continue;

        var ek: [Kem.PublicKey.encoded_length]u8 = undefined;
        var m: [Kem.encaps_seed_length]u8 = undefined;
        var c: [Kem.ciphertext_length]u8 = undefined;
        var k: [Kem.shared_length]u8 = undefined;
        try decodeField(&ek, block, "ek");
        try decodeField(&m, block, "m");
        try decodeField(&c, block, "c");
        try decodeField(&k, block, "k");

        const public_key = try Kem.PublicKey.fromBytes(&ek);
        const encapsulated = public_key.encapsDeterministic(&m);
        try testing.expectEqualSlices(u8, &c, &encapsulated.ciphertext);
        try testing.expectEqualSlices(u8, &k, &encapsulated.shared_secret);
        count += 1;
    }
    return count;
}

fn runDecapsulate(comptime Kem: type, text: []const u8) !usize {
    var count: usize = 0;
    var blocks = std.mem.splitSequence(u8, text, "\n\n");
    while (blocks.next()) |block| {
        if (std.mem.trim(u8, block, " \r\n").len == 0) continue;

        var dk: [Kem.SecretKey.encoded_length]u8 = undefined;
        var c: [Kem.ciphertext_length]u8 = undefined;
        var k: [Kem.shared_length]u8 = undefined;
        try decodeField(&dk, block, "dk");
        try decodeField(&c, block, "c");
        try decodeField(&k, block, "k");

        const secret_key = try Kem.SecretKey.fromBytes(&dk);
        const shared = try secret_key.decaps(&c);
        try testing.expectEqualSlices(u8, &k, &shared);

        if (count == 0) {
            var corrupted = c;
            corrupted[0] ^= 1;
            const rejected = try secret_key.decaps(&corrupted);
            try testing.expect(!std.mem.eql(u8, &k, &rejected));
        }
        count += 1;
    }
    return count;
}

fn runFacadeRoundTrip(comptime Kem: type, comptime set: ParameterSet) !void {
    var seed: [Kem.seed_length]u8 = undefined;
    for (&seed, 0..) |*byte, i| byte.* = @truncate(i *% 7 +% 3);
    defer std.crypto.secureZero(u8, &seed);

    var key = try backend_native.kemKeygenFromSeed(set, &seed);
    defer std.crypto.secureZero(u8, std.mem.asBytes(&key));

    var public_buf: [Kem.PublicKey.encoded_length]u8 = undefined;
    const public = try backend_native.kemPublic(key, &public_buf);

    var peer: backend_native.KemPeerKey = undefined;
    try backend_native.kemLoadPublic(set, public, &peer);

    var ciphertext: [Kem.ciphertext_length]u8 = undefined;
    var secret: [Kem.shared_length]u8 = undefined;
    _ = try backend_native.kemEncapsulate(set, &peer, &ciphertext, &secret);

    var decapsulated: [Kem.shared_length]u8 = undefined;
    _ = try backend_native.kemDecapsulate(set, key, &ciphertext, &decapsulated);
    try testing.expectEqualSlices(u8, &secret, &decapsulated);
}

test "native ML-KEM facade round-trips both parameter sets" {
    try runFacadeRoundTrip(ml_kem.MLKem768, .mlkem768);
    try runFacadeRoundTrip(ml_kem.MLKem1024, .mlkem1024);
}

test "native ML-KEM matches ACVP FIPS 203 vectors" {
    const archive = fixtures.mlkem_acvp;
    try testing.expectEqual(@as(usize, 1), try runKeyGen(ml_kem.MLKem768, archive.get("mlkem768-keygen.txt")));
    try testing.expectEqual(@as(usize, 1), try runEncapsulate(ml_kem.MLKem768, archive.get("mlkem768-encap.txt")));
    try testing.expectEqual(@as(usize, 1), try runDecapsulate(ml_kem.MLKem768, archive.get("mlkem768-decap.txt")));
    try testing.expectEqual(@as(usize, 2), try runKeyGen(ml_kem.MLKem1024, archive.get("mlkem1024-keygen.txt")));
    try testing.expectEqual(@as(usize, 2), try runEncapsulate(ml_kem.MLKem1024, archive.get("mlkem1024-encap.txt")));
    try testing.expectEqual(@as(usize, 3), try runDecapsulate(ml_kem.MLKem1024, archive.get("mlkem1024-decap.txt")));
}
