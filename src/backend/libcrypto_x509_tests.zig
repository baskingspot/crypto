//! `x509.selfSignedDer` checked by the linked libcrypto's X.509 parser and
//! path verifier, for both TLS authentication purposes.

const std = @import("std");
const testing = std.testing;

const backend = @import("../backend.zig");
const c_openssl = @import("../c_openssl.zig");
const c = c_openssl.openssl;
const x509 = @import("../x509.zig");

const scalar: backend.p256.Scalar = @splat(0x21);
const seed: backend.sign.Ed25519Seed = @splat(0x42);
/// 2026-01-01T00:00:00Z.
const not_before = 1_767_225_600;

const Expected = union(enum) {
    purpose: c_int,
    host: []const u8,
    ip: []const u8,
};

const Trust = enum {
    /// The stored certificate is trusted as it stands (pinning).
    pinned,
    /// The stored certificate must work as a root that issued itself.
    root,
};

/// Verify `cert` with itself as the only trust anchor, at a time inside its
/// validity, against one more requirement.
fn verifies(cert: *c.X509, trust: Trust, expected: Expected) !bool {
    const store = c.X509_STORE_new() orelse return error.LibcryptoFailed;
    defer c.X509_STORE_free(store);
    if (c.X509_STORE_add_cert(store, cert) != 1) return error.LibcryptoFailed;
    const ctx = c.X509_STORE_CTX_new() orelse return error.LibcryptoFailed;
    defer c.X509_STORE_CTX_free(ctx);
    if (c.X509_STORE_CTX_init(ctx, store, cert, null) != 1) return error.LibcryptoFailed;

    const param = c.X509_STORE_CTX_get0_param(ctx) orelse return error.LibcryptoFailed;
    c.X509_VERIFY_PARAM_set_time(param, not_before + 1);
    var flags: c_ulong = c.X509_V_FLAG_CHECK_SS_SIGNATURE;
    if (trust == .pinned) flags |= c.X509_V_FLAG_PARTIAL_CHAIN;
    if (c.X509_VERIFY_PARAM_set_flags(param, flags) != 1)
        return error.LibcryptoFailed;
    switch (expected) {
        .purpose => |purpose| if (c.X509_STORE_CTX_set_purpose(ctx, purpose) != 1)
            return error.LibcryptoFailed,
        .host => |name| if (c.X509_VERIFY_PARAM_set1_host(param, name.ptr, name.len) != 1)
            return error.LibcryptoFailed,
        .ip => |bytes| if (c.X509_VERIFY_PARAM_set1_ip(param, bytes.ptr, bytes.len) != 1)
            return error.LibcryptoFailed,
    }
    return c.X509_verify_cert(ctx) == 1;
}

fn parse(der: []const u8) !*c.X509 {
    var ptr: ?[*]const u8 = der.ptr;
    const cert = c.d2i_X509(null, &ptr, @intCast(der.len)) orelse return error.LibcryptoFailed;
    errdefer c.X509_free(cert);
    if (ptr.? != der.ptr + der.len) return error.TrailingBytes;
    return cert;
}

fn verifiesSignature(cert: *c.X509) !bool {
    const public_key = c.X509_get_pubkey(cert) orelse return error.LibcryptoFailed;
    defer c.EVP_PKEY_free(public_key);
    return c.X509_verify(cert, public_key) == 1;
}

test "libcrypto x509: parses, verifies, and authenticates both TLS roles" {
    _ = c.ERR_set_mark();
    defer _ = c.ERR_pop_to_mark();

    const keys = [_]x509.Key{ .{ .p256 = &scalar }, .{ .ed25519 = &seed } };
    for (keys) |key| {
        if (key == .ed25519 and !backend.supportsScheme(.ed25519)) continue;
        for ([_]x509.Kind{ .end_entity, .ca }) |kind| {
            var out: [2048]u8 = undefined;
            const der = try x509.selfSignedDer(&.{
                .key = key,
                .serial = &.{0x80},
                .not_before = not_before,
                .not_after = x509.time_max,
                .common_name = "device",
                .subject_alt_names = &.{ .{ .dns = "example.com" }, .{ .ip4 = .{ 127, 0, 0, 1 } } },
                .purposes = .full,
                .kind = kind,
            }, &out);
            const cert = try parse(der);
            defer c.X509_free(cert);

            try testing.expect(try verifiesSignature(cert));
            for ([_]c_int{ c.X509_PURPOSE_SSL_CLIENT, c.X509_PURPOSE_SSL_SERVER }) |purpose| {
                try testing.expect(try verifies(cert, .pinned, .{ .purpose = purpose }));
            }
            try testing.expect(try verifies(cert, .pinned, .{ .host = "example.com" }));
            try testing.expect(!try verifies(cert, .pinned, .{ .host = "other.example" }));
            try testing.expect(try verifies(cert, .pinned, .{ .ip = &.{ 127, 0, 0, 1 } }));
            try testing.expect(!try verifies(cert, .pinned, .{ .ip = &.{ 127, 0, 0, 2 } }));

            // The signature covers the common name.
            const at = std.mem.find(u8, der, "device").?;
            der[at] = 'D';
            const tampered = try parse(der);
            defer c.X509_free(tampered);
            try testing.expect(!try verifiesSignature(tampered));
        }
    }
}

test "libcrypto x509: only a CA certificate is a root on every family" {
    _ = c.ERR_set_mark();
    defer _ = c.ERR_pop_to_mark();

    var template: x509.Template = .{
        .key = .{ .p256 = &scalar },
        .serial = &.{1},
        .not_before = not_before,
        .not_after = x509.time_max,
        .common_name = "server",
        .kind = .ca,
    };
    var out: [2048]u8 = undefined;
    const server: Expected = .{ .purpose = c.X509_PURPOSE_SSL_SERVER };
    const ca = try parse(try x509.selfSignedDer(&template, &out));
    defer c.X509_free(ca);
    try testing.expect(try verifies(ca, .root, server));

    // AWS-LC and BoringSSL do not take a certificate without keyCertSign as
    // its own issuer. OpenSSL does.
    template.kind = .end_entity;
    const leaf = try parse(try x509.selfSignedDer(&template, &out));
    defer c.X509_free(leaf);
    try testing.expectEqual(!c_openssl.is_boringssl_family, try verifies(leaf, .root, server));
}

test "libcrypto x509: a server-only certificate cannot authenticate a client" {
    _ = c.ERR_set_mark();
    defer _ = c.ERR_pop_to_mark();

    var out: [2048]u8 = undefined;
    const cert = try parse(try x509.selfSignedDer(&.{
        .key = .{ .p256 = &scalar },
        .serial = &.{1},
        .not_before = not_before,
        .not_after = x509.time_max,
        .common_name = "server",
        .purposes = .init(.{ .server_auth = true }),
    }, &out));
    defer c.X509_free(cert);
    try testing.expect(try verifies(cert, .pinned, .{ .purpose = c.X509_PURPOSE_SSL_SERVER }));
    try testing.expect(!try verifies(cert, .pinned, .{ .purpose = c.X509_PURPOSE_SSL_CLIENT }));
}
