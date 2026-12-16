//! ML-KEM contract across every backend.
//!
//! The output buffers are deliberately larger than the primitive needs. A
//! backend that requires an exact size or writes past the encoded length
//! fails here.

const std = @import("std");
const testing = std.testing;

const backend = @import("../backend.zig");
const backend_native = @import("native.zig");

test "backend.kem: native handle stores the 64-byte FIPS 203 seed plus parameter set" {
    try testing.expectEqual(@as(usize, 65), @sizeOf(backend_native.KemKey));
    try testing.expect(@FieldType(backend_native.KemKey, "parameter_set") == backend.ParameterSet);
    try testing.expectEqual(@as(usize, 64), @sizeOf(@FieldType(backend_native.KemKey, "seed")));
    if (comptime backend.native_selected) {
        try testing.expect(@sizeOf(backend.kem.KemKey) <= 66);
        try testing.expectEqual(@as(usize, 65), @sizeOf(backend.kem.KemKey));
    }
}

test "backend.kem: oversized output buffers are sliced" {
    const set = backend.ParameterSet.mlkem768;
    var key = try backend.kem.kemKeygen(set);
    defer backend.kem.freeKey(&key);

    var public_buf: backend.kem.PublicKeyBuffer = undefined;
    const public = try backend.kem.kemPublic(&key, &public_buf);
    try testing.expectEqual(@as(usize, set.publicKeyLen()), public.len);

    var peer: backend.kem.KemPeerKey = undefined;
    defer backend.kem.freeKey(&peer);
    peer = try backend.kem.kemLoadPublic(set, public);

    var ciphertext_buf: backend.kem.CiphertextBuffer = undefined;
    var secret_buf: [backend.kem.shared_secret_len * 2]u8 = undefined;
    const encapsulated = try backend.kem.kemEncapsulate(
        set,
        &peer,
        &ciphertext_buf,
        &secret_buf,
    );
    try testing.expectEqual(@as(usize, set.ciphertextLen()), encapsulated.ciphertext.len);
    try testing.expectEqual(@as(usize, set.sharedSecretLen()), encapsulated.secret.len);

    var opened_buf: [backend.kem.shared_secret_len * 2]u8 = undefined;
    const opened = try backend.kem.kemDecapsulate(
        set,
        &key,
        encapsulated.ciphertext,
        &opened_buf,
    );
    try testing.expectEqual(@as(usize, set.sharedSecretLen()), opened.len);
    try testing.expectEqualSlices(u8, encapsulated.secret, opened);
}

test "backend.kem: rejects a non-canonical encapsulation key" {
    // AWS-LC accepts the bytes at load and rejects later. Track that provider
    // difference separately; the native and other libcrypto paths reject here.
    if (backend.active == .@"aws-lc" or backend.active == .@"aws-lc-approved")
        return error.SkipZigTest;

    var bad: backend.kem.PublicKeyBuffer = @splat(0xff);
    try testing.expectError(
        error.LibcryptoFailed,
        backend.kem.kemLoadPublic(.mlkem768, bad[0..backend.ParameterSet.mlkem768.publicKeyLen()]),
    );
    try testing.expectError(error.LibcryptoFailed, backend.kem.kemLoadPublic(.mlkem1024, &bad));
}

test "backend.kem: kemKeyFromSeed matches native public key and decapsulates across all sets" {
    var seed: backend.kem.Seed = undefined;
    for (&seed, 0..) |*byte, i| byte.* = @truncate(0xa0 +% i);

    inline for (.{ backend.ParameterSet.mlkem768, backend.ParameterSet.mlkem1024 }) |set| {
        var key = try backend.kem.kemKeyFromSeed(set, &seed);
        defer backend.kem.freeKey(&key);

        var native_key = try backend_native.kemKeyFromSeed(set, &seed);
        defer backend_native.freeKey(&native_key);

        var pub_buf: backend.kem.PublicKeyBuffer = undefined;
        var native_pub_buf: backend.kem.PublicKeyBuffer = undefined;
        const pub_bytes = try backend.kem.kemPublic(&key, &pub_buf);
        const native_pub_bytes = try backend_native.kemPublic(&native_key, &native_pub_buf);
        try testing.expectEqualSlices(u8, native_pub_bytes, pub_bytes);

        var peer = try backend.kem.kemLoadPublic(set, pub_bytes);
        defer backend.kem.freeKey(&peer);
        var ct_buf: backend.kem.CiphertextBuffer = undefined;
        var ss_enc: backend.kem.SharedSecret = undefined;
        const enc = try backend.kem.kemEncapsulate(set, &peer, &ct_buf, &ss_enc);

        var ss_dec: backend.kem.SharedSecret = undefined;
        const dec = try backend.kem.kemDecapsulate(set, &key, enc.ciphertext, &ss_dec);
        try testing.expectEqualSlices(u8, enc.secret, dec);

        var native_dec: backend.kem.SharedSecret = undefined;
        const native_ss = try backend_native.kemDecapsulate(
            set,
            &native_key,
            enc.ciphertext,
            &native_dec,
        );
        try testing.expectEqualSlices(u8, enc.secret, native_ss);
    }
}
