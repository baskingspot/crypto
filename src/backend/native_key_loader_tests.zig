//! Native DER, PEM, Ed25519, and RSA key-loader tests using committed fixtures.

const std = @import("std");
const crypto = std.crypto;
const mem = std.mem;
const testing = std.testing;

const fixtures = @import("fixtures");
const hex = fixtures.hex;
const stdx = @import("stdx");
const buffer = stdx.buffer;

const der_codec = @import("../der.zig");
const rsa = @import("../rsa.zig");
const SignatureAlgorithm = @import("../types.zig").SignatureAlgorithm;
const encrypted_key = @import("encrypted_key.zig");
const native = @import("native.zig");

/// Concatenated PEM blocks with no separator, the shape `cat` and
/// `openssl ecparam -genkey` produce.
const PemFile = struct {
    buf: buffer.Array(u8, 1024),

    const empty: PemFile = .{ .buf = .empty };

    fn add(self: *PemFile, block: []const u8) error{NoSpaceLeft}!void {
        try self.buf.appendSlice(mem.trimEnd(u8, block, "\n"));
        try self.buf.append('\n');
    }

    fn text(self: *const PemFile) []const u8 {
        return self.buf.constSlice();
    }
};

// RFC 8032 §7.1 TEST 1 — empty-message Ed25519 known-answer vector.
test "native Ed25519 matches RFC 8032 TEST 1" {
    const seed = hex("9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60");
    const expected_public = hex("d75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a");
    const expected_signature = hex(
        "e5564300c360ac729086e2cc806e828a84877f1eb8e5d974d873e06522490155" ++
            "5fb8821590a33bacc61e39701cf9b46bd25bf5f0595bbe24655141438e7a100b",
    );

    var key = try native.ed25519.keyPairFromSeed(&seed);
    defer crypto.secureZero(u8, mem.asBytes(&key));
    try testing.expectEqualSlices(u8, &expected_public, &key.public_key.toBytes());

    var signature: [native.ed25519.signature_length]u8 = undefined;
    const signed = try native.ed25519.sign(&key, "", &signature);
    try testing.expectEqualSlices(u8, &expected_signature, signed);
    try native.ed25519.verify(&expected_public, "", signed);

    signature[0] ^= 1;
    try testing.expectError(error.SignatureVerificationFailed, native.ed25519.verify(
        &expected_public,
        "",
        &signature,
    ));
    try testing.expectError(
        error.InvalidEncoding,
        native.ed25519.verify(&expected_public, "", "short"),
    );

    var short: [native.ed25519.signature_length - 1]u8 = undefined;
    try testing.expectError(error.BufferTooShort, native.ed25519.sign(&key, "", &short));
}

