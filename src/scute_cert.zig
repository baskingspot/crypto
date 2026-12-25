//! Self-signed P-256 X.509 v3 certificate generation for `scute cert`.
//!
//! The key and signature come from the active crypto backend. This file owns
//! only the test-certificate policy: a `CN=<name>` subject and issuer, four
//! extensions, and the DER/PEM armoring for the files the caller asks for.

const std = @import("std");
const Io = std.Io;
const mem = std.mem;
const Allocator = std.mem.Allocator;

const crypto = @import("crypto");
const stdx = @import("stdx");
const out = stdx.stdio.out;

const files = @import("scute_files.zig");
const validation = @import("scute_validation.zig");

const oid_common_name = [_]u8{ 0x55, 0x04, 0x03 };
const oid_ecdsa_with_sha256 = [_]u8{ 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x04, 0x03, 0x02 };
const oid_basic_constraints = [_]u8{ 0x55, 0x1d, 0x13 };
const oid_key_usage = [_]u8{ 0x55, 0x1d, 0x0f };
const oid_ext_key_usage = [_]u8{ 0x55, 0x1d, 0x25 };
const oid_subject_alt_name = [_]u8{ 0x55, 0x1d, 0x11 };
const oid_server_auth = [_]u8{ 0x2b, 0x06, 0x01, 0x05, 0x05, 0x07, 0x03, 0x01 };

const day_seconds: i64 = 24 * 60 * 60;

pub const IpAddress = union(enum) {
    v4: [4]u8,
    v6: [16]u8,
};

pub const San = union(enum) {
    dns: []const u8,
    ip: IpAddress,
};

pub const ParseSanError = error{InvalidSan};

pub const isValidCommonName = validation.isValidCommonName;
pub const isValidDnsName = validation.isValidDnsName;

/// Parse one `--san` value: `dns:<name>` or `ip:<address>`.
pub fn parseSan(text: []const u8) ParseSanError!San {
    if (mem.startsWith(u8, text, "dns:")) {
        const name = text["dns:".len..];
        if (!isValidDnsName(name)) return error.InvalidSan;
        return .{ .dns = name };
    }
    if (mem.startsWith(u8, text, "ip:")) {
        const literal = text["ip:".len..];
        const address = Io.net.IpAddress.parse(literal, 0) catch return error.InvalidSan;
        return .{ .ip = switch (address) {
            .ip4 => |a| .{ .v4 = a.bytes },
            .ip6 => |a| .{ .v6 = a.bytes },
        } };
    }
    return error.InvalidSan;
}

// ast-grep-ignore: public-struct-field-default -- options bag: CN and SANs have defaults
pub const Options = struct {
    cn: []const u8 = "localhost",
    sans: []const San = &.{},
    prefix: []const u8,
    force: bool = false,
};

