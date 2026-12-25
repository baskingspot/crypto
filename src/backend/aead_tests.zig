//! Backend AEAD contract, boundary, and native/libcrypto differential tests.
const std = @import("std");
const testing = std.testing;
const assert = std.debug.assert;
const builtin = @import("builtin");

const backend = @import("../backend.zig");
const backend_native = @import("native.zig");
const types = @import("../types.zig");
const fixtures = @import("fixtures");

const hex = fixtures.hex;

// ---------------------------------------------------------------------------
// AEAD — direct backend.aead facade for every advertised cipher suite
// ---------------------------------------------------------------------------

// RFC 8446 §5.2 — TLS 1.3 record protection uses AEAD with a 16-byte tag and
// 12-byte nonce. The backend must encrypt/decrypt consistently for every
// AEAD algorithm available through `backend.supportsAlg`.
test "backend.aead: round-trip for every advertised cipher suite" {
    inline for (types.aead_algorithms) |suite| {
        if (comptime !backend.supportsAlg(suite)) continue;
        const key_bytes: [suite.keyLen()]u8 = @splat(0xab);
        const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
        const ad = "tls-record-header";
        const plaintext = "backend-aead-contract";

        var ctx: backend.aead.Context = try backend.aead.init(suite, &key_bytes);
        defer backend.aead.deinit(&ctx);

        var ciphertext: [plaintext.len]u8 = undefined;
        var tag: [backend.aead.tag_len]u8 = undefined;
        try backend.aead.encrypt(&ctx, &ciphertext, &tag, plaintext, ad, &nonce);

        var decrypted: [plaintext.len]u8 = undefined;
        try backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, ad, &nonce);
        try testing.expectEqualSlices(u8, plaintext, &decrypted);
    }
}

// RFC 8446 §5.2 — AEAD must reject tag corruption for every advertised suite.
test "backend.aead: tag corruption is rejected for every advertised cipher suite" {
    inline for (types.aead_algorithms) |suite| {
        if (comptime !backend.supportsAlg(suite)) continue;
        const key_bytes: [suite.keyLen()]u8 = @splat(0xab);
        const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
        const ad = "tls-record-header";
        const plaintext = "backend-aead-contract";

        var ctx: backend.aead.Context = try backend.aead.init(suite, &key_bytes);
        defer backend.aead.deinit(&ctx);

        var ciphertext: [plaintext.len]u8 = undefined;
        var tag: [backend.aead.tag_len]u8 = undefined;
        try backend.aead.encrypt(&ctx, &ciphertext, &tag, plaintext, ad, &nonce);

        tag[0] ^= 0xff;
        var decrypted: [plaintext.len]u8 = undefined;
        try testing.expectError(
            error.AuthenticationFailed,
            backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, ad, &nonce),
        );
    }
}

// RFC 8446 §5.2 — AEAD must reject ciphertext corruption for every advertised suite.
test "backend.aead: ciphertext corruption is rejected for every advertised cipher suite" {
    inline for (types.aead_algorithms) |suite| {
        if (comptime !backend.supportsAlg(suite)) continue;
        const key_bytes: [suite.keyLen()]u8 = @splat(0xab);
        const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
        const ad = "tls-record-header";
        const plaintext = "backend-aead-contract";

        var ctx: backend.aead.Context = try backend.aead.init(suite, &key_bytes);
        defer backend.aead.deinit(&ctx);

        var ciphertext: [plaintext.len]u8 = undefined;
        var tag: [backend.aead.tag_len]u8 = undefined;
        try backend.aead.encrypt(&ctx, &ciphertext, &tag, plaintext, ad, &nonce);

        ciphertext[0] ^= 0xff;
        var decrypted: [plaintext.len]u8 = undefined;
        try testing.expectError(
            error.AuthenticationFailed,
            backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, ad, &nonce),
        );
    }
}

const aead_test_key: [16]u8 = @splat(0xab);
const aead_test_ad = "tls-record-header";

fn aeadTestContext(key: *const [16]u8) backend.aead.Error!backend.aead.Context {
    return backend.aead.init(.aes_128_gcm, key);
}

fn aeadTestEncrypt(
    ciphertext: []u8,
    tag: *[backend.aead.tag_len]u8,
    plaintext: []const u8,
) !void {
    const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
    var ctx = try aeadTestContext(&aead_test_key);
    defer backend.aead.deinit(&ctx);
    try backend.aead.encrypt(&ctx, ciphertext, tag, plaintext, aead_test_ad, &nonce);
}

fn expectZeroBytes(bytes: []const u8) !void {
    for (bytes) |byte| try testing.expectEqual(@as(u8, 0), byte);
}

