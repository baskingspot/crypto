//! Native DER, PEM, PKCS#8, SEC1, PKCS#1, PBES2, and X.509 SPKI key loaders.
//!
//! Separated from `native.zig` so the key-parsing, PBES2/PBKDF2 decryption, and
//! certificate key-pairing logic stays isolated from the primitive dispatch
//! surface.

const std = @import("std");
const crypto = std.crypto;
const P256 = crypto.ecc.P256;
const P384 = crypto.ecc.P384;
const mem = std.mem;

const stdx = @import("stdx");
const ct = stdx.ct;

const aes_ct = @import("../aes_ct.zig");
const der_codec = @import("../der.zig");
const DerElement = der_codec.Element;
const isContext = der_codec.isContext;
const DerReader = der_codec.Reader;
const fastp = @import("../fastp.zig");
const p521 = @import("../p521.zig");
const rsa = @import("../rsa.zig");
const encrypted_key = @import("encrypted_key.zig");
const native = @import("native.zig");
const KeyLoadError = native.KeyLoadError;
const pkey = native.pkey;

const EcCurve = enum { p256, p384, p521 };

const oid_rsa_encryption = [_]u8{ 0x2a, 0x86, 0x48, 0x86, 0xf7, 0x0d, 0x01, 0x01, 0x01 };
const oid_rsassa_pss = [_]u8{ 0x2a, 0x86, 0x48, 0x86, 0xf7, 0x0d, 0x01, 0x01, 0x0a };
const oid_ec_public_key = [_]u8{ 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x02, 0x01 };
const oid_p256 = [_]u8{ 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x03, 0x01, 0x07 };
const oid_p384 = [_]u8{ 0x2b, 0x81, 0x04, 0x00, 0x22 };
const oid_p521 = [_]u8{ 0x2b, 0x81, 0x04, 0x00, 0x23 };
const oid_ed25519 = [_]u8{ 0x2b, 0x65, 0x70 };

fn curveFromOid(oid: []const u8) KeyLoadError!EcCurve {
    if (mem.eql(u8, oid, &oid_p256)) return .p256;
    if (mem.eql(u8, oid, &oid_p384)) return .p384;
    if (mem.eql(u8, oid, &oid_p521)) {
        if (comptime !fastp.compiled) return error.UnsupportedCurve;
        return .p521;
    }
    return error.UnsupportedCurve;
}

const PrivateKeyAlgorithm = union(enum) {
    ec: EcCurve,
    ed25519,
    rsa,
};

fn parsePrivateKeyAlgorithm(contents: []const u8) KeyLoadError!PrivateKeyAlgorithm {
    var reader: DerReader = try .init(contents);
    const algorithm_element = try reader.read(.object_identifier);
    const algorithm = reader.content(algorithm_element);
    if (mem.eql(u8, algorithm, &oid_rsa_encryption)) {
        // RFC 8017 §A.1 — rsaEncryption parameters are NULL.
        const parameters = reader.content(try reader.read(.null));
        if (parameters.len != 0 or !reader.done()) return error.InvalidDer;
        return .rsa;
    }
    if (mem.eql(u8, algorithm, &oid_rsassa_pss))
        return error.RsaPssParametersUnsupported;
    if (mem.eql(u8, algorithm, &oid_ed25519)) {
        // RFC 8410 §3 — Ed25519 AlgorithmIdentifier parameters are absent.
        if (!reader.done()) return error.InvalidDer;
        return .ed25519;
    }
    if (!mem.eql(u8, algorithm, &oid_ec_public_key))
        return error.UnsupportedKeyAlgorithm;

    // RFC 5480 §2.1.1.1 — id-ecPublicKey carries a named-curve OID.
    const parameters_element = try reader.read(.object_identifier);
    const curve = try curveFromOid(reader.content(parameters_element));
    if (!reader.done()) return error.InvalidDer;
    return .{ .ec = curve };
}

