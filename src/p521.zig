//! P-521 ECDSA, RFC 6979 nonces, and strict DER over the fastp engine.
//!
//! Zig's std has no P-521 curve, so the native backend uses fastp for the
//! group operations and this module for the scalar-width rules fastp leaves
//! to the caller.

const std = @import("std");
const crypto = std.crypto;
const mem = std.mem;
const testing = std.testing;

const stdx = @import("stdx");
const ct = stdx.ct;

const der_codec = @import("der.zig");
const DerReader = der_codec.Reader;
const ecdsa = @import("ecdsa.zig");
const entropy = @import("entropy.zig");
const fastp = @import("fastp.zig");

pub const NonceMode = ecdsa.NonceMode;

pub const scalar_length = 66;
pub const public_key_length = 133;
pub const shared_secret_length = 66;
pub const der_length_max = 141;

pub const Error = error{ BufferTooShort, InvalidPrivateKey, LibcryptoFailed };
pub const VerifyError = error{ InvalidEncoding, LibcryptoFailed, SignatureVerificationFailed };

const Sha512 = crypto.hash.sha2.Sha512;
const Prf = crypto.auth.hmac.Hmac(Sha512);

const order_be: [scalar_length]u8 = .{
    0x01, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff,
    0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff,
    0xff, 0xfa, 0x51, 0x86, 0x87, 0x83, 0xbf, 0x2f, 0x96, 0x6b, 0x7f, 0xcc, 0x01, 0x48, 0xf7, 0x09,
    0xa5, 0xd0, 0x3b, 0xb5, 0xc9, 0xb8, 0x89, 0x9c, 0x47, 0xae, 0xbb, 0x6f, 0xb7, 0x1e, 0x91, 0x38,
    0x64, 0x09,
};

/// Constant-time check for `1 <= bytes < n` (big-endian).
pub fn isValidScalarBe(bytes: *const [scalar_length]u8) bool {
    var borrow: u8 = 0;
    var i: usize = scalar_length;
    while (i > 0) {
        i -= 1;
        const diff = @as(i16, bytes[i]) - @as(i16, order_be[i]) - @as(i16, borrow);
        borrow = @intCast(ct.valueBarrier(@as(u16, @bitCast(diff)) >> 15));
    }
    const lt_order: u8 = borrow & 1;
    const non_zero: u8 = ct.isNonZero(bytes) & 1;
    return (lt_order & non_zero) != 0;
}

pub fn checkPoint(xy: *const [132]u8) error{LibcryptoFailed}!bool {
    if (comptime fastp.compiled) return fastp.p521CheckPoint(xy);
    return error.LibcryptoFailed;
}

pub fn publicFromSecret(secret: *const [scalar_length]u8) Error![public_key_length]u8 {
    if (!ct.declassifyValue(isValidScalarBe(secret))) return error.InvalidPrivateKey;
    if (comptime fastp.compiled) {
        if (!fastp.p521Available()) return error.LibcryptoFailed;
        var point: [public_key_length]u8 = undefined;
        point[0] = 0x04;
        const ok = fastp.p521PublicKey(secret, point[1..public_key_length]) catch
            return error.LibcryptoFailed;
        if (!ok) return error.LibcryptoFailed;
        return point;
    }
    return error.LibcryptoFailed;
}

fn wipe(value: anytype) void {
    crypto.secureZero(u8, mem.asBytes(value));
}

fn mac(out: *[Sha512.digest_length]u8, key: []const u8, parts: anytype) void {
    var h: Prf = .init(key);
    defer wipe(&h);
    inline for (parts) |part| h.update(part);
    h.final(out);
}

