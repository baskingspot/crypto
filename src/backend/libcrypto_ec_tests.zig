//! Libcrypto P-256 and P-384 ECDH facade contract tests.
const std = @import("std");
const testing = std.testing;

const backend = @import("../backend.zig");
const fixtures = @import("fixtures");

const hex = fixtures.hex;

// ---------------------------------------------------------------------------
// P-256 ECDH — direct backend.p256 facade
// ---------------------------------------------------------------------------

// SEC 1 §2.3.4 (via RFC 8446 §4.2.8) — P-256 uncompressed SEC1 public key is
// 65 bytes: 0x04 || X || Y. Two parties with fixed scalars must derive the
// same 32-byte shared secret through the backend facade.
test "backend.p256: mutual key agreement with fixed scalars" {
    const alice_scalar: [32]u8 = hex(
        "000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f",
    );
    const bob_scalar: [32]u8 = hex(
        "202122232425262728292a2b2c2d2e2f303132333435363738393a3b3c3d3e3f",
    );

    var alice_priv = try backend.p256.privateKeyFromSecret(&alice_scalar);
    defer backend.p256.freeKey(&alice_priv);
    const alice_pub = try backend.p256.rawPublicKeyFromPrivate(&alice_priv);

    var bob_priv = try backend.p256.privateKeyFromSecret(&bob_scalar);
    defer backend.p256.freeKey(&bob_priv);
    const bob_pub = try backend.p256.rawPublicKeyFromPrivate(&bob_priv);

    // Both public keys must be uncompressed SEC1 (0x04 prefix, 65 bytes).
    try testing.expectEqual(@as(u8, 0x04), alice_pub[0]);
    try testing.expectEqual(@as(u8, 0x04), bob_pub[0]);

    var alice_peer = try backend.p256.publicKeyFromRaw(&bob_pub);
    defer backend.p256.freeKey(&alice_peer);
    var alice_shared: [32]u8 = undefined;
    try backend.p256.sharedSecretDerive(&alice_priv, &alice_peer, &alice_shared);

    var bob_peer = try backend.p256.publicKeyFromRaw(&alice_pub);
    defer backend.p256.freeKey(&bob_peer);
    var bob_shared: [32]u8 = undefined;
    try backend.p256.sharedSecretDerive(&bob_priv, &bob_peer, &bob_shared);

    try testing.expectEqualSlices(u8, &alice_shared, &bob_shared);
}

// SEC 1 §2.3.4 — an uncompressed P-256 public key must start with 0x04. A
// malformed prefix is rejected by the backend facade before any point math.
test "backend.p256: non-04 SEC1 prefix is rejected" {
    const scalar: [32]u8 = @splat(0);
    var fixed_scalar: [32]u8 = scalar;
    fixed_scalar[31] = 1;

    var priv = try backend.p256.privateKeyFromSecret(&fixed_scalar);
    defer backend.p256.freeKey(&priv);
    const pub_bytes = try backend.p256.rawPublicKeyFromPrivate(&priv);

    // Tamper with the prefix: 0x03 (compressed) is not accepted by this facade.
    var bad_pub = pub_bytes;
    bad_pub[0] = 0x03;

    try testing.expectError(
        error.IdentityElement,
        backend.p256.publicKeyFromRaw(&bad_pub),
    );
}

// SEC 1 §2.3.3 — a point with valid 0x04 prefix but coordinates not on the
// P-256 curve must be rejected. x=1, y=0 does not satisfy the curve equation.
test "backend.p256: off-curve point is rejected" {
    var off_curve: [65]u8 = @splat(0);
    off_curve[0] = 0x04;
    off_curve[32] = 0x01; // x = 1 (big-endian, last byte of X field)

    try testing.expectError(
        error.IdentityElement,
        backend.p256.publicKeyFromRaw(&off_curve),
    );
}

// SEC 1 §3.2.1 — a private key scalar must be in [1, n - 1]. Scalar zero is
// invalid and must not construct a usable backend P-256 key.
test "backend.p256: zero scalar private key is rejected" {
    // `IdentityElement`, not `LibcryptoFailed`: the backend range-checks the
    // scalar against [1, n-1] before any point math, so this rejection is a
    // property of the caller's data — the one rejection a caller may answer
    // by drawing again. Keeping it distinct from the library failing is what
    // stops `KeyPair.generate`'s retry from spinning on an error no draw can
    // fix (#88).
    const scalar: [32]u8 = @splat(0);
    try testing.expectError(
        error.IdentityElement,
        backend.p256.privateKeyFromSecret(&scalar),
    );
}