fn ed25519KeyFromPkcs8(private_key: []const u8) KeyLoadError!pkey {
    // RFC 8410 §7 — the outer OCTET STRING contains a second OCTET STRING,
    // whose 32 bytes are the seed rather than an expanded secret scalar.
    var reader: DerReader = try .init(private_key);
    const seed_element = try reader.read(.octetstring);
    const seed = reader.content(seed_element);
    if (!reader.done() or seed.len != native.ed25519.seed_length) return error.InvalidDer;
    const keypair = native.ed25519.keyPairFromSeed(seed[0..native.ed25519.seed_length]) catch
        return error.LibcryptoFailed;
    return .{ .ed25519_private = keypair };
}

fn ecKeyFromSecret(curve: EcCurve, secret: []const u8) KeyLoadError!pkey {
    return switch (curve) {
        .p256 => if (secret.len != 32)
            error.InvalidDer
        else
            native.privateKeyFromP256Scalar(secret[0..32]),
        .p384 => if (secret.len != 48)
            error.InvalidDer
        else
            native.p384PrivateKeyFromSecret(secret[0..48]) catch |err| switch (err) {
                error.IdentityElement => error.InvalidPrivateKey,
                error.LibcryptoFailed => error.LibcryptoFailed,
            },
        .p521 => if (secret.len != 66)
            error.InvalidDer
        else
            native.p521PrivateKeyFromSecret(secret[0..66]) catch |err| switch (err) {
                error.IdentityElement => error.InvalidPrivateKey,
                error.LibcryptoFailed => error.LibcryptoFailed,
            },
    };
}

fn expectP521Sec1Point(actual: []const u8, secret: *const [66]u8) KeyLoadError!void {
    const expected = p521.publicFromSecret(secret) catch |err| switch (err) {
        error.InvalidPrivateKey => return error.InvalidPrivateKey,
        error.LibcryptoFailed => return error.LibcryptoFailed,
        error.BufferTooShort => unreachable,
    };
    switch (actual[0]) {
        0x04 => {
            if (actual.len != 133) return error.PublicKeyMismatch;
            if (!mem.eql(u8, actual, &expected)) return error.PublicKeyMismatch;
        },
        0x02, 0x03 => {
            if (actual.len != 1 + 66) return error.PublicKeyMismatch;
            const y_last = expected[132];
            if (actual[0] != (0x02 | (y_last & 0x01))) return error.PublicKeyMismatch;
            if (!mem.eql(u8, actual[1..67], expected[1..67])) return error.PublicKeyMismatch;
        },
        0x06, 0x07 => return error.UnsupportedPointFormat,
        else => return error.InvalidDer,
    }
}

fn validateSec1PublicKey(
    key: pkey,
    reader: *const DerReader,
    element: DerElement,
) KeyLoadError!void {
    var public_reader = reader.nested(element);
    const bit_string = public_reader.content(try public_reader.read(.bitstring));
    if (!public_reader.done() or bit_string.len < 2 or bit_string[0] != 0)
        return error.InvalidDer;
    const actual = bit_string[1..];
    switch (key) {
        .p256_private => |*secret| try expectSec1Point(P256, actual, secret),
        .p384_private => |*secret| try expectSec1Point(P384, actual, secret),
        .p521_private => |*secret| try expectP521Sec1Point(actual, secret),
        else => unreachable,
    }
}

// SEC 1 §2.3.3 — the optional public key may use the compressed form, which
// `openssl ec -conv_form compressed` writes. Decode the point and compare it
// to the one the scalar derives, so a valid key loads as it does on libcrypto.
fn expectSec1Point(
    comptime Curve: type,
    actual: []const u8,
    secret: *const [Curve.scalar.encoded_length]u8,
) KeyLoadError!void {
    const point = switch (actual[0]) {
        0x02, 0x03, 0x04 => Curve.fromSec1(actual) catch return error.PublicKeyMismatch,
        // Hybrid points are legal SEC 1, and std.crypto cannot decode them.
        0x06, 0x07 => return error.UnsupportedPointFormat,
        else => return error.InvalidDer,
    };
    const expected = native.publicFromSecret(Curve, secret) catch return error.LibcryptoFailed;
    if (!mem.eql(u8, &point.toUncompressedSec1(), &expected)) return error.PublicKeyMismatch;
}