/// RFC 6979 §3.2 HMAC_DRBG state for qlen 521 and hlen 512. One candidate
/// takes two HMAC blocks because qlen exceeds hlen; bits2int shifts the
/// 1024-bit candidate right by 503.
const NonceGenerator = struct {
    k: [Sha512.digest_length]u8,
    v: [Sha512.digest_length]u8,

    fn init(
        secret_key: *const [scalar_length]u8,
        hash_octets: *const [scalar_length]u8,
        noise: ?*const [scalar_length]u8,
    ) NonceGenerator {
        var self: NonceGenerator = .{
            .k = @splat(0),
            .v = @splat(1),
        };
        self.rekey(0, secret_key, hash_octets, noise);
        self.rekey(1, secret_key, hash_octets, noise);
        return self;
    }

    fn rekey(
        self: *NonceGenerator,
        separator: u8,
        secret_key: *const [scalar_length]u8,
        hash_octets: *const [scalar_length]u8,
        noise: ?*const [scalar_length]u8,
    ) void {
        const additional: []const u8 = if (noise) |n| n else "";
        mac(&self.k, &self.k, .{
            &self.v,
            &[_]u8{separator},
            secret_key,
            hash_octets,
            additional,
        });
        mac(&self.v, &self.k, .{&self.v});
    }

    fn reject(self: *NonceGenerator) void {
        mac(&self.k, &self.k, .{ &self.v, &[_]u8{0} });
        mac(&self.v, &self.k, .{&self.v});
    }

    fn next(self: *NonceGenerator) [scalar_length]u8 {
        var t: [2 * Sha512.digest_length]u8 = undefined;
        defer wipe(&t);
        while (true) {
            mac(&self.v, &self.k, .{&self.v});
            @memcpy(t[0..Sha512.digest_length], &self.v);
            mac(&self.v, &self.k, .{&self.v});
            @memcpy(t[Sha512.digest_length..], &self.v);
            // bits2int(T): T has 1024 bits, qlen is 521, so shift the
            // leading 528 bits right by 7.
            var candidate: [scalar_length]u8 = undefined;
            var prev: u8 = 0;
            for (0..scalar_length) |i| {
                const cur = t[i];
                candidate[i] = ((prev & 0x7f) << 1) | (cur >> 7);
                prev = cur;
            }
            if (!ct.declassifyValue(isValidScalarBe(&candidate))) {
                wipe(&candidate);
                self.reject();
                continue;
            }
            const out = candidate;
            wipe(&candidate);
            return out;
        }
    }
};

fn integerBody(value: []const u8, out: *[67]u8) []const u8 {
    var start: usize = 0;
    while (start < value.len and value[start] == 0) start += 1;
    if (start == value.len) {
        out[0] = 0;
        return out[0..1];
    }
    var pos: usize = 0;
    if (value[start] & 0x80 != 0) {
        out[0] = 0;
        pos = 1;
    }
    const body = value[start..];
    @memcpy(out[pos..][0..body.len], body);
    return out[0 .. pos + body.len];
}

fn writeDer(r: *const [scalar_length]u8, s: *const [scalar_length]u8, out: []u8) Error![]const u8 {
    var r_body_buf: [67]u8 = undefined;
    var s_body_buf: [67]u8 = undefined;
    const r_body = integerBody(r, &r_body_buf);
    const s_body = integerBody(s, &s_body_buf);
    const content_len = 2 + r_body.len + 2 + s_body.len;
    const header_len: usize = if (content_len < 128) 2 else 3;
    const total = header_len + content_len;
    if (out.len < total) return error.BufferTooShort;

    var pos: usize = 0;
    out[pos] = 0x30;
    pos += 1;
    if (header_len == 2) {
        out[pos] = @intCast(content_len);
        pos += 1;
    } else {
        out[pos] = 0x81;
        out[pos + 1] = @intCast(content_len);
        pos += 2;
    }
    out[pos] = 0x02;
    out[pos + 1] = @intCast(r_body.len);
    pos += 2;
    @memcpy(out[pos..][0..r_body.len], r_body);
    pos += r_body.len;
    out[pos] = 0x02;
    out[pos + 1] = @intCast(s_body.len);
    pos += 2;
    @memcpy(out[pos..][0..s_body.len], s_body);
    pos += s_body.len;
    return out[0..pos];
}

