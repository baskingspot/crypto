//! Ed25519 to Curve25519 (X25519) key conversion.
//!
//! The public conversion decodes the compressed Edwards point, rejects
//! non-canonical encodings and points not on the curve, and maps it to the
//! Montgomery u-coordinate with `u = (1 + y) / (1 - y)`. Canonical low-order
//! points are mapped like any other point: the identity maps to all-zero u,
//! matching Go's `filippo.io/edwards25519` `BytesMontgomery`. Callers that
//! need a usable X25519 key must reject low-order results when they derive a
//! shared secret, which `crypto.x25519` already does.
//!
//! The secret conversion hashes the 32-byte Ed25519 seed with SHA-512 and
//! clamps the first 32 bytes, as age does for `ssh-ed25519` identities.

const std = @import("std");
const crypto = std.crypto;
const Ed = crypto.ecc.Edwards25519;
const Fe = Ed.Fe;
const Scalar = Ed.scalar;
const Sha512 = crypto.hash.sha2.Sha512;
const testing = std.testing;

/// Errors from `publicKeyToCurve25519`.
pub const PublicKeyError = error{ NonCanonical, InvalidEncoding };

/// Convert a compressed Ed25519 public key to its Curve25519 u-coordinate.
///
/// Rejects a non-canonical `y` encoding or a point that is not on the curve.
/// Canonical low-order points are converted, not rejected.
pub fn publicKeyToCurve25519(public_key: [32]u8) PublicKeyError![32]u8 {
    try Ed.rejectNonCanonical(public_key);
    const point = Ed.fromBytes(public_key) catch return error.InvalidEncoding;
    // The birational map collapses v and -v, which is why the x-coordinate is
    // not needed after decoding. Inverting zero yields zero, so the identity
    // y = 1 maps to u = 0 like X25519.
    const one = Fe.one;
    const py = point.y.mul(point.z.invert());
    const u = one.add(py).mul(one.sub(py).invert());
    return u.toBytes();
}

/// Convert an Ed25519 seed to the clamped Curve25519 scalar.
///
/// The scalar is SHA-512(seed)[0..32] with the RFC 7748 clamping bits applied.
pub fn secretKeyToCurve25519(seed: [32]u8) [32]u8 {
    var digest: [Sha512.digest_length]u8 = undefined;
    defer crypto.secureZero(u8, &digest);
    Sha512.hash(&seed, &digest, .{});
    var scalar = digest[0..32].*;
    Scalar.clamp(&scalar);
    return scalar;
}

fn hex(comptime input: []const u8) [input.len / 2]u8 {
    @setEvalBranchQuota(2 * input.len + 1_000);
    const output = comptime blk: {
        if (input.len % 2 != 0) @compileError("hex input must have even length");
        var decoded: [input.len / 2]u8 = undefined;
        for (0..decoded.len) |i| {
            const high = std.fmt.charToDigit(input[2 * i], 16) catch @compileError("invalid hex");
            const low = std.fmt.charToDigit(
                input[2 * i + 1],
                16,
            ) catch @compileError("invalid hex");
            decoded[i] = high * 16 + low;
        }
        break :blk decoded;
    };
    return output;
}

test "Ed25519 public key to Curve25519 matches independent vectors" {
    const Vectors = struct {
        seed: []const u8,
        public_key: []const u8,
        scalar: []const u8,
        curve25519: []const u8,
    };
    const vectors = [_]Vectors{
        .{
            .seed = "9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60",
            .public_key = "d75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a",
            .scalar = "307c83864f2833cb427a2ef1c00a013cfdff2768d980c0a3a520f006904de94f",
            .curve25519 = "d85e07ec22b0ad881537c2f44d662d1a143cf830c57aca4305d85c7a90f6b62e",
        },
        .{
            .seed = "4ccd089b28ff96da9db6c346ec114e0f5b8a319f35aba624da8cf6ed4fb8a6fb",
            .public_key = "3d4017c3e843895a92b70aa74d1b7ebc9c982ccf2ec4968cc0cd55f12af4660c",
            .scalar = "68bd9ed75882d52815a97585caf4790a7f6c6b3b7f821c5e259a24b02e502e51",
            .curve25519 = "25c704c594b88afc00a76b69d1ed2b984d7e22550f3ed0802d04fbcd07d38d47",
        },
        .{
            .seed = "c5aa8df43f9f837bedb7442f31dcb7b166d38535076f094b85ce3a2e0b4458f7",
            .public_key = "fc51cd8e6218a1a38da47ed00230f0580816ed13ba3303ac5deb911548908025",
            .scalar = "909a8b755ed902849023a55b15c23d11ba4d7f4ec5c2f51b1325a181991ea95c",
            .curve25519 = "cbb22fc9f790bd3eba9b84680c157ca4950a9894362601701f89c3c4d9fda23a",
        },
        .{
            .seed = "833fe62409237b9d62ec77587520911e9a759cec1d19755b7da901b96dca3d42",
            .public_key = "ec172b93ad5e563bf4932c70e1245034c35467ef2efd4d64ebf819683467e2bf",
            .scalar = "30ddce4f59e04bec0b5713f19b07a09272d8dbd65da8a5f41a8f52c77241b645",
            .curve25519 = "d5948dca7a9ad7175303dc6881c34aa7881fb946ee34dfd8fab126ed6db8da69",
        },
    };
    inline for (vectors) |vector| {
        const seed = hex(vector.seed);
        const public_key = hex(vector.public_key);
        try testing.expectEqualSlices(u8, &hex(vector.scalar), &secretKeyToCurve25519(seed));
        try testing.expectEqualSlices(
            u8,
            &hex(vector.curve25519),
            &try publicKeyToCurve25519(public_key),
        );
    }
}

