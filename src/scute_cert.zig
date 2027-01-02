//! Local test certificates. Scute owns the clock, fresh keys, and files.
//! `crypto.x509` owns the issuer checks and the DER for all three commands.

const std = @import("std");
const secureZero = std.crypto.secureZero;
const Io = std.Io;
const mem = std.mem;
const Allocator = mem.Allocator;

const crypto = @import("crypto");
const encode = crypto.key_encode;
const x509 = crypto.x509;
const stdx = @import("stdx");
const out = stdx.stdio.out;

const files = @import("scute_files.zig");

const day_seconds: i64 = 24 * 60 * 60;
const default_sans = [_]x509.San{ .{ .dns = "localhost" }, .{ .ip4 = .{ 127, 0, 0, 1 } } };

pub const Mode = union(enum) {
    /// Only the original command supports --force.
    @"self-signed": bool,
    ca,
    sign: struct {
        ca: []const u8,
        ca_key: []const u8,
        purpose: x509.Purpose,
    },

    pub fn defaultName(mode: *const Mode) []const u8 {
        return switch (mode.*) {
            .@"self-signed" => "localhost",
            .ca => "scute test CA",
            .sign => |issuer| switch (issuer.purpose) {
                .server_auth => "localhost",
                .client_auth => "client",
            },
        };
    }
};

pub const Options = struct {
    mode: Mode,
    cn: []const u8,
    sans: []const x509.San,
    prefix: []const u8,
};