// RFC 8446 §5.2 — exact in-place decryption is a supported record-buffer shape.
test "backend.aead: in-place decrypt succeeds" {
    const source = "backend-aead-in-place";
    const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
    var buf: [source.len]u8 = undefined;
    var tag: [backend.aead.tag_len]u8 = undefined;
    try aeadTestEncrypt(&buf, &tag, source);

    var ctx = try aeadTestContext(&aead_test_key);
    defer backend.aead.deinit(&ctx);
    try backend.aead.decrypt(&ctx, &buf, &buf, &tag, aead_test_ad, &nonce);
    try testing.expectEqualSlices(u8, source, &buf);
}

// RFC 8446 §5.2 — ciphertext corruption fails and clears the whole output.
test "backend.aead: flipped ciphertext byte fails and zeros the output" {
    const source = "backend-aead-ciphertext";
    const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
    var ciphertext: [source.len]u8 = undefined;
    var tag: [backend.aead.tag_len]u8 = undefined;
    try aeadTestEncrypt(&ciphertext, &tag, source);
    ciphertext[source.len - 1] ^= 0x80;

    var ctx = try aeadTestContext(&aead_test_key);
    defer backend.aead.deinit(&ctx);
    var decrypted: [source.len]u8 = @splat(0xa5);
    try testing.expectError(
        error.AuthenticationFailed,
        backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, aead_test_ad, &nonce),
    );
    try expectZeroBytes(&decrypted);
}

// RFC 8446 §5.2 — associated data is authenticated and failure clears the output.
test "backend.aead: wrong AAD fails and zeros the output" {
    const source = "backend-aead-wrong-aad";
    const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
    var ciphertext: [source.len]u8 = undefined;
    var tag: [backend.aead.tag_len]u8 = undefined;
    try aeadTestEncrypt(&ciphertext, &tag, source);

    var ctx = try aeadTestContext(&aead_test_key);
    defer backend.aead.deinit(&ctx);
    var decrypted: [source.len]u8 = @splat(0xa5);
    try testing.expectError(
        error.AuthenticationFailed,
        backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, "TLS-RECORD-HEADER", &nonce),
    );
    try expectZeroBytes(&decrypted);
}

// RFC 8446 §5.2 — the traffic key authenticates the record and failure clears output.
test "backend.aead: wrong key fails and zeros the output" {
    const source = "backend-aead-wrong-key";
    const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
    const wrong_key: [16]u8 = @splat(0xac);
    var ciphertext: [source.len]u8 = undefined;
    var tag: [backend.aead.tag_len]u8 = undefined;
    try aeadTestEncrypt(&ciphertext, &tag, source);

    var ctx = try aeadTestContext(&wrong_key);
    defer backend.aead.deinit(&ctx);
    var decrypted: [source.len]u8 = @splat(0xa5);
    try testing.expectError(
        error.AuthenticationFailed,
        backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, aead_test_ad, &nonce),
    );
    try expectZeroBytes(&decrypted);
}

// Exact in-place operation is valid, but a shifted overlapping slice is an argument error.
test "backend.aead: partial input and output overlap is rejected" {
    const source = "backend-aead-overlap";
    const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
    var storage: [source.len + 1]u8 = @splat(0xa5);
    var tag: [backend.aead.tag_len]u8 = undefined;
    try aeadTestEncrypt(storage[0..source.len], &tag, source);
    const before = storage;

    var ctx = try aeadTestContext(&aead_test_key);
    defer backend.aead.deinit(&ctx);
    try testing.expectError(
        error.InputAliasesOutput,
        backend.aead.decrypt(
            &ctx,
            storage[1..],
            storage[0..source.len],
            &tag,
            aead_test_ad,
            &nonce,
        ),
    );
    try testing.expectEqualSlices(u8, &before, &storage);
}

