//! Allocation-free PKCS#8 private-key and SPKI public-key DER and PEM encoders.
//!
//! Lowest-primitive layering: the DER functions emit RFC 5958 / 5915 / 5480 /
//! 8410 byte strings into caller-owned buffers; `encodePem` wraps any DER slice
//! in RFC 7468 64-column base64 PEM armor; the `*Pem` conveniences compose
//! those two primitives directly and wipe temporary secret DER buffers.

const std = @import("std");
const crypto = std.crypto;
const assert = std.debug.assert;
const mem = std.mem;
const testing = std.testing;

const stdx = @import("stdx");
const base64 = stdx.base64.standard;

const backend = @import("backend.zig");

pub const Error = error{BufferTooShort};

pub const ed25519_pkcs8_der_len = 48;
pub const p256_pkcs8_der_len = 67;
pub const p384_pkcs8_der_len = 80;
pub const p521_pkcs8_der_len = 98;

pub const ed25519_spki_der_len = 44;
pub const p256_spki_der_len = 91;
pub const p384_spki_der_len = 120;
pub const p521_spki_der_len = 158;

pub const max_pkcs8_der_len = p521_pkcs8_der_len;
pub const max_spki_der_len = p521_spki_der_len;
pub const max_pkcs8_pem_len = pemEncodedLen("PRIVATE KEY", max_pkcs8_der_len);
pub const max_spki_pem_len = pemEncodedLen("PUBLIC KEY", max_spki_der_len);

pub const Pkcs8DerBuffer = [max_pkcs8_der_len]u8;
pub const SpkiDerBuffer = [max_spki_der_len]u8;
pub const Pkcs8PemBuffer = [max_pkcs8_pem_len]u8;
pub const SpkiPemBuffer = [max_spki_pem_len]u8;

const ed25519_pkcs8_prefix = [_]u8{
    0x30, 0x2e,
    0x02, 0x01,
    0x00, 0x30,
    0x05, 0x06,
    0x03, 0x2b,
    0x65, 0x70,
    0x04, 0x22,
    0x04, 0x20,
};

const p256_pkcs8_prefix = [_]u8{
    0x30, 0x41,
    0x02, 0x01,
    0x00, 0x30,
    0x13, 0x06,
    0x07, 0x2a,
    0x86, 0x48,
    0xce, 0x3d,
    0x02, 0x01,
    0x06, 0x08,
    0x2a, 0x86,
    0x48, 0xce,
    0x3d, 0x03,
    0x01, 0x07,
    0x04, 0x27,
    0x30, 0x25,
    0x02, 0x01,
    0x01, 0x04,
    0x20,
};

const p384_pkcs8_prefix = [_]u8{
    0x30, 0x4e,
    0x02, 0x01,
    0x00, 0x30,
    0x10, 0x06,
    0x07, 0x2a,
    0x86, 0x48,
    0xce, 0x3d,
    0x02, 0x01,
    0x06, 0x05,
    0x2b, 0x81,
    0x04, 0x00,
    0x22, 0x04,
    0x37, 0x30,
    0x35, 0x02,
    0x01, 0x01,
    0x04, 0x30,
};

const p521_pkcs8_prefix = [_]u8{
    0x30, 0x60,
    0x02, 0x01,
    0x00, 0x30,
    0x10, 0x06,
    0x07, 0x2a,
    0x86, 0x48,
    0xce, 0x3d,
    0x02, 0x01,
    0x06, 0x05,
    0x2b, 0x81,
    0x04, 0x00,
    0x23, 0x04,
    0x49, 0x30,
    0x47, 0x02,
    0x01, 0x01,
    0x04, 0x42,
};

const ed25519_spki_prefix = [_]u8{
    0x30, 0x2a,
    0x30, 0x05,
    0x06, 0x03,
    0x2b, 0x65,
    0x70, 0x03,
    0x21, 0x00,
};