pub fn parseSan(text: []const u8) error{InvalidSan}!x509.San {
    if (mem.startsWith(u8, text, "dns:")) {
        const name = text["dns:".len..];
        if (!x509.isValidDnsName(name)) return error.InvalidSan;
        return .{ .dns = name };
    }
    if (mem.startsWith(u8, text, "uri:")) {
        const uri = text["uri:".len..];
        if (!x509.isValidUri(uri)) return error.InvalidSan;
        return .{ .uri = uri };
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

pub fn generate(arena: Allocator, io: Io, opts: *const Options) !void {
    switch (opts.mode) {
        .@"self-signed" => try generateFor(crypto.p256, arena, io, opts),
        .ca, .sign => try generateFor(crypto.p384, arena, io, opts),
    }
}

fn generateFor(comptime Curve: type, arena: Allocator, io: Io, opts: *const Options) !void {
    var secret: Curve.Scalar = undefined;
    defer secureZero(u8, &secret);
    var key = for (0..128) |_| {
        crypto.entropy.fill(&secret);
        break Curve.privateKeyFromSecret(&secret) catch |err| switch (err) {
            error.IdentityElement => continue,
            error.LibcryptoFailed => return err,
        };
    } else return error.KeyGenerationFailed;
    defer Curve.freeKey(&key);
    const public = try Curve.rawPublicKeyFromPrivate(&key);

    var serial: [12]u8 = undefined;
    crypto.entropy.fill(&serial);
    serial[0] &= 0x7f;
    serial[0] |= 0x01;
    const now = Io.Timestamp.now(io, .real).toSeconds();
    const cert_der = if (Curve == crypto.p384 and opts.mode == .sign)
        try issueLeaf(arena, io, opts, &public, &serial, now)
    else blk: {
        const template: x509.Template = .{
            .key = if (Curve == crypto.p256) .{ .p256 = &secret } else .{ .p384 = &secret },
            .serial = &serial,
            .not_before = now - day_seconds,
            .not_after = now + 10 * 365 * day_seconds,
            .common_name = opts.cn,
            .subject_alt_names = if (Curve == crypto.p256 and opts.sans.len == 0)
                &default_sans
            else
                opts.sans,
            .purposes = if (Curve == crypto.p256) .initOne(.server_auth) else .empty,
            .kind = .ca,
        };
        const buf = try arena.alloc(u8, x509.selfSignedDerLenMax(&template));
        break :blk try x509.selfSignedDer(&template, buf);
    };

    var priv_buf: encode.Pkcs8PemBuffer = undefined;
    defer secureZero(u8, &priv_buf);
    var pub_buf: encode.SpkiPemBuffer = undefined;
    const priv_pem = if (Curve == crypto.p256)
        try encode.p256Pkcs8Pem(&secret, &priv_buf)
    else
        try encode.p384Pkcs8Pem(&secret, &priv_buf);
    const pub_pem = if (Curve == crypto.p256)
        try encode.p256SpkiPem(&public, &pub_buf)
    else
        try encode.p384SpkiPem(&public, &pub_buf);
    try writeFiles(arena, io, opts, priv_pem, pub_pem, cert_der);
}

fn issueLeaf(
    arena: Allocator,
    io: Io,
    opts: *const Options,
    public: *const crypto.p384.PublicKey,
    serial: []const u8,
    now: i64,
) ![]const u8 {
    const issuer = &opts.mode.sign;
    const dir = Io.Dir.cwd();
    // Both the PEM and DER from `cert ca` fit. A full buffer can mean truncation.
    var cert_buf: [2048]u8 = undefined;
    const cert = try dir.readFile(io, issuer.ca, &cert_buf);
    if (cert.len == cert_buf.len) return error.InvalidIssuer;
    var der_buf: [1024]u8 = undefined;
    const cert_der = try certificateDer(cert, &der_buf);

    var key_buf: [encode.max_pkcs8_pem_len + 1]u8 = undefined;
    defer secureZero(u8, &key_buf);
    const pem = try dir.readFile(io, issuer.ca_key, &key_buf);
    if (pem.len == key_buf.len) return error.InvalidPrivateKey;
    var ca_key = try crypto.sign.privateKeyFromPem(pem);
    defer crypto.sign.freeKey(&ca_key);

    const leaf: x509.Leaf = .{
        .public_key = public,
        .serial = serial,
        .not_before = now,
        .not_after = now + 365 * day_seconds,
        .common_name = opts.cn,
        .subject_alt_names = opts.sans,
        .purpose = issuer.purpose,
    };
    const buf = try arena.alloc(u8, x509.issueDerLenMax(&leaf));
    return x509.issueDer(&.{ .certificate_der = cert_der, .key = &ca_key }, &leaf, buf);
}

/// Accept one exact DER object or one CERTIFICATE block, never a bundle.
fn certificateDer(input: []const u8, buf: []u8) ![]const u8 {
    if (input.len != 0 and input[0] == 0x30) return input;
    const begin = "-----BEGIN CERTIFICATE-----";
    const end = "-----END CERTIFICATE-----";
    const pem = mem.trim(u8, input, &std.ascii.whitespace);
    if (pem.len < begin.len + end.len) return error.InvalidIssuer;
    if (!mem.startsWith(u8, pem, begin) or !mem.endsWith(u8, pem, end))
        return error.InvalidIssuer;
    const decoder = std.base64.standard.decoderWithIgnore("\r\n");
    const len = decoder.decode(buf, pem[begin.len .. pem.len - end.len]) catch
        return error.InvalidIssuer;
    return buf[0..len];
}

fn writeFiles(
    arena: Allocator,
    io: Io,
    opts: *const Options,
    priv_pem: []const u8,
    pub_pem: []const u8,
    cert_der: []const u8,
) !void {
    const prefix = opts.prefix;
    const pem_len = encode.pemEncodedLen("CERTIFICATE", cert_der.len);
    const cert_pem = try encode.encodePem("CERTIFICATE", cert_der, try arena.alloc(u8, pem_len));
    const key_path = try arena.print("{s}.key", .{prefix});
    const pub_path = try arena.print("{s}.pub", .{prefix});
    const crt_path = try arena.print("{s}.crt", .{prefix});
    const der_path = try arena.print("{s}.crt.der", .{prefix});

    // A leaf prefix must not overwrite any CA file. Only remove files that
    // this command created exclusively, never an old self-signed output.
    const exclusive = opts.mode != .@"self-signed";
    const force = !exclusive and opts.mode.@"self-signed";
    const dir = Io.Dir.cwd();
    try files.writeSecret(io, key_path, priv_pem, force);
    errdefer if (exclusive) dir.deleteFile(io, key_path) catch {};
    try writeFile(io, pub_path, pub_pem, exclusive);
    errdefer if (exclusive) dir.deleteFile(io, pub_path) catch {};
    try writeFile(io, crt_path, cert_pem, exclusive);
    errdefer if (exclusive) dir.deleteFile(io, crt_path) catch {};
    try writeFile(io, der_path, cert_der, exclusive);
    out.print("wrote {s}, {s}, {s}, and {s}\n", .{ key_path, pub_path, crt_path, der_path });
}

fn writeFile(io: Io, path: []const u8, data: []const u8, exclusive: bool) !void {
    const dir = Io.Dir.cwd();
    const file = try dir.createFile(io, path, .{ .exclusive = exclusive });
    errdefer if (exclusive) dir.deleteFile(io, path) catch {};
    defer file.close(io);
    try file.writeStreamingAll(io, data);
}