// Wycheproof v1 (google-wycheproof 0.9rc5) — AES-128-GCM tcId 2, exercised
// directly through the backend facade with tag corruption rejection.
test "backend.aead: Wycheproof AES-128-GCM tcId 2" {
    const key: [16]u8 = hex("5b9604fe14eadba931b0ccf34843dab9");
    const nonce: [12]u8 = hex("921d2507fa8007b7bd067d34");
    const ad = hex("00112233445566778899aabbccddeeff");
    const plaintext = hex("001d0c231287c1182784554ca3a21908");
    const expected_ct = hex("49d8b9783e911913d87094d1f63cc765");
    const expected_tag = hex("1e348ba07cca2cf04c618cb4d43a5b92");

    var ctx: backend.aead.Context = try backend.aead.init(.aes_128_gcm, &key);
    defer backend.aead.deinit(&ctx);

    var ciphertext: [plaintext.len]u8 = undefined;
    var tag: [backend.aead.tag_len]u8 = undefined;
    try backend.aead.encrypt(&ctx, &ciphertext, &tag, &plaintext, &ad, &nonce);
    try testing.expectEqualSlices(u8, &expected_ct, &ciphertext);
    try testing.expectEqualSlices(u8, &expected_tag, &tag);

    var decrypted: [plaintext.len]u8 = undefined;
    try backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, &ad, &nonce);
    try testing.expectEqualSlices(u8, &plaintext, &decrypted);

    tag[0] ^= 1;
    try testing.expectError(
        error.AuthenticationFailed,
        backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, &ad, &nonce),
    );
}

// Wycheproof v1 (google-wycheproof 0.9rc5) — AES-256-GCM non-empty AAD
// boundary vector, exercised directly through the backend facade.
test "backend.aead: Wycheproof AES-256-GCM AAD boundary" {
    const key: [32]u8 = hex(
        "000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f",
    );
    const nonce: [12]u8 = hex("000102030405060708090a0b");
    const ad = hex("00112233445566778899aabbccddeeff");
    const plaintext = hex("001d0c231287c1182784554ca3a21908");
    const expected_ct = hex("471fda38d7620303aac5c2c7124b6165");
    const expected_tag = hex("01af015e2daf8b415dc2027e8d51aa80");

    var ctx: backend.aead.Context = try backend.aead.init(.aes_256_gcm, &key);
    defer backend.aead.deinit(&ctx);

    var ciphertext: [plaintext.len]u8 = undefined;
    var tag: [backend.aead.tag_len]u8 = undefined;
    try backend.aead.encrypt(&ctx, &ciphertext, &tag, &plaintext, &ad, &nonce);
    try testing.expectEqualSlices(u8, &expected_ct, &ciphertext);
    try testing.expectEqualSlices(u8, &expected_tag, &tag);

    var decrypted: [plaintext.len]u8 = undefined;
    try backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, &ad, &nonce);
    try testing.expectEqualSlices(u8, &plaintext, &decrypted);

    tag[0] ^= 1;
    try testing.expectError(
        error.AuthenticationFailed,
        backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, &ad, &nonce),
    );
}

// Wycheproof v1 (google-wycheproof 0.9rc5) — ChaCha20-Poly1305 non-empty AAD
// boundary vector, exercised directly through the backend facade.
test "backend.aead: Wycheproof ChaCha20-Poly1305 AAD boundary" {
    const key: [32]u8 = hex(
        "cc56b680552eb75008f5484b4cb803fa5063ebd6eab91f6ab6aef4916a766273",
    );
    const nonce: [12]u8 = hex("99e23ec48985bccdeeab60f1");
    const ad = hex("00112233445566778899aabbccddeeff");
    const plaintext = hex("2a");
    const expected_ct = hex("3a");
    const expected_tag = hex("d7d9204f3da54c5438a2454128a7438e");

    var ctx: backend.aead.Context = try backend.aead.init(.chacha20_poly1305, &key);
    defer backend.aead.deinit(&ctx);

    var ciphertext: [plaintext.len]u8 = undefined;
    var tag: [backend.aead.tag_len]u8 = undefined;
    try backend.aead.encrypt(&ctx, &ciphertext, &tag, &plaintext, &ad, &nonce);
    try testing.expectEqualSlices(u8, &expected_ct, &ciphertext);
    try testing.expectEqualSlices(u8, &expected_tag, &tag);

    var decrypted: [plaintext.len]u8 = undefined;
    try backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, &ad, &nonce);
    try testing.expectEqualSlices(u8, &plaintext, &decrypted);

    tag[15] ^= 1;
    try testing.expectError(
        error.AuthenticationFailed,
        backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, &ad, &nonce),
    );
}