const p256_spki_prefix = [_]u8{
    0x30, 0x59,
    0x30, 0x13,
    0x06, 0x07,
    0x2a, 0x86,
    0x48, 0xce,
    0x3d, 0x02,
    0x01, 0x06,
    0x08, 0x2a,
    0x86, 0x48,
    0xce, 0x3d,
    0x03, 0x01,
    0x07, 0x03,
    0x42, 0x00,
};

const p384_spki_prefix = [_]u8{
    0x30, 0x76,
    0x30, 0x10,
    0x06, 0x07,
    0x2a, 0x86,
    0x48, 0xce,
    0x3d, 0x02,
    0x01, 0x06,
    0x05, 0x2b,
    0x81, 0x04,
    0x00, 0x22,
    0x03, 0x62,
    0x00,
};

const p521_spki_prefix = [_]u8{
    0x30, 0x81,
    0x9b, 0x30,
    0x10, 0x06,
    0x07, 0x2a,
    0x86, 0x48,
    0xce, 0x3d,
    0x02, 0x01,
    0x06, 0x05,
    0x2b, 0x81,
    0x04, 0x00,
    0x23, 0x03,
    0x81, 0x86,
    0x00,
};

comptime {
    assert(ed25519_pkcs8_prefix.len + 32 == ed25519_pkcs8_der_len);
    assert(p256_pkcs8_prefix.len + 32 == p256_pkcs8_der_len);
    assert(p384_pkcs8_prefix.len + 48 == p384_pkcs8_der_len);
    assert(p521_pkcs8_prefix.len + 66 == p521_pkcs8_der_len);
    assert(ed25519_spki_prefix.len + 32 == ed25519_spki_der_len);
    assert(p256_spki_prefix.len + 65 == p256_spki_der_len);
    assert(p384_spki_prefix.len + 97 == p384_spki_der_len);
    assert(p521_spki_prefix.len + 133 == p521_spki_der_len);
}

fn concatFixed(prefix: []const u8, payload: []const u8, out: []u8) Error![]u8 {
    const total = prefix.len + payload.len;
    if (out.len < total) return error.BufferTooShort;
    @memcpy(out[0..prefix.len], prefix);
    @memcpy(out[prefix.len..total], payload);
    return out[0..total];
}

pub fn ed25519Pkcs8Der(seed: *const [32]u8, out: []u8) Error![]u8 {
    return concatFixed(&ed25519_pkcs8_prefix, seed, out);
}

pub fn p256Pkcs8Der(scalar: *const [32]u8, out: []u8) Error![]u8 {
    return concatFixed(&p256_pkcs8_prefix, scalar, out);
}

pub fn p384Pkcs8Der(scalar: *const [48]u8, out: []u8) Error![]u8 {
    return concatFixed(&p384_pkcs8_prefix, scalar, out);
}

pub fn p521Pkcs8Der(scalar: *const [66]u8, out: []u8) Error![]u8 {
    return concatFixed(&p521_pkcs8_prefix, scalar, out);
}

pub fn ed25519SpkiDer(public_key: *const [32]u8, out: []u8) Error![]u8 {
    return concatFixed(&ed25519_spki_prefix, public_key, out);
}

pub fn p256SpkiDer(public_key: *const [65]u8, out: []u8) Error![]u8 {
    return concatFixed(&p256_spki_prefix, public_key, out);
}

pub fn p384SpkiDer(public_key: *const [97]u8, out: []u8) Error![]u8 {
    return concatFixed(&p384_spki_prefix, public_key, out);
}

pub fn p521SpkiDer(public_key: *const [133]u8, out: []u8) Error![]u8 {
    return concatFixed(&p521_spki_prefix, public_key, out);
}

