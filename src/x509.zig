//! X.509 v3 certificates (RFC 5280) in a caller-owned DER buffer.
//!
//! The caller supplies the keys, serial number, validity interval, and names.
//! The encoder needs no clock, entropy, files, or allocator. Signatures are
//! deterministic. `issueDer` accepts one test CA profile, not a trust path.

const std = @import("std");
const ascii = std.ascii;
const Certificate = std.crypto.Certificate;
const secureZero = std.crypto.secureZero;
const assert = std.debug.assert;
const mem = std.mem;
const testing = std.testing;
const epoch = std.time.epoch;

const backend = @import("backend.zig");
const sha2 = backend.sha2;
const der = @import("der.zig");
const Reader = der.Reader;
const Writer = der.Writer;
const entropy = @import("entropy.zig");
const key_encode = @import("key_encode.zig");

/// The private key that is both certified and used to sign.
pub const Key = union(enum) {
    /// A P-256 private scalar. Signs `ecdsa-with-SHA256` (RFC 5758).
    p256: *const backend.p256.Scalar,
    /// A P-384 private scalar. Signs `ecdsa-with-SHA384` (RFC 5758).
    p384: *const backend.p384.Scalar,
    /// An Ed25519 seed. Signs `Ed25519` (RFC 8410).
    ed25519: *const backend.sign.Ed25519Seed,
};

/// One subject alternative name.
pub const San = union(enum) {
    /// A name that passes `isValidDnsName`.
    dns: []const u8,
    /// An absolute URI that passes `isValidUri`. The encoder preserves its bytes.
    uri: []const u8,
    /// Address bytes in network order.
    ip4: [4]u8,
    ip6: [16]u8,
};

/// Extended key usage purposes.
pub const Purpose = enum { server_auth, client_auth };

pub const Kind = enum {
    /// `basicConstraints` CA:FALSE, `keyUsage` digitalSignature.
    end_entity,
    /// `basicConstraints` CA:TRUE, `keyUsage` digitalSignature and
    /// keyCertSign, for a verifier that wants the certificate as its own trust
    /// anchor to be a CA.
    ca,
};

// ast-grep-ignore: public-struct-field-default -- options bag: the plain leaf has no extras
pub const Template = struct {
    key: Key,
    /// An unsigned big-endian integer, not zero, that DER encodes in at most
    /// `serial_len_max` octets (RFC 5280 §4.1.2.2). Leading zeros are dropped.
    serial: []const u8,
    /// Unix seconds, from 0 through `time_max`.
    not_before: i64,
    /// Unix seconds, from `not_before` through `time_max`. `time_max` is the
    /// RFC 5280 §4.1.2.5 value for a certificate with no expiration date.
    not_after: i64,
    /// The only attribute of both subject and issuer. See `isValidCommonName`.
    common_name: []const u8,
    /// Empty omits the `subjectAltName` extension.
    subject_alt_names: []const San = &.{},
    /// Empty omits the `extendedKeyUsage` extension, which leaves the key
    /// unrestricted.
    purposes: std.enums.EnumSet(Purpose) = .empty,
    kind: Kind = .end_entity,
};

/// The test CA from `selfSignedDer` with a P-384 key, `.kind = .ca`, no SANs,
/// and no extended key usage. The caller retains ownership of both inputs.
pub const Issuer = struct {
    certificate_der: []const u8,
    key: *const backend.sign.pkey,
};

/// A P-384 end entity. Only the public point crosses the issuer boundary.
/// The serial must be unique for this CA. The validity must fit inside the CA's.
pub const Leaf = struct {
    public_key: *const backend.p384.PublicKey,
    serial: []const u8,
    not_before: i64,
    not_after: i64,
    common_name: []const u8,
    subject_alt_names: []const San,
    purpose: Purpose,
};

pub const Error = error{
    BufferTooShort,
    InvalidPrivateKey,
    InvalidSerial,
    InvalidValidity,
    InvalidCommonName,
    InvalidDnsName,
    InvalidUri,
    LibcryptoFailed,
};

pub const IssueError = Error || error{ InvalidIssuer, IssuerKeyMismatch, InvalidPublicKey };

pub const serial_len_max = 20;
/// 9999-12-31T23:59:59Z.
pub const time_max = 253_402_300_799;

pub const common_name_chars_max = 64;
pub const dns_name_len_max = 253;
pub const dns_label_len_max = 63;
/// At most two length octets after the DER long-form prefix.
pub const uri_len_max = std.math.maxInt(u16);

/// Everything but the subject alternative names, with the longest serial and
/// common name.
const fixed_der_len_max = 1024;

const tag_boolean = 0x01;
const tag_integer = 0x02;
const tag_bit_string = 0x03;
const tag_octet_string = 0x04;
const tag_utf8_string = 0x0c;
const tag_utc_time = 0x17;
const tag_generalized_time = 0x18;
const tag_sequence = 0x30;
const tag_set = 0x31;
const tag_san_dns = 0x82;
const tag_san_uri = 0x86;
const tag_san_ip = 0x87;
const tag_version = 0xa0;
const tag_extensions = 0xa3;

/// `[0] { INTEGER 2 }`: v3.
const version_v3 = [_]u8{ tag_version, 0x03, tag_integer, 0x01, 0x02 };
/// `ecdsa-with-SHA256`, parameters absent (RFC 5758 §3.2).
const algorithm_ecdsa_p256_sha256 = [_]u8{
    0x30, 0x0a, 0x06, 0x08, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x04, 0x03, 0x02,
};
/// `ecdsa-with-SHA384`, parameters absent (RFC 5758 §3.2).
const algorithm_ecdsa_p384_sha384 = [_]u8{
    0x30, 0x0a, 0x06, 0x08, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x04, 0x03, 0x03,
};
/// `id-Ed25519`, parameters absent (RFC 8410 §3).
const algorithm_ed25519 = [_]u8{ 0x30, 0x05, 0x06, 0x03, 0x2b, 0x65, 0x70 };
const oid_common_name = [_]u8{ 0x06, 0x03, 0x55, 0x04, 0x03 };
const oid_server_auth = [_]u8{ 0x06, 0x08, 0x2b, 0x06, 0x01, 0x05, 0x05, 0x07, 0x03, 0x01 };
const oid_client_auth = [_]u8{ 0x06, 0x08, 0x2b, 0x06, 0x01, 0x05, 0x05, 0x07, 0x03, 0x02 };