// RFC 8439 §2.8.2 — ChaCha20-Poly1305 known-answer vector through the backend facade.
test "backend.aead: ChaCha20-Poly1305 RFC 8439 §2.8.2 known-answer vector" {
    const key: [32]u8 = hex(
        "808182838485868788898a8b8c8d8e8f909192939495969798999a9b9c9d9e9f",
    );
    const nonce: [12]u8 = hex("070000004041424344454647");
    const ad = hex("50515253c0c1c2c3c4c5c6c7");
    const plaintext = hex(
        "4c616469657320616e642047656e746c656d656e206f662074686520636c61737320" ++
            "6f66202739393a204966204920636f756c64206f6666657220796f75206f6e6c7920" ++
            "6f6e652074697020666f7220746865206675747572652c2073756e73637265656e20" ++
            "776f756c642062652069742e",
    );
    const expected_ct = hex(
        "d31a8d34648e60db7b86afbc53ef7ec2a4aded51296e08fea9e2b5a736ee62d" ++
            "63dbea45e8ca9671282fafb69da92728b1a71de0a9e060b2905d6a5b67ecd3b" ++
            "3692ddbd7f2d778b8c9803aee328091b58fab324e4fad675945585808b4831" ++
            "d7bc3ff4def08e4b7a9de576d26586cec64b6116",
    );
    const expected_tag = hex("1ae10b594f09e26a7e902ecbd0600691");

    var ctx: backend.aead.Context = try backend.aead.init(
        .chacha20_poly1305,
        &key,
    );
    defer backend.aead.deinit(&ctx);

    var ciphertext: [plaintext.len]u8 = undefined;
    var tag: [backend.aead.tag_len]u8 = undefined;
    try backend.aead.encrypt(&ctx, &ciphertext, &tag, &plaintext, &ad, &nonce);
    try testing.expectEqualSlices(u8, &expected_ct, &ciphertext);
    try testing.expectEqualSlices(u8, &expected_tag, &tag);

    var decrypted: [plaintext.len]u8 = undefined;
    try backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, &ad, &nonce);
    try testing.expectEqualSlices(u8, &plaintext, &decrypted);
}

// RFC 8446 §5.2 — native and libcrypto agree on ciphertext bytes and tags for
// all three TLS 1.3 AEAD suites, not just on decrypting their own output.
test "backend.native differential: AEAD ciphertext and tags match libcrypto" {
    if (comptime backend.native_selected) return error.SkipZigTest;
    const lengths = [_]usize{ 0, 1, 15, 16, 17, 127, 128, 129, 255, 256, 300 };
    var source: [300]u8 = undefined;
    for (&source, 0..) |*byte, i| byte.* = @truncate(i);

    inline for (types.aead_algorithms) |suite| {
        if (comptime !backend.supportsAlg(suite)) continue;
        inline for (lengths) |len| {
            const key: [suite.keyLen()]u8 = @splat(0xa5);
            const nonce: [backend.aead.nonce_len]u8 = @splat(0x5a);
            const plaintext = source[0..len];
            const ad = source[300 - len ..];

            var native_ctx = try backend_native.aeadInit(suite, &key);
            defer backend_native.aeadDeinit(&native_ctx);
            var linked_ctx = try backend.aead.init(suite, &key);
            defer backend.aead.deinit(&linked_ctx);

            var native_ciphertext: [plaintext.len]u8 = undefined;
            var native_tag: [backend_native.aead_tag_len]u8 = undefined;
            backend_native.aeadEncrypt(
                &native_ctx,
                &native_ciphertext,
                &native_tag,
                plaintext,
                ad,
                &nonce,
            ) catch unreachable;
            var linked_ciphertext: [plaintext.len]u8 = undefined;
            var linked_tag: [backend.aead.tag_len]u8 = undefined;
            try backend.aead.encrypt(
                &linked_ctx,
                &linked_ciphertext,
                &linked_tag,
                plaintext,
                ad,
                &nonce,
            );
            try testing.expectEqualSlices(u8, &linked_ciphertext, &native_ciphertext);
            try testing.expectEqualSlices(u8, &linked_tag, &native_tag);
        }
    }
}

// A caller must not be able to size the output independently of the input.
// The backends write input.len bytes; the facade rejects the mismatch before
// any backend call, in every build mode.
test "backend.aead: mismatched input and output lengths are rejected" {
    const key: [16]u8 = @splat(0x42);
    const nonce: [12]u8 = @splat(0x24);
    const plaintext: [16]u8 = @splat(0x11);
    var ctx = try backend.aead.init(.aes_128_gcm, &key);
    defer backend.aead.deinit(&ctx);

    var short: [15]u8 = undefined;
    var tag: [16]u8 = undefined;
    try testing.expectError(
        error.InputOutputLengthMismatch,
        backend.aead.encrypt(&ctx, &short, &tag, &plaintext, "", &nonce),
    );
    try testing.expectError(
        error.InputOutputLengthMismatch,
        backend.aead.decrypt(&ctx, &short, &plaintext, &tag, "", &nonce),
    );
}