// RFC 5208 §5 and RFC 5915 §3 — existing OpenSSL fixtures load through both
// public input forms, and each DER load constructs the same native key as PEM.
test "native PKCS#8 loads P-256, P-384, and P-521 from PEM and DER" {
    var p256_pem = try native.privateKeyFromPem(fixtures.ec_p256_key_pem);
    defer native.freeEcKey(&p256_pem);
    var p256_der = try native.privateKeyFromDer(&fixtures.native_p256_pkcs8_der);
    defer native.freeEcKey(&p256_der);
    try testing.expectEqual(SignatureAlgorithm.ecdsa_p256_sha256, try native.keyScheme(&p256_der));
    try testing.expect(try native.privateKeyPairsWithCertificate(
        &p256_der,
        &fixtures.server_cert_der,
    ));
    const p256_pem_public = try native.p256RawPublicKeyFromPrivate(&p256_pem);
    const p256_der_public = try native.p256RawPublicKeyFromPrivate(&p256_der);
    try testing.expectEqualSlices(u8, &p256_pem_public, &p256_der_public);

    var p384_pem = try native.privateKeyFromPem(fixtures.ec_p384_key_pem);
    defer native.freeEcKey(&p384_pem);
    var p384_der = try native.privateKeyFromDer(&fixtures.native_p384_pkcs8_der);
    defer native.freeEcKey(&p384_der);
    try testing.expectEqual(SignatureAlgorithm.ecdsa_p384_sha384, try native.keyScheme(&p384_der));
    const p384_pem_public = try native.p384RawPublicKeyFromPrivate(&p384_pem);
    const p384_der_public = try native.p384RawPublicKeyFromPrivate(&p384_der);
    try testing.expectEqualSlices(u8, &p384_pem_public, &p384_der_public);

    if (native.supportsCurve(.p521)) {
        var p521_pem = try native.privateKeyFromPem(fixtures.ec_p521_key_pem);
        defer native.freeEcKey(&p521_pem);
        try testing.expectEqual(
            SignatureAlgorithm.ecdsa_p521_sha512,
            try native.keyScheme(&p521_pem),
        );
        const p521_public = try native.p521RawPublicKeyFromPrivate(&p521_pem);
        try testing.expectEqual(@as(u8, 0x04), p521_public[0]);

        var p521_compressed = try native.privateKeyFromPem(
            fixtures.ec_p521_key_compressed_pem,
        );
        defer native.freeEcKey(&p521_compressed);
        const compressed_public = try native.p521RawPublicKeyFromPrivate(&p521_compressed);
        try testing.expectEqualSlices(u8, &p521_public, &compressed_public);
    }
}

// RFC 7468 §2 and RFC 5915 §3 — SEC1 armor accepts CRLF, carries its own
// named curve, and checks the optional public key against the private scalar.
test "native SEC1 loads P-256 from PEM and DER with CRLF tolerance" {
    var der_key = try native.privateKeyFromDer(&fixtures.native_p256_sec1_der);
    defer native.freeEcKey(&der_key);
    try testing.expect(try native.privateKeyPairsWithCertificate(
        &der_key,
        &fixtures.server_cert_der,
    ));

    var crlf: buffer.Array(u8, 512) = .empty;
    for (fixtures.native_p256_sec1_pem) |byte| {
        if (byte == '\n') try crlf.append('\r');
        try crlf.append(byte);
    }
    var pem_key = try native.privateKeyFromPem(crlf.constSlice());
    defer native.freeEcKey(&pem_key);
    const der_public = try native.p256RawPublicKeyFromPrivate(&der_key);
    const pem_public = try native.p256RawPublicKeyFromPrivate(&pem_key);
    try testing.expectEqualSlices(u8, &der_public, &pem_public);
}

// RFC 8410 §3 and §7 — the nested OCTET STRING contains an Ed25519 seed.
// Scheme inference identifies it for CertificateVerify at the facade.
test "native PKCS#8 loads the same Ed25519 seed from PEM and DER" {
    var pem_key = try native.privateKeyFromPem(fixtures.ed25519_key_pem);
    defer native.freeEcKey(&pem_key);
    var der_key = try native.privateKeyFromDer(&fixtures.native_ed25519_pkcs8_der);
    defer native.freeEcKey(&der_key);
    try testing.expectEqual(SignatureAlgorithm.ed25519, try native.keyScheme(&pem_key));
    const pem_public = switch (pem_key) {
        .ed25519_private => |keypair| keypair.public_key.toBytes(),
        else => unreachable,
    };
    const der_public = switch (der_key) {
        .ed25519_private => |keypair| keypair.public_key.toBytes(),
        else => unreachable,
    };
    try testing.expectEqualSlices(u8, &pem_public, &der_public);
}