/// The last arc of each `id-ce` (2.5.29) extension written here.
const ExtensionId = enum(u8) {
    subject_key_identifier = 14,
    key_usage = 15,
    subject_alt_name = 17,
    basic_constraints = 19,
    authority_key_identifier = 35,
    ext_key_usage = 37,
};

const Algorithm = std.meta.Tag(Key);
const KeyIdentifier = [20]u8;

/// Both entry points use the same TBSCertificate encoder. The private key
/// stays outside this structure so the issuer check can encode without a key.
const Tbs = struct {
    algorithm: Algorithm,
    issuer_name: []const u8,
    common_name: []const u8,
    serial: []const u8,
    not_before: i64,
    not_after: i64,
    spki: []const u8,
    kind: Kind,
    subject_alt_names: []const San = &.{},
    purposes: std.enums.EnumSet(Purpose) = .empty,
    authority_key_id: ?KeyIdentifier = null,
};

const Criticality = enum { critical, non_critical };

/// An open `Extension` SEQUENCE and the OCTET STRING that wraps its value.
const Extension = struct {
    sequence: Writer.Mark,
    value: Writer.Mark,
};

/// A common name is non-empty UTF-8 of at most 64 characters (RFC 5280
/// `ub-common-name`) with no C0 or C1 control characters.
pub fn isValidCommonName(common_name: []const u8) bool {
    const view = std.unicode.Utf8View.init(common_name) catch return false;
    var it = view.iterator();
    var count: u32 = 0;
    while (it.nextCodepoint()) |cp| {
        if (cp < 0x20) return false;
        if (cp >= 0x7f and cp <= 0x9f) return false;
        count += 1;
        if (count > common_name_chars_max) return false;
    }
    return count != 0;
}

/// A DNS name in RFC 5280 §4.2.1.6 preferred name syntax: letter, digit, and
/// hyphen labels of 1 to 63 bytes, at most 253 bytes in all, with an optional
/// leading `*.` wildcard label and no trailing dot.
pub fn isValidDnsName(name: []const u8) bool {
    if (name.len > dns_name_len_max) return false;
    const rest = if (mem.startsWith(u8, name, "*.")) name[2..] else name;
    var labels = mem.splitScalar(u8, rest, '.');
    while (labels.next()) |label| {
        if (label.len == 0 or label.len > dns_label_len_max) return false;
        if (label[0] == '-' or label[label.len - 1] == '-') return false;
        for (label) |c| {
            if (!ascii.isAlphanumeric(c) and c != '-') return false;
        }
    }
    return true;
}

/// RFC 5280 §4.2.1.6. This profile accepts `scheme://host` plus an optional
/// path. It excludes credentials, wildcards, ports, queries, and fragments.
pub fn isValidUri(text: []const u8) bool {
    if (text.len > uri_len_max) return false;
    const uri = std.Uri.parse(text) catch return false;
    const host = (uri.host orelse return false).percent_encoded;
    if (uri.user != null or uri.port != null) return false;
    if (uri.query != null or uri.fragment != null) return false;
    if (!isValidDnsName(host) or host[0] == '*') return false;

    // std.Uri splits components but does not check the RFC 3986 §3.3
    // path alphabet or percent escapes. Do not decode or normalize identity.
    const path = uri.path.percent_encoded;
    for (path, 0..) |byte, i| {
        if (ascii.isAlphanumeric(byte)) continue;
        if (mem.findScalar(u8, "-._~!$&'()*+,;=:@/", byte) != null) continue;
        if (byte != '%' or path.len - i < 3) return false;
        if (!ascii.isHex(path[i + 1]) or !ascii.isHex(path[i + 2])) return false;
    }
    return true;
}

/// An `out` length that always holds `selfSignedDer(template, out)`.
pub fn selfSignedDerLenMax(template: *const Template) usize {
    return derLenMax(template.subject_alt_names);
}

/// An `out` length that always holds `issueDer(issuer, leaf, out)`.
pub fn issueDerLenMax(leaf: *const Leaf) usize {
    // The non-critical authorityKeyIdentifier adds 33 octets.
    return derLenMax(leaf.subject_alt_names) +| 33;
}

fn derLenMax(names: []const San) usize {
    var len: usize = fixed_der_len_max;
    for (names) |san| {
        // One tag and at most three length octets per name.
        len +|= 4 +| switch (san) {
            .dns, .uri => |name| name.len,
            .ip4 => |bytes| bytes.len,
            .ip6 => |bytes| bytes.len,
        };
    }
    return len;
}

/// Encode and sign a self-signed certificate. Returns the DER certificate, a
/// prefix of `out`. On error the contents of `out` are unspecified.
pub fn selfSignedDer(template: *const Template, out: []u8) Error![]u8 {
    var key = try privateKey(template.key);
    defer backend.sign.freeKey(&key);
    var spki_buf: key_encode.SpkiDerBuffer = undefined;
    return signCertificate(&.{
        .algorithm = template.key,
        .issuer_name = template.common_name,
        .common_name = template.common_name,
        .serial = template.serial,
        .not_before = template.not_before,
        .not_after = template.not_after,
        .spki = try encodeSpki(template.key, &key, &spki_buf),
        .kind = template.kind,
        .subject_alt_names = template.subject_alt_names,
        .purposes = template.purposes,
    }, &key, out);
}

