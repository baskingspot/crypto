//! Native DER, PEM, PKCS#8, SEC1, PKCS#1, PBES2, and X.509 SPKI key loaders.
//!
//! Separated from `native.zig` so the key-parsing, PBES2/PBKDF2 decryption, and
//! certificate key-pairing logic stays isolated from the primitive dispatch
//! surface.
const std = @import("std");
const crypto = std.crypto;
const mem = std.mem;

const der_codec = @import("../der.zig");
const rsa = @import("../rsa.zig");
const native = @import("native.zig");

const P256 = crypto.ecc.P256;
const P384 = crypto.ecc.P384;

const DerElement = der_codec.Element;
const DerReader = der_codec.Reader;
const isContext = der_codec.isContext;

const KeyLoadError = native.KeyLoadError;
const pkey = native.pkey;

const EcCurve = enum { p256, p384 };

const oid_rsa_encryption = [_]u8{ 0x2a, 0x86, 0x48, 0x86, 0xf7, 0x0d, 0x01, 0x01, 0x01 };
const oid_rsassa_pss = [_]u8{ 0x2a, 0x86, 0x48, 0x86, 0xf7, 0x0d, 0x01, 0x01, 0x0a };
const oid_ec_public_key = [_]u8{ 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x02, 0x01 };
const oid_p256 = [_]u8{ 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x03, 0x01, 0x07 };
const oid_p384 = [_]u8{ 0x2b, 0x81, 0x04, 0x00, 0x22 };
const oid_ed25519 = [_]u8{ 0x2b, 0x65, 0x70 };

fn curveFromOid(oid: []const u8) KeyLoadError!EcCurve {
    if (mem.eql(u8, oid, &oid_p256)) return .p256;
    if (mem.eql(u8, oid, &oid_p384)) return .p384;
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
    };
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
    var reader = try DerReader.sequenceBody(der);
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
    var reader = try DerReader.sequenceBody(der);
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
    var reader = try DerReader.sequenceBody(der);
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
    var reader = try DerReader.sequenceBody(der);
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

const PemBlock = struct {
    label: []const u8,
    body: []const u8,
    next: usize,
};

const pem_begin_prefix = "-----BEGIN ";

fn parsePemBlock(pem: []const u8, start: usize) KeyLoadError!?PemBlock {
    const begin = start + (mem.find(u8, pem[start..], pem_begin_prefix) orelse
        return null);
    const label_start = begin + pem_begin_prefix.len;
    const begin_end = label_start + (mem.find(u8, pem[label_start..], "-----") orelse
        return error.InvalidPemEncoding);
    if (begin_end == label_start) return error.InvalidPemEncoding;
    const body_start = begin_end + "-----".len;

    const end_prefix = "-----END ";
    const end = body_start + (mem.find(u8, pem[body_start..], end_prefix) orelse
        return error.InvalidPemEncoding);
    const end_label_start = end + end_prefix.len;
    const end_label_end = end_label_start + (mem.find(
        u8,
        pem[end_label_start..],
        "-----",
    ) orelse return error.InvalidPemEncoding);
    if (!mem.eql(u8, pem[label_start..begin_end], pem[end_label_start..end_label_end]))
        return error.PemLabelMismatch;
    return .{
        .label = pem[label_start..begin_end],
        .body = pem[body_start..end],
        .next = end_label_end + "-----".len,
    };
}

const pem_decoder = std.base64.standard.decoderWithIgnore("\t\n\x0b\x0c\r ");
// Supported EC and Ed25519 keys need only a few hundred bytes. The larger
// bound lets an RSA-8192 PKCS#8 file reach the named RSA capability error.
const max_private_key_der_len = 8192;

const oid_pbes2 = [_]u8{ 0x2a, 0x86, 0x48, 0x86, 0xf7, 0x0d, 0x01, 0x05, 0x0d };
const oid_pbkdf2 = [_]u8{ 0x2a, 0x86, 0x48, 0x86, 0xf7, 0x0d, 0x01, 0x05, 0x0c };
const oid_hmac_sha1 = [_]u8{ 0x2a, 0x86, 0x48, 0x86, 0xf7, 0x0d, 0x02, 0x07 };
const oid_hmac_sha224 = [_]u8{ 0x2a, 0x86, 0x48, 0x86, 0xf7, 0x0d, 0x02, 0x08 };
const oid_hmac_sha256 = [_]u8{ 0x2a, 0x86, 0x48, 0x86, 0xf7, 0x0d, 0x02, 0x09 };
const oid_hmac_sha384 = [_]u8{ 0x2a, 0x86, 0x48, 0x86, 0xf7, 0x0d, 0x02, 0x0a };
const oid_hmac_sha512 = [_]u8{ 0x2a, 0x86, 0x48, 0x86, 0xf7, 0x0d, 0x02, 0x0b };
const oid_aes128_cbc = [_]u8{ 0x60, 0x86, 0x48, 0x01, 0x65, 0x03, 0x04, 0x01, 0x02 };
const oid_aes192_cbc = [_]u8{ 0x60, 0x86, 0x48, 0x01, 0x65, 0x03, 0x04, 0x01, 0x16 };
const oid_aes256_cbc = [_]u8{ 0x60, 0x86, 0x48, 0x01, 0x65, 0x03, 0x04, 0x01, 0x2a };