fn sec1PrivateKeyFromDer(der: []const u8, outer_curve: ?EcCurve) KeyLoadError!pkey {
    // RFC 5915 §3 — version 1, the scalar, optional named-curve parameters,
    // and an optional public key. PKCS#8 supplies the curve when [0] is absent.
    var reader: DerReader = try .sequenceBody(der);
    try reader.readVersion(1);
    const secret = reader.content(try reader.read(.octetstring));
    var curve = outer_curve;
    var public_element: ?DerElement = null;

    if (!reader.done()) {
        const element = try reader.next();
        if (isContext(element, 0)) {
            var parameters = reader.nested(element);
            const oid = parameters.content(try parameters.read(.object_identifier));
            if (!parameters.done()) return error.InvalidDer;
            const inner_curve = try curveFromOid(oid);
            if (curve) |expected| {
                if (inner_curve != expected) return error.CurveMismatch;
            }
            curve = inner_curve;
        } else if (isContext(element, 1)) {
            public_element = element;
        } else {
            return error.InvalidDer;
        }
    }
    if (public_element == null and !reader.done())
        public_element = try reader.readContext(1);
    if (!reader.done()) return error.InvalidDer;

    var key = try ecKeyFromSecret(curve orelse return error.InvalidDer, secret);
    errdefer native.freeEcKey(&key);
    if (public_element) |element| try validateSec1PublicKey(key, &reader, element);
    return key;
}

fn rsaPrivateKeyFromDer(der: []const u8) KeyLoadError!pkey {
    // RFC 8017 §A.1.2 — two-prime RSAPrivateKey. CRT values are validated
    // as positive DER integers but the constant-time signer uses n, e, d.
    var reader: DerReader = try .sequenceBody(der);
    const version = reader.content(try reader.read(.integer));
    if (version.len != 1) return error.InvalidDer;
    if (version[0] == 1) return error.RsaMultiPrimeUnsupported;
    if (version[0] != 0) return error.InvalidDer;
    const modulus = try reader.readPositiveInteger();
    const exponent = try reader.readPositiveInteger();
    const private_exponent = try reader.readPositiveInteger();
    const prime1 = try reader.readPositiveInteger();
    const prime2 = try reader.readPositiveInteger();
    _ = try reader.readPositiveInteger(); // exponent1
    _ = try reader.readPositiveInteger(); // exponent2
    _ = try reader.readPositiveInteger(); // coefficient
    if (!reader.done()) return error.InvalidDer;

    const key = rsa.PrivateKey.fromBytes(
        modulus,
        exponent,
        private_exponent,
        prime1,
        prime2,
    ) catch |err| return switch (err) {
        error.InvalidEncoding => error.InvalidDer,
        error.InvalidPublicKey, error.InvalidPrivateKey => error.InvalidPrivateKey,
        error.UnsupportedModulusLength => error.UnsupportedModulusLength,
    };
    return .{ .rsa_private = key };
}

fn pkcs8PrivateKeyFromDer(der: []const u8) KeyLoadError!pkey {
    // RFC 5208 §5 — PrivateKeyInfo version 0, AlgorithmIdentifier, and an
    // OCTET STRING containing the algorithm-specific private-key structure.
    var reader: DerReader = try .sequenceBody(der);
    try reader.readVersion(0);
    const algorithm = try parsePrivateKeyAlgorithm(
        reader.content(try reader.read(.sequence)),
    );
    const private_key = reader.content(try reader.read(.octetstring));
    if (!reader.done()) _ = try reader.readContext(0); // Optional attributes.
    if (!reader.done()) return error.InvalidDer;

    return switch (algorithm) {
        .ec => |curve| sec1PrivateKeyFromDer(private_key, curve),
        .ed25519 => ed25519KeyFromPkcs8(private_key),
        .rsa => rsaPrivateKeyFromDer(private_key),
    };
}