/// Sign a P-384 TLS leaf with a separate P-384 test CA. The issuer must match
/// the `Issuer` profile and its private key. This does not establish trust.
/// The result is a prefix of `out`. On error its contents are unspecified.
pub fn issueDer(issuer: *const Issuer, leaf: *const Leaf, out: []u8) IssueError![]u8 {
    const scheme = backend.sign.keyScheme(issuer.key) catch return error.InvalidPrivateKey;
    if (scheme != .ecdsa_p384_sha384) return error.InvalidPrivateKey;
    const ca_public = backend.p384.rawPublicKeyFromPrivate(issuer.key) catch
        return error.InvalidPrivateKey;
    var ca_spki_buf: key_encode.SpkiDerBuffer = undefined;
    const ca_spki = try key_encode.p384SpkiDer(&ca_public, &ca_spki_buf);
    const ca = checkIssuer(issuer.certificate_der, ca_spki) catch |err| switch (err) {
        error.IssuerKeyMismatch => return error.IssuerKeyMismatch,
        else => return error.InvalidIssuer,
    };
    if (leaf.not_before < ca.not_before or leaf.not_after > ca.not_after)
        return error.InvalidValidity;
    if (mem.eql(u8, mem.trimStart(u8, leaf.serial, &.{0}), ca.serial)) return error.InvalidSerial;
    if (mem.eql(u8, leaf.public_key, &ca_public)) return error.InvalidPublicKey;
    var subject = backend.p384.publicKeyFromRaw(leaf.public_key) catch |err| switch (err) {
        error.IdentityElement => return error.InvalidPublicKey,
        error.LibcryptoFailed => return error.LibcryptoFailed,
    };
    defer backend.p384.freeKey(&subject);

    var spki_buf: key_encode.SpkiDerBuffer = undefined;
    return signCertificate(&.{
        .algorithm = .p384,
        .issuer_name = ca.common_name,
        .common_name = leaf.common_name,
        .serial = leaf.serial,
        .not_before = leaf.not_before,
        .not_after = leaf.not_after,
        .spki = try key_encode.p384SpkiDer(leaf.public_key, &spki_buf),
        .kind = .end_entity,
        .subject_alt_names = leaf.subject_alt_names,
        .purposes = .initOne(leaf.purpose),
        .authority_key_id = keyIdentifier(&ca_public),
    }, issuer.key, out);
}

/// Read only the variable fields of the test CA. Compare the entire signed
/// body with its canonical encoding to enforce the exact issuer profile,
/// including CA:TRUE, keyCertSign, the SKI, and absence of extra extensions.
fn checkIssuer(cert_der: []const u8, expected_spki: []const u8) !Tbs {
    if (cert_der.len > fixed_der_len_max) return error.InvalidIssuer;
    var cert: Reader = try .sequenceBody(cert_der);
    var tbs = cert.nested(try cert.read(.sequence));
    const signed = cert.bytes[0..cert.index];
    const algorithm = cert.content(try cert.read(.sequence));
    if (!mem.eql(u8, algorithm, algorithm_ecdsa_p384_sha384[2..])) return error.InvalidIssuer;
    const signature = cert.content(try cert.read(.bitstring));
    if (!cert.done() or signature.len < 2 or signature[0] != 0) return error.InvalidIssuer;

    _ = try tbs.readContext(0);
    const serial = try tbs.readPositiveInteger();
    _ = try tbs.read(.sequence); // Signature algorithm.
    _ = try tbs.read(.sequence); // Issuer.
    var validity = tbs.nested(try tbs.read(.sequence));
    const time: Certificate = .{ .buffer = validity.bytes, .index = 0 };
    const not_before = try time.parseTime(try validity.next());
    const not_after = try time.parseTime(try validity.next());
    var name = tbs.nested(try tbs.read(.sequence));
    var rdn = name.nested(try name.read(.set));
    var cn = rdn.nested(try rdn.read(.sequence));
    _ = try cn.read(.object_identifier);
    const common_name = cn.content(try cn.next());
    const start = tbs.index;
    _ = try tbs.read(.sequence);
    if (!mem.eql(u8, expected_spki, tbs.bytes[start..tbs.index])) return error.IssuerKeyMismatch;

    const ca: Tbs = .{
        .algorithm = .p384,
        .issuer_name = common_name,
        .common_name = common_name,
        .serial = serial,
        .not_before = @intCast(not_before),
        .not_after = @intCast(not_after),
        .spki = expected_spki,
        .kind = .ca,
    };
    var buf: [fixed_der_len_max]u8 = undefined;
    var writer: Writer = .init(&buf);
    try writeTbs(&writer, &ca);
    if (!mem.eql(u8, signed, writer.written())) return error.InvalidIssuer;

    var public = try backend.sign.publicKeyFromSpkiDer(expected_spki);
    defer backend.sign.freeKey(&public);
    try backend.sign.verify(&public, .ecdsa_p384_sha384, signed, signature[1..]);
    return ca;
}

fn signCertificate(tbs: *const Tbs, key: *const backend.sign.pkey, out: []u8) Error![]u8 {
    var writer: Writer = .init(out);
    const certificate = try writer.open(tag_sequence);
    const tbs_start = writer.end;
    try writeTbs(&writer, tbs);

    // Sign the bytes where they lie. `close` below moves them unchanged.
    var signature_buf: backend.sign.EcdsaP384SignatureBuffer = undefined;
    const signature = backend.sign.sign(
        key,
        signatureScheme(tbs.algorithm),
        writer.written()[tbs_start..],
        &signature_buf,
        .deterministic,
    ) catch return error.LibcryptoFailed;

    try writer.raw(algorithmIdentifier(tbs.algorithm));
    const bits = try writer.open(tag_bit_string);
    try writer.raw(&.{0});
    try writer.raw(signature);
    try writer.close(bits);
    try writer.close(certificate);
    return writer.written();
}