fn parseDer(der: []const u8, r: *[scalar_length]u8, s: *[scalar_length]u8) VerifyError!void {
    var reader = DerReader.sequenceBody(der) catch return error.InvalidEncoding;
    const r_raw = reader.readPositiveInteger() catch return error.InvalidEncoding;
    const s_raw = reader.readPositiveInteger() catch return error.InvalidEncoding;
    if (!reader.done()) return error.InvalidEncoding;
    if (r_raw.len > scalar_length or s_raw.len > scalar_length)
        return error.InvalidEncoding;
    r.* = @splat(0);
    s.* = @splat(0);
    @memcpy(r[scalar_length - r_raw.len ..], r_raw);
    @memcpy(s[scalar_length - s_raw.len ..], s_raw);
}

/// Strict RFC 3279 DER check for a P-521 signature.
pub fn isCanonicalDer(der: []const u8) bool {
    var r: [scalar_length]u8 = undefined;
    var s: [scalar_length]u8 = undefined;
    parseDer(der, &r, &s) catch return false;
    return true;
}

/// Sign a message with a private scalar in [1, n-1].
pub fn sign(
    secret_key: *const [scalar_length]u8,
    msg: []const u8,
    out: []u8,
    nonce_mode: NonceMode,
) Error![]const u8 {
    if (!ct.declassifyValue(isValidScalarBe(secret_key))) return error.InvalidPrivateKey;
    if (comptime fastp.compiled) {
        if (!fastp.p521Available()) return error.LibcryptoFailed;
    } else return error.LibcryptoFailed;

    var digest: [Sha512.digest_length]u8 = undefined;
    Sha512.hash(msg, &digest, .{});
    var hash_octets: [scalar_length]u8 = @splat(0);
    @memcpy(hash_octets[scalar_length - digest.len ..], &digest);

    var noise: [scalar_length]u8 = @splat(0);
    defer wipe(&noise);
    const noise_arg: ?*const [scalar_length]u8 = switch (nonce_mode) {
        .deterministic => null,
        .random => blk: {
            entropy.fill(&noise);
            break :blk &noise;
        },
    };

    var generator: NonceGenerator = .init(secret_key, &hash_octets, noise_arg);
    defer wipe(&generator);
    while (true) {
        var k = generator.next();
        defer wipe(&k);
        var raw: [2 * scalar_length]u8 = undefined;
        if (comptime fastp.compiled) {
            const ok = ct.declassifyValue(fastp.p521Sign(secret_key, &k, &digest, &raw) catch
                return error.LibcryptoFailed);
            if (!ok) {
                generator.reject();
                continue;
            }
        } else unreachable;
        ct.declassify(&raw);
        return writeDer(raw[0..scalar_length], raw[scalar_length..], out);
    }
}

fn verifyPrehashed(
    xy: *const [132]u8,
    digest: *const [Sha512.digest_length]u8,
    encoded_signature: []const u8,
) VerifyError!void {
    const point_ok = checkPoint(xy) catch return error.LibcryptoFailed;
    if (!point_ok) return error.InvalidEncoding;
    var r: [scalar_length]u8 = undefined;
    var s: [scalar_length]u8 = undefined;
    try parseDer(encoded_signature, &r, &s);
    if (!isValidScalarBe(&r) or !isValidScalarBe(&s))
        return error.SignatureVerificationFailed;

    var is_zero = ct.isZero(digest.*);
    ct.declassify(&is_zero);
    if (is_zero != 0) return error.SignatureVerificationFailed;

    var raw_sig: [2 * scalar_length]u8 = undefined;
    @memcpy(raw_sig[0..scalar_length], &r);
    @memcpy(raw_sig[scalar_length..], &s);
    if (comptime fastp.compiled) {
        const ok = fastp.p521Verify(xy, digest, &raw_sig) catch
            return error.LibcryptoFailed;
        if (!ok) return error.SignatureVerificationFailed;
        return;
    }
    return error.LibcryptoFailed;
}