// Wycheproof v1 (google-wycheproof 0.9rc5) — P-256 ECDH tcId 1, normal case.
// Source: ecdh_secp256r1_test.json. The public key is the SEC1 uncompressed
// point extracted from the Wycheproof SPKI; the private scalar and shared
// secret are taken verbatim from the test vector.
test "backend.p256: Wycheproof tcId 1 shared secret" {
    const scalar: [32]u8 = hex(
        "0612465c89a023ab17855b0a6bcebfd3febb53aef84138647b5352e02c10c346",
    );
    const peer_pub: [65]u8 = hex(
        "0462d5bd3372af75fe85a040715d0f502428e07046868b0bfdfa61d731afe44f26" ++
            "ac333a93a9e70a81cd5a95b5bf8d13990eb741c8c38872b4a07d275a014e30cf",
    );
    const want: [32]u8 = hex(
        "53020d908b0219328b658b525f26780e3ae12bcd952bb25a93bc0895e1714285",
    );

    var priv = try backend.p256.privateKeyFromSecret(&scalar);
    defer backend.p256.freeKey(&priv);
    var peer = try backend.p256.publicKeyFromRaw(&peer_pub);
    defer backend.p256.freeKey(&peer);

    var shared: [32]u8 = undefined;
    try backend.p256.sharedSecretDerive(&priv, &peer, &shared);
    try testing.expectEqualSlices(u8, &want, &shared);
}

// #134 — `publicFromSecret` (one fixed-base multiplication, no EC_KEY) must
// produce the point the checked key construction stores, for every scalar.
test "backend.p256: publicFromSecret matches the checked construction" {
    const scalars = [_][32]u8{
        hex("000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f"),
        hex("202122232425262728292a2b2c2d2e2f303132333435363738393a3b3c3d3e3f"),
        hex("0612465c89a023ab17855b0a6bcebfd3febb53aef84138647b5352e02c10c346"),
        // n - 1, the largest valid scalar.
        hex("ffffffff00000000ffffffffffffffffbce6faada7179e84f3b9cac2fc632550"),
    };
    for (&scalars) |*scalar| {
        var priv = try backend.p256.privateKeyFromSecret(scalar);
        defer backend.p256.freeKey(&priv);
        const want = try backend.p256.rawPublicKeyFromPrivate(&priv);
        const got = try backend.p256.publicFromSecret(scalar);
        try testing.expectEqualSlices(u8, &want, &got);
    }
}

// #134 — an ECDH key built from the scalar alone (no public point) derives
// the Wycheproof tcId 1 secret, and both new entry points keep the SEC 1
// §3.2.1 range check: 0 and n are `IdentityElement` (#88).
test "backend.p256: ecdhKeyFromSecret derives the Wycheproof secret and range-checks" {
    const scalar: [32]u8 = hex(
        "0612465c89a023ab17855b0a6bcebfd3febb53aef84138647b5352e02c10c346",
    );
    const peer_pub: [65]u8 = hex(
        "0462d5bd3372af75fe85a040715d0f502428e07046868b0bfdfa61d731afe44f26" ++
            "ac333a93a9e70a81cd5a95b5bf8d13990eb741c8c38872b4a07d275a014e30cf",
    );
    const want: [32]u8 = hex(
        "53020d908b0219328b658b525f26780e3ae12bcd952bb25a93bc0895e1714285",
    );
    var ours = try backend.p256.ecdhKeyFromSecret(&scalar);
    defer backend.p256.freeKey(&ours);
    var peer = try backend.p256.publicKeyFromRaw(&peer_pub);
    defer backend.p256.freeKey(&peer);
    var shared: [32]u8 = undefined;
    try backend.p256.sharedSecretDerive(&ours, &peer, &shared);
    try testing.expectEqualSlices(u8, &want, &shared);

    const zero: [32]u8 = @splat(0);
    const order: [32]u8 = hex(
        "ffffffff00000000ffffffffffffffffbce6faada7179e84f3b9cac2fc632551",
    );
    for ([_]*const [32]u8{ &zero, &order }) |bad| {
        try testing.expectError(error.IdentityElement, backend.p256.publicFromSecret(bad));
        try testing.expectError(error.IdentityElement, backend.p256.ecdhKeyFromSecret(bad));
    }
}

// The existing deterministic off-curve rejection tests ("backend.p256: off-
// curve point is rejected", "backend.p256: non-04 SEC1 prefix is rejected")
// already cover the boundary where OpenSSL rejects invalid P-256 public keys.
// Wycheproof off-curve vectors (tcId 332+) use all-zero points which cause
// OpenSSL to hang rather than return an error, so they are not usable here.
// Source: ecdh_secp256r1_test.json (tcId 332+).

// ---------------------------------------------------------------------------
// P-384 ECDH — direct backend.p384 facade
// ---------------------------------------------------------------------------