test "Ed25519 to Curve25519 converts canonical small-order points" {
    const Cases = struct { edwards: []const u8, curve25519: []const u8 };
    // Canonical encodings of the order-4, identity, order-8, and order-2
    // points, including both x signs where the encodings differ.
    const cases = [_]Cases{
        .{
            .edwards = "0000000000000000000000000000000000000000000000000000000000000000",
            .curve25519 = "0100000000000000000000000000000000000000000000000000000000000000",
        },
        .{
            .edwards = "0100000000000000000000000000000000000000000000000000000000000000",
            .curve25519 = "0000000000000000000000000000000000000000000000000000000000000000",
        },
        .{
            .edwards = "ecffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f",
            .curve25519 = "0000000000000000000000000000000000000000000000000000000000000000",
        },
        .{
            .edwards = "26e8958fc2b227b045c3f489f2ef98f0d5dfac05d3c63339b13802886d53fc05",
            .curve25519 = "5f9c95bca3508c24b1d0b1559c83ef5b04445cc4581c8e86d8224eddd09f1157",
        },
        .{
            .edwards = "26e8958fc2b227b045c3f489f2ef98f0d5dfac05d3c63339b13802886d53fc85",
            .curve25519 = "5f9c95bca3508c24b1d0b1559c83ef5b04445cc4581c8e86d8224eddd09f1157",
        },
        .{
            .edwards = "c7176a703d4dd84fba3c0b760d10670f2a2053fa2c39ccc64ec7fd7792ac037a",
            .curve25519 = "e0eb7a7c3b41b8ae1656e3faf19fc46ada098deb9c32b1fd866205165f49b800",
        },
        .{
            .edwards = "c7176a703d4dd84fba3c0b760d10670f2a2053fa2c39ccc64ec7fd7792ac03fa",
            .curve25519 = "e0eb7a7c3b41b8ae1656e3faf19fc46ada098deb9c32b1fd866205165f49b800",
        },
    };
    inline for (cases) |case| {
        try testing.expectEqualSlices(
            u8,
            &hex(case.curve25519),
            &try publicKeyToCurve25519(hex(case.edwards)),
        );
    }
}

test "Ed25519 to Curve25519 rejects non-canonical and invalid encodings" {
    // p and p + 1 are unreduced field encodings.
    try testing.expectError(
        error.NonCanonical,
        publicKeyToCurve25519(hex(
            "edffffffffffffffffffffffffffffff" ++
                "ffffffffffffffffffffffffffffff7f",
        )),
    );
    try testing.expectError(
        error.NonCanonical,
        publicKeyToCurve25519(hex(
            "eeffffffffffffffffffffffffffffff" ++
                "ffffffffffffffffffffffffffffff7f",
        )),
    );
    // y = 2 and y = 7 are not on the curve.
    try testing.expectError(
        error.InvalidEncoding,
        publicKeyToCurve25519(hex(
            "02000000000000000000000000000000" ++
                "00000000000000000000000000000000",
        )),
    );
    try testing.expectError(
        error.InvalidEncoding,
        publicKeyToCurve25519(hex(
            "07000000000000000000000000000000" ++
                "00000000000000000000000000000000",
        )),
    );
    // x = 0 with the sign bit set is not a canonical encoding.
    try testing.expectError(
        error.InvalidEncoding,
        publicKeyToCurve25519(hex(
            "01000000000000000000000000000000" ++
                "00000000000000000000000000000080",
        )),
    );
    try testing.expectError(
        error.InvalidEncoding,
        publicKeyToCurve25519(hex(
            "ecffffffffffffffffffffffffffffff" ++
                "ffffffffffffffffffffffffffffffff",
        )),
    );
}

test "Ed25519 to Curve25519 key pair stays consistent with X25519" {
    var seed: [32]u8 = @splat(0x42);
    for (0..16) |_| {
        const key_pair = try crypto.sign.Ed25519.KeyPair.generateDeterministic(seed);
        const public_key = key_pair.public_key.toBytes();
        const scalar = secretKeyToCurve25519(seed);
        const from_secret = crypto.dh.X25519.recoverPublicKey(scalar);
        const from_public = try publicKeyToCurve25519(public_key);
        try testing.expectEqualSlices(u8, &from_secret, &from_public);
        try testing.expectEqualSlices(
            u8,
            &try crypto.dh.X25519.publicKeyFromEd25519(key_pair.public_key),
            &from_public,
        );
        var digest: [Sha512.digest_length]u8 = undefined;
        Sha512.hash(&seed, &digest, .{});
        seed = digest[0..32].*;
    }
}
