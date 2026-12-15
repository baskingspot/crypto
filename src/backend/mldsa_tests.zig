//! Backend FIPS 204 ML-DSA signing and verification contract tests.
const std = @import("std");
const testing = std.testing;

const backend = @import("../backend.zig");
const backend_native = @import("native.zig");
const MldsaParameterSet = @import("../mldsa_parameters.zig").ParameterSet;
const fixtures = @import("fixtures");

// ---------------------------------------------------------------------------
// ML-DSA — verify seam (FIPS 204, pure mode, empty context)
// ---------------------------------------------------------------------------

const MldsaFixture = struct {
    public_key: []const u8,
    signature: []const u8,
};

fn mldsaFixture(comptime set: backend.mldsa.ParameterSet) MldsaFixture {
    return switch (set) {
        .mldsa44 => .{
            .public_key = &fixtures.mldsa44_public_key,
            .signature = &fixtures.mldsa44_signature,
        },
        .mldsa65 => .{
            .public_key = &fixtures.mldsa65_public_key,
            .signature = &fixtures.mldsa65_signature,
        },
        .mldsa87 => .{
            .public_key = &fixtures.mldsa87_public_key,
            .signature = &fixtures.mldsa87_signature,
        },
    };
}

// FIPS 204 §4 — the encoded lengths are fixed per parameter set. The maxima
// are what a caller sizes one-set buffers with (tls uses the public-key one).
test "backend.mldsa: parameter-set lengths match FIPS 204" {
    const P = backend.mldsa.ParameterSet;
    try testing.expectEqual(@as(u16, 1312), P.mldsa44.publicKeyLen());
    try testing.expectEqual(@as(u16, 1952), P.mldsa65.publicKeyLen());
    try testing.expectEqual(@as(u16, 2592), P.mldsa87.publicKeyLen());
    try testing.expectEqual(@as(u16, 2420), P.mldsa44.signatureLen());
    try testing.expectEqual(@as(u16, 3309), P.mldsa65.signatureLen());
    try testing.expectEqual(@as(u16, 4627), P.mldsa87.signatureLen());
    try testing.expectEqual(@as(usize, 2592), P.max_public_key_len);
    try testing.expectEqual(@as(usize, 4627), P.max_signature_len);

    // `supports` must fold at comptime: tls gates its advertised schemes on
    // it and cannot read a runtime capability there.
    comptime {
        _ = backend.mldsa.supports(.mldsa44);
        _ = backend.mldsa.supports(.mldsa65);
        _ = backend.mldsa.supports(.mldsa87);
    }
}

// The fixtures are OpenSSL 3.6.5 signatures over `fixtures.mldsa_message`,
// one per set, from seed-only private keys. Every backend must verify all
// three, and `supports` must be true on every lane that actually runs one.
test "backend.mldsa: OpenSSL fixtures verify for every parameter set" {
    inline for (std.enums.values(backend.mldsa.ParameterSet)) |set| {
        if (comptime !backend.mldsa.supports(set)) return error.SkipZigTest;
        const fixture = mldsaFixture(set);
        try testing.expectEqual(
            @as(usize, set.publicKeyLen()),
            fixture.public_key.len,
        );
        try testing.expectEqual(
            @as(usize, set.signatureLen()),
            fixture.signature.len,
        );
        try backend.mldsa.verify(
            set,
            fixture.public_key,
            fixtures.mldsa_message,
            fixture.signature,
        );
    }
}

