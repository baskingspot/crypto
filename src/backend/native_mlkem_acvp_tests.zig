//! NIST ACVP ML-KEM vectors for the native FIPS 203 primitive. The facade
//! wraps these operations; the ACVP shapes (a raw decapsulation key and a
//! fixed encapsulation seed) only exist here.
//!
//! The decapsulation runner also corrupts the first ciphertext and requires a
//! 32-byte result that differs from the valid secret. FIPS 203 §7.3 defines
//! that implicit rejection: the input is not rejected with an error.

const std = @import("std");
const crypto = std.crypto;
const mem = std.mem;
const testing = std.testing;

const fixtures = @import("fixtures");

const acvp = @import("../acvp.zig");
const fastpq = @import("../fastpq.zig");
const ml_kem = @import("../mlkem_native.zig").nist;
const ParameterSet = @import("../mlkem_parameters.zig").ParameterSet;
const backend_native = @import("native.zig");

fn expectStdDifferential(
    comptime Native: type,
    comptime Reference: type,
    seed: [64]u8,
    m: [32]u8,
) !void {
    var native = try Native.KeyPair.generateDeterministic(seed);
    defer crypto.secureZero(u8, mem.asBytes(&native));
    var reference = try Reference.KeyPair.generateDeterministic(seed);
    defer crypto.secureZero(u8, mem.asBytes(&reference));

    try testing.expectEqualSlices(
        u8,
        &reference.public_key.toBytes(),
        &native.public_key.toBytes(),
    );
    try testing.expectEqualSlices(
        u8,
        &reference.secret_key.toBytes(),
        &native.secret_key.toBytes(),
    );

    var native_encapsulated = native.public_key.encapsDeterministic(&m);
    defer crypto.secureZero(u8, mem.asBytes(&native_encapsulated));
    var reference_encapsulated = reference.public_key.encapsDeterministic(&m);
    defer crypto.secureZero(u8, mem.asBytes(&reference_encapsulated));
    try testing.expectEqualSlices(
        u8,
        &reference_encapsulated.ciphertext,
        &native_encapsulated.ciphertext,
    );
    try testing.expectEqualSlices(
        u8,
        &reference_encapsulated.shared_secret,
        &native_encapsulated.shared_secret,
    );

    const native_secret = try native.secret_key.decaps(&native_encapsulated.ciphertext);
    const reference_secret = try reference.secret_key.decaps(&reference_encapsulated.ciphertext);
    try testing.expectEqualSlices(u8, &reference_secret, &native_secret);

    var corrupted = native_encapsulated.ciphertext;
    corrupted[corrupted.len / 2] ^= 0x80;
    const native_rejected = try native.secret_key.decaps(&corrupted);
    const reference_rejected = try reference.secret_key.decaps(&corrupted);
    try testing.expectEqualSlices(u8, &reference_rejected, &native_rejected);
}

test "native ML-KEM matches std over random seeds and implicit rejection" {
    var prng: std.Random.DefaultPrng = .init(0x2301024);
    for (0..8) |_| {
        var seed: [64]u8 = undefined;
        var m: [32]u8 = undefined;
        prng.random().bytes(&seed);
        prng.random().bytes(&m);
        try expectStdDifferential(ml_kem.MLKem768, crypto.kem.ml_kem.MLKem768, seed, m);
        prng.random().bytes(&seed);
        prng.random().bytes(&m);
        try expectStdDifferential(ml_kem.MLKem1024, crypto.kem.ml_kem.MLKem1024, seed, m);
    }
    crypto.secureZero(u8, mem.asBytes(&prng));
}