test "backend.aead: partial overlap on encrypt is rejected" {
    const key: [16]u8 = @splat(0x42);
    const nonce: [12]u8 = @splat(0x24);
    var ctx = try backend.aead.init(.aes_128_gcm, &key);
    defer backend.aead.deinit(&ctx);
    var buffer: [32]u8 = @splat(0x11);
    var tag: [16]u8 = undefined;
    try testing.expectError(
        error.InputAliasesOutput,
        backend.aead.encrypt(&ctx, buffer[1..17], &tag, buffer[0..16], "", &nonce),
    );
}

// ---------------------------------------------------------------------------
// AEAD — directional EncryptContext / DecryptContext (#60)
// ---------------------------------------------------------------------------

// RFC 8446 §5.2 — a unidirectional handle carries one key and one direction.
test "backend.aead: directional contexts round-trip every advertised suite" {
    inline for (types.aead_algorithms) |suite| {
        if (comptime !backend.supportsAlg(suite)) continue;
        const key_bytes: [suite.keyLen()]u8 = @splat(0xab);
        const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
        const ad = "tls-record-header";
        const plaintext = "backend-aead-directional-contract";

        var enc = try backend.aead.EncryptContext.init(suite, &key_bytes);
        defer enc.deinit();
        var dec = try backend.aead.DecryptContext.init(suite, &key_bytes);
        defer dec.deinit();

        var ciphertext: [plaintext.len]u8 = undefined;
        var tag: [backend.aead.tag_len]u8 = undefined;
        try enc.encrypt(&ciphertext, &tag, plaintext, ad, &nonce);

        var decrypted: [plaintext.len]u8 = undefined;
        try dec.decrypt(&decrypted, &ciphertext, &tag, ad, &nonce);
        try testing.expectEqualSlices(u8, plaintext, &decrypted);
    }
}

// Caller-owned directional storage takes the same in-place init path.
test "backend.aead: directional initInto round-trips every advertised suite" {
    inline for (types.aead_algorithms) |suite| {
        if (comptime !backend.supportsAlg(suite)) continue;
        const key_bytes: [suite.keyLen()]u8 = @splat(0xab);
        const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
        const ad = "tls-record-header";
        const plaintext = "backend-aead-directional-init-into";

        var enc: backend.aead.EncryptContext = undefined;
        try enc.initInto(suite, &key_bytes);
        defer enc.deinit();
        var dec: backend.aead.DecryptContext = undefined;
        try dec.initInto(suite, &key_bytes);
        defer dec.deinit();

        var ciphertext: [plaintext.len]u8 = undefined;
        var tag: [backend.aead.tag_len]u8 = undefined;
        try enc.encrypt(&ciphertext, &tag, plaintext, ad, &nonce);

        var decrypted: [plaintext.len]u8 = undefined;
        try dec.decrypt(&decrypted, &ciphertext, &tag, ad, &nonce);
        try testing.expectEqualSlices(u8, plaintext, &decrypted);
    }
}

// RFC 8446 §5.2 — tampered ciphertext or tag fails and clears the whole output.
test "backend.aead: directional decrypt rejects tampering and zeros output" {
    inline for (types.aead_algorithms) |suite| {
        if (comptime !backend.supportsAlg(suite)) continue;
        const key_bytes: [suite.keyLen()]u8 = @splat(0xab);
        const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
        const ad = "tls-record-header";
        const plaintext = "backend-aead-directional-tamper";

        var enc = try backend.aead.EncryptContext.init(suite, &key_bytes);
        defer enc.deinit();
        var dec = try backend.aead.DecryptContext.init(suite, &key_bytes);
        defer dec.deinit();

        var ciphertext: [plaintext.len]u8 = undefined;
        var tag: [backend.aead.tag_len]u8 = undefined;
        try enc.encrypt(&ciphertext, &tag, plaintext, ad, &nonce);

        var broken_ciphertext = ciphertext;
        broken_ciphertext[0] ^= 0xff;
        var decrypted: [plaintext.len]u8 = @splat(0xa5);
        try testing.expectError(
            error.AuthenticationFailed,
            dec.decrypt(&decrypted, &broken_ciphertext, &tag, ad, &nonce),
        );
        try expectZeroBytes(&decrypted);

        tag[0] ^= 0xff;
        decrypted = @splat(0xa5);
        try testing.expectError(
            error.AuthenticationFailed,
            dec.decrypt(&decrypted, &ciphertext, &tag, ad, &nonce),
        );
        try expectZeroBytes(&decrypted);
    }
}