// RFC 5208 §5 and RFC 8017 §A.1.2 — both RSA containers load the same key.
// PSS signatures are raw modulus-width octets and every TLS hash round-trips.
test "native RSA loads PEM and DER and signs PSS" {
    var pem_key = try native.privateKeyFromPem(fixtures.rsa_pss_key_pem);
    defer native.freeEcKey(&pem_key);
    var der_key = try native.privateKeyFromDer(&fixtures.native_rsa_pkcs1_der);
    defer native.freeEcKey(&der_key);
    var pkcs1_key = try native.privateKeyFromPem(fixtures.rsa_pkcs1_key_pem);
    defer native.freeEcKey(&pkcs1_key);
    try testing.expectEqual(SignatureAlgorithm.rsa_pss_sha256, try native.keyScheme(&pem_key));
    try testing.expect(pem_key.rsa_private.n.toUint().eql(der_key.rsa_private.n.toUint()));
    try testing.expect(pem_key.rsa_private.d.eql(der_key.rsa_private.d));
    try testing.expect(pem_key.rsa_private.d.eql(pkcs1_key.rsa_private.d));
    try testing.expect(try native.privateKeyPairsWithCertificate(
        &pem_key,
        &fixtures.rsa_pss_cert_der,
    ));

    const public = pem_key.rsa_private.publicKey();
    var public_key: native.pkey = .{ .rsa_public = public };
    defer native.freeEcKey(&public_key);
    inline for (.{
        SignatureAlgorithm.rsa_pss_sha256,
        SignatureAlgorithm.rsa_pss_sha384,
        SignatureAlgorithm.rsa_pss_sha512,
    }) |scheme| {
        const msg = "native RSA-PSS round trip";
        var signature_buf: [rsa.max_modulus_len]u8 = undefined;
        const signature = try native.signatureSign(&pem_key, scheme, msg, &signature_buf, .random);
        try testing.expectEqual(@as(usize, 256), signature.len);
        try native.signatureVerify(&public_key, scheme, msg, signature);
        try native.signatureVerify(&pem_key, scheme, msg, signature);
        try testing.expectError(
            error.SignatureVerificationFailed,
            native.signatureVerify(&public_key, scheme, "wrong message", signature),
        );
        signature_buf[signature.len - 1] ^= 1;
        try testing.expectError(
            error.SignatureVerificationFailed,
            native.signatureVerify(&public_key, scheme, msg, signature),
        );
    }
    var short: [255]u8 = undefined;
    try testing.expectError(
        error.BufferTooShort,
        native.signatureSign(&pem_key, .rsa_pss_sha256, "short", &short, .random),
    );
}

test "native RSA bounds a composite-factor key to signing failure" {
    var key = try native.privateKeyFromPem(fixtures.rsa_composite_factors_key_pem);
    defer native.freeEcKey(&key);
    var signature: [rsa.max_modulus_len]u8 = undefined;
    try testing.expectError(
        error.SigningFailed,
        native.signatureSign(&key, .rsa_pss_sha256, "composite", &signature, .random),
    );
}

test "native RSA rejects equal factors and an inconsistent private exponent" {
    var reader: der_codec.Reader = try .sequenceBody(&fixtures.native_rsa_pkcs1_der);
    try reader.readVersion(0);
    const modulus = try reader.readPositiveInteger();
    const exponent = try reader.readPositiveInteger();
    const private_exponent = try reader.readPositiveInteger();
    const prime1 = try reader.readPositiveInteger();
    const prime2 = try reader.readPositiveInteger();

    try testing.expectError(error.InvalidPrivateKey, rsa.PrivateKey.fromBytes(
        modulus,
        exponent,
        private_exponent,
        prime1,
        prime1,
    ));

    var invalid_d: [rsa.max_modulus_len]u8 = @splat(0);
    const d_offset = invalid_d.len - private_exponent.len;
    @memcpy(invalid_d[d_offset..], private_exponent);
    invalid_d[invalid_d.len - 1] ^= 1;
    var wrong_key: rsa.PrivateKey = try .fromBytes(
        modulus,
        exponent,
        invalid_d[d_offset..],
        prime1,
        prime2,
    );
    defer crypto.secureZero(u8, mem.asBytes(&wrong_key));
    var signature: [rsa.max_modulus_len]u8 = undefined;
    const signed = try wrong_key.signPss(
        crypto.hash.sha2.Sha256,
        "inconsistent exponent",
        &signature,
    );
    const public = wrong_key.publicKey();
    try testing.expectError(
        error.SignatureVerificationFailed,
        public.verifyPss(crypto.hash.sha2.Sha256, "inconsistent exponent", signed),
    );
}

