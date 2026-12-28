const std = @import("std");
const testing = std.testing;

const crypto = @import("crypto");

test "self-signed certificate for a device identity" {
    // Generate these once and store them with the certificate.
    var seed: crypto.sign.Ed25519Seed = undefined;
    crypto.entropy.fill(&seed);
    var serial: [16]u8 = undefined;
    crypto.entropy.fill(&serial);
    serial[0] &= 0x7f;

    var buf: [2048]u8 = undefined;
    const der = try crypto.x509.selfSignedDer(&.{
        .key = .{ .ed25519 = &seed },
        .serial = &serial,
        .not_before = 1_767_225_600, // 2026-01-01T00:00:00Z
        .not_after = crypto.x509.time_max, // no expiration date
        .common_name = "syncthing",
        .subject_alt_names = &.{.{ .dns = "syncthing" }},
        .purposes = .init(.{ .server_auth = true, .client_auth = true }),
    }, &buf);

    var fingerprint: [32]u8 = undefined;
    std.crypto.hash.sha2.Sha256.hash(der, &fingerprint, .{});

    var key = try crypto.sign.privateKeyFromEd25519Seed(&seed);
    defer crypto.sign.freeKey(&key);
    try testing.expect(try crypto.sign.privateKeyPairsWithCertificate(&key, der));
}