/// Verify a strict DER ECDSA signature over a SEC1 uncompressed P-521 key.
pub fn verify(
    public_key: []const u8,
    msg: []const u8,
    encoded_signature: []const u8,
) VerifyError!void {
    if (public_key.len != public_key_length or public_key[0] != 0x04)
        return error.InvalidEncoding;
    const xy: *const [132]u8 = @ptrCast(public_key.ptr + 1);
    var digest: [Sha512.digest_length]u8 = undefined;
    Sha512.hash(msg, &digest, .{});
    try verifyPrehashed(xy, &digest, encoded_signature);
}

test "P-521 scalar range checks" {
    var zero: [scalar_length]u8 = @splat(0);
    try testing.expect(!isValidScalarBe(&zero));
    zero[scalar_length - 1] = 1;
    try testing.expect(isValidScalarBe(&zero));

    var max: [scalar_length]u8 = @splat(0xff);
    try testing.expect(!isValidScalarBe(&max));
    max = order_be;
    try testing.expect(!isValidScalarBe(&max));
    max[scalar_length - 1] -= 1;
    try testing.expect(isValidScalarBe(&max));
}

test "P-521 DER encoding is strict and round-trips" {
    var r: [scalar_length]u8 = @splat(0);
    r[scalar_length - 1] = 0x80;
    var s: [scalar_length]u8 = @splat(0);
    s[scalar_length - 1] = 0x01;

    var out: [der_length_max]u8 = undefined;
    const der = try writeDer(&r, &s, &out);
    try testing.expectEqual(@as(usize, 9), der.len);
    var got_r: [scalar_length]u8 = undefined;
    var got_s: [scalar_length]u8 = undefined;
    try parseDer(der, &got_r, &got_s);
    try testing.expectEqualSlices(u8, &r, &got_r);
    try testing.expectEqualSlices(u8, &s, &got_s);

    const non_minimal = [_]u8{ 0x30, 0x07, 0x02, 0x02, 0x00, 0x01, 0x02, 0x01, 0x01 };
    try testing.expectError(
        error.InvalidEncoding,
        parseDer(&non_minimal, &got_r, &got_s),
    );
}

fn hexDigit(c: u8) u8 {
    return if (c >= '0' and c <= '9')
        c - '0'
    else if (c >= 'a' and c <= 'f')
        c - 'a' + 10
    else
        c - 'A' + 10;
}

fn hex(comptime encoded: []const u8) [encoded.len / 2]u8 {
    var out: [encoded.len / 2]u8 = undefined;
    for (0..out.len) |i| {
        out[i] = (hexDigit(encoded[i * 2]) << 4) | hexDigit(encoded[i * 2 + 1]);
    }
    return out;
}