test "native RSA-PSS signs and verifies with a 3072-bit key" {
    var private = try native.privateKeyFromPem(fixtures.rsa_pss_3072_key_pem);
    defer native.freeEcKey(&private);
    var public: native.pkey = .{ .rsa_public = private.rsa_private.publicKey() };
    defer native.freeEcKey(&public);
    var signature_buf: [rsa.max_modulus_len]u8 = undefined;
    const signature = try native.signatureSign(
        &private,
        .rsa_pss_sha384,
        "3072-bit RSA-PSS",
        &signature_buf,
        .random,
    );
    try testing.expectEqual(@as(usize, 384), signature.len);
    try native.signatureVerify(&public, .rsa_pss_sha384, "3072-bit RSA-PSS", signature);

    // A different modulus size is a wrong key, not a truncated signature.
    var other = try native.privateKeyFromPem(fixtures.rsa_pss_key_pem);
    defer native.freeEcKey(&other);
    try testing.expectError(
        error.InvalidEncoding,
        native.signatureVerify(&other, .rsa_pss_sha384, "3072-bit RSA-PSS", signature),
    );
}

// Unsupported curves are capability failures, not malformed DER.
test "native private-key loading names unsupported algorithms" {
    for ([_][]const u8{
        fixtures.ec_secp224r1_key_pem,
    }) |pem| {
        try testing.expectError(error.UnsupportedCurve, native.privateKeyFromPem(pem));
    }

    const multi_prime = [_]u8{ 0x30, 0x06, 0x02, 0x01, 0x01, 0x02, 0x01, 0x03 };
    try testing.expectError(error.RsaMultiPrimeUnsupported, native.privateKeyFromDer(&multi_prime));
    const rsassa_pss = [_]u8{
        0x30, 0x10, 0x02, 0x01, 0x00, 0x30, 0x0b, 0x06,
        0x09, 0x2a, 0x86, 0x48, 0x86, 0xf7, 0x0d, 0x01,
        0x01, 0x0a,
    };
    try testing.expectError(
        error.RsaPssParametersUnsupported,
        native.privateKeyFromDer(&rsassa_pss),
    );
}

// RFC 7468 §2 — label mismatch, truncated base64, and encrypted containers
// have distinct errors. Both encrypted PKCS#8 and legacy encryption are named.
test "native PEM rejects wrong labels truncated base64 and encrypted keys" {
    const wrong_label = "-----BEGIN PRIVATE KEY-----\nMIGHA\n-----END EC PRIVATE KEY-----";
    try testing.expectError(error.PemLabelMismatch, native.privateKeyFromPem(wrong_label));
    const truncated = "-----BEGIN PRIVATE KEY-----\nMIGHA\n-----END PRIVATE KEY-----";
    try testing.expectError(error.InvalidPemEncoding, native.privateKeyFromPem(truncated));
    for ([_][]const u8{
        fixtures.rsa_pss_key_encrypted_pkcs8_pem,
        fixtures.rsa_pss_key_encrypted_legacy_pem,
    }) |pem| {
        try testing.expectError(
            error.EncryptedPrivateKeyUnsupported,
            native.privateKeyFromPem(pem),
        );
    }
}

