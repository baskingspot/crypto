//! `scute cert self-signed`: `crypto.x509` plus a key, a clock, and files.
//!
//! This file owns only the test-certificate policy: a P-256 key, a CA
//! certificate for server authentication valid for ten years, and the PEM and
//! DER files the caller asks for.

const std = @import("std");
const Io = std.Io;
const mem = std.mem;
const Allocator = std.mem.Allocator;

const crypto = @import("crypto");
const x509 = crypto.x509;
const stdx = @import("stdx");
const out = stdx.stdio.out;

const files = @import("scute_files.zig");

const day_seconds: i64 = 24 * 60 * 60;

pub const ParseSanError = error{InvalidSan};

/// Parse one `--san` value: `dns:<name>` or `ip:<address>`.
pub fn parseSan(text: []const u8) ParseSanError!x509.San {
    if (mem.startsWith(u8, text, "dns:")) {
        const name = text["dns:".len..];
        if (!x509.isValidDnsName(name)) return error.InvalidSan;
        return .{ .dns = name };
    }
    if (mem.startsWith(u8, text, "ip:")) {
        const literal = text["ip:".len..];
        const address = Io.net.IpAddress.parse(literal, 0) catch return error.InvalidSan;
        return switch (address) {
            .ip4 => |a| .{ .ip4 = a.bytes },
            .ip6 => |a| .{ .ip6 = a.bytes },
        };
    }
    return error.InvalidSan;
}

// ast-grep-ignore: public-struct-field-default -- options bag: CN and SANs have defaults
pub const Options = struct {
    cn: []const u8 = "localhost",
    sans: []const x509.San = &.{},
    prefix: []const u8,
    force: bool = false,
};

pub fn generate(gpa: Allocator, io: Io, opts: Options) !void {
    var secret: crypto.p256.Scalar = undefined;
    defer std.crypto.secureZero(u8, &secret);
    const public_key = while (true) {
        crypto.entropy.fill(&secret);
        break crypto.p256.publicFromSecret(&secret) catch continue;
    };

    var priv_buf: crypto.key_encode.Pkcs8PemBuffer = undefined;
    defer std.crypto.secureZero(u8, &priv_buf);
    const priv_pem = try crypto.key_encode.p256Pkcs8Pem(&secret, &priv_buf);
    var pub_buf: crypto.key_encode.SpkiPemBuffer = undefined;
    const pub_pem = try crypto.key_encode.p256SpkiPem(&public_key, &pub_buf);

    var serial: [12]u8 = undefined;
    crypto.entropy.fill(&serial);
    serial[0] &= 0x7f;
    serial[0] |= 0x01;

    const now = Io.Timestamp.now(io, .real).toSeconds();
    const template: x509.Template = .{
        .key = .{ .p256 = &secret },
        .serial = &serial,
        .not_before = now - day_seconds,
        .not_after = now + 10 * 365 * day_seconds,
        .common_name = opts.cn,
        .subject_alt_names = opts.sans,
        .purposes = .init(.{ .server_auth = true }),
        .kind = .ca,
    };
    const der_buf = try gpa.alloc(u8, x509.selfSignedDerLenMax(&template));
    const cert_der = try x509.selfSignedDer(&template, der_buf);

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