// A flipped message byte and a flipped signature byte are verification
// failures; short inputs and a key from another set are encoding failures
// that never reach the backend.
test "backend.mldsa: tampered and short inputs map to the named errors" {
    inline for (std.enums.values(backend.mldsa.ParameterSet)) |set| {
        if (comptime !backend.mldsa.supports(set)) return error.SkipZigTest;
        const fixture = mldsaFixture(set);

        var message: [fixtures.mldsa_message.len]u8 = fixtures.mldsa_message.*;
        message[0] ^= 1;
        try testing.expectError(
            error.SignatureVerificationFailed,
            backend.mldsa.verify(set, fixture.public_key, &message, fixture.signature),
        );

        var tampered: [backend.mldsa.ParameterSet.max_signature_len]u8 = undefined;
        @memcpy(tampered[0..fixture.signature.len], fixture.signature);
        tampered[0] ^= 1;
        try testing.expectError(
            error.SignatureVerificationFailed,
            backend.mldsa.verify(
                set,
                fixture.public_key,
                fixtures.mldsa_message,
                tampered[0..fixture.signature.len],
            ),
        );

        try testing.expectError(
            error.InvalidEncoding,
            backend.mldsa.verify(
                set,
                fixture.public_key[0 .. fixture.public_key.len - 1],
                fixtures.mldsa_message,
                fixture.signature,
            ),
        );
        try testing.expectError(
            error.InvalidEncoding,
            backend.mldsa.verify(
                set,
                fixture.public_key,
                fixtures.mldsa_message,
                fixture.signature[0 .. fixture.signature.len - 1],
            ),
        );

        // Sets have distinct lengths, so another set's key cannot be
        // re-labelled: the Zig length check rejects it before any loader.
        const other: backend.mldsa.ParameterSet = switch (set) {
            .mldsa44 => .mldsa65,
            .mldsa65 => .mldsa87,
            .mldsa87 => .mldsa44,
        };
        const other_fixture = mldsaFixture(other);
        try testing.expectError(
            error.InvalidEncoding,
            backend.mldsa.verify(
                set,
                other_fixture.public_key,
                fixtures.mldsa_message,
                fixture.signature,
            ),
        );
    }
}

// ---------------------------------------------------------------------------
// ML-DSA — signing seam (FIPS 204, pure mode, empty context)
// ---------------------------------------------------------------------------

const MldsaSignFixture = struct {
    seed: *const [backend.mldsa.seed_len]u8,
    public_key: []const u8,
    signature: []const u8,
};

fn mldsaSignFixture(comptime set: backend.mldsa.ParameterSet) MldsaSignFixture {
    return switch (set) {
        .mldsa44 => .{
            .seed = &fixtures.mldsa44_sign_seed,
            .public_key = &fixtures.mldsa44_sign_public_key,
            .signature = &fixtures.mldsa44_sign_signature,
        },
        .mldsa65 => .{
            .seed = &fixtures.mldsa65_sign_seed,
            .public_key = &fixtures.mldsa65_sign_public_key,
            .signature = &fixtures.mldsa65_sign_signature,
        },
        .mldsa87 => .{
            .seed = &fixtures.mldsa87_sign_seed,
            .public_key = &fixtures.mldsa87_sign_public_key,
            .signature = &fixtures.mldsa87_sign_signature,
        },
    };
}

// `supportsSign` must fold at comptime like `supports`: tls gates its
// advertised schemes on it and cannot read a runtime capability there.
test "backend.mldsa: supportsSign folds at comptime" {
    comptime {
        _ = backend.mldsa.supportsSign(.mldsa44);
        _ = backend.mldsa.supportsSign(.mldsa65);
        _ = backend.mldsa.supportsSign(.mldsa87);
    }
}

// The seed fixtures are FIPS 204 private seeds from OpenSSL seed-only keys:
// signing with one must produce a signature that verifies against the
// independently generated public key on every lane that can sign. Both the
// native and libcrypto lanes hedge their signatures, so only the verify
// result is compared. The committed OpenSSL signature is checked too, which
// pins the seed/public-key pairing.
test "backend.mldsa: sign with fixture seeds verifies against fixture public keys" {
    inline for (std.enums.values(backend.mldsa.ParameterSet)) |set| {
        if (comptime !backend.mldsa.supportsSign(set)) return error.SkipZigTest;
        const fixture = mldsaSignFixture(set);
        try testing.expectEqual(@as(usize, backend.mldsa.seed_len), fixture.seed.len);
        try testing.expectEqual(
            @as(usize, set.publicKeyLen()),
            fixture.public_key.len,
        );
        try testing.expectEqual(
            @as(usize, set.signatureLen()),
            fixture.signature.len,
        );

        try backend.mldsa.verify(
            set,
            fixture.public_key,
            fixtures.mldsa_message,
            fixture.signature,
        );

        var out: [backend.mldsa.ParameterSet.max_signature_len]u8 = undefined;
        const signature = try backend.mldsa.sign(
            set,
            fixture.seed,
            fixtures.mldsa_message,
            &out,
        );
        try testing.expectEqual(@as(usize, set.signatureLen()), signature.len);
        try backend.mldsa.verify(
            set,
            fixture.public_key,
            fixtures.mldsa_message,
            signature,
        );
    }
}