// RFC 5915 §3 and RFC 5480 §2.1.1.1 — outer and inner curves must agree.
// Invalid lengths and an inconsistent optional public key are separate failures.
test "native DER rejects bad lengths curve mismatches and wrong public keys" {
    const bad_length = [_]u8{ 0x30, 0x04, 0x02, 0x01, 0x00 };
    try testing.expectError(error.InvalidDer, native.privateKeyFromDer(&bad_length));
    const trailing = fixtures.native_p256_pkcs8_der ++ [_]u8{0};
    try testing.expectError(error.InvalidDer, native.privateKeyFromDer(&trailing));

    // PKCS#8 says P-256 while the inner SEC1 parameters say P-384.
    const curve_mismatch = hex("305A020100301306072A8648CE3D020106082A8648CE3D030107" ++
        "0440303E02010104300101010101010101010101010101010101010101010101010101010101010101" ++
        "01010101010101010101010101010101" ++
        "A00706052B81040022");
    try testing.expectError(error.CurveMismatch, native.privateKeyFromDer(&curve_mismatch));

    var wrong_public = fixtures.native_p256_sec1_der;
    wrong_public[wrong_public.len - 1] ^= 1;
    try testing.expectError(error.PublicKeyMismatch, native.privateKeyFromDer(&wrong_public));
}

// RFC 7468 §3 — a PEM file may hold several blocks. `openssl ecparam -genkey`
// writes EC PARAMETERS before the key, and `cat server.crt server.key` puts a
// certificate first. libcrypto loads both; the loader returns the first key
// block instead of rejecting the file's first block.
test "native PEM skips non-key blocks before the first private key" {
    // openssl ecparam -name prime256v1 -genkey -out key.pem
    var ecparam_pem: PemFile = .empty;
    try ecparam_pem.add(fixtures.native_ec_parameters_pem);
    try ecparam_pem.add(fixtures.native_p256_sec1_pem);
    var ecparam_key = try native.privateKeyFromPem(ecparam_pem.text());
    defer native.freeEcKey(&ecparam_key);
    try testing.expectEqual(
        SignatureAlgorithm.ecdsa_p256_sha256,
        try native.keyScheme(&ecparam_key),
    );

    // cat server.crt server.key
    var combined_pem: PemFile = .empty;
    try combined_pem.add(fixtures.native_server_cert_pem);
    try combined_pem.add(fixtures.ec_p256_key_pem);
    var combined_key = try native.privateKeyFromPem(combined_pem.text());
    defer native.freeEcKey(&combined_key);
    try testing.expect(try native.privateKeyPairsWithCertificate(
        &combined_key,
        &fixtures.server_cert_der,
    ));

    // A file with no key block keeps the label error instead of the parse error.
    try testing.expectError(
        error.UnsupportedPemLabel,
        native.privateKeyFromPem(fixtures.native_server_cert_pem),
    );
}

// SEC 1 §2.3.3 — P-521 embedded points reject wrong parity, a mismatched X,
// the hybrid form, and a truncated coordinate.
test "native P-521 SEC1 rejects invalid embedded points" {
    if (!native.supportsCurve(.p521)) return error.SkipZigTest;

    var valid = try native.privateKeyFromDer(&fixtures.native_p521_sec1_compressed_der);
    defer native.freeEcKey(&valid);

    const compressed_der = fixtures.native_p521_sec1_compressed_der;
    const bit_offset = mem.find(u8, &compressed_der, "\x03\x44\x00\x03").?;
    const point_offset = bit_offset + 3;

    var wrong_parity = compressed_der;
    wrong_parity[point_offset] = 0x02;
    try testing.expectError(error.PublicKeyMismatch, native.privateKeyFromDer(&wrong_parity));

    var wrong_x = compressed_der;
    wrong_x[point_offset + 1] ^= 1;
    try testing.expectError(error.PublicKeyMismatch, native.privateKeyFromDer(&wrong_x));

    const uncompressed_bit = mem.find(
        u8,
        &fixtures.native_p521_pkcs8_der,
        "\x03\x81\x86\x00\x04",
    ).?;
    var hybrid = fixtures.native_p521_pkcs8_der;
    hybrid[uncompressed_bit + 4] = 0x06;
    try testing.expectError(error.UnsupportedPointFormat, native.privateKeyFromDer(&hybrid));

    var truncated: [compressed_der.len - 1]u8 = undefined;
    @memcpy(&truncated, compressed_der[0 .. compressed_der.len - 1]);
    truncated[2] = 0x97; // SEQUENCE length 152 -> 151
    truncated[bit_offset - 1] = 0x45; // [1] length 70 -> 69
    truncated[bit_offset + 1] = 0x43; // BIT STRING length 68 -> 67
    try testing.expectError(error.PublicKeyMismatch, native.privateKeyFromDer(&truncated));
}