const Prf = enum { sha1, sha224, sha256, sha384, sha512 };

const Cipher = enum {
    aes128,
    aes256,

    fn keyLen(self: Cipher) usize {
        return switch (self) {
            .aes128 => 16,
            .aes256 => 32,
        };
    }
};

const Pbes2 = struct {
    salt: []const u8,
    iterations: u32,
    prf: Prf,
    cipher: Cipher,
    iv: [16]u8,
};

fn prfFromOid(oid: []const u8) KeyLoadError!Prf {
    if (mem.eql(u8, oid, &oid_hmac_sha1)) return .sha1;
    if (mem.eql(u8, oid, &oid_hmac_sha224)) return .sha224;
    if (mem.eql(u8, oid, &oid_hmac_sha256)) return .sha256;
    if (mem.eql(u8, oid, &oid_hmac_sha384)) return .sha384;
    if (mem.eql(u8, oid, &oid_hmac_sha512)) return .sha512;
    return error.EncryptedPrivateKeyUnsupported;
}

fn cipherFromOid(oid: []const u8) KeyLoadError!Cipher {
    if (mem.eql(u8, oid, &oid_aes128_cbc)) return .aes128;
    if (mem.eql(u8, oid, &oid_aes192_cbc)) return error.EncryptedPrivateKeyUnsupported;
    if (mem.eql(u8, oid, &oid_aes256_cbc)) return .aes256;
    return error.EncryptedPrivateKeyUnsupported;
}

fn parsePrf(contents: []const u8) KeyLoadError!Prf {
    var reader = try DerReader.init(contents);
    const oid_element = try reader.read(.object_identifier);
    const prf = try prfFromOid(reader.content(oid_element));
    // The PRF parameters are NULL or absent.
    if (!reader.done()) _ = try reader.next();
    if (!reader.done()) return error.InvalidDer;
    return prf;
}

fn parsePbes2(contents: []const u8) KeyLoadError!Pbes2 {
    var reader = try DerReader.init(contents);
    const oid_element = try reader.read(.object_identifier);
    if (!mem.eql(u8, reader.content(oid_element), &oid_pbes2))
        return error.EncryptedPrivateKeyUnsupported;
    const params_element = try reader.read(.sequence);
    if (!reader.done()) return error.InvalidDer;

    var params = reader.nested(params_element);
    const kdf_element = try params.read(.sequence);
    const enc_element = try params.read(.sequence);
    if (!params.done()) return error.InvalidDer;

    var kdf = params.nested(kdf_element);
    const kdf_oid = try kdf.read(.object_identifier);
    if (!mem.eql(u8, kdf.content(kdf_oid), &oid_pbkdf2))
        return error.EncryptedPrivateKeyUnsupported;
    const kdf_params_element = try kdf.read(.sequence);
    if (!kdf.done()) return error.InvalidDer;

    var kdf_params = kdf.nested(kdf_params_element);
    const salt = kdf_params.content(try kdf_params.read(.octetstring));
    const iterations = try kdf_params.readU32();
    if (iterations == 0 or iterations > 1_000_000) return error.InvalidDer;

    var prf: Prf = .sha1;
    var key_len: ?usize = null;
    while (!kdf_params.done()) {
        const element = try kdf_params.next();
        if (element.identifier.class != .universal) return error.InvalidDer;
        switch (element.identifier.tag) {
            .integer => {
                if (key_len != null) return error.InvalidDer;
                key_len = try kdf_params.parseU32(element);
            },
            .sequence => prf = try parsePrf(kdf_params.content(element)),
            else => return error.InvalidDer,
        }
    }

    var enc = params.nested(enc_element);
    const enc_oid = try enc.read(.object_identifier);
    const cipher = try cipherFromOid(enc.content(enc_oid));
    const iv_element = try enc.read(.octetstring);
    const iv = enc.content(iv_element);
    if (!enc.done() or iv.len != 16) return error.InvalidDer;
    if (key_len) |length| {
        if (length != cipher.keyLen()) return error.InvalidDer;
    }

    return .{
        .salt = salt,
        .iterations = iterations,
        .prf = prf,
        .cipher = cipher,
        .iv = iv[0..16].*,
    };
}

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
    const valid_low: u8 = (pad | (@as(u8, 0) -% pad)) >> 7;
    const valid_high: u8 = 1 ^ @as(u8, @truncate((@as(u16, 16) -% pad) >> 15));
    var diff: u8 = 0;
    for (block, 0..) |byte, i| {
        const from_end: u8 = @intCast(16 - i);
        const in_pad: u8 = @as(u8, @truncate((@as(u16, pad) -% from_end) >> 15)) -% 1;
        diff |= (byte ^ pad) & in_pad;
    }
    const diff_zero: u8 = 1 ^ ((diff | (@as(u8, 0) -% diff)) >> 7);
    var valid: u8 = valid_low & valid_high & diff_zero;
    crypto.timing_safe.declassify(&valid);
    if (valid == 0) return error.InvalidPassword;
    var length: usize = total_len - pad;
    crypto.timing_safe.declassify(&length);
    return length;
}