/// Exact output length in bytes for RFC 7468 PEM encoding with 64-character
/// base64 lines and LF endings.
pub fn pemEncodedLen(label: []const u8, der_len: usize) usize {
    const header_len = "-----BEGIN ".len + label.len + "-----\n".len;
    const footer_len = "-----END ".len + label.len + "-----\n".len;
    const b64_len = base64.encodedLen(der_len);
    const lines = if (b64_len == 0) 0 else (b64_len + 63) / 64;
    return header_len + b64_len + lines + footer_len;
}

/// Wrap `der` in RFC 7468 PEM armor with 64-character base64 lines.
pub fn encodePem(label: []const u8, der: []const u8, out: []u8) Error![]u8 {
    const total = pemEncodedLen(label, der.len);
    if (out.len < total) return error.BufferTooShort;

    var pos: usize = 0;
    const begin_prefix = "-----BEGIN ";
    const end_prefix = "-----END ";
    const suffix = "-----\n";

    @memcpy(out[pos..][0..begin_prefix.len], begin_prefix);
    pos += begin_prefix.len;
    @memcpy(out[pos..][0..label.len], label);
    pos += label.len;
    @memcpy(out[pos..][0..suffix.len], suffix);
    pos += suffix.len;

    // Encode in 48-byte input chunks (= 64 base64 characters per line).
    var der_pos: usize = 0;
    while (der_pos < der.len) {
        const take: usize = @min(der.len - der_pos, 48);
        const line = base64.encode(
            out[pos..][0..base64.encodedLen(take)],
            der[der_pos .. der_pos + take],
        );
        pos += line.len;
        out[pos] = '\n';
        pos += 1;
        der_pos += take;
    }

    @memcpy(out[pos..][0..end_prefix.len], end_prefix);
    pos += end_prefix.len;
    @memcpy(out[pos..][0..label.len], label);
    pos += label.len;
    @memcpy(out[pos..][0..suffix.len], suffix);
    pos += suffix.len;

    assert(pos == total);
    return out[0..pos];
}

pub fn ed25519Pkcs8Pem(seed: *const [32]u8, out: []u8) Error![]u8 {
    var der_buf: [ed25519_pkcs8_der_len]u8 = undefined;
    defer crypto.secureZero(u8, &der_buf);
    const der = try ed25519Pkcs8Der(seed, &der_buf);
    return encodePem("PRIVATE KEY", der, out);
}

pub fn p256Pkcs8Pem(scalar: *const [32]u8, out: []u8) Error![]u8 {
    var der_buf: [p256_pkcs8_der_len]u8 = undefined;
    defer crypto.secureZero(u8, &der_buf);
    const der = try p256Pkcs8Der(scalar, &der_buf);
    return encodePem("PRIVATE KEY", der, out);
}

pub fn p384Pkcs8Pem(scalar: *const [48]u8, out: []u8) Error![]u8 {
    var der_buf: [p384_pkcs8_der_len]u8 = undefined;
    defer crypto.secureZero(u8, &der_buf);
    const der = try p384Pkcs8Der(scalar, &der_buf);
    return encodePem("PRIVATE KEY", der, out);
}

pub fn p521Pkcs8Pem(scalar: *const [66]u8, out: []u8) Error![]u8 {
    var der_buf: [p521_pkcs8_der_len]u8 = undefined;
    defer crypto.secureZero(u8, &der_buf);
    const der = try p521Pkcs8Der(scalar, &der_buf);
    return encodePem("PRIVATE KEY", der, out);
}

pub fn ed25519SpkiPem(public_key: *const [32]u8, out: []u8) Error![]u8 {
    var der_buf: [ed25519_spki_der_len]u8 = undefined;
    const der = try ed25519SpkiDer(public_key, &der_buf);
    return encodePem("PUBLIC KEY", der, out);
}

pub fn p256SpkiPem(public_key: *const [65]u8, out: []u8) Error![]u8 {
    var der_buf: [p256_spki_der_len]u8 = undefined;
    const der = try p256SpkiDer(public_key, &der_buf);
    return encodePem("PUBLIC KEY", der, out);
}