fn validate(template: *const Tbs) Error!void {
    const serial = mem.trimStart(u8, template.serial, &.{0});
    if (serial.len == 0) return error.InvalidSerial;
    // A set top bit costs one more octet of sign padding.
    if (serial.len + (serial[0] >> 7) > serial_len_max) return error.InvalidSerial;

    if (template.not_before < 0) return error.InvalidValidity;
    if (template.not_after < template.not_before) return error.InvalidValidity;
    if (template.not_after > time_max) return error.InvalidValidity;

    if (!isValidCommonName(template.common_name)) return error.InvalidCommonName;
    for (template.subject_alt_names) |san| switch (san) {
        .dns => |name| if (!isValidDnsName(name)) return error.InvalidDnsName,
        .uri => |text| if (!isValidUri(text)) return error.InvalidUri,
        .ip4, .ip6 => {},
    };
}

fn privateKey(key: Key) Error!backend.sign.pkey {
    return switch (key) {
        inline .p256, .p384 => |scalar, tag| blk: {
            const Curve = if (tag == .p256) backend.p256 else backend.p384;
            break :blk Curve.privateKeyFromSecret(scalar) catch |err| switch (err) {
                error.IdentityElement => error.InvalidPrivateKey,
                error.LibcryptoFailed => error.LibcryptoFailed,
            };
        },
        .ed25519 => |seed| backend.sign.privateKeyFromEd25519Seed(seed) catch error.LibcryptoFailed,
    };
}

fn encodeSpki(
    algorithm: Algorithm,
    key: *const backend.sign.pkey,
    out: *key_encode.SpkiDerBuffer,
) Error![]const u8 {
    switch (algorithm) {
        .p256 => {
            const public = backend.p256.rawPublicKeyFromPrivate(key) catch
                return error.LibcryptoFailed;
            return key_encode.p256SpkiDer(&public, out);
        },
        .p384 => {
            const public = backend.p384.rawPublicKeyFromPrivate(key) catch
                return error.LibcryptoFailed;
            return key_encode.p384SpkiDer(&public, out);
        },
        .ed25519 => {
            const public = backend.sign.ed25519RawPublicKeyFromPrivate(key) catch
                return error.LibcryptoFailed;
            return key_encode.ed25519SpkiDer(&public, out);
        },
    }
}

/// The subjectPublicKey BIT STRING without the unused-bit count.
fn publicKeyBits(algorithm: Algorithm, spki: []const u8) []const u8 {
    const len: u32 = switch (algorithm) {
        .p256 => backend.p256.public_key_len,
        .p384 => backend.p384.public_key_len,
        .ed25519 => backend.sign.ed25519_public_key_len,
    };
    return spki[spki.len - len ..];
}

/// RFC 7093 §2 method 1: the leftmost 160 bits of the SHA-256 of the public
/// key. RFC 5280 §4.2.1.2 requires the extension in a CA certificate.
fn keyIdentifier(public_key: []const u8) KeyIdentifier {
    var digest: [32]u8 = undefined;
    sha2.Sha256.hash(public_key, &digest, .{});
    return digest[0..20].*;
}

fn signatureScheme(algorithm: Algorithm) backend.SignatureAlgorithm {
    return switch (algorithm) {
        .p256 => .ecdsa_p256_sha256,
        .p384 => .ecdsa_p384_sha384,
        .ed25519 => .ed25519,
    };
}

fn algorithmIdentifier(algorithm: Algorithm) []const u8 {
    return switch (algorithm) {
        .p256 => &algorithm_ecdsa_p256_sha256,
        .p384 => &algorithm_ecdsa_p384_sha384,
        .ed25519 => &algorithm_ed25519,
    };
}

/// RFC 5280 §4.1: `TBSCertificate`.
fn writeTbs(writer: *Writer, template: *const Tbs) Error!void {
    try validate(template);
    const tbs = try writer.open(tag_sequence);
    try writer.raw(&version_v3);
    try writeSerial(writer, template.serial);
    try writer.raw(algorithmIdentifier(template.algorithm));
    try writeName(writer, template.issuer_name);
    const validity = try writer.open(tag_sequence);
    try writeTime(writer, template.not_before);
    try writeTime(writer, template.not_after);
    try writer.close(validity);
    try writeName(writer, template.common_name);
    try writer.raw(template.spki);
    try writeExtensions(writer, template);
    try writer.close(tbs);
}

fn writeSerial(writer: *Writer, serial: []const u8) Error!void {
    const magnitude = mem.trimStart(u8, serial, &.{0});
    const integer = try writer.open(tag_integer);
    if (magnitude[0] & 0x80 != 0) try writer.raw(&.{0});
    try writer.raw(magnitude);
    try writer.close(integer);
}

fn writeName(writer: *Writer, common_name: []const u8) Error!void {
    const name = try writer.open(tag_sequence);
    const rdn = try writer.open(tag_set);
    const attribute = try writer.open(tag_sequence);
    try writer.raw(&oid_common_name);
    try writer.element(tag_utf8_string, common_name);
    try writer.close(attribute);
    try writer.close(rdn);
    try writer.close(name);
}

/// RFC 5280 §4.1.2.5: UTCTime through 2049, GeneralizedTime from 2050.
fn writeTime(writer: *Writer, unix_seconds: i64) Error!void {
    const instant: epoch.EpochSeconds = .{ .secs = @intCast(unix_seconds) };
    const year_day = instant.getEpochDay().calculateYearDay();
    const month_day = year_day.calculateMonthDay();
    const clock = instant.getDaySeconds();
    const utc = year_day.year < 2050;

    var text_buf: [15]u8 = undefined;
    const year_len: u3 = if (utc) 2 else 4;
    const year = if (utc) year_day.year % 100 else year_day.year;
    const text = mem.print(&text_buf, "{d:0>[6]}{d:0>2}{d:0>2}{d:0>2}{d:0>2}{d:0>2}Z", .{
        year,
        month_day.month.numeric(),
        @as(u8, month_day.day_index) + 1,
        clock.getHoursIntoDay(),
        clock.getMinutesIntoHour(),
        clock.getSecondsIntoMinute(),
        year_len,
    }) catch unreachable;
    try writer.element(if (utc) tag_utc_time else tag_generalized_time, text);
}