pub fn generate(gpa: Allocator, io: Io, opts: Options) !void {
    if (!isValidCommonName(opts.cn)) return error.InvalidCommonName;

    var secret: crypto.p256.Scalar = undefined;
    defer std.crypto.secureZero(u8, &secret);
    const public_key = while (true) {
        crypto.entropy.fill(&secret);
        break crypto.p256.publicFromSecret(&secret) catch continue;
    };

    var spki_buf: crypto.key_encode.SpkiDerBuffer = undefined;
    const spki = try crypto.key_encode.p256SpkiDer(&public_key, &spki_buf);

    var priv_buf: crypto.key_encode.Pkcs8PemBuffer = undefined;
    defer std.crypto.secureZero(u8, &priv_buf);
    const priv_pem = try crypto.key_encode.p256Pkcs8Pem(&secret, &priv_buf);
    var pub_buf: crypto.key_encode.SpkiPemBuffer = undefined;
    const pub_pem = try crypto.key_encode.p256SpkiPem(&public_key, &pub_buf);

    const now = Io.Timestamp.now(io, .real).toSeconds();
    const not_before = try formatTime(gpa, now - day_seconds);
    const not_after = try formatTime(gpa, now + 10 * 365 * day_seconds);

    const alg_id = try tlv(gpa, 0x30, &.{
        try tlv(gpa, 0x06, &.{&oid_ecdsa_with_sha256}),
    });
    const name = try commonName(gpa, opts.cn);

    var serial: [12]u8 = undefined;
    crypto.entropy.fill(&serial);
    serial[0] &= 0x7f;
    serial[0] |= 0x01;
    const serial_tlv = try tlv(gpa, 0x02, &.{&serial});

    const version = try tlv(gpa, 0xa0, &.{
        try tlv(gpa, 0x02, &.{&[_]u8{0x02}}),
    });
    const validity = try tlv(gpa, 0x30, &.{ not_before, not_after });

    const basic_constraints = try extension(
        gpa,
        &oid_basic_constraints,
        true,
        try tlv(gpa, 0x30, &.{try tlv(gpa, 0x01, &.{&[_]u8{0xff}})}),
    );
    // BIT STRING: digitalSignature (bit 0) and keyCertSign (bit 5), 2 unused.
    const key_usage = try extension(
        gpa,
        &oid_key_usage,
        true,
        try tlv(gpa, 0x03, &.{ &[_]u8{0x02}, &[_]u8{0x84} }),
    );
    const ext_key_usage = try extension(
        gpa,
        &oid_ext_key_usage,
        false,
        try tlv(gpa, 0x30, &.{try tlv(gpa, 0x06, &.{&oid_server_auth})}),
    );
    const san = try subjectAltName(gpa, opts.sans);

    const extensions = try tlv(gpa, 0xa3, &.{
        try tlv(gpa, 0x30, &.{
            basic_constraints,
            key_usage,
            ext_key_usage,
            san,
        }),
    });

    const tbs = try tlv(gpa, 0x30, &.{
        version,
        serial_tlv,
        alg_id,
        name,
        validity,
        name,
        spki,
        extensions,
    });

    var key = try crypto.sign.privateKeyFromP256Scalar(&secret);
    defer crypto.sign.freeKey(&key);
    var sig_buf: crypto.sign.EcdsaP256SignatureBuffer = undefined;
    const signature = try crypto.sign.sign(
        &key,
        .ecdsa_p256_sha256,
        tbs,
        &sig_buf,
        .random,
    );

    const cert_der = try tlv(gpa, 0x30, &.{
        tbs,
        alg_id,
        try tlv(gpa, 0x03, &.{ &[_]u8{0x00}, signature }),
    });

    const cert_pem_len = crypto.key_encode.pemEncodedLen("CERTIFICATE", cert_der.len);
    const cert_pem_buf = try gpa.alloc(u8, cert_pem_len);
    const cert_pem = try crypto.key_encode.encodePem("CERTIFICATE", cert_der, cert_pem_buf);

    const key_path = try gpa.print("{s}.key", .{opts.prefix});
    try files.writeSecret(io, key_path, priv_pem, opts.force);
    try writeFile(gpa, io, opts.prefix, ".pub", pub_pem);
    try writeFile(gpa, io, opts.prefix, ".crt", cert_pem);
    try writeFile(gpa, io, opts.prefix, ".crt.der", cert_der);

    out.print("wrote {s}.key, {s}.pub, {s}.crt, and {s}.crt.der\n", .{
        opts.prefix,
        opts.prefix,
        opts.prefix,
        opts.prefix,
    });
}

fn writeFile(
    gpa: Allocator,
    io: Io,
    prefix: []const u8,
    suffix: []const u8,
    data: []const u8,
) !void {
    const path = try gpa.print("{s}{s}", .{ prefix, suffix });
    try Io.Dir.cwd().writeFile(io, .{ .sub_path = path, .data = data });
}

fn commonName(gpa: Allocator, cn: []const u8) ![]u8 {
    return tlv(gpa, 0x30, &.{
        try tlv(gpa, 0x31, &.{
            try tlv(gpa, 0x30, &.{
                try tlv(gpa, 0x06, &.{&oid_common_name}),
                try tlv(gpa, 0x0c, &.{cn}),
            }),
        }),
    });
}