pub fn privateKeyFromDer(der: []const u8) KeyLoadError!pkey {
    var reader: DerReader = try .sequenceBody(der);
    const version = reader.content(try reader.read(.integer));
    if (reader.done()) return error.InvalidDer;
    const second = try reader.next();
    if (version.len == 1 and version[0] == 0) {
        if (second.identifier.class == .universal and
            second.identifier.pc == .constructed and
            second.identifier.tag == .sequence) return pkcs8PrivateKeyFromDer(der);
        // PKCS#1 RSAPrivateKey has the modulus where PKCS#8 has an
        // AlgorithmIdentifier.
        if (second.identifier.class == .universal and
            second.identifier.pc == .primitive and
            second.identifier.tag == .integer) return rsaPrivateKeyFromDer(der);
    }
    if (version.len == 1 and version[0] == 1 and
        second.identifier.class == .universal and
        second.identifier.pc == .primitive)
    {
        if (second.identifier.tag == .octetstring)
            return sec1PrivateKeyFromDer(der, null);
        if (second.identifier.tag == .integer) return rsaPrivateKeyFromDer(der);
    }
    return error.InvalidDer;
}

const parsePemBlock = encrypted_key.parsePemBlock;
const max_private_key_der_len = encrypted_key.max_private_key_der_len;
const Prf = encrypted_key.Prf;

fn deriveKey(
    prf: Prf,
    out: []u8,
    password: []const u8,
    salt: []const u8,
    iterations: u32,
) KeyLoadError!void {
    const pbkdf2 = crypto.pwhash.pbkdf2;
    switch (prf) {
        .sha1 => pbkdf2(out, password, salt, iterations, crypto.auth.hmac.HmacSha1) catch
            return error.InvalidPassword,
        .sha224 => pbkdf2(out, password, salt, iterations, crypto.auth.hmac.sha2.HmacSha224) catch
            return error.InvalidPassword,
        .sha256 => pbkdf2(out, password, salt, iterations, crypto.auth.hmac.sha2.HmacSha256) catch
            return error.InvalidPassword,
        .sha384 => pbkdf2(out, password, salt, iterations, crypto.auth.hmac.sha2.HmacSha384) catch
            return error.InvalidPassword,
        .sha512 => pbkdf2(out, password, salt, iterations, crypto.auth.hmac.sha2.HmacSha512) catch
            return error.InvalidPassword,
    }
}

/// Constant-time PKCS#7 padding check over the final 16-byte CBC block.
/// Returns the unpadded length when padding is valid, or `InvalidPassword`.
pub fn unpadPkcs7(block: *const [16]u8, total_len: usize) KeyLoadError!usize {
    const pad = block[15];
    const valid_low = ct.isNonZero(pad);
    const valid_high = ~ct.lt(@as(u8, 16), pad);
    var diff: u8 = 0;
    for (block, 0..) |byte, i| {
        const from_end: u8 = @intCast(16 - i);
        const in_pad = ct.valueBarrier(~ct.lt(pad, from_end));
        diff |= (byte ^ pad) & in_pad;
    }
    var valid = ct.valueBarrier(valid_low & valid_high & ct.isZero(diff));
    ct.declassify(&valid);
    if (valid == 0) return error.InvalidPassword;
    var length: usize = total_len - pad;
    ct.declassify(&length);
    return length;
}