fn openExtension(writer: *Writer, id: ExtensionId, criticality: Criticality) Error!Extension {
    const sequence = try writer.open(tag_sequence);
    try writer.raw(&.{ 0x06, 0x03, 0x55, 0x1d, @backingInt(id) });
    switch (criticality) {
        .critical => try writer.element(tag_boolean, &.{0xff}),
        // DER omits a value equal to its DEFAULT.
        .non_critical => {},
    }
    return .{ .sequence = sequence, .value = try writer.open(tag_octet_string) };
}

fn closeExtension(writer: *Writer, extension: Extension) Error!void {
    try writer.close(extension.value);
    try writer.close(extension.sequence);
}

fn writeExtensions(writer: *Writer, template: *const Tbs) Error!void {
    const explicit = try writer.open(tag_extensions);
    const list = try writer.open(tag_sequence);

    const constraints = try openExtension(writer, .basic_constraints, .critical);
    switch (template.kind) {
        // cA defaults to FALSE, so the SEQUENCE is empty.
        .end_entity => try writer.element(tag_sequence, ""),
        .ca => try writer.element(tag_sequence, &.{ tag_boolean, 0x01, 0xff }),
    }
    try closeExtension(writer, constraints);

    const usage = try openExtension(writer, .key_usage, .critical);
    // Named bit list: unused-bit count, then digitalSignature (bit 0) and,
    // for a CA, keyCertSign (bit 5).
    try writer.element(tag_bit_string, switch (template.kind) {
        .end_entity => &.{ 7, 0x80 },
        .ca => &.{ 2, 0x84 },
    });
    try closeExtension(writer, usage);

    if (template.purposes.count() != 0) try writePurposes(writer, template.purposes);
    if (template.subject_alt_names.len != 0)
        try writeSubjectAltName(writer, template.subject_alt_names);
    const ski = try openExtension(writer, .subject_key_identifier, .non_critical);
    const public = publicKeyBits(template.algorithm, template.spki);
    try writer.element(tag_octet_string, &keyIdentifier(public));
    try closeExtension(writer, ski);

    // RFC 5280 §4.2.1.1: the issuer's SKI as [0] IMPLICIT KeyIdentifier.
    if (template.authority_key_id) |id| {
        const aki = try openExtension(writer, .authority_key_identifier, .non_critical);
        const sequence = try writer.open(tag_sequence);
        try writer.element(0x80, &id);
        try writer.close(sequence);
        try closeExtension(writer, aki);
    }

    try writer.close(list);
    try writer.close(explicit);
}

fn writePurposes(writer: *Writer, purposes: std.enums.EnumSet(Purpose)) Error!void {
    const extension = try openExtension(writer, .ext_key_usage, .non_critical);
    const list = try writer.open(tag_sequence);
    if (purposes.contains(.server_auth)) try writer.raw(&oid_server_auth);
    if (purposes.contains(.client_auth)) try writer.raw(&oid_client_auth);
    try writer.close(list);
    try closeExtension(writer, extension);
}

fn writeSubjectAltName(writer: *Writer, sans: []const San) Error!void {
    const extension = try openExtension(writer, .subject_alt_name, .non_critical);
    const list = try writer.open(tag_sequence);
    for (sans) |san| switch (san) {
        .dns => |name| try writer.element(tag_san_dns, name),
        .uri => |text| try writer.element(tag_san_uri, text),
        .ip4 => |bytes| try writer.element(tag_san_ip, &bytes),
        .ip6 => |bytes| try writer.element(tag_san_ip, &bytes),
    };
    try writer.close(list);
    try closeExtension(writer, extension);
}

const test_scalar: backend.p256.Scalar = @splat(0x21);
const test_seed: backend.sign.Ed25519Seed = @splat(0x42);
/// 2026-01-01T00:00:00Z.
const test_time = 1_767_225_600;

fn testTemplate(key: Key) Template {
    return .{
        .key = key,
        .serial = &.{ 0x01, 0x02, 0x03 },
        .not_before = test_time,
        .not_after = test_time + 86_400,
        .common_name = "device",
    };
}

fn testSupports(key: Key) bool {
    return backend.supportsScheme(signatureScheme(key));
}

const test_keys = [_]Key{ .{ .p256 = &test_scalar }, .{ .ed25519 = &test_seed } };

fn testP384Key(secret: *backend.p384.Scalar) !backend.sign.pkey {
    for (0..128) |_| {
        entropy.fill(secret);
        return backend.p384.privateKeyFromSecret(secret) catch |err| switch (err) {
            error.IdentityElement => continue,
            error.LibcryptoFailed => return err,
        };
    }
    return error.KeyGenerationFailed;
}

const test_uri = "spiffe://example.org/ns/edge/sa/proxy";

fn testLeaf(public: *const backend.p384.PublicKey) Leaf {
    return .{
        .public_key = public,
        .serial = &.{2},
        .not_before = test_time,
        .not_after = test_time + 3600,
        .common_name = "proxy",
        .subject_alt_names = &.{.{ .uri = test_uri }},
        .purpose = .client_auth,
    };
}