// RFC 8446 §5.2 — exact in-place operation is a supported record-buffer shape.
test "backend.aead: directional contexts support in-place encrypt and decrypt" {
    inline for (types.aead_algorithms) |suite| {
        if (comptime !backend.supportsAlg(suite)) continue;
        const key_bytes: [suite.keyLen()]u8 = @splat(0xab);
        const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
        const ad = "tls-record-header";
        const source = "backend-aead-directional-in-place";

        var enc = try backend.aead.EncryptContext.init(suite, &key_bytes);
        defer enc.deinit();
        var dec = try backend.aead.DecryptContext.init(suite, &key_bytes);
        defer dec.deinit();

        var buf: [source.len]u8 = undefined;
        @memcpy(buf[0..], source);
        var tag: [backend.aead.tag_len]u8 = undefined;
        try enc.encrypt(&buf, &tag, &buf, ad, &nonce);
        try dec.decrypt(&buf, &buf, &tag, ad, &nonce);
        try testing.expectEqualSlices(u8, source, &buf);
    }
}

// Directional contexts share the bidirectional facade validation: length
// equality, the 32-bit and c_int bounds, partial overlap, and key length.
test "backend.aead: directional contexts validate lengths, bounds, and aliasing" {
    const key: [16]u8 = @splat(0x42);
    const nonce: [12]u8 = @splat(0x24);
    const plaintext: [16]u8 = @splat(0x11);

    const wrong_key: [1]u8 = @splat(0);
    try testing.expectError(
        error.AeadSetupFailed,
        backend.aead.EncryptContext.init(.aes_256_gcm, &wrong_key),
    );
    try testing.expectError(
        error.AeadSetupFailed,
        backend.aead.DecryptContext.init(.aes_256_gcm, &wrong_key),
    );

    var enc = try backend.aead.EncryptContext.init(.aes_128_gcm, &key);
    defer enc.deinit();
    var dec = try backend.aead.DecryptContext.init(.aes_128_gcm, &key);
    defer dec.deinit();

    var short: [15]u8 = undefined;
    var tag: [16]u8 = undefined;
    try testing.expectError(
        error.InputOutputLengthMismatch,
        enc.encrypt(&short, &tag, &plaintext, "", &nonce),
    );
    try testing.expectError(
        error.InputOutputLengthMismatch,
        dec.decrypt(&short, &plaintext, &tag, "", &nonce),
    );

    var buffer: [32]u8 = @splat(0x11);
    try testing.expectError(
        error.InputAliasesOutput,
        enc.encrypt(buffer[1..17], &tag, buffer[0..16], "", &nonce),
    );

    var ciphertext: [16]u8 = undefined;
    try enc.encrypt(&ciphertext, &tag, &plaintext, "", &nonce);
    var storage: [17]u8 = undefined;
    @memcpy(storage[0..16], &ciphertext);
    try testing.expectError(
        error.InputAliasesOutput,
        dec.decrypt(storage[1..17], storage[0..16], &tag, "", &nonce),
    );

    const huge = std.math.maxInt(c_int) + 1;
    const huge_ad = @as([*]const u8, @ptrFromInt(@alignOf(u8)))[0..huge];
    try testing.expectError(
        error.MessageTooLong,
        enc.encrypt(&ciphertext, &tag, &plaintext, huge_ad, &nonce),
    );
    try testing.expectError(
        error.MessageTooLong,
        dec.decrypt(&ciphertext, &plaintext, &tag, huge_ad, &nonce),
    );

    const huge_out: []u8 = @as([*]u8, @ptrFromInt(@alignOf(u8)))[0..huge];
    const huge_in: []const u8 = @as([*]const u8, @ptrFromInt(@alignOf(u8)))[0..huge];
    try testing.expectError(
        error.MessageTooLong,
        enc.encrypt(huge_out, &tag, huge_in, "", &nonce),
    );
    try testing.expectError(
        error.MessageTooLong,
        dec.decrypt(huge_out, huge_in, &tag, "", &nonce),
    );
}

// #60 — OpenSSL directional handles hold one `EVP_CIPHER_CTX` pointer (8 B)
// instead of the bidirectional pair (16 B). AWS-LC/BoringSSL (`EVP_AEAD_CTX`)
// and native share one handle across directions, so the distinct wrapper types
// add no storage over `Context`.
test "backend.aead: directional context size matches active backend" {
    const pointer_size = @sizeOf(*anyopaque);
    switch (backend.active) {
        .openssl, .@"openssl-approved" => {
            try testing.expectEqual(pointer_size, @sizeOf(backend.aead.EncryptContext));
            try testing.expectEqual(pointer_size, @sizeOf(backend.aead.DecryptContext));
        },
        .native, .@"aws-lc", .@"aws-lc-approved", .boringssl => {
            try testing.expectEqual(
                @sizeOf(backend.aead.Context),
                @sizeOf(backend.aead.EncryptContext),
            );
            try testing.expectEqual(
                @sizeOf(backend.aead.Context),
                @sizeOf(backend.aead.DecryptContext),
            );
        },
    }
}