pub fn decryptCbc(
    comptime AesDecryptCtx: type,
    comptime key_len: usize,
    key: []const u8,
    iv: [16]u8,
    ciphertext: []const u8,
    out: []u8,
) KeyLoadError!usize {
    if (ciphertext.len == 0 or ciphertext.len % 16 != 0 or ciphertext.len > out.len)
        return error.InvalidPassword;
    if (key.len != key_len) return error.InvalidPassword;
    var key_array: [key_len]u8 = undefined;
    @memcpy(&key_array, key);
    defer crypto.secureZero(u8, &key_array);
    var ctx: AesDecryptCtx = undefined;
    AesDecryptCtx.initInto(&ctx, key_array);
    defer crypto.secureZero(u8, mem.asBytes(&ctx));

    var previous = iv;
    var offset: usize = 0;
    while (offset < ciphertext.len) : (offset += 16) {
        var block: [16]u8 = ciphertext[offset..][0..16].*;
        var plain: [16]u8 = undefined;
        defer crypto.secureZero(u8, &plain);
        ctx.decrypt(&plain, &block);
        for (&plain, previous) |*byte, last| byte.* ^= last;
        out[offset..][0..16].* = plain;
        previous = block;
    }

    return unpadPkcs7(out[ciphertext.len - 16 ..][0..16], ciphertext.len);
}

fn encryptedPkcs8PrivateKeyFromDer(der: []const u8, password: []const u8) KeyLoadError!pkey {
    var reader: DerReader = try .sequenceBody(der);
    const algorithm = try reader.read(.sequence);
    const ciphertext = reader.content(try reader.read(.octetstring));
    if (!reader.done()) return error.InvalidDer;

    const pbes2 = try encrypted_key.parsePbes2(reader.content(algorithm));
    var key: [32]u8 = undefined;
    defer crypto.secureZero(u8, &key);
    try deriveKey(
        pbes2.prf,
        key[0..pbes2.cipher.keyLen()],
        password,
        pbes2.salt,
        pbes2.iterations,
    );

    var plaintext: [max_private_key_der_len]u8 = undefined;
    defer crypto.secureZero(u8, &plaintext);
    const plaintext_len = switch (pbes2.cipher) {
        .aes128 => try decryptCbc(
            aes_ct.Aes128DecryptCtx,
            16,
            key[0..16],
            pbes2.iv,
            ciphertext,
            &plaintext,
        ),
        .aes256 => try decryptCbc(
            aes_ct.Aes256DecryptCtx,
            32,
            key[0..32],
            pbes2.iv,
            ciphertext,
            &plaintext,
        ),
    };
    // One failure category for the whole decrypted path: a distinct
    // InvalidDer for a well-padded but malformed plaintext would give a
    // padding oracle to a caller that can vary the ciphertext.
    return pkcs8PrivateKeyFromDer(plaintext[0..plaintext_len]) catch |err| switch (err) {
        error.InvalidPassword => error.InvalidPassword,
        else => error.InvalidPassword,
    };
}

pub fn privateKeyFromPem(pem: []const u8) KeyLoadError!pkey {
    return privateKeyFromPemInner(pem, null);
}

pub fn privateKeyFromPemWithPassword(pem: []const u8, password: []const u8) KeyLoadError!pkey {
    return privateKeyFromPemInner(pem, password);
}