fn runKeyGen(comptime Kem: type, text: []const u8) !usize {
    var count: usize = 0;
    var blocks = mem.splitSequence(u8, text, "\n\n");
    while (blocks.next()) |block| {
        if (mem.trim(u8, block, " \r\n").len == 0) continue;

        var d: [32]u8 = undefined;
        var z: [32]u8 = undefined;
        var ek: [Kem.PublicKey.encoded_length]u8 = undefined;
        var dk: [Kem.SecretKey.encoded_length]u8 = undefined;
        try acvp.decodeField(&d, block, "d");
        try acvp.decodeField(&z, block, "z");
        try acvp.decodeField(&ek, block, "ek");
        try acvp.decodeField(&dk, block, "dk");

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
    var blocks = mem.splitSequence(u8, text, "\n\n");
    while (blocks.next()) |block| {
        if (mem.trim(u8, block, " \r\n").len == 0) continue;

        var ek: [Kem.PublicKey.encoded_length]u8 = undefined;
        var m: [Kem.encaps_seed_length]u8 = undefined;
        var c: [Kem.ciphertext_length]u8 = undefined;
        var k: [Kem.shared_length]u8 = undefined;
        try acvp.decodeField(&ek, block, "ek");
        try acvp.decodeField(&m, block, "m");
        try acvp.decodeField(&c, block, "c");
        try acvp.decodeField(&k, block, "k");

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
    var blocks = mem.splitSequence(u8, text, "\n\n");
    while (blocks.next()) |block| {
        if (mem.trim(u8, block, " \r\n").len == 0) continue;

        var dk: [Kem.SecretKey.encoded_length]u8 = undefined;
        var c: [Kem.ciphertext_length]u8 = undefined;
        var k: [Kem.shared_length]u8 = undefined;
        try acvp.decodeField(&dk, block, "dk");
        try acvp.decodeField(&c, block, "c");
        try acvp.decodeField(&k, block, "k");

        const secret_key = try Kem.SecretKey.fromBytes(&dk);
        const shared = try secret_key.decaps(&c);
        try testing.expectEqualSlices(u8, &k, &shared);

        if (count == 0) {
            var corrupted = c;
            corrupted[0] ^= 1;
            const rejected = try secret_key.decaps(&corrupted);

            // FIPS 203 §7.3: an invalid ciphertext returns J(z || c), not an
            // error and not the valid secret.
            var input: [32 + Kem.ciphertext_length]u8 = undefined;
            @memcpy(input[0..32], dk[dk.len - 32 ..]);
            @memcpy(input[32..], &corrupted);
            var expected: [Kem.shared_length]u8 = undefined;
            crypto.hash.sha3.Shake256.hash(&input, &expected, .{});
            try testing.expectEqualSlices(u8, &expected, &rejected);
        }
        count += 1;
    }
    return count;
}

fn runFacadeRoundTrip(comptime Kem: type, comptime set: ParameterSet) !void {
    var seed: [Kem.seed_length]u8 = undefined;
    for (&seed, 0..) |*byte, i| byte.* = @truncate(i *% 7 +% 3);
    defer crypto.secureZero(u8, &seed);

    var key = try backend_native.kemKeygenFromSeed(set, &seed);
    defer crypto.secureZero(u8, mem.asBytes(&key));

    var public_buf: [Kem.PublicKey.encoded_length]u8 = undefined;
    const public = try backend_native.kemPublic(&key, &public_buf);

    var peer: backend_native.KemPeerKey = undefined;
    try backend_native.kemLoadPublic(set, public, &peer);

    var ciphertext: [Kem.ciphertext_length]u8 = undefined;
    var secret: [Kem.shared_length]u8 = undefined;
    _ = try backend_native.kemEncapsulate(set, &peer, &ciphertext, &secret);

    var decapsulated: [Kem.shared_length]u8 = undefined;
    _ = try backend_native.kemDecapsulate(set, &key, &ciphertext, &decapsulated);
    try testing.expectEqualSlices(u8, &secret, &decapsulated);
}

test "native ML-KEM facade round-trips both parameter sets" {
    try runFacadeRoundTrip(ml_kem.MLKem768, .mlkem768);
    try runFacadeRoundTrip(ml_kem.MLKem1024, .mlkem1024);
}

test "native ML-KEM facade rejects a mismatched key parameter set" {
    const seed: [64]u8 = @splat(0x31);
    inline for (.{ ParameterSet.mlkem768, ParameterSet.mlkem1024 }) |set| {
        const other: ParameterSet = if (set == .mlkem768) .mlkem1024 else .mlkem768;
        var key = try backend_native.kemKeyFromSeed(set, &seed);
        defer backend_native.freeKey(&key);
        var ciphertext: [ParameterSet.max_ciphertext_len]u8 = @splat(0);
        var secret: [ParameterSet.shared_secret_len]u8 = undefined;
        try testing.expectError(
            error.UnsupportedPrimitive,
            backend_native.kemDecapsulate(other, &key, &ciphertext, &secret),
        );
    }
}

test "native ML-KEM matches ACVP FIPS 203 vectors" {
    const archive = fixtures.mlkem_acvp;
    try testing.expectEqual(
        @as(usize, 1),
        try runKeyGen(ml_kem.MLKem768, archive.get("mlkem768-keygen.txt")),
    );
    try testing.expectEqual(
        @as(usize, 1),
        try runEncapsulate(ml_kem.MLKem768, archive.get("mlkem768-encap.txt")),
    );
    try testing.expectEqual(
        @as(usize, 1),
        try runDecapsulate(ml_kem.MLKem768, archive.get("mlkem768-decap.txt")),
    );
    try testing.expectEqual(
        @as(usize, 2),
        try runKeyGen(ml_kem.MLKem1024, archive.get("mlkem1024-keygen.txt")),
    );
    try testing.expectEqual(
        @as(usize, 2),
        try runEncapsulate(ml_kem.MLKem1024, archive.get("mlkem1024-encap.txt")),
    );
    try testing.expectEqual(
        @as(usize, 3),
        try runDecapsulate(ml_kem.MLKem1024, archive.get("mlkem1024-decap.txt")),
    );
}

test "native ML-KEM rejects a non-canonical encapsulation key" {
    var bad: [ParameterSet.max_public_key_len]u8 = @splat(0xff);
    var peer: backend_native.KemPeerKey = undefined;
    try testing.expectError(
        error.LibcryptoFailed,
        backend_native.kemLoadPublic(
            .mlkem768,
            bad[0..ParameterSet.mlkem768.publicKeyLen()],
            &peer,
        ),
    );
    try testing.expectError(
        error.LibcryptoFailed,
        backend_native.kemLoadPublic(.mlkem1024, &bad, &peer),
    );
}

test "native ML-KEM slices oversized output buffers" {
    const set = ParameterSet.mlkem768;
    var key = try backend_native.kemKeygen(set);
    defer backend_native.freeKey(&key);

    var public_buf: [ParameterSet.max_public_key_len]u8 = undefined;
    const public = try backend_native.kemPublic(&key, &public_buf);
    try testing.expectEqual(@as(usize, set.publicKeyLen()), public.len);

    var peer: backend_native.KemPeerKey = undefined;
    defer backend_native.freeKey(&peer);
    try backend_native.kemLoadPublic(set, public, &peer);

    var ciphertext_buf: [ParameterSet.max_ciphertext_len]u8 = undefined;
    var secret_buf: [ParameterSet.shared_secret_len * 2]u8 = undefined;
    const encapsulated = try backend_native.kemEncapsulate(
        set,
        &peer,
        &ciphertext_buf,
        &secret_buf,
    );
    try testing.expectEqual(@as(usize, set.ciphertextLen()), encapsulated.ciphertext.len);
    try testing.expectEqual(@as(usize, set.sharedSecretLen()), encapsulated.secret.len);

    var opened_buf: [ParameterSet.shared_secret_len * 2]u8 = undefined;
    const opened = try backend_native.kemDecapsulate(
        set,
        &key,
        encapsulated.ciphertext,
        &opened_buf,
    );
    try testing.expectEqual(@as(usize, set.sharedSecretLen()), opened.len);
    try testing.expectEqualSlices(u8, encapsulated.secret, opened);
}

test "fastpq ML-KEM matches ACVP FIPS 203 vectors" {
    if (comptime !fastpq.compiled) return error.SkipZigTest;
    const archive = fixtures.mlkem_acvp;

    var keygen_count: usize = 0;
    var encaps_count: usize = 0;
    var decaps_count: usize = 0;

    inline for (.{
        .{ ParameterSet.mlkem768, ml_kem.MLKem768, "mlkem768" },
        .{ ParameterSet.mlkem1024, ml_kem.MLKem1024, "mlkem1024" },
    }) |case| {
        const set, const Kem, const prefix = case;
        var blocks = mem.splitSequence(
            u8,
            archive.get(prefix ++ "-keygen.txt"),
            "\n\n",
        );
        while (blocks.next()) |block| {
            if (mem.trim(u8, block, " \r\n").len == 0) continue;
            var d: [32]u8 = undefined;
            var z: [32]u8 = undefined;
            var ek: [Kem.PublicKey.encoded_length]u8 = undefined;
            var dk: [Kem.SecretKey.encoded_length]u8 = undefined;
            try acvp.decodeField(&d, block, "d");
            try acvp.decodeField(&z, block, "z");
            try acvp.decodeField(&ek, block, "ek");
            try acvp.decodeField(&dk, block, "dk");
            var seed: [64]u8 = undefined;
            @memcpy(seed[0..32], &d);
            @memcpy(seed[32..], &z);
            var got_ek: [Kem.PublicKey.encoded_length]u8 = undefined;
            var got_dk: [Kem.SecretKey.encoded_length]u8 = undefined;
            fastpq.mlkemKeygen(set, &seed, &got_ek, &got_dk);
            try testing.expectEqualSlices(u8, &ek, &got_ek);
            try testing.expectEqualSlices(u8, &dk, &got_dk);
            keygen_count += 1;
        }

        blocks = mem.splitSequence(u8, archive.get(prefix ++ "-encap.txt"), "\n\n");
        while (blocks.next()) |block| {
            if (mem.trim(u8, block, " \r\n").len == 0) continue;
            var ek: [Kem.PublicKey.encoded_length]u8 = undefined;
            var m: [32]u8 = undefined;
            var c: [Kem.ciphertext_length]u8 = undefined;
            var k: [32]u8 = undefined;
            try acvp.decodeField(&ek, block, "ek");
            try acvp.decodeField(&m, block, "m");
            try acvp.decodeField(&c, block, "c");
            try acvp.decodeField(&k, block, "k");
            var got_c: [Kem.ciphertext_length]u8 = undefined;
            var got_k: [32]u8 = undefined;
            try testing.expect(fastpq.mlkemEncaps(set, &got_c, &got_k, &ek, &m));
            try testing.expectEqualSlices(u8, &c, &got_c);
            try testing.expectEqualSlices(u8, &k, &got_k);
            encaps_count += 1;
        }

        blocks = mem.splitSequence(u8, archive.get(prefix ++ "-decap.txt"), "\n\n");
        while (blocks.next()) |block| {
            if (mem.trim(u8, block, " \r\n").len == 0) continue;
            var dk: [Kem.SecretKey.encoded_length]u8 = undefined;
            var c: [Kem.ciphertext_length]u8 = undefined;
            var k: [32]u8 = undefined;
            try acvp.decodeField(&dk, block, "dk");
            try acvp.decodeField(&c, block, "c");
            try acvp.decodeField(&k, block, "k");
            var got_k: [32]u8 = undefined;
            try testing.expect(fastpq.mlkemDecaps(set, &got_k, &c, &dk));
            try testing.expectEqualSlices(u8, &k, &got_k);
            decaps_count += 1;
        }
    }
    try testing.expectEqual(@as(usize, 3), keygen_count);
    try testing.expectEqual(@as(usize, 3), encaps_count);
    try testing.expectEqual(@as(usize, 4), decaps_count);
}