// A flipped byte in the produced signature is a verification failure.
test "backend.mldsa: tampered sign output fails verification" {
    inline for (std.enums.values(backend.mldsa.ParameterSet)) |set| {
        if (comptime !backend.mldsa.supportsSign(set)) return error.SkipZigTest;
        const fixture = mldsaSignFixture(set);

        var out: [backend.mldsa.ParameterSet.max_signature_len]u8 = undefined;
        const signature = try backend.mldsa.sign(
            set,
            fixture.seed,
            fixtures.mldsa_message,
            &out,
        );
        var tampered: [backend.mldsa.ParameterSet.max_signature_len]u8 = undefined;
        @memcpy(tampered[0..signature.len], signature);
        tampered[0] ^= 1;
        try testing.expectError(
            error.SignatureVerificationFailed,
            backend.mldsa.verify(
                set,
                fixture.public_key,
                fixtures.mldsa_message,
                tampered[0..signature.len],
            ),
        );
    }
}

// The facade checks `signatureLen` before any backend call: one byte short is
// BufferTooShort, exactly signatureLen succeeds and returns that length.
test "backend.mldsa: sign enforces the signatureLen buffer contract" {
    inline for (std.enums.values(backend.mldsa.ParameterSet)) |set| {
        if (comptime !backend.mldsa.supportsSign(set)) return error.SkipZigTest;
        const fixture = mldsaSignFixture(set);
        const signature_len = @as(usize, set.signatureLen());

        var out: [backend.mldsa.ParameterSet.max_signature_len]u8 = undefined;
        try testing.expectError(
            error.BufferTooShort,
            backend.mldsa.sign(
                set,
                fixture.seed,
                fixtures.mldsa_message,
                out[0 .. signature_len - 1],
            ),
        );
        const signature = try backend.mldsa.sign(
            set,
            fixture.seed,
            fixtures.mldsa_message,
            out[0..signature_len],
        );
        try testing.expectEqual(signature_len, signature.len);
    }
}

// FIPS 204 §5.2/§5.3 — the context string binds the signature. Signing and
// verification through the facade must agree on the context and reject a
// different one.
test "backend.mldsa: context-bound signing verifies" {
    const set: MldsaParameterSet = .mldsa44;
    if (!backend.mldsa.supportsSign(set)) return error.SkipZigTest;

    const seed: [32]u8 = @splat(0x42);
    var out: [4627]u8 = undefined;
    const signature = try backend.mldsa.signWithContext(set, &seed, "message", "ctx", &out);

    var pk_buf: backend.mldsa.PublicKeyBuffer = undefined;
    const public_key = try backend.mldsa.publicFromSeed(set, &seed, &pk_buf);

    try backend.mldsa.verifyWithContext(set, public_key, "message", signature, "ctx");
    try testing.expectError(
        error.SignatureVerificationFailed,
        backend.mldsa.verifyWithContext(set, public_key, "message", signature, "other"),
    );
}

test "backend.mldsa: publicFromSeed matches fixtures and native across all sets" {
    inline for (std.enums.values(backend.mldsa.ParameterSet)) |set| {
        if (comptime !backend.mldsa.supportsSign(set)) return error.SkipZigTest;
        const fixture = mldsaSignFixture(set);
        const expected_len = @as(usize, set.publicKeyLen());

        var buf: backend.mldsa.PublicKeyBuffer = undefined;
        try testing.expectError(
            error.BufferTooShort,
            backend.mldsa.publicFromSeed(set, fixture.seed, buf[0 .. expected_len - 1]),
        );
        const derived = try backend.mldsa.publicFromSeed(set, fixture.seed, buf[0..expected_len]);
        try testing.expectEqualSlices(u8, fixture.public_key, derived);

        var native_buf: backend.mldsa.PublicKeyBuffer = undefined;
        const native_pk = try backend_native.mldsaPublicFromSeed(set, fixture.seed, &native_buf);
        try testing.expectEqualSlices(u8, native_pk, derived);
    }
}