// SEC 1 §2.3.4 (via RFC 8446 §4.2.8) — P-384 uncompressed SEC1 public key is
// 97 bytes: 0x04 || X || Y. Two parties with fixed scalars must derive the
// same 48-byte shared secret through the backend facade.
test "backend.p384: mutual key agreement with fixed scalars" {
    const alice_scalar: [48]u8 = hex(
        "000102030405060708090a0b0c0d0e0f" ++
            "101112131415161718191a1b1c1d1e1f" ++
            "202122232425262728292a2b2c2d2e2f",
    );
    const bob_scalar: [48]u8 = hex(
        "303132333435363738393a3b3c3d3e3f" ++
            "404142434445464748494a4b4c4d4e4f" ++
            "505152535455565758595a5b5c5d5e5f",
    );

    var alice_priv = try backend.p384.privateKeyFromSecret(&alice_scalar);
    defer backend.p384.freeKey(&alice_priv);
    const alice_pub = try backend.p384.rawPublicKeyFromPrivate(&alice_priv);

    var bob_priv = try backend.p384.privateKeyFromSecret(&bob_scalar);
    defer backend.p384.freeKey(&bob_priv);
    const bob_pub = try backend.p384.rawPublicKeyFromPrivate(&bob_priv);

    try testing.expectEqual(@as(u8, 0x04), alice_pub[0]);
    try testing.expectEqual(@as(u8, 0x04), bob_pub[0]);

    var alice_peer = try backend.p384.publicKeyFromRaw(&bob_pub);
    defer backend.p384.freeKey(&alice_peer);
    var alice_shared: [48]u8 = undefined;
    try backend.p384.sharedSecretDerive(&alice_priv, &alice_peer, &alice_shared);

    var bob_peer = try backend.p384.publicKeyFromRaw(&alice_pub);
    defer backend.p384.freeKey(&bob_peer);
    var bob_shared: [48]u8 = undefined;
    try backend.p384.sharedSecretDerive(&bob_priv, &bob_peer, &bob_shared);

    try testing.expectEqualSlices(u8, &alice_shared, &bob_shared);
}

// SEC 1 §2.3.4 — an uncompressed P-384 public key must start with 0x04.
test "backend.p384: non-04 SEC1 prefix is rejected" {
    var scalar: [48]u8 = @splat(0);
    scalar[47] = 1;

    var priv = try backend.p384.privateKeyFromSecret(&scalar);
    defer backend.p384.freeKey(&priv);
    const pub_bytes = try backend.p384.rawPublicKeyFromPrivate(&priv);

    var bad_pub = pub_bytes;
    bad_pub[0] = 0x03;

    try testing.expectError(
        error.IdentityElement,
        backend.p384.publicKeyFromRaw(&bad_pub),
    );
}

// SEC 1 §2.3.3 — a point with valid 0x04 prefix but coordinates not on the
// P-384 curve must be rejected. x=1, y=0 does not satisfy the curve equation.
test "backend.p384: off-curve point is rejected" {
    var off_curve: [97]u8 = @splat(0);
    off_curve[0] = 0x04;
    off_curve[48] = 0x01; // x = 1 (big-endian, last byte of X field)

    try testing.expectError(
        error.IdentityElement,
        backend.p384.publicKeyFromRaw(&off_curve),
    );
}

// SEC 1 §3.2.1 — a private key scalar must be in [1, n - 1]. Scalar zero is
// invalid and must not construct a usable backend P-384 key.
test "backend.p384: zero scalar private key is rejected" {
    // `IdentityElement` for the same reason as the P-256 case above (#88).
    const scalar: [48]u8 = @splat(0);
    try testing.expectError(
        error.IdentityElement,
        backend.p384.privateKeyFromSecret(&scalar),
    );
}

// Wycheproof v1 (google-wycheproof 0.9rc5) — P-384 ECDH tcId 1, normal case.
// Source: ecdh_secp384r1_test.json. The public key is the SEC1 uncompressed
// point extracted from the Wycheproof SPKI; the private scalar and shared
// secret are taken verbatim from the test vector.
test "backend.p384: Wycheproof tcId 1 shared secret" {
    const scalar: [48]u8 = hex(
        "766e61425b2da9f846c09fc3564b93a6f8603b7392c785165bf20da948c49fd1" ++
            "fb1dee4edd64356b9f21c588b75dfd81",
    );
    const peer_pub: [97]u8 = hex(
        "04790a6e059ef9a5940163183d4a7809135d29791643fc43a2f17ee8bf677ab84f" ++
            "791b64a6be15969ffa012dd9185d8796d9b954baa8a75e82df711b3b56eadff6b" ++
            "0f668c3b26b4b1aeb308a1fcc1c680d329a6705025f1c98a0b5e5bfcb163caa",
    );
    const want: [48]u8 = hex(
        "6461defb95d996b24296f5a1832b34db05ed031114fbe7d98d098f93859866e4" ++
            "de1e229da71fef0c77fe49b249190135",
    );

    var priv = try backend.p384.privateKeyFromSecret(&scalar);
    defer backend.p384.freeKey(&priv);
    var peer = try backend.p384.publicKeyFromRaw(&peer_pub);
    defer backend.p384.freeKey(&peer);

    var shared: [48]u8 = undefined;
    try backend.p384.sharedSecretDerive(&priv, &peer, &shared);
    try testing.expectEqualSlices(u8, &want, &shared);
}

// The existing deterministic off-curve rejection tests ("backend.p384: off-
// curve point is rejected", "backend.p384: non-04 SEC1 prefix is rejected")
// already cover the boundary where OpenSSL rejects invalid P-384 public keys.
// Wycheproof off-curve vectors (tcId 773+) use all-zero points which cause
// OpenSSL to hang rather than return an error, so they are not usable here.
// Source: ecdh_secp384r1_test.json (tcId 773+).