test "x509: the P-384 CA signs the leaf public key, URI bytes, and authority identifier" {
    var ca_secret: backend.p384.Scalar = undefined;
    defer secureZero(u8, &ca_secret);
    var ca_key = try testP384Key(&ca_secret);
    defer backend.sign.freeKey(&ca_key);
    var leaf_secret: backend.p384.Scalar = undefined;
    defer secureZero(u8, &leaf_secret);
    var leaf_key = try testP384Key(&leaf_secret);
    defer backend.sign.freeKey(&leaf_key);

    var root = testTemplate(.{ .p384 = &ca_secret });
    root.kind = .ca;
    var ca_buf: [fixed_der_len_max]u8 = undefined;
    const ca_der = try selfSignedDer(&root, &ca_buf);
    const ca = try (Certificate{ .buffer = ca_der, .index = 0 }).parse();
    try ca.verify(ca, test_time);
    const issuer: Issuer = .{ .certificate_der = ca_der, .key = &ca_key };
    const public = try backend.p384.rawPublicKeyFromPrivate(&leaf_key);
    const leaf = testLeaf(&public);
    var buf: [2048]u8 = undefined;
    const encoded = try issueDer(&issuer, &leaf, buf[0..issueDerLenMax(&leaf)]);
    const parsed = try (Certificate{ .buffer = encoded, .index = 0 }).parse();
    try parsed.verify(ca, test_time);
    try testing.expectEqual(.ecdsa_with_SHA384, parsed.signature_algorithm);
    try testing.expectEqualStrings("proxy", parsed.commonName());
    try testing.expectEqualSlices(u8, ca.subject(), parsed.issuer());
    try testing.expectEqualSlices(u8, &public, parsed.pubKey());
    try testing.expect(try backend.sign.privateKeyPairsWithCertificate(&leaf_key, encoded));
    try testing.expect(!try backend.sign.privateKeyPairsWithCertificate(&ca_key, encoded));
    const san = [_]u8{ 0x30, 2 + test_uri.len, 0x86, test_uri.len } ++ test_uri.*;
    try testing.expectEqualSlices(u8, &san, parsed.subjectAltName());
    var digest: [32]u8 = undefined;
    std.crypto.hash.sha2.Sha256.hash(ca.pubKey(), &digest, .{});
    const aki = [_]u8{ 0x30, 0x1f, 6, 3, 0x55, 0x1d, 35, 4, 24, 0x30, 22, 0x80, 20 } ++
        digest[0..20].*;
    try testing.expect(mem.find(u8, encoded, &aki) != null);
    var copy: [2048]u8 = undefined;
    try testing.expectError(
        error.BufferTooShort,
        issueDer(&issuer, &leaf, copy[0 .. encoded.len - 1]),
    );
    try testing.expectEqualSlices(u8, encoded, try issueDer(&issuer, &leaf, copy[0..encoded.len]));
}

test "x509: reject a different issuer key, a non-CA, restricted roots, and corrupt DER" {
    var ca_secret: backend.p384.Scalar = undefined;
    defer secureZero(u8, &ca_secret);
    var ca_key = try testP384Key(&ca_secret);
    defer backend.sign.freeKey(&ca_key);
    var leaf_secret: backend.p384.Scalar = undefined;
    defer secureZero(u8, &leaf_secret);
    var leaf_key = try testP384Key(&leaf_secret);
    defer backend.sign.freeKey(&leaf_key);
    const public = try backend.p384.rawPublicKeyFromPrivate(&leaf_key);
    const leaf = testLeaf(&public);
    var buf: [2048]u8 = undefined;
    var ca_buf: [fixed_der_len_max]u8 = undefined;
    var root = testTemplate(.{ .p384 = &ca_secret });
    var issuer: Issuer = .{
        .certificate_der = try selfSignedDer(&root, &ca_buf),
        .key = &ca_key,
    };
    try testing.expectError(error.InvalidIssuer, issueDer(&issuer, &leaf, &buf));
    root.kind = .ca;
    root.purposes = .initOne(.server_auth);
    issuer.certificate_der = try selfSignedDer(&root, &ca_buf);
    try testing.expectError(error.InvalidIssuer, issueDer(&issuer, &leaf, &buf));
    root.purposes = .empty;
    const ca_der = try selfSignedDer(&root, &ca_buf);
    issuer.certificate_der = ca_der;
    issuer.key = &leaf_key;
    try testing.expectError(error.IssuerKeyMismatch, issueDer(&issuer, &leaf, &buf));
    issuer.key = &ca_key;
    var bad = leaf;
    bad.not_after = root.not_after + 1;
    try testing.expectError(error.InvalidValidity, issueDer(&issuer, &bad, &buf));
    bad = leaf;
    bad.serial = &.{ 0, 1, 2, 3 };
    try testing.expectError(error.InvalidSerial, issueDer(&issuer, &bad, &buf));
    bad = leaf;
    bad.subject_alt_names = &.{.{ .uri = "relative" }};
    try testing.expectError(error.InvalidUri, issueDer(&issuer, &bad, &buf));
    bad = leaf;
    const ca_public = try backend.p384.rawPublicKeyFromPrivate(&ca_key);
    bad.public_key = &ca_public;
    try testing.expectError(error.InvalidPublicKey, issueDer(&issuer, &bad, &buf));
    const invalid: backend.p384.PublicKey = @splat(0);
    bad.public_key = &invalid;
    try testing.expectError(error.InvalidPublicKey, issueDer(&issuer, &bad, &buf));
    issuer.certificate_der = ca_der[0 .. ca_der.len - 1];
    try testing.expectError(error.InvalidIssuer, issueDer(&issuer, &leaf, &buf));
    issuer.certificate_der = ca_der;
    ca_der[ca_der.len - 1] ^= 1;
    try testing.expectError(error.InvalidIssuer, issueDer(&issuer, &leaf, &buf));
}

test "x509: URI SANs retain escapes and reject ambiguous authorities and invalid bytes" {
    try testing.expect(isValidUri(test_uri));
    try testing.expect(isValidUri("https://example.org/path%2Fcase"));
    for ([_][]const u8{
        "",
        "relative",
        "1bad://example.org",
        "spiffe:",
        "spiffe:///path",
        "spiffe://a b",
        "spiffe://*.org",
        "spiffe://user@example.org",
        "spiffe://host:80",
        "spiffe://host/a\x00b",
        "spiffe://host/\xff",
        "spiffe://host/\n",
        "spiffe://host/a b",
        "spiffe://host/%",
        "spiffe://host/%gg",
        "spiffe://host/?query",
        "spiffe://host/#id",
    }) |text| try testing.expect(!isValidUri(text));
}