// SEC 1 §2.3.3 — the optional public key may use the compressed form, which
// `openssl ec -conv_form compressed` writes. The loader decompresses it and
// compares the point, so the key loads as it does on libcrypto.
test "native SEC1 accepts a compressed public point" {
    var key = try native.privateKeyFromDer(&fixtures.native_p256_sec1_compressed_der);
    defer native.freeEcKey(&key);
    try testing.expect(try native.privateKeyPairsWithCertificate(&key, &fixtures.server_cert_der));

    // The comparison decodes the point, so a different x is still a mismatch.
    var wrong_point = fixtures.native_p256_sec1_compressed_der;
    wrong_point[wrong_point.len - 1] ^= 1;
    try testing.expectError(error.PublicKeyMismatch, native.privateKeyFromDer(&wrong_point));

    // Hybrid points are legal SEC 1 and std.crypto cannot decode them.
    var hybrid_point = fixtures.native_p256_sec1_der;
    hybrid_point[hybrid_point.len - 65] = 0x06;
    try testing.expectError(error.UnsupportedPointFormat, native.privateKeyFromDer(&hybrid_point));
}

// SEC 1 §3.2.1 — zero and the curve order are not private scalars in [1, n - 1].
// Invalid key material is distinct from a provider failure on every native path.
test "native private-key loading rejects invalid scalars by name" {
    const p256_order = hex("FFFFFFFF00000000FFFFFFFFFFFFFFFFBCE6FAADA7179E84F3B9CAC2FC632551");
    // P-384 order n, 48 bytes.
    const p384_order = hex("FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF" ++
        "FFFFFFFFFFFFFFFFC7634D81F4372DDF" ++
        "581A0DB248B0A77AECEC196ACCC52973");

    const zero_scalar: [32]u8 = @splat(0);
    try testing.expectError(error.InvalidPrivateKey, native.privateKeyFromP256Scalar(&zero_scalar));
    try testing.expectError(error.InvalidPrivateKey, native.privateKeyFromP256Scalar(&p256_order));

    // SEC 1 §3.2.1 — 7 is the scalar in a P-256 ECPrivateKey, 8 in a P-384 one:
    // the P-384 SEQUENCE length needs three length bytes instead of two.
    var zero_p256 = fixtures.native_p256_sec1_der;
    @memset(zero_p256[7..39], 0);
    try testing.expectError(error.InvalidPrivateKey, native.privateKeyFromDer(&zero_p256));

    var order_p256 = fixtures.native_p256_sec1_der;
    @memcpy(order_p256[7..39], &p256_order);
    try testing.expectError(error.InvalidPrivateKey, native.privateKeyFromDer(&order_p256));

    var zero_p384 = fixtures.native_p384_sec1_der;
    @memset(zero_p384[8..56], 0);
    try testing.expectError(error.InvalidPrivateKey, native.privateKeyFromDer(&zero_p384));

    var order_p384 = fixtures.native_p384_sec1_der;
    @memcpy(order_p384[8..56], &p384_order);
    try testing.expectError(error.InvalidPrivateKey, native.privateKeyFromDer(&order_p384));
}

const Pbes2Case = struct {
    key_first: bool = true,
    key_len_twice: bool = false,
    prf_twice: bool = false,
    omit_key_len: bool = false,
    omit_prf: bool = false,
    prf_params: enum { absent, null, octet_string, nonempty_null } = .null,
    integer_tag: u8 = 0x02,
    prf_tag: u8 = 0x30,
};