fn subjectAltName(gpa: Allocator, sans: []const San) ![]u8 {
    var names: std.ArrayList([]const u8) = .empty;
    for (sans) |san| switch (san) {
        .dns => |name| try names.append(gpa, try tlv(gpa, 0x82, &.{name})),
        .ip => |ip| switch (ip) {
            .v4 => |bytes| try names.append(gpa, try tlv(gpa, 0x87, &.{&bytes})),
            .v6 => |bytes| try names.append(gpa, try tlv(gpa, 0x87, &.{&bytes})),
        },
    };
    return extension(
        gpa,
        &oid_subject_alt_name,
        false,
        try tlv(gpa, 0x30, names.items),
    );
}

fn extension(
    gpa: Allocator,
    oid: []const u8,
    critical: bool,
    value: []const u8,
) ![]u8 {
    if (critical) {
        return tlv(gpa, 0x30, &.{
            try tlv(gpa, 0x06, &.{oid}),
            try tlv(gpa, 0x01, &.{&[_]u8{0xff}}),
            try tlv(gpa, 0x04, &.{value}),
        });
    }
    return tlv(gpa, 0x30, &.{
        try tlv(gpa, 0x06, &.{oid}),
        try tlv(gpa, 0x04, &.{value}),
    });
}

fn tlv(gpa: Allocator, tag: u8, parts: []const []const u8) ![]u8 {
    var content_len: usize = 0;
    for (parts) |part| content_len += part.len;

    var result: std.ArrayList(u8) = .empty;
    try result.append(gpa, tag);
    try appendLength(gpa, &result, content_len);
    for (parts) |part| try result.appendSlice(gpa, part);
    return result.items;
}

fn appendLength(gpa: Allocator, list: *std.ArrayList(u8), len: usize) !void {
    if (len < 0x80) {
        try list.append(gpa, @intCast(len));
        return;
    }
    var tmp: [@sizeOf(usize)]u8 = undefined;
    var count: usize = 0;
    var value = len;
    while (value != 0) : (value >>= 8) {
        tmp[count] = @intCast(value & 0xff);
        count += 1;
    }
    try list.append(gpa, @intCast(0x80 | count));
    var i = count;
    while (i != 0) {
        i -= 1;
        try list.append(gpa, tmp[i]);
    }
}

/// Format a Unix time as UTCTime, or GeneralizedTime outside 1950..2049.
fn formatTime(gpa: Allocator, epoch: i64) ![]u8 {
    const days = @divFloor(epoch, day_seconds);
    const seconds = @mod(epoch, day_seconds);
    const date = civilFromDays(days);
    const hh: u8 = @intCast(@divTrunc(seconds, 3600));
    const mm: u8 = @intCast(@divTrunc(@mod(seconds, 3600), 60));
    const ss: u8 = @intCast(@mod(seconds, 60));

    if (date.year >= 1950 and date.year <= 2049) {
        const yy: u8 = @intCast(@mod(date.year, 100));
        const text = try gpa.print("{d:0>2}{d:0>2}{d:0>2}{d:0>2}{d:0>2}{d:0>2}Z", .{
            yy, date.month, date.day, hh, mm, ss,
        });
        return tlv(gpa, 0x17, &.{text});
    }
    const year: u16 = @intCast(date.year);
    const text = try gpa.print("{d:0>4}{d:0>2}{d:0>2}{d:0>2}{d:0>2}{d:0>2}Z", .{
        year, date.month, date.day, hh, mm, ss,
    });
    return tlv(gpa, 0x18, &.{text});
}

const Date = struct {
    year: i64,
    month: u8,
    day: u8,
};

fn civilFromDays(days_since_epoch: i64) Date {
    const z = days_since_epoch + 719468;
    const era = @divFloor(z, 146097);
    const doe = z - era * 146097;
    const yoe = @divTrunc(
        doe - @divTrunc(doe, 1460) + @divTrunc(doe, 36524) - @divTrunc(doe, 146096),
        365,
    );
    const y = yoe + era * 400;
    const doy = doe - (365 * yoe + @divTrunc(yoe, 4) - @divTrunc(yoe, 100));
    const mp = @divTrunc(5 * doy + 2, 153);
    const day = doy - @divTrunc(153 * mp + 2, 5) + 1;
    const month = if (mp < 10) mp + 3 else mp - 9;
    return .{
        .year = if (month <= 2) y + 1 else y,
        .month = @intCast(month),
        .day = @intCast(day),
    };
}