test "x509: std.crypto.Certificate accepts the signature, names, validity, and key" {
    for (test_keys) |key| {
        if (!testSupports(key)) continue;
        for ([_]Kind{ .end_entity, .ca }) |kind| {
            var template = testTemplate(key);
            template.kind = kind;
            template.purposes = .full;
            template.subject_alt_names = &.{
                .{ .dns = "example.com" },
                .{ .dns = "*.wild.example" },
                .{ .ip4 = .{ 127, 0, 0, 1 } },
                .{ .ip6 = @as([15]u8, @splat(0)) ++ [_]u8{1} },
            };
            var out: [2048]u8 = undefined;
            const cert_der = try selfSignedDer(&template, &out);

            const parsed = try (Certificate{ .buffer = cert_der, .index = 0 }).parse();
            try parsed.verify(parsed, test_time + 1);
            try testing.expectError(
                error.CertificateNotYetValid,
                parsed.verify(parsed, test_time - 1),
            );
            try testing.expectError(
                error.CertificateExpired,
                parsed.verify(parsed, test_time + 86_401),
            );
            try testing.expectEqualStrings("device", parsed.commonName());
            try parsed.verifyHostName("example.com");
            try parsed.verifyHostName("a.wild.example");
            try testing.expectError(
                error.CertificateHostMismatch,
                parsed.verifyHostName("other.example"),
            );

            var handle = try privateKey(key);
            defer backend.sign.freeKey(&handle);
            var spki_buf: key_encode.SpkiDerBuffer = undefined;
            const spki = try encodeSpki(key, &handle, &spki_buf);
            try testing.expectEqualSlices(u8, publicKeyBits(key, spki), parsed.pubKey());

            // The subject key identifier, as an Extension with no criticality.
            var digest: [32]u8 = undefined;
            std.crypto.hash.sha2.Sha256.hash(parsed.pubKey(), &digest, .{});
            const prefix = [_]u8{
                0x30, 0x1d, 0x06, 0x03, 0x55, 0x1d, 0x0e, 0x04, 0x16, 0x04, 0x14,
            };
            const identifier = prefix ++ digest[0..20].*;
            try testing.expect(mem.find(u8, cert_der, &identifier) != null);
        }
    }
}

test "x509: the certificate pairs with its own key and no other" {
    const other_scalar: backend.p256.Scalar = @splat(0x22);
    var other = try backend.sign.privateKeyFromP256Scalar(&other_scalar);
    defer backend.sign.freeKey(&other);
    for (test_keys) |key| {
        if (!testSupports(key)) continue;
        var own = try privateKey(key);
        defer backend.sign.freeKey(&own);
        var out: [2048]u8 = undefined;
        const cert_der = try selfSignedDer(&testTemplate(key), &out);
        try testing.expect(try backend.sign.privateKeyPairsWithCertificate(&own, cert_der));
        try testing.expect(!try backend.sign.privateKeyPairsWithCertificate(&other, cert_der));
    }
}

test "x509: one template is one byte string on every backend" {
    // SHA-256 of the DER. A change here changes every fingerprint a caller
    // derives by rebuilding a certificate from the same template.
    const expected = [_]*const [64]u8{
        "3403a2ea2b14363971f476d8ca4e5954d556311c8fa55a768d531b1cf26ab018",
        "03acde119db275a72b73fbce821be2d3b3037887a7db3a8f9540ad802114903e",
    };
    for (test_keys, expected) |key, want| {
        if (!testSupports(key)) continue;
        var first: [2048]u8 = undefined;
        var second: [2048]u8 = undefined;
        const cert_der = try selfSignedDer(&testTemplate(key), &first);
        try testing.expectEqualSlices(u8, cert_der, try selfSignedDer(&testTemplate(key), &second));
        var digest: [32]u8 = undefined;
        std.crypto.hash.sha2.Sha256.hash(cert_der, &digest, .{});
        try testing.expectEqualStrings(want, &std.fmt.bytesToHex(digest, .lower));
    }
}

test "x509: every short buffer is BufferTooShort and the exact length fits" {
    for (test_keys) |key| {
        if (!testSupports(key)) continue;
        var template = testTemplate(key);
        template.purposes = .full;
        template.subject_alt_names = &.{.{ .dns = "example.com" }};
        var full: [2048]u8 = undefined;
        const len = (try selfSignedDer(&template, &full)).len;
        var out: [2048]u8 = undefined;
        for (0..len) |short| {
            try testing.expectError(
                error.BufferTooShort,
                selfSignedDer(&template, out[0..short]),
            );
        }
        try testing.expectEqualSlices(u8, full[0..len], try selfSignedDer(&template, out[0..len]));
    }
}

test "x509: selfSignedDerLenMax holds the largest fields" {
    var common_name: [common_name_chars_max * 4]u8 = undefined;
    var index: u32 = 0;
    while (index < common_name.len) : (index += 4) common_name[index..][0..4].* = "\u{1f98e}".*;
    const label: [dns_label_len_max]u8 = @splat('a');
    const name = label ++ "." ++ label ++ "." ++ label ++ "." ++ label[0..61].*;
    comptime assert(name.len == dns_name_len_max);
    const sans: [40]San = @splat(.{ .dns = name });
    const serial: [serial_len_max]u8 = @splat(0x7f);

    for (test_keys) |key| {
        if (!testSupports(key)) continue;
        for ([_]usize{ 0, sans.len }) |count| {
            const template: Template = .{
                .key = key,
                .serial = &serial,
                .not_before = time_max,
                .not_after = time_max,
                .common_name = &common_name,
                .subject_alt_names = sans[0..count],
                .purposes = .full,
                .kind = .ca,
            };
            var out: [fixed_der_len_max + sans.len * (dns_name_len_max + 4)]u8 = undefined;
            const limit = selfSignedDerLenMax(&template);
            _ = try selfSignedDer(&template, out[0..limit]);
        }
    }
}