pub fn p384SpkiPem(public_key: *const [97]u8, out: []u8) Error![]u8 {
    var der_buf: [p384_spki_der_len]u8 = undefined;
    const der = try p384SpkiDer(public_key, &der_buf);
    return encodePem("PUBLIC KEY", der, out);
}

pub fn p521SpkiPem(public_key: *const [133]u8, out: []u8) Error![]u8 {
    var der_buf: [p521_spki_der_len]u8 = undefined;
    const der = try p521SpkiDer(public_key, &der_buf);
    return encodePem("PUBLIC KEY", der, out);
}

test "key_encode: PEM conveniences match hand-composed DER + encodePem bytes" {
    const p256_scalar: [32]u8 = @splat(0x21);
    var der_buf: Pkcs8DerBuffer = undefined;
    var expected: Pkcs8PemBuffer = undefined;
    var actual: Pkcs8PemBuffer = undefined;
    const hand = try encodePem("PRIVATE KEY", try p256Pkcs8Der(&p256_scalar, &der_buf), &expected);
    const conv = try p256Pkcs8Pem(&p256_scalar, &actual);
    try testing.expectEqualSlices(u8, hand, conv);

    try testing.expectError(
        error.BufferTooShort,
        p256Pkcs8Pem(&p256_scalar, actual[0 .. conv.len - 1]),
    );
    try testing.expectError(
        error.BufferTooShort,
        p256Pkcs8Der(&p256_scalar, der_buf[0 .. p256_pkcs8_der_len - 1]),
    );
}