test "P-521 RFC 6979 A.2.7 SHA-512 vector" {
    if (comptime !fastp.compiled) return error.SkipZigTest;
    const secret = hex("00fad06daa62ba3b25d2fb40133da757205de67f5bb0018fee8c86e1b68c7e75c" ++
        "aa896eb32f1f47c70855836a6d16fcc1466f6d8fbec67db89ec0c08b0e996b83538");
    const ux = hex("01894550d0785932e00eaa23b694f213f8c3121f86dc97a04e5a7167db4e5bcd3" ++
        "71123d46e45db6b5d5370a7f20fb633155d38ffa16d2bd761dcac474b9a2f5023a4");
    const uy = hex("00493101c962cd4d2fddf782285e64584139c2f91b47f87ff82354d6630f746a2" ++
        "8a0db25741b5b34a828008b22acc23f924faafbd4d33f81ea66956dfeaa2bfdfcf5");
    var expected_public: [public_key_length]u8 = undefined;
    expected_public[0] = 0x04;
    @memcpy(expected_public[1..67], &ux);
    @memcpy(expected_public[67..133], &uy);
    const public_key = try publicFromSecret(&secret);
    try testing.expectEqualSlices(u8, &expected_public, &public_key);

    const expected_r = hex("00c328fafcbd79dd77850370c46325d987cb525569fb63c5d3bc53950e6d4c5f1" ++
        "74e25a1ee9017b5d450606add152b534931d7d4e8455cc91f9b15bf05ec36e377fa");
    const expected_s = hex("00617cce7cf5064806c467f678d3b4080d6f1cc50af26ca209417308281b68af2" ++
        "82623eaa63e5b5c0723d8b8c37ff0777b1a20f8ccb1dccc43997f1ee0e44da4a67a");
    var out: [der_length_max]u8 = undefined;
    const der = try sign(&secret, "sample", &out, .deterministic);
    var r: [scalar_length]u8 = undefined;
    var s: [scalar_length]u8 = undefined;
    try parseDer(der, &r, &s);
    try testing.expectEqualSlices(u8, &expected_r, &r);
    try testing.expectEqualSlices(u8, &expected_s, &s);
    try verify(&public_key, "sample", der);
    try testing.expectError(error.SignatureVerificationFailed, verify(&public_key, "wrong", der));

    var bad_r: [scalar_length]u8 = @splat(0);
    var bad_s = expected_s;
    var bad_out: [der_length_max]u8 = undefined;
    const bad_der = try writeDer(&bad_r, &bad_s, &bad_out);
    try testing.expectError(
        error.SignatureVerificationFailed,
        verify(&public_key, "sample", bad_der),
    );
    bad_r = expected_r;
    bad_s = order_be;
    const range_der = try writeDer(&bad_r, &bad_s, &bad_out);
    try testing.expectError(
        error.SignatureVerificationFailed,
        verify(&public_key, "sample", range_der),
    );
}

test "P-521 Wycheproof verification vector" {
    if (comptime !fastp.compiled) return error.SkipZigTest;
    const xy = hex("005c6457ec088d532f482093965ae53ccd07e556ed59e2af945cd8c7a95c1c644f8a" ++
        "56a8a8a3cd77392ddd861e8a924dac99c69069093bd52a52fa6c56004a0745080078" ++
        "78d6d42e4b4dd1e9c0696cb3e19f63033c3db4e60d473259b3ebe079aaf0a986ee61" ++
        "77f8217a78c68b813f7e149a4e56fd9562c07fed3d895942d7d101cb83f6");
    const digest = hex("43f800fbeaf9238c58af795bcdad04bc49cd850c394d3382953356b023210281" ++
        "757b30e19218a37cbd612086fbc158caa8b4e1acb2ec00837e5d941f342fb3cc");
    const raw_sig = hex("004e4223ee43e8cb89de3b1339ffc279e582f82c7ab0f71bbde43dbe374ac75f" ++
        "fbef29acdf8e70750b9a04f66fda48351de7bbfd515720b0ec5cd736f9b73bdf8645" ++
        "01d74a2f6d95be8d4cb64f02d16d6b785a1246b4ebd206dc596818bb953253245f5a" ++
        "27a24a1aae1e218fdccd8cd7d4990b666d4bf4902b84fdad123f941fe906d948");

    var der_buf: [der_length_max]u8 = undefined;
    const der = try writeDer(raw_sig[0..66], raw_sig[66..132], &der_buf);
    try verifyPrehashed(&xy, &digest, der);

    const bad = hex("01b1bddc11bc17347621c4ecc6003d861a7d07d3854f08e4421bc241c8b538a0" ++
        "040b27d9a7f54eba8ad17ad5916eaed487e87fb8786168eb5b51e438bd675558ddc4" ++
        "0028b5d0926a4172b349b0fd2e929487a5edb94b142df923a697e7446acdacdba0a0" ++
        "29e43d69111174dba2fe747122709a69ce69d5285e174a01a93022fea8318ac1");
    var bad_der_buf: [der_length_max]u8 = undefined;
    const bad_der = try writeDer(bad[0..66], bad[66..132], &bad_der_buf);
    try testing.expectError(
        error.SignatureVerificationFailed,
        verifyPrehashed(&xy, &digest, bad_der),
    );
}
