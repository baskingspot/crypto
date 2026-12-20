const std = @import("std");
const testing = std.testing;

const crypto = @import("crypto");

test "seal and open an age mlkem768x25519 recipient" {
    const suite = crypto.hpke.Suite.mlkem768x25519;
    const identity: [32]u8 = @splat(0x42);
    var public_buf: [crypto.hpke.max_public_key_len]u8 = undefined;
    const recipient = try crypto.hpke.kem.publicFromSecret(
        suite,
        &identity,
        &public_buf,
    );

    const file_key: [16]u8 = .{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15 };
    const info = "age-encryption.org/mlkem768x25519";
    var enc_buf: [crypto.hpke.max_enc_len]u8 = undefined;
    var ct_buf: [16 + crypto.hpke.tag_len]u8 = undefined;
    const sealed = try crypto.hpke.sealBase(
        suite,
        recipient,
        info,
        "",
        &file_key,
        &enc_buf,
        &ct_buf,
    );

    var opened_buf: [16]u8 = undefined;
    const opened = try crypto.hpke.openBase(
        suite,
        &identity,
        sealed.enc,
        info,
        "",
        sealed.ciphertext,
        &opened_buf,
    );
    try testing.expectEqualSlices(u8, &file_key, opened);
}