fn decryptCbc(
    comptime Aes: type,
    key: []const u8,
    iv: [16]u8,
    ciphertext: []const u8,
    out: []u8,
) KeyLoadError!usize {
    if (ciphertext.len == 0 or ciphertext.len % 16 != 0 or ciphertext.len > out.len)
        return error.InvalidPassword;
    const key_len = Aes.key_bits / 8;
    if (key.len != key_len) return error.InvalidPassword;
    var key_array: [key_len]u8 = undefined;
    @memcpy(&key_array, key);
    defer crypto.secureZero(u8, &key_array);
    var ctx = Aes.initDec(key_array);
    defer crypto.secureZero(u8, mem.asBytes(&ctx));

    var previous = iv;
    var offset: usize = 0;
    while (offset < ciphertext.len) : (offset += 16) {
        var block: [16]u8 = ciphertext[offset..][0..16].*;
        var plain: [16]u8 = undefined;
        ctx.decrypt(&plain, &block);
        for (&plain, previous) |*byte, last| byte.* ^= last;
        out[offset..][0..16].* = plain;
        previous = block;
    }

    return unpadPkcs7(out[ciphertext.len - 16 ..][0..16], ciphertext.len);
}

fn encryptedPkcs8PrivateKeyFromDer(der: []const u8, password: []const u8) KeyLoadError!pkey {
    var reader = try DerReader.sequenceBody(der);
    const algorithm = try reader.read(.sequence);
    const ciphertext = reader.content(try reader.read(.octetstring));
    if (!reader.done()) return error.InvalidDer;

    const pbes2 = try parsePbes2(reader.content(algorithm));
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
        .aes128 => try decryptCbc(crypto.core.aes.Aes128, key[0..16], pbes2.iv, ciphertext, &plaintext),
        .aes256 => try decryptCbc(crypto.core.aes.Aes256, key[0..32], pbes2.iv, ciphertext, &plaintext),
    };
    return pkcs8PrivateKeyFromDer(plaintext[0..plaintext_len]);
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
            const der_len = pem_decoder.decode(&der, block.body) catch |err| return switch (err) {
                error.NoSpaceLeft => error.PrivateKeyTooLarge,
                error.InvalidCharacter, error.InvalidPadding => error.InvalidPemEncoding,
            };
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
        const der_len = pem_decoder.decode(&der, block.body) catch |err| return switch (err) {
            error.NoSpaceLeft => error.PrivateKeyTooLarge,
            error.InvalidCharacter, error.InvalidPadding => error.InvalidPemEncoding,
        };
        return switch (format) {
            .pkcs8 => pkcs8PrivateKeyFromDer(der[0..der_len]),
            .pkcs1 => rsaPrivateKeyFromDer(der[0..der_len]),
            .sec1 => sec1PrivateKeyFromDer(der[0..der_len], null),
        };
    }
    return if (position == 0) error.InvalidPemEncoding else error.UnsupportedPemLabel;
}

const CertificatePublicKey = struct {
    algorithm: PrivateKeyAlgorithm,
    bytes: []const u8,
};

fn certificatePublicKey(leaf_cert_der: []const u8) error{InvalidEncoding}!CertificatePublicKey {
    return certificatePublicKeyInner(leaf_cert_der) catch error.InvalidEncoding;
}

fn certificatePublicKeyInner(leaf_cert_der: []const u8) KeyLoadError!CertificatePublicKey {
    // Certificate ::= SEQUENCE { tbsCertificate, signatureAlgorithm, signatureValue }
    var certificate = try DerReader.sequenceBody(leaf_cert_der);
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
    const algorithm = try parsePrivateKeyAlgorithm(
        spki.content(try spki.read(.sequence)),
    );
    const bit_string = spki.content(try spki.read(.bitstring));
    if (!spki.done() or bit_string.len == 0 or bit_string[0] != 0)
        return error.InvalidDer;
    return .{ .algorithm = algorithm, .bytes = bit_string[1..] };
}

pub fn privateKeyPairsWithCertificate(
    key: pkey,
    leaf_cert_der: []const u8,
) error{InvalidEncoding}!bool {
    // One exact DER certificate, matching the libcrypto loader's trailing-byte
    // rejection. No signature or path validation belongs to this comparison.
    const leaf = try certificatePublicKey(leaf_cert_der);

    switch (key) {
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