test "key_encode: P-256, P-384, and Ed25519 PKCS#8 and SPKI round-trip through active backend" {
    const msg = "key_encode round-trip";

    // P-256
    if (backend.supportsScheme(.ecdsa_p256_sha256)) {
        const scalar: backend.p256.Scalar = @splat(0x33);
        const pub_raw = try backend.p256.publicFromSecret(&scalar);

        var priv_pem_buf: Pkcs8PemBuffer = undefined;
        const priv_pem = try p256Pkcs8Pem(&scalar, &priv_pem_buf);
        var pub_pem_buf: SpkiPemBuffer = undefined;
        const pub_pem = try p256SpkiPem(&pub_raw, &pub_pem_buf);

        var priv = try backend.sign.privateKeyFromPem(priv_pem);
        defer backend.sign.freeKey(&priv);
        var pub_key = try backend.sign.publicKeyFromPem(pub_pem);
        defer backend.sign.freeKey(&pub_key);

        try testing.expectEqual(
            backend.SignatureAlgorithm.ecdsa_p256_sha256,
            try backend.sign.keyScheme(&priv),
        );
        try testing.expectEqual(
            backend.SignatureAlgorithm.ecdsa_p256_sha256,
            try backend.sign.keyScheme(&pub_key),
        );

        var sig_buf: backend.sign.EcdsaP256SignatureBuffer = undefined;
        const sig = try backend.sign.sign(&priv, .ecdsa_p256_sha256, msg, &sig_buf, .random);
        try backend.sign.verify(&pub_key, .ecdsa_p256_sha256, msg, sig);
    }

    // P-384
    if (backend.supportsScheme(.ecdsa_p384_sha384)) {
        const scalar: backend.p384.Scalar = @splat(0x44);
        var tmp = try backend.p384.privateKeyFromSecret(&scalar);
        defer backend.p384.freeKey(&tmp);
        const pub_raw = try backend.p384.rawPublicKeyFromPrivate(&tmp);

        var priv_pem_buf: Pkcs8PemBuffer = undefined;
        const priv_pem = try p384Pkcs8Pem(&scalar, &priv_pem_buf);
        var pub_pem_buf: SpkiPemBuffer = undefined;
        const pub_pem = try p384SpkiPem(&pub_raw, &pub_pem_buf);

        var priv = try backend.sign.privateKeyFromPem(priv_pem);
        defer backend.sign.freeKey(&priv);
        var pub_key = try backend.sign.publicKeyFromPem(pub_pem);
        defer backend.sign.freeKey(&pub_key);

        try testing.expectEqual(
            backend.SignatureAlgorithm.ecdsa_p384_sha384,
            try backend.sign.keyScheme(&priv),
        );
        try testing.expectEqual(
            backend.SignatureAlgorithm.ecdsa_p384_sha384,
            try backend.sign.keyScheme(&pub_key),
        );

        var sig_buf: backend.sign.EcdsaP384SignatureBuffer = undefined;
        const sig = try backend.sign.sign(&priv, .ecdsa_p384_sha384, msg, &sig_buf, .random);
        try backend.sign.verify(&pub_key, .ecdsa_p384_sha384, msg, sig);
    }

    // P-521
    if (backend.supportsScheme(.ecdsa_p521_sha512)) {
        var scalar: backend.p521.Scalar = @splat(0);
        scalar[65] = 0x46;
        var tmp = try backend.p521.privateKeyFromSecret(&scalar);
        defer backend.p521.freeKey(&tmp);
        const pub_raw = try backend.p521.rawPublicKeyFromPrivate(&tmp);

        var priv_pem_buf: Pkcs8PemBuffer = undefined;
        const priv_pem = try p521Pkcs8Pem(&scalar, &priv_pem_buf);
        var pub_pem_buf: SpkiPemBuffer = undefined;
        const pub_pem = try p521SpkiPem(&pub_raw, &pub_pem_buf);

        var priv = try backend.sign.privateKeyFromPem(priv_pem);
        defer backend.sign.freeKey(&priv);
        var pub_key = try backend.sign.publicKeyFromPem(pub_pem);
        defer backend.sign.freeKey(&pub_key);

        try testing.expectEqual(
            backend.SignatureAlgorithm.ecdsa_p521_sha512,
            try backend.sign.keyScheme(&priv),
        );
        try testing.expectEqual(
            backend.SignatureAlgorithm.ecdsa_p521_sha512,
            try backend.sign.keyScheme(&pub_key),
        );

        var sig_buf: backend.sign.EcdsaP521SignatureBuffer = undefined;
        const sig = try backend.sign.sign(&priv, .ecdsa_p521_sha512, msg, &sig_buf, .random);
        try backend.sign.verify(&pub_key, .ecdsa_p521_sha512, msg, sig);
    }

    // Ed25519
    if (backend.supportsScheme(.ed25519)) {
        const seed: backend.sign.Ed25519Seed = @splat(0x55);
        var tmp = try backend.sign.privateKeyFromEd25519Seed(&seed);
        defer backend.sign.freeKey(&tmp);
        const pub_raw = try backend.sign.ed25519RawPublicKeyFromPrivate(&tmp);

        var priv_pem_buf: Pkcs8PemBuffer = undefined;
        const priv_pem = try ed25519Pkcs8Pem(&seed, &priv_pem_buf);
        var pub_pem_buf: SpkiPemBuffer = undefined;
        const pub_pem = try ed25519SpkiPem(&pub_raw, &pub_pem_buf);

        var priv = try backend.sign.privateKeyFromPem(priv_pem);
        defer backend.sign.freeKey(&priv);
        var pub_key = try backend.sign.publicKeyFromPem(pub_pem);
        defer backend.sign.freeKey(&pub_key);

        try testing.expectEqual(
            backend.SignatureAlgorithm.ed25519,
            try backend.sign.keyScheme(&priv),
        );
        try testing.expectEqual(
            backend.SignatureAlgorithm.ed25519,
            try backend.sign.keyScheme(&pub_key),
        );

        var sig_buf: backend.sign.Ed25519SignatureBuffer = undefined;
        const sig = try backend.sign.sign(&priv, .ed25519, msg, &sig_buf, .deterministic);
        try backend.sign.verify(&pub_key, .ed25519, msg, sig);
    }
}
