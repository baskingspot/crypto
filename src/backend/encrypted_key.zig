//! Lane-independent PEM and PBES2/PBKDF2 parsing for encrypted PKCS#8 keys.
//!
//! This module imports only the bounded DER reader and std. In particular, it
//! does not import native cryptography or libcrypto, so every backend can apply
//! the same PBKDF2 work-factor bound before a provider sees the key.

const std = @import("std");
const mem = std.mem;

const der_codec = @import("../der.zig");
const DerReader = der_codec.Reader;

pub const Error = error{
    EncryptedPrivateKeyUnsupported,
    InvalidDer,
    InvalidPemEncoding,
    PemLabelMismatch,
    PrivateKeyTooLarge,
};

// Supported EC and Ed25519 keys need only a few hundred bytes. The larger
// bound lets an RSA-8192 PKCS#8 file reach the named RSA capability error.
pub const max_private_key_der_len = 8192;
pub const max_pbkdf2_iterations = 1_000_000;

pub const PemBlock = struct {
    label: []const u8,
    body: []const u8,
    next: usize,
};

const pem_begin_prefix = "-----BEGIN ";

pub fn parsePemBlock(pem: []const u8, start: usize) Error!?PemBlock {
    if (start > pem.len) return error.InvalidPemEncoding;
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

pub fn decodeBase64(out: []u8, body: []const u8) Error!usize {
    return pem_decoder.decode(out, body) catch |err| switch (err) {
        error.NoSpaceLeft => error.PrivateKeyTooLarge,
        error.InvalidCharacter, error.InvalidPadding => error.InvalidPemEncoding,
    };
}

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

pub const Prf = enum { sha1, sha224, sha256, sha384, sha512 };

pub const Cipher = enum {
    aes128,
    aes256,

    pub fn keyLen(self: Cipher) usize {
        return switch (self) {
            .aes128 => 16,
            .aes256 => 32,
        };
    }
};

pub const Pbes2 = struct {
    salt: []const u8,
    iterations: u32,
    prf: Prf,
    cipher: Cipher,
    iv: [16]u8,
};

fn prfFromOid(oid: []const u8) Error!Prf {
    if (mem.eql(u8, oid, &oid_hmac_sha1)) return .sha1;
    if (mem.eql(u8, oid, &oid_hmac_sha224)) return .sha224;
    if (mem.eql(u8, oid, &oid_hmac_sha256)) return .sha256;
    if (mem.eql(u8, oid, &oid_hmac_sha384)) return .sha384;
    if (mem.eql(u8, oid, &oid_hmac_sha512)) return .sha512;
    return error.EncryptedPrivateKeyUnsupported;
}

fn cipherFromOid(oid: []const u8) Error!Cipher {
    if (mem.eql(u8, oid, &oid_aes128_cbc)) return .aes128;
    if (mem.eql(u8, oid, &oid_aes192_cbc)) return error.EncryptedPrivateKeyUnsupported;
    if (mem.eql(u8, oid, &oid_aes256_cbc)) return .aes256;
    return error.EncryptedPrivateKeyUnsupported;
}

fn parsePrf(contents: []const u8) Error!Prf {
    var reader: DerReader = try .init(contents);
    const oid_element = try reader.read(.object_identifier);
    const prf = try prfFromOid(reader.content(oid_element));
    // RFC 8018 §A.2 — the PRF parameters are an empty NULL or absent.
    if (!reader.done()) {
        const null_element = try reader.read(.null);
        if (reader.content(null_element).len != 0) return error.InvalidDer;
    }
    if (!reader.done()) return error.InvalidDer;
    return prf;
}

pub fn parsePbes2(contents: []const u8) Error!Pbes2 {
    var reader: DerReader = try .init(contents);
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
    if (!mem.eql(u8, kdf.content(kdf_oid), &oid_pbkdf2)) return error.InvalidDer;
    const kdf_params_element = try kdf.read(.sequence);
    if (!kdf.done()) return error.InvalidDer;

    var kdf_params = kdf.nested(kdf_params_element);
    const salt = kdf_params.content(try kdf_params.read(.octetstring));
    const iterations = try kdf_params.readU32();
    if (iterations == 0 or iterations > max_pbkdf2_iterations) return error.InvalidDer;

    // RFC 8018 §A.2 — keyLength precedes the optional PRF, with no
    // duplicates. Check the primitive/constructed bit rather than matching
    // only the tag number.
    var prf: Prf = .sha1;
    var key_len: ?usize = null;
    var saw_prf = false;
    while (!kdf_params.done()) {
        const element = try kdf_params.next();
        if (element.identifier.class != .universal) return error.InvalidDer;
        if (element.identifier.tag == .integer) {
            if (element.identifier.pc != .primitive) return error.InvalidDer;
            if (key_len != null or saw_prf) return error.InvalidDer;
            key_len = try kdf_params.parseU32(element);
        } else if (element.identifier.tag == .sequence) {
            if (element.identifier.pc != .constructed) return error.InvalidDer;
            if (saw_prf) return error.InvalidDer;
            prf = try parsePrf(kdf_params.content(element));
            saw_prf = true;
        } else {
            return error.InvalidDer;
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

/// Parse an RFC 5958 EncryptedPrivateKeyInfo without deriving a key. The
/// returned parameter slices borrow `der` and must not outlive it.
pub fn parseEncryptedPkcs8(der: []const u8) Error!Pbes2 {
    var reader: DerReader = try .sequenceBody(der);
    const algorithm = try reader.read(.sequence);
    _ = try reader.read(.octetstring); // encryptedData
    if (!reader.done()) return error.InvalidDer;
    return parsePbes2(reader.content(algorithm));
}

fn isPrivateKeyLabel(label: []const u8) bool {
    return mem.eql(u8, label, "PRIVATE KEY") or
        mem.eql(u8, label, "RSA PRIVATE KEY") or
        mem.eql(u8, label, "EC PRIVATE KEY");
}

/// Check the first private-key block, matching the loaders' block selection.
/// Clear keys need no PBES2 work. An encrypted key is base64-decoded into a
/// fixed-size buffer and fully parsed, but no PBKDF2 or provider call is made.
pub fn checkPem(pem: []const u8) Error!void {
    var position: usize = 0;
    while (try parsePemBlock(pem, position)) |block| {
        position = block.next;
        if (mem.eql(u8, block.label, "ENCRYPTED PRIVATE KEY")) {
            var der: [max_private_key_der_len]u8 = undefined;
            const der_len = try decodeBase64(&der, block.body);
            _ = try parseEncryptedPkcs8(der[0..der_len]);
            return;
        }
        if (isPrivateKeyLabel(block.label)) return;
    }
}