// #59 — the native aarch64 AEAD context stores one tagged key arm and one
// 192-byte GHASH table instead of a product struct with two tables, shrinking
// from 720 bytes to 464 bytes per direction.
test "backend.native: aarch64 AEAD context is at most 512 bytes" {
    if (comptime builtin.target.cpu.arch != .aarch64) return error.SkipZigTest;
    try testing.expect(@sizeOf(backend_native.AeadContext) <= 512);
}

test "backend.aead: encrypt2 matches encrypt across suites and split lengths" {
    const suites = [_]backend.AeadAlgorithm{
        .aes_128_gcm,
        .aes_256_gcm,
        .chacha20_poly1305,
    };
    const head_lens = [_]usize{ 0, 1, 4, 8, 11, 15, 16, 20 };
    const body_lens = [_]usize{ 0, 1, 15, 16, 63, 512, 1416, 1424, 8904, 8912 };

    var key: [32]u8 = undefined;
    for (&key, 0..) |*b, i| b.* = @truncate(i * 13 + 7);
    const nonce: [12]u8 = .{ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 };
    const ad = "quic-short-header-ad";

    var plain_buf: [9000]u8 = undefined;
    for (&plain_buf, 0..) |*b, i| b.* = @truncate(i * 31 + 3);
    var ct_ref: [9000]u8 = undefined;
    var ct_two: [9000]u8 = undefined;

    for (suites) |suite| {
        var ctx = try backend.aead.init(suite, key[0..suite.keyLen()]);
        defer backend.aead.deinit(&ctx);
        var enc_ctx = try backend.aead.EncryptContext.init(suite, key[0..suite.keyLen()]);
        defer enc_ctx.deinit();

        for (head_lens) |hlen| {
            for (body_lens) |blen| {
                const total = hlen + blen;
                const head = plain_buf[0..hlen];
                const body = plain_buf[hlen..total];

                var tag_ref: [backend.aead.tag_len]u8 = undefined;
                var tag_two: [backend.aead.tag_len]u8 = undefined;
                try backend.aead.encrypt(
                    &ctx,
                    ct_ref[0..total],
                    &tag_ref,
                    plain_buf[0..total],
                    ad,
                    &nonce,
                );
                try backend.aead.encrypt2(
                    &ctx,
                    ct_two[0..total],
                    &tag_two,
                    head,
                    body,
                    ad,
                    &nonce,
                );
                try testing.expectEqualSlices(u8, ct_ref[0..total], ct_two[0..total]);
                try testing.expectEqualSlices(u8, &tag_ref, &tag_two);

                // Exercise the contiguous [ciphertext | tag] layout that QUIC
                // and TLS packet buffers pass, so AWS-LC / BoringSSL take the
                // zero-copy EVP_AEAD_CTX_seal_scatter extra_in fast path.
                var pkt_two: [9000 + backend.aead.tag_len]u8 = undefined;
                const pkt_tag: *backend.aead.Tag = @ptrCast(
                    pkt_two[total..][0..backend.aead.tag_len],
                );
                try backend.aead.encrypt2(
                    &ctx,
                    pkt_two[0..total],
                    pkt_tag,
                    head,
                    body,
                    ad,
                    &nonce,
                );
                try testing.expectEqualSlices(u8, ct_ref[0..total], pkt_two[0..total]);
                try testing.expectEqualSlices(u8, &tag_ref, pkt_tag);

                // Directional EncryptContext.encrypt2 must produce identical bytes.
                try enc_ctx.encrypt2(
                    pkt_two[0..total],
                    pkt_tag,
                    head,
                    body,
                    ad,
                    &nonce,
                );
                try testing.expectEqualSlices(u8, ct_ref[0..total], pkt_two[0..total]);
                try testing.expectEqualSlices(u8, &tag_ref, pkt_tag);
            }
        }
    }
}