test "x509: invalid fields are named" {
    var out: [2048]u8 = undefined;
    const base = testTemplate(.{ .p256 = &test_scalar });
    var template = base;

    const high_bit: [serial_len_max]u8 = @splat(0x80);
    const too_long: [serial_len_max + 1]u8 = @splat(0x01);
    for ([_][]const u8{ "", &.{ 0, 0 }, &high_bit, &too_long }) |serial| {
        template.serial = serial;
        try testing.expectError(error.InvalidSerial, selfSignedDer(&template, &out));
    }

    for ([_][2]i64{
        .{ -1, test_time },
        .{ test_time, test_time - 1 },
        .{ test_time, time_max + 1 },
    }) |validity| {
        template = base;
        template.not_before = validity[0];
        template.not_after = validity[1];
        try testing.expectError(error.InvalidValidity, selfSignedDer(&template, &out));
    }

    template = base;
    template.common_name = "";
    try testing.expectError(error.InvalidCommonName, selfSignedDer(&template, &out));

    template = base;
    template.subject_alt_names = &.{.{ .dns = "a_b.example" }};
    try testing.expectError(error.InvalidDnsName, selfSignedDer(&template, &out));

    // Zero and the P-256 group order are not private keys.
    var order: backend.p256.Scalar = undefined;
    mem.writeInt(u256, &order, std.crypto.ecc.P256.scalar.field_order, .big);
    const zero: backend.p256.Scalar = @splat(0);
    for ([_]*const backend.p256.Scalar{ &zero, &order }) |scalar| {
        template = base;
        template.key = .{ .p256 = scalar };
        try testing.expectError(error.InvalidPrivateKey, selfSignedDer(&template, &out));
    }
}

/// The DER of the `serialNumber` and `validity` fields.
fn testSerialAndValidity(cert_der: []const u8) !struct { []const u8, []const u8, []const u8 } {
    var certificate: Reader = try .sequenceBody(cert_der);
    var tbs = certificate.nested(try certificate.read(.sequence));
    _ = try tbs.readContext(0);
    const serial = tbs.content(try tbs.read(.integer));
    _ = try tbs.read(.sequence);
    _ = try tbs.read(.sequence);
    var validity = tbs.nested(try tbs.read(.sequence));
    const not_before = validity.content(try validity.next());
    const not_after = validity.content(try validity.next());
    return .{ serial, not_before, not_after };
}

test "x509: serial and validity encodings at their boundaries" {
    var out: [2048]u8 = undefined;
    var template = testTemplate(.{ .p256 = &test_scalar });

    template.serial = &.{ 0, 0, 0x80 };
    // 2049-12-31T23:59:59Z and 2050-01-01T00:00:00Z.
    template.not_before = 2_524_607_999;
    template.not_after = 2_524_608_000;
    var serial, var not_before, var not_after =
        try testSerialAndValidity(try selfSignedDer(&template, &out));
    try testing.expectEqualSlices(u8, &.{ 0, 0x80 }, serial);
    try testing.expectEqualStrings("491231235959Z", not_before);
    try testing.expectEqualStrings("20500101000000Z", not_after);

    template.serial = &.{ 0, 0x7f };
    // The epoch, and the RFC 5280 "no expiration" date.
    template.not_before = 0;
    template.not_after = time_max;
    serial, not_before, not_after =
        try testSerialAndValidity(try selfSignedDer(&template, &out));
    try testing.expectEqualSlices(u8, &.{0x7f}, serial);
    try testing.expectEqualStrings("700101000000Z", not_before);
    try testing.expectEqualStrings("99991231235959Z", not_after);

    // 2028-02-29T12:34:56Z, a leap day.
    template.not_before = 1_835_440_496;
    serial, not_before, not_after =
        try testSerialAndValidity(try selfSignedDer(&template, &out));
    try testing.expectEqualStrings("280229123456Z", not_before);
}

test "x509: DNS names are letter, digit, and hyphen labels with an optional wildcard" {
    for ([_][]const u8{
        "localhost",
        "example.com",
        "*.example.com",
        "a-b.c0",
        "EXAMPLE.COM",
        "a.b.c.d",
        "xn--bcher-kva.example",
    }) |name| {
        try testing.expect(isValidDnsName(name));
    }
    var label63: [63]u8 = @splat('a');
    try testing.expect(isValidDnsName(&label63));
    var label64: [64]u8 = @splat('a');
    try testing.expect(!isValidDnsName(&label64));
    label63[62] = '-';
    try testing.expect(!isValidDnsName(&label63));

    for ([_][]const u8{
        "",
        "http://a/b",
        "*:evil..x",
        "*",
        "*.",
        "*x.example.com",
        "*.*.example.com",
        "-a.example.com",
        "a-.example.com",
        "a..b",
        "a_b.example.com",
        "example.com.",
        ".example.com",
    }) |name| {
        try testing.expect(!isValidDnsName(name));
    }
}

test "x509: common names cap at 64 characters and reject control characters" {
    try testing.expect(isValidCommonName("localhost"));
    try testing.expect(isValidCommonName("h\xc3\xa9llo"));
    const cn64: [64]u8 = @splat('a');
    try testing.expect(isValidCommonName(&cn64));
    const cn65: [65]u8 = @splat('a');
    try testing.expect(!isValidCommonName(&cn65));

    for ([_][]const u8{
        "",
        "line\nbreak",
        "tab\there",
        "esc\x1b",
        "del\x7f",
        "nel\xc2\x85",
        "\xff",
    }) |common_name| {
        try testing.expect(!isValidCommonName(common_name));
    }
}