fn privateKeyFromPemInner(pem: []const u8, password: ?[]const u8) KeyLoadError!pkey {
    var position: usize = 0;
    while (try parsePemBlock(pem, position)) |block| {
        position = block.next;
        if (mem.eql(u8, block.label, "ENCRYPTED PRIVATE KEY")) {
            const passphrase = password orelse return error.EncryptedPrivateKeyUnsupported;
            var der: [max_private_key_der_len]u8 = undefined;
            defer crypto.secureZero(u8, &der);
            const der_len = try encrypted_key.decodeBase64(&der, block.body);
            return encryptedPkcs8PrivateKeyFromDer(der[0..der_len], passphrase);
        }
        const Format = enum { pkcs8, pkcs1, sec1 };
        const format: Format = if (mem.eql(u8, block.label, "PRIVATE KEY"))
            .pkcs8
        else if (mem.eql(u8, block.label, "RSA PRIVATE KEY"))
            .pkcs1
        else if (mem.eql(u8, block.label, "EC PRIVATE KEY"))
            .sec1
        else {
            continue;
        };
        if (mem.find(u8, block.body, "Proc-Type: 4,ENCRYPTED") != null)
            return error.EncryptedPrivateKeyUnsupported;

        var der: [max_private_key_der_len]u8 = undefined;
        defer crypto.secureZero(u8, &der);
        const der_len = try encrypted_key.decodeBase64(&der, block.body);
        return switch (format) {
            .pkcs8 => pkcs8PrivateKeyFromDer(der[0..der_len]),
            .pkcs1 => rsaPrivateKeyFromDer(der[0..der_len]),
            .sec1 => sec1PrivateKeyFromDer(der[0..der_len], null),
        };
    }
    return if (position == 0) error.InvalidPemEncoding else error.UnsupportedPemLabel;
}

const SpkiParts = struct {
    algorithm: PrivateKeyAlgorithm,
    bytes: []const u8,
};

fn parseSpkiParts(spki: *DerReader) KeyLoadError!SpkiParts {
    const algorithm = try parsePrivateKeyAlgorithm(
        spki.content(try spki.read(.sequence)),
    );
    const bit_string = spki.content(try spki.read(.bitstring));
    if (!spki.done() or bit_string.len == 0 or bit_string[0] != 0)
        return error.InvalidDer;
    return .{ .algorithm = algorithm, .bytes = bit_string[1..] };
}

pub fn publicKeyFromSpkiDer(der: []const u8) KeyLoadError!pkey {
    var spki: DerReader = try .sequenceBody(der);
    const parts = try parseSpkiParts(&spki);
    return switch (parts.algorithm) {
        .ec => |curve| switch (curve) {
            .p256 => {
                if (parts.bytes.len != 65) return error.InvalidDer;
                return native.p256PublicKeyFromRaw(parts.bytes[0..65]) catch |err| switch (err) {
                    error.IdentityElement => error.InvalidDer,
                    error.LibcryptoFailed => error.LibcryptoFailed,
                };
            },
            .p384 => {
                if (parts.bytes.len != 97) return error.InvalidDer;
                return native.p384PublicKeyFromRaw(parts.bytes[0..97]) catch |err| switch (err) {
                    error.IdentityElement => error.InvalidDer,
                    error.LibcryptoFailed => error.LibcryptoFailed,
                };
            },
            .p521 => {
                if (parts.bytes.len != 133) return error.InvalidDer;
                return native.p521PublicKeyFromRaw(parts.bytes[0..133]) catch |err| switch (err) {
                    error.IdentityElement => error.InvalidDer,
                    error.LibcryptoFailed => error.LibcryptoFailed,
                };
            },
        },
        .ed25519 => {
            if (parts.bytes.len != 32) return error.InvalidDer;
            return native.publicKeyFromEd25519Raw(parts.bytes[0..32]);
        },
        .rsa => {
            const public = rsa.PublicKey.fromDer(parts.bytes) catch |err| switch (err) {
                error.UnsupportedModulusLength => return error.UnsupportedModulusLength,
                error.InvalidEncoding,
                error.InvalidPrivateKey,
                error.InvalidPublicKey,
                => return error.InvalidDer,
            };
            return .{ .rsa_public = public };
        },
    };
}

pub fn publicKeyFromPem(pem: []const u8) KeyLoadError!pkey {
    var position: usize = 0;
    while (try parsePemBlock(pem, position)) |block| {
        position = block.next;
        if (!mem.eql(u8, block.label, "PUBLIC KEY")) continue;
        var der: [max_private_key_der_len]u8 = undefined;
        const der_len = try encrypted_key.decodeBase64(&der, block.body);
        return publicKeyFromSpkiDer(der[0..der_len]);
    }
    return if (position == 0) error.InvalidPemEncoding else error.UnsupportedPemLabel;
}

