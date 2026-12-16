const std = @import("std");
const testing = std.testing;

const crypto = @import("crypto");

test "encapsulate and decapsulate with ML-KEM-768" {
    const set = crypto.ParameterSet.mlkem768;
    var key = try crypto.kem.kemKeygen(set);
    defer crypto.kem.freeKey(&key);

    var public_buf: crypto.kem.PublicKeyBuffer = undefined;
    const public_bytes = try crypto.kem.kemPublic(&key, &public_buf);

    var peer = try crypto.kem.kemLoadPublic(set, public_bytes);
    defer crypto.kem.freeKey(&peer);

    var ciphertext_buf: crypto.kem.CiphertextBuffer = undefined;
    var secret_buf: crypto.kem.SharedSecret = undefined;
    const encapsulated = try crypto.kem.kemEncapsulate(
        set,
        &peer,
        &ciphertext_buf,
        &secret_buf,
    );

    var opened_buf: crypto.kem.SharedSecret = undefined;
    const opened = try crypto.kem.kemDecapsulate(set, &key, encapsulated.ciphertext, &opened_buf);
    try testing.expectEqualSlices(u8, encapsulated.secret, opened);
}
