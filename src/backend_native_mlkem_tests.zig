//! Independent native/OpenSSL ML-KEM differential (#199).
const std = @import("std");
const crypto = std.crypto;
const mem = std.mem;
const testing = std.testing;

const backend = @import("backend.zig");
const backend_native = @import("backend_native.zig");
const c_openssl = @import("c_openssl.zig");
const c = c_openssl.openssl;
const MlKem768 = crypto.kem.ml_kem.MLKem768;

/// OpenSSL imports the exact expanded FIPS 203 decapsulation key that std
/// derives from the native seed. The comparison therefore shares one key pair.
fn opensslKeyFromNativeSeed(
    seed: *const [MlKem768.seed_length]u8,
) !backend.kem_impl.KemKey {
    var keypair = try MlKem768.KeyPair.generateDeterministic(seed.*);
    defer crypto.secureZero(u8, mem.asBytes(&keypair));
    var encoded = keypair.secret_key.toBytes();
    defer crypto.secureZero(u8, &encoded);
    return c.EVP_PKEY_new_raw_private_key_ex(
        null,
        "ML-KEM-768",
        null,
        &encoded,
        encoded.len,
    ) orelse error.LibcryptoFailed;
}

fn expectNativeMlKem768Differential(seed: *const [MlKem768.seed_length]u8) !void {
    var native_key = try backend_native.kemKeygenFromSeed(.mlkem768, seed);
    defer crypto.secureZero(u8, mem.asBytes(&native_key));
    var native_public_buf: [MlKem768.PublicKey.encoded_length]u8 = undefined;
    const native_public = try backend_native.kemPublic(native_key, &native_public_buf);

    const linked_key = try opensslKeyFromNativeSeed(seed);
    defer backend.kem_impl.freeKey(linked_key);
    var linked_public_buf: [MlKem768.PublicKey.encoded_length]u8 = undefined;
    const linked_public = try backend.kem_impl.kemPublic(linked_key, &linked_public_buf);
    try testing.expectEqualSlices(u8, native_public, linked_public);

    var linked_peer: backend.kem_impl.KemPeerKey = undefined;
    try backend.kem_impl.kemLoadPublic(.mlkem768, native_public, &linked_peer);
    defer backend.kem_impl.freeKey(linked_peer);
    var linked_ciphertext: [MlKem768.ciphertext_length]u8 = undefined;
    var linked_server_secret: [MlKem768.shared_length]u8 = undefined;
    defer crypto.secureZero(u8, &linked_server_secret);
    const linked_server = try backend.kem_impl.kemEncapsulate(
        .mlkem768,
        &linked_peer,
        &linked_ciphertext,
        &linked_server_secret,
    );

    var native_client_secret: [MlKem768.shared_length]u8 = undefined;
    defer crypto.secureZero(u8, &native_client_secret);
    _ = try backend_native.kemDecapsulate(
        .mlkem768,
        native_key,
        linked_server.ciphertext,
        &native_client_secret,
    );
    var linked_client_secret: [MlKem768.shared_length]u8 = undefined;
    defer crypto.secureZero(u8, &linked_client_secret);
    _ = try backend.kem_impl.kemDecapsulate(
        .mlkem768,
        linked_key,
        linked_server.ciphertext,
        &linked_client_secret,
    );
    try testing.expectEqualSlices(u8, linked_server.secret, &native_client_secret);
    try testing.expectEqualSlices(u8, linked_server.secret, &linked_client_secret);

    var native_peer: backend_native.KemPeerKey = undefined;
    try backend_native.kemLoadPublic(.mlkem768, linked_public, &native_peer);
    var native_ciphertext: [MlKem768.ciphertext_length]u8 = undefined;
    var native_server_secret: [MlKem768.shared_length]u8 = undefined;
    defer crypto.secureZero(u8, &native_server_secret);
    const native_server = try backend_native.kemEncapsulate(
        .mlkem768,
        &native_peer,
        &native_ciphertext,
        &native_server_secret,
    );
    var linked_native_client_secret: [MlKem768.shared_length]u8 = undefined;
    defer crypto.secureZero(u8, &linked_native_client_secret);
    _ = try backend.kem_impl.kemDecapsulate(
        .mlkem768,
        linked_key,
        native_server.ciphertext,
        &linked_native_client_secret,
    );
    try testing.expectEqualSlices(u8, native_server.secret, &linked_native_client_secret);
}

// FIPS 203 §7 — two fixed seeds produce identical public keys and ML-KEM
// secrets on std and OpenSSL. Encapsulation runs in both backend directions.
test "backend.native differential: ML-KEM-768 secrets match libcrypto in both roles" {
    if (comptime c_openssl.family != .openssl) return error.SkipZigTest;
    var prng: std.Random.DefaultPrng = .init(0x199303);
    for (0..2) |_| {
        var seed: [MlKem768.seed_length]u8 = undefined;
        defer crypto.secureZero(u8, &seed);
        prng.random().bytes(&seed);
        try expectNativeMlKem768Differential(&seed);
    }
}