const CertificatePublicKey = SpkiParts;

fn certificatePublicKey(leaf_cert_der: []const u8) error{InvalidEncoding}!CertificatePublicKey {
    return certificatePublicKeyInner(leaf_cert_der) catch error.InvalidEncoding;
}

fn certificatePublicKeyInner(leaf_cert_der: []const u8) KeyLoadError!CertificatePublicKey {
    // Certificate ::= SEQUENCE { tbsCertificate, signatureAlgorithm, signatureValue }
    var certificate: DerReader = try .sequenceBody(leaf_cert_der);
    const tbs_element = try certificate.read(.sequence);
    _ = try certificate.read(.sequence);
    const signature = certificate.content(try certificate.read(.bitstring));
    if (signature.len == 0 or signature[0] != 0 or !certificate.done())
        return error.InvalidDer;

    var tbs = certificate.nested(tbs_element);
    const first = try tbs.next();
    if (isContext(first, 0)) {
        // Version is DEFAULT v1 and, when present, is [0] EXPLICIT INTEGER.
        var version = tbs.nested(first);
        const encoded = version.content(try version.read(.integer));
        if (encoded.len != 1 or encoded[0] > 2 or !version.done())
            return error.InvalidDer;
        _ = try tbs.read(.integer); // serialNumber
    } else if (first.identifier.class != .universal or
        first.identifier.pc != .primitive or first.identifier.tag != .integer)
    {
        return error.InvalidDer;
    }
    _ = try tbs.read(.sequence); // signature
    _ = try tbs.read(.sequence); // issuer
    _ = try tbs.read(.sequence); // validity
    _ = try tbs.read(.sequence); // subject
    const spki_element = try tbs.read(.sequence);
    // Optional unique identifiers and extensions do not affect key pairing.
    while (!tbs.done()) _ = try tbs.next();

    var spki = tbs.nested(spki_element);
    return parseSpkiParts(&spki);
}

pub fn privateKeyPairsWithCertificate(
    key: *const pkey,
    leaf_cert_der: []const u8,
) error{InvalidEncoding}!bool {
    // One exact DER certificate, matching the libcrypto loader's trailing-byte
    // rejection. No signature or path validation belongs to this comparison.
    const leaf = try certificatePublicKey(leaf_cert_der);

    switch (key.*) {
        .p256_private => |*secret| {
            const curve = switch (leaf.algorithm) {
                .ec => |curve| curve,
                else => return false,
            };
            if (curve != .p256) return false;
            const public_key = native.publicFromSecret(P256, secret) catch return false;
            return mem.eql(u8, &public_key, leaf.bytes);
        },
        .p384_private => |*secret| {
            const curve = switch (leaf.algorithm) {
                .ec => |curve| curve,
                else => return false,
            };
            if (curve != .p384) return false;
            const public_key = native.publicFromSecret(P384, secret) catch return false;
            return mem.eql(u8, &public_key, leaf.bytes);
        },
        .p521_private => |*secret| {
            const curve = switch (leaf.algorithm) {
                .ec => |curve| curve,
                else => return false,
            };
            if (curve != .p521) return false;
            const public_key = p521.publicFromSecret(secret) catch return false;
            return mem.eql(u8, &public_key, leaf.bytes);
        },
        .ed25519_private => |*keypair| {
            switch (leaf.algorithm) {
                .ed25519 => {},
                else => return false,
            }
            const public_key = keypair.public_key.toBytes();
            return mem.eql(u8, &public_key, leaf.bytes);
        },
        .rsa_private => |*private| {
            switch (leaf.algorithm) {
                .rsa => {},
                else => return false,
            }
            const public = rsa.PublicKey.fromDer(leaf.bytes) catch return false;
            return private.modulus_len == public.modulus_len and
                private.n.toUint().eql(public.n.toUint()) and private.e.eql(public.e);
        },
        else => return false,
    }
}