fn tlv(allocator: mem.Allocator, tag: u8, parts: []const []const u8) ![]u8 {
    var content_len: usize = 0;
    for (parts) |part| content_len += part.len;
    var list: std.ArrayList(u8) = .empty;
    errdefer list.deinit(allocator);
    try list.append(allocator, tag);
    if (content_len < 0x80) {
        try list.append(allocator, @intCast(content_len));
    } else {
        var tmp: [@sizeOf(usize)]u8 = undefined;
        var count: usize = 0;
        var value = content_len;
        while (value != 0) : (value >>= 8) {
            tmp[count] = @intCast(value & 0xff);
            count += 1;
        }
        try list.append(allocator, @intCast(0x80 | count));
        var i = count;
        while (i != 0) {
            i -= 1;
            try list.append(allocator, tmp[i]);
        }
    }
    for (parts) |part| try list.appendSlice(allocator, part);
    return list.toOwnedSlice(allocator);
}

fn buildPbes2(allocator: mem.Allocator, opts: Pbes2Case) ![]u8 {
    const oid_pbes2 = [_]u8{ 0x2a, 0x86, 0x48, 0x86, 0xf7, 0x0d, 0x01, 0x05, 0x0d };
    const oid_pbkdf2 = [_]u8{ 0x2a, 0x86, 0x48, 0x86, 0xf7, 0x0d, 0x01, 0x05, 0x0c };
    const oid_hmac_sha256 = [_]u8{ 0x2a, 0x86, 0x48, 0x86, 0xf7, 0x0d, 0x02, 0x09 };
    const oid_aes256_cbc = [_]u8{ 0x60, 0x86, 0x48, 0x01, 0x65, 0x03, 0x04, 0x01, 0x2a };
    const salt: [16]u8 = @splat(0);
    const iv: [16]u8 = @splat(0x10);
    const one = [_]u8{1};
    const key_bytes = [_]u8{32};
    const zero = [_]u8{0};
    const empty: []const u8 = &.{};

    var prf_parts: std.ArrayList([]const u8) = .empty;
    try prf_parts.append(allocator, try tlv(allocator, 0x06, &.{&oid_hmac_sha256}));
    switch (opts.prf_params) {
        .absent => {},
        .null => try prf_parts.append(allocator, try tlv(allocator, 0x05, &.{empty})),
        .octet_string => try prf_parts.append(allocator, try tlv(allocator, 0x04, &.{empty})),
        .nonempty_null => try prf_parts.append(allocator, try tlv(allocator, 0x05, &.{&zero})),
    }
    const prf = try tlv(allocator, opts.prf_tag, prf_parts.items);
    const key_len = try tlv(allocator, opts.integer_tag, &.{&key_bytes});

    var kdf_parts: std.ArrayList([]const u8) = .empty;
    try kdf_parts.append(allocator, try tlv(allocator, 0x04, &.{&salt}));
    try kdf_parts.append(allocator, try tlv(allocator, 0x02, &.{&one}));
    if (opts.key_first) {
        if (!opts.omit_key_len) try kdf_parts.append(allocator, key_len);
        if (opts.key_len_twice) try kdf_parts.append(allocator, key_len);
        if (!opts.omit_prf) try kdf_parts.append(allocator, prf);
        if (opts.prf_twice) try kdf_parts.append(allocator, prf);
    } else {
        if (!opts.omit_prf) try kdf_parts.append(allocator, prf);
        if (opts.prf_twice) try kdf_parts.append(allocator, prf);
        if (!opts.omit_key_len) try kdf_parts.append(allocator, key_len);
        if (opts.key_len_twice) try kdf_parts.append(allocator, key_len);
    }
    const kdf_params = try tlv(allocator, 0x30, kdf_parts.items);
    const kdf = try tlv(allocator, 0x30, &.{
        try tlv(allocator, 0x06, &.{&oid_pbkdf2}),
        kdf_params,
    });
    const enc = try tlv(allocator, 0x30, &.{
        try tlv(allocator, 0x06, &.{&oid_aes256_cbc}),
        try tlv(allocator, 0x04, &.{&iv}),
    });
    const params = try tlv(allocator, 0x30, &.{ kdf, enc });
    const pbes2_oid = try tlv(allocator, 0x06, &.{&oid_pbes2});
    var algorithm: std.ArrayList(u8) = .empty;
    try algorithm.appendSlice(allocator, pbes2_oid);
    try algorithm.appendSlice(allocator, params);
    return algorithm.toOwnedSlice(allocator);
}