test "backend.aead: encrypt2 rejects AAD aliasing ciphertext or tag across suites" {
    inline for (types.aead_algorithms) |suite| {
        if (comptime !backend.supportsAlg(suite)) continue;
        const key: [suite.keyLen()]u8 = @splat(0x42);
        const nonce: [12]u8 = @splat(0x11);
        var ctx = try backend.aead.init(suite, &key);
        defer backend.aead.deinit(&ctx);
        var enc_ctx = try backend.aead.EncryptContext.init(suite, &key);
        defer enc_ctx.deinit();

        const plain: [32]u8 = @splat(0x55);
        const head_lens = [_]usize{ 5, 20 };
        for (head_lens) |hlen| {
            var storage: [32 + backend.aead.tag_len]u8 = @splat(0xaa);
            const ct = storage[0..32];
            const tag: *backend.aead.Tag = @ptrCast(&storage[32]);
            const head = plain[0..hlen];
            const body = plain[hlen..32];
            const ad_in_head = storage[0..4];
            const ad_in_body = storage[24..28];
            const ad_in_tag = storage[36..44];
            const before = storage;

            try testing.expectError(
                error.InputAliasesOutput,
                backend.aead.encrypt2(&ctx, ct, tag, head, body, ad_in_head, &nonce),
            );
            try testing.expectError(
                error.InputAliasesOutput,
                backend.aead.encrypt2(&ctx, ct, tag, head, body, ad_in_body, &nonce),
            );
            try testing.expectError(
                error.InputAliasesOutput,
                backend.aead.encrypt2(&ctx, ct, tag, head, body, ad_in_tag, &nonce),
            );
            try testing.expectError(
                error.InputAliasesOutput,
                enc_ctx.encrypt2(ct, tag, head, body, ad_in_head, &nonce),
            );
            try testing.expectError(
                error.InputAliasesOutput,
                enc_ctx.encrypt2(ct, tag, head, body, ad_in_body, &nonce),
            );
            try testing.expectError(
                error.InputAliasesOutput,
                enc_ctx.encrypt2(ct, tag, head, body, ad_in_tag, &nonce),
            );
            try testing.expectEqualSlices(u8, &before, &storage);
        }
    }
}

test "backend.aead: decrypt rejects tag aliasing output across suites" {
    const plaintext = "0123456789abcdef";
    const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
    inline for (types.aead_algorithms) |suite| {
        if (comptime !backend.supportsAlg(suite)) continue;
        const key: [suite.keyLen()]u8 = @splat(0xab);
        var ctx = try backend.aead.init(suite, &key);
        defer backend.aead.deinit(&ctx);
        var enc = try backend.aead.EncryptContext.init(suite, &key);
        defer enc.deinit();
        var dec = try backend.aead.DecryptContext.init(suite, &key);
        defer dec.deinit();

        var ciphertext: [plaintext.len]u8 = undefined;
        var tag: backend.aead.Tag = undefined;
        try enc.encrypt(&ciphertext, &tag, plaintext, aead_test_ad, &nonce);

        var storage: [backend.aead.tag_len + plaintext.len]u8 = undefined;
        @memcpy(storage[0..backend.aead.tag_len], &tag);
        @memcpy(storage[backend.aead.tag_len..], &ciphertext);
        const tag_alias: *const backend.aead.Tag = @ptrCast(&storage[0]);
        const ct = storage[backend.aead.tag_len..];
        const before = storage;

        try testing.expectError(
            error.InputAliasesOutput,
            backend.aead.decrypt(
                &ctx,
                storage[0..plaintext.len],
                ct,
                tag_alias,
                aead_test_ad,
                &nonce,
            ),
        );
        try testing.expectError(
            error.InputAliasesOutput,
            dec.decrypt(storage[0..plaintext.len], ct, tag_alias, aead_test_ad, &nonce),
        );
        try testing.expectEqualSlices(u8, &before, &storage);
    }
}

test "backend.aead: encrypt2 rejects input aliasing tag" {
    const key: [16]u8 = @splat(0x42);
    const nonce: [12]u8 = @splat(0x11);
    var ctx = try backend.aead.init(.aes_128_gcm, &key);
    defer backend.aead.deinit(&ctx);
    var enc_ctx = try backend.aead.EncryptContext.init(.aes_128_gcm, &key);
    defer enc_ctx.deinit();

    var buf: [64]u8 = @splat(0xaa);
    const ct = buf[0..16];
    const tag: *backend.aead.Tag = @ptrCast(buf[16..32]);
    try testing.expectError(
        error.InputAliasesOutput,
        backend.aead.encrypt2(&ctx, ct, tag, buf[16..24], buf[32..40], "", &nonce),
    );
    try testing.expectError(
        error.InputAliasesOutput,
        backend.aead.encrypt2(&ctx, ct, tag, buf[32..40], buf[20..28], "", &nonce),
    );
    try testing.expectError(
        error.InputAliasesOutput,
        enc_ctx.encrypt2(ct, tag, buf[16..24], buf[32..40], "", &nonce),
    );
}