// RFC 8018 §A.2 — PBES2 parameters are canonical: optional keyLength, then
// optional PRF, with no duplicates or non-primitive/non-constructed tags.
test "PBES2 parser rejects non-canonical optional parameters" {
    var arena: std.heap.ArenaAllocator = .init(testing.allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    const valid = try encrypted_key.parsePbes2(try buildPbes2(allocator, .{}));
    try testing.expectEqual(.sha256, valid.prf);
    try testing.expectEqual(.aes256, valid.cipher);
    _ = try encrypted_key.parsePbes2(try buildPbes2(allocator, .{ .omit_key_len = true }));
    _ = try encrypted_key.parsePbes2(try buildPbes2(allocator, .{ .omit_prf = true }));
    _ = try encrypted_key.parsePbes2(try buildPbes2(allocator, .{
        .omit_key_len = true,
        .omit_prf = true,
    }));
    _ = try encrypted_key.parsePbes2(try buildPbes2(allocator, .{ .prf_params = .absent }));

    try testing.expectError(
        error.InvalidDer,
        encrypted_key.parsePbes2(try buildPbes2(allocator, .{ .prf_params = .octet_string })),
    );
    try testing.expectError(
        error.InvalidDer,
        encrypted_key.parsePbes2(try buildPbes2(allocator, .{ .prf_params = .nonempty_null })),
    );
    try testing.expectError(
        error.InvalidDer,
        encrypted_key.parsePbes2(try buildPbes2(allocator, .{ .key_first = false })),
    );
    try testing.expectError(
        error.InvalidDer,
        encrypted_key.parsePbes2(try buildPbes2(allocator, .{ .key_len_twice = true })),
    );
    try testing.expectError(
        error.InvalidDer,
        encrypted_key.parsePbes2(try buildPbes2(allocator, .{ .prf_twice = true })),
    );
    try testing.expectError(
        error.InvalidDer,
        encrypted_key.parsePbes2(try buildPbes2(allocator, .{ .integer_tag = 0x22 })),
    );
    try testing.expectError(
        error.InvalidDer,
        encrypted_key.parsePbes2(try buildPbes2(allocator, .{ .prf_tag = 0x10 })),
    );
}

test "DER INTEGER parser accepts DER sign padding and rejects negatives" {
    const cases = [_]struct { bytes: []const u8, value: ?u32 }{
        .{ .bytes = "\x02\x01\x00", .value = 0 },
        .{ .bytes = "\x02\x01\x7f", .value = 127 },
        .{ .bytes = "\x02\x02\x00\xc8", .value = 200 },
        .{ .bytes = "\x02\x03\x00\xc3\x50", .value = 50000 },
        .{ .bytes = "\x02\x05\x00\xff\xff\xff\xff", .value = 0xffffffff },
        // Negative and non-minimal encodings.
        .{ .bytes = "\x02\x01\x80", .value = null },
        .{ .bytes = "\x02\x02\x00\x01", .value = null },
        .{ .bytes = "\x02\x02\x00\xc8", .value = 200 },
    };
    for (cases) |case| {
        var reader: der_codec.Reader = try .init(case.bytes);
        const element = try reader.read(.integer);
        const result = reader.parseU32(element);
        if (case.value) |value| {
            try testing.expectEqual(value, try result);
        } else {
            try testing.expectError(error.InvalidDer, result);
        }
    }
}
