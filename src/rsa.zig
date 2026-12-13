//! RSA signature primitives for 2048-, 3072-, and 4096-bit moduli.
//!
//! Verification uses the variable-time public exponent operation. Signing is a
//! separate path: fixed-width secret exponentiation and multiplicative RSA
//! blinding protect the private operation. No operation allocates.
const std = @import("std");
const crypto = std.crypto;
const sha512 = @import("sha512_armv8.zig");
const mem = std.mem;
const assert = std.debug.assert;

const entropy = @import("entropy.zig");

pub const min_modulus_bits = 2048;
pub const max_modulus_bits = 4096;
pub const max_modulus_len = max_modulus_bits / 8;

const Uint = crypto.ff.Uint(max_modulus_bits);
const WideUint = crypto.ff.Uint(2 * max_modulus_bits);
const Modulus = crypto.ff.Modulus(max_modulus_bits);
const Fe = Modulus.Fe;

pub const KeyError = error{
    InvalidEncoding,
    InvalidPublicKey,
    InvalidPrivateKey,
    UnsupportedModulusLength,
};

pub const VerifyError = error{
    InvalidEncoding,
    SignatureVerificationFailed,
};

pub const SignError = error{
    BufferTooShort,
    SigningFailed,
};

const DerElement = crypto.Certificate.der.Element;
const DerTag = crypto.Certificate.der.Tag;

const DerReader = struct {
    bytes: []const u8,
    index: u32 = 0,

    fn next(self: *DerReader) KeyError!DerElement {
        const start: usize = self.index;
        if (start + 2 > self.bytes.len) return error.InvalidEncoding;
        const length_byte = self.bytes[start + 1];
        const long_length: usize = if (length_byte & 0x80 != 0) length_byte & 0x7f else 0;
        if (length_byte & 0x80 != 0 and long_length == 0) return error.InvalidEncoding;
        if (long_length > 4 or start + 2 + long_length > self.bytes.len)
            return error.InvalidEncoding;

        var declared: u64 = length_byte;
        if (long_length != 0) {
            declared = 0;
            for (self.bytes[start + 2 .. start + 2 + long_length]) |byte|
                declared = (declared << 8) | byte;
            if (declared < 128 or self.bytes[start + 2] == 0)
                return error.InvalidEncoding;
        }

        const content_start = start + 2 + long_length;
        if (declared > self.bytes.len - content_start) return error.InvalidEncoding;

        const element = DerElement.parse(self.bytes, self.index) catch
            return error.InvalidEncoding;
        if (element.slice.start != content_start or
            element.slice.end != content_start + declared)
            return error.InvalidEncoding;

        self.index = element.slice.end;
        return element;
    }

    fn read(self: *DerReader, tag: DerTag) KeyError!DerElement {
        const element = try self.next();
        const expected_pc: crypto.Certificate.der.PC = if (tag == .sequence)
            .constructed
        else
            .primitive;
        if (element.identifier.class != .universal or
            element.identifier.pc != expected_pc or
            element.identifier.tag != tag) return error.InvalidEncoding;
        return element;
    }

    fn content(self: *const DerReader, element: DerElement) []const u8 {
        return self.bytes[element.slice.start..element.slice.end];
    }

    fn done(self: *const DerReader) bool {
        return self.index == self.bytes.len;
    }
};

fn positiveInteger(reader: *DerReader) KeyError![]const u8 {
    const raw = reader.content(try reader.read(.integer));
    if (raw.len == 0 or raw[0] & 0x80 != 0) return error.InvalidEncoding;
    if (raw.len > 1 and raw[0] == 0) {
        if (raw[1] & 0x80 == 0) return error.InvalidEncoding;
        return raw[1..];
    }
    return raw;
}

pub const PublicKey = struct {
    n: Modulus,
    e: Fe,
    modulus_len: u16,

    /// RFC 8017 §A.1.2 RSAPublicKey, as carried in an X.509
    /// SubjectPublicKeyInfo BIT STRING.
    pub fn fromDer(der: []const u8) KeyError!PublicKey {
        var outer: DerReader = .{ .bytes = der };
        const sequence = try outer.read(.sequence);
        if (!outer.done()) return error.InvalidEncoding;
        var reader: DerReader = .{ .bytes = outer.content(sequence) };
        const modulus = try positiveInteger(&reader);
        const exponent = try positiveInteger(&reader);
        if (!reader.done()) return error.InvalidEncoding;
        return fromBytes(modulus, exponent);
    }

    pub fn fromBytes(modulus: []const u8, exponent: []const u8) KeyError!PublicKey {
        switch (modulus.len) {
            256, 384, 512 => {},
            else => return error.UnsupportedModulusLength,
        }
        const n = Modulus.fromBytes(modulus, .big) catch
            return error.InvalidPublicKey;
        if (n.bits() < min_modulus_bits or n.bits() > max_modulus_bits)
            return error.InvalidPublicKey;

        var exponent_offset: usize = 0;
        while (exponent_offset < exponent.len and exponent[exponent_offset] == 0)
            exponent_offset += 1;
        const exponent_bytes = exponent[exponent_offset..];
        if (exponent_bytes.len == 0 or exponent_bytes.len > 4)
            return error.InvalidPublicKey;
        const e = Fe.fromBytes(n, exponent_bytes, .big) catch
            return error.InvalidPublicKey;
        if (!e.isOdd()) return error.InvalidPublicKey;
        const e_value = e.toPrimitive(u32) catch return error.InvalidPublicKey;
        if (e_value < 3) return error.InvalidPublicKey;

        return .{
            .n = n,
            .e = e,
            .modulus_len = @intCast(modulus.len),
        };
    }

    /// RFC 8017 §8.2 RSASSA-PKCS1-v1_5 with a SHA-2 DigestInfo.
    pub fn verifyPkcs1(
        self: *const PublicKey,
        comptime Hash: type,
        msg: []const u8,
        signature: []const u8,
    ) VerifyError!void {
        switch (self.modulus_len) {
            inline 256, 384, 512 => |modulus_len| {
                if (signature.len != modulus_len) return error.InvalidEncoding;
                const decoded = applyPublic(
                    modulus_len,
                    signature[0..modulus_len].*,
                    self,
                ) catch return error.SignatureVerificationFailed;
                const expected = encodePkcs1(Hash, msg, modulus_len) catch
                    return error.SignatureVerificationFailed;
                if (!mem.eql(u8, &decoded, &expected))
                    return error.SignatureVerificationFailed;
            },
            else => unreachable,
        }
    }

    /// RFC 8017 §8.1 RSASSA-PSS. MGF1 uses `Hash` and the salt length is
    /// exactly hLen, as required by TLS 1.3 RSA-PSS signature schemes.
    pub fn verifyPss(
        self: *const PublicKey,
        comptime Hash: type,
        msg: []const u8,
        signature: []const u8,
    ) VerifyError!void {
        switch (self.modulus_len) {
            inline 256, 384, 512 => |modulus_len| {
                if (signature.len != modulus_len) return error.InvalidEncoding;
                const decoded = applyPublic(
                    modulus_len,
                    signature[0..modulus_len].*,
                    self,
                ) catch return error.SignatureVerificationFailed;
                const em_bits = self.n.bits() - 1;
                const em_len = (em_bits + 7) / 8;
                assert(em_len <= modulus_len and modulus_len - em_len <= 1);
                for (decoded[0 .. modulus_len - em_len]) |byte| {
                    if (byte != 0) return error.SignatureVerificationFailed;
                }
                try verifyPssEncoded(
                    Hash,
                    msg,
                    decoded[modulus_len - em_len ..],
                    em_bits,
                );
            },
            else => unreachable,
        }
    }
};

pub const PrivateKey = struct {
    n: Modulus,
    e: Fe,
    d: Fe,
    // phi(n) - 1, used only to invert the random blinding factor. Euler's
    // theorem gives r^(phi(n)-1) = r^-1 mod n when gcd(r, n) = 1.
    phi_minus_one: Fe,
    modulus_len: u16,

    /// Construct a two-prime RSA private key. CRT exponents are optional to
    /// callers and are not used by the constant-time private operation.
    pub fn fromBytes(
        modulus: []const u8,
        exponent: []const u8,
        private_exponent: []const u8,
        prime1: []const u8,
        prime2: []const u8,
    ) KeyError!PrivateKey {
        const public = PublicKey.fromBytes(modulus, exponent) catch |err| switch (err) {
            error.InvalidPublicKey => return error.InvalidPrivateKey,
            else => return err,
        };
        const d = Fe.fromBytes(public.n, private_exponent, .big) catch
            return error.InvalidPrivateKey;
        if (d.isZero()) return error.InvalidPrivateKey;

        const p = Uint.fromBytes(prime1, .big) catch return error.InvalidPrivateKey;
        const q = Uint.fromBytes(prime2, .big) catch return error.InvalidPrivateKey;
        if (p.isZero() or q.isZero() or !p.isOdd() or !q.isOdd())
            return error.InvalidPrivateKey;
        const n_uint = public.n.toUint();
        if (p.compare(n_uint) != .lt or q.compare(n_uint) != .lt)
            return error.InvalidPrivateKey;

        // Check the factors before using them to derive the blinding inverse
        // exponent. A malformed PKCS#1 file must not become a signing oracle
        // with an inverse modulo a different integer.
        const p_wide = WideUint.fromBytes(prime1, .big) catch
            return error.InvalidPrivateKey;
        const q_wide = WideUint.fromBytes(prime2, .big) catch
            return error.InvalidPrivateKey;
        const n_wide = WideUint.fromBytes(modulus, .big) catch
            return error.InvalidPrivateKey;
        var product: WideUint = .zero;
        if (product.mulAddWithOverflow(p_wide, q_wide) != 0 or
            !product.eql(n_wide)) return error.InvalidPrivateKey;

        var phi_uint = n_uint;
        if (phi_uint.subWithOverflow(p) != 0 or
            phi_uint.subWithOverflow(q) != 0) return error.InvalidPrivateKey;
        const one_uint = Uint.fromPrimitive(u8, 1) catch unreachable;
        if (phi_uint.addWithOverflow(one_uint) != 0)
            return error.InvalidPrivateKey;
        var phi_bytes: [max_modulus_len]u8 = undefined;
        defer crypto.secureZero(u8, &phi_bytes);
        phi_uint.toBytes(&phi_bytes, .big) catch return error.InvalidPrivateKey;
        const phi = Fe.fromBytes(public.n, &phi_bytes, .big) catch
            return error.InvalidPrivateKey;
        if (phi.isZero()) return error.InvalidPrivateKey;
        const phi_minus_one = public.n.sub(phi, public.n.one());

        return .{
            .n = public.n,
            .e = public.e,
            .d = d,
            .phi_minus_one = phi_minus_one,
            .modulus_len = public.modulus_len,
        };
    }

    pub fn publicKey(self: *const PrivateKey) PublicKey {
        return .{
            .n = self.n,
            .e = self.e,
            .modulus_len = self.modulus_len,
        };
    }

    /// RFC 8017 §8.1 RSASSA-PSS with a fresh random hLen-octet salt.
    pub fn signPss(
        self: *const PrivateKey,
        comptime Hash: type,
        msg: []const u8,
        out: []u8,
    ) SignError![]const u8 {
        var salt: [Hash.digest_length]u8 = undefined;
        defer crypto.secureZero(u8, &salt);
        entropy.fill(&salt);
        return self.signPssWithSalt(Hash, msg, &salt, out);
    }

    fn signPssWithSalt(
        self: *const PrivateKey,
        comptime Hash: type,
        msg: []const u8,
        salt: *const [Hash.digest_length]u8,
        out: []u8,
    ) SignError![]const u8 {
        switch (self.modulus_len) {
            inline 256, 384, 512 => |modulus_len| {
                if (out.len < modulus_len) return error.BufferTooShort;
                const em_bits = self.n.bits() - 1;
                const em_len = (em_bits + 7) / 8;
                assert(em_len <= modulus_len and modulus_len - em_len <= 1);

                var encoded: [modulus_len]u8 = @splat(0);
                defer crypto.secureZero(u8, &encoded);
                encodePss(
                    Hash,
                    msg,
                    salt,
                    encoded[modulus_len - em_len ..],
                    em_bits,
                ) catch return error.SigningFailed;
                applyPrivate(modulus_len, self, &encoded, out[0..modulus_len]) catch
                    return error.SigningFailed;
                return out[0..modulus_len];
            },
            else => unreachable,
        }
    }
};

fn applyPublic(
    comptime modulus_len: usize,
    signature: [modulus_len]u8,
    public_key: *const PublicKey,
) VerifyError![modulus_len]u8 {
    const signature_element = Fe.fromBytes(public_key.n, &signature, .big) catch
        return error.SignatureVerificationFailed;
    const decoded = public_key.n.powPublic(signature_element, public_key.e) catch
        return error.SignatureVerificationFailed;
    var out: [modulus_len]u8 = undefined;
    decoded.toBytes(&out, .big) catch return error.SignatureVerificationFailed;
    return out;
}

/// RSASP1 with multiplicative blinding. Both secret exponents use ff's
/// fixed-width constant-time path; the variable-time public operation is never
/// used with d or with the blinded private input.
fn applyPrivate(
    comptime modulus_len: usize,
    key: *const PrivateKey,
    encoded: *const [modulus_len]u8,
    out: []u8,
) SignError!void {
    assert(out.len == modulus_len);
    var message = Fe.fromBytes(key.n, encoded, .big) catch
        return error.SigningFailed;
    defer crypto.secureZero(u8, mem.asBytes(&message));

    var random: [modulus_len]u8 = undefined;
    defer crypto.secureZero(u8, &random);
    var r: Fe = key.n.zero;
    var r_inverse: Fe = key.n.zero;
    defer crypto.secureZero(u8, mem.asBytes(&r));
    defer crypto.secureZero(u8, mem.asBytes(&r_inverse));

    var found_inverse = false;
    for (0..128) |_| {
        entropy.fill(&random);
        const candidate = Fe.fromBytes(key.n, &random, .big) catch continue;
        if (candidate.isZero()) continue;
        const inverse = key.n.pow(candidate, key.phi_minus_one) catch continue;
        // A non-coprime candidate has no inverse and Euler's theorem yields
        // zero. Check the inverse as well, then retry with a fresh factor;
        // the attempt bound is explicit.
        if (inverse.isZero()) continue;
        if (!key.n.mul(candidate, inverse).eql(key.n.one())) continue;
        r = candidate;
        r_inverse = inverse;
        found_inverse = true;
        break;
    }
    if (!found_inverse) return error.SigningFailed;

    var r_to_e = key.n.powPublic(r, key.e) catch return error.SigningFailed;
    defer crypto.secureZero(u8, mem.asBytes(&r_to_e));
    var blinded = key.n.mul(message, r_to_e);
    defer crypto.secureZero(u8, mem.asBytes(&blinded));
    var blinded_signature = key.n.pow(blinded, key.d) catch
        return error.SigningFailed;
    defer crypto.secureZero(u8, mem.asBytes(&blinded_signature));
    var signature = key.n.mul(blinded_signature, r_inverse);
    defer crypto.secureZero(u8, mem.asBytes(&signature));
    signature.toBytes(out, .big) catch return error.SigningFailed;
}

fn digestInfoPrefix(comptime Hash: type) []const u8 {
    return &switch (Hash) {
        crypto.hash.sha2.Sha256 => .{
            0x30, 0x31, 0x30, 0x0d, 0x06, 0x09, 0x60, 0x86,
            0x48, 0x01, 0x65, 0x03, 0x04, 0x02, 0x01, 0x05,
            0x00, 0x04, 0x20,
        },
        crypto.hash.sha2.Sha384, sha512.Sha384 => .{
            0x30, 0x41, 0x30, 0x0d, 0x06, 0x09, 0x60, 0x86,
            0x48, 0x01, 0x65, 0x03, 0x04, 0x02, 0x02, 0x05,
            0x00, 0x04, 0x30,
        },
        crypto.hash.sha2.Sha512, sha512.Sha512 => .{
            0x30, 0x51, 0x30, 0x0d, 0x06, 0x09, 0x60, 0x86,
            0x48, 0x01, 0x65, 0x03, 0x04, 0x02, 0x03, 0x05,
            0x00, 0x04, 0x40,
        },
        else => @compileError("RSA supports SHA-256, SHA-384, and SHA-512"),
    };
}

fn encodePkcs1(
    comptime Hash: type,
    msg: []const u8,
    comptime modulus_len: usize,
) VerifyError![modulus_len]u8 {
    const prefix = digestInfoPrefix(Hash);
    const digest_info_len = prefix.len + Hash.digest_length;
    if (modulus_len < digest_info_len + 11) return error.SignatureVerificationFailed;

    var encoded: [modulus_len]u8 = undefined;
    encoded[0] = 0;
    encoded[1] = 1;
    const separator = modulus_len - digest_info_len - 1;
    @memset(encoded[2..separator], 0xff);
    encoded[separator] = 0;
    @memcpy(encoded[separator + 1 ..][0..prefix.len], prefix);
    Hash.hash(msg, encoded[modulus_len - Hash.digest_length ..], .{});
    return encoded;
}

fn mgf1(comptime Hash: type, seed: []const u8, out: []u8) void {
    assert(seed.len == Hash.digest_length);
    assert(out.len <= max_modulus_len);
    var offset: usize = 0;
    var counter: u32 = 0;
    while (offset < out.len) {
        var counter_bytes: [4]u8 = undefined;
        mem.writeInt(u32, &counter_bytes, counter, .big);
        var hasher: Hash = .init(.{});
        hasher.update(seed);
        hasher.update(&counter_bytes);
        var digest: [Hash.digest_length]u8 = undefined;
        hasher.final(&digest);
        const take = @min(Hash.digest_length, out.len - offset);
        @memcpy(out[offset..][0..take], digest[0..take]);
        offset += take;
        counter += 1;
    }
}

fn hashPssMessage(
    comptime Hash: type,
    msg: []const u8,
    salt: []const u8,
    out: *[Hash.digest_length]u8,
) void {
    assert(salt.len == Hash.digest_length);
    var hasher: Hash = .init(.{});
    hasher.update(&@as([8]u8, @splat(0)));
    var message_hash: [Hash.digest_length]u8 = undefined;
    Hash.hash(msg, &message_hash, .{});
    hasher.update(&message_hash);
    hasher.update(salt);
    hasher.final(out);
}

fn encodePss(
    comptime Hash: type,
    msg: []const u8,
    salt: *const [Hash.digest_length]u8,
    em: []u8,
    em_bits: usize,
) VerifyError!void {
    const h_len = Hash.digest_length;
    const em_len = (em_bits + 7) / 8;
    if (em.len != em_len or em_len < 2 * h_len + 2)
        return error.SignatureVerificationFailed;
    const db_len = em_len - h_len - 1;
    const ps_len = db_len - h_len - 1;

    var db: [max_modulus_len]u8 = @splat(0);
    db[ps_len] = 1;
    @memcpy(db[db_len - h_len ..][0..h_len], salt);
    var h: [h_len]u8 = undefined;
    hashPssMessage(Hash, msg, salt, &h);
    var db_mask: [max_modulus_len]u8 = undefined;
    mgf1(Hash, &h, db_mask[0..db_len]);
    for (0..db_len) |i| em[i] = db[i] ^ db_mask[i];
    const zero_bits = em_len * 8 - em_bits;
    assert(zero_bits < 8);
    em[0] &= @as(u8, 0xff) >> @intCast(zero_bits);
    @memcpy(em[db_len..][0..h_len], &h);
    em[em_len - 1] = 0xbc;
}

fn verifyPssEncoded(
    comptime Hash: type,
    msg: []const u8,
    em: []const u8,
    em_bits: usize,
) VerifyError!void {
    const h_len = Hash.digest_length;
    const em_len = (em_bits + 7) / 8;
    if (em.len != em_len or em_len < 2 * h_len + 2)
        return error.SignatureVerificationFailed;
    if (em[em_len - 1] != 0xbc) return error.SignatureVerificationFailed;

    const db_len = em_len - h_len - 1;
    const masked_db = em[0..db_len];
    const h = em[db_len..][0..h_len];
    const zero_bits = em_len * 8 - em_bits;
    assert(zero_bits < 8);
    const low_mask = @as(u8, 0xff) >> @intCast(zero_bits);
    if (masked_db[0] & ~low_mask != 0) return error.SignatureVerificationFailed;

    var db_mask: [max_modulus_len]u8 = undefined;
    mgf1(Hash, h, db_mask[0..db_len]);
    var db: [max_modulus_len]u8 = undefined;
    for (0..db_len) |i| db[i] = masked_db[i] ^ db_mask[i];
    db[0] &= low_mask;

    const ps_len = db_len - h_len - 1;
    for (db[0..ps_len]) |byte| {
        if (byte != 0) return error.SignatureVerificationFailed;
    }
    if (db[ps_len] != 1) return error.SignatureVerificationFailed;
    const salt = db[db_len - h_len ..][0..h_len];
    var expected_h: [h_len]u8 = undefined;
    hashPssMessage(Hash, msg, salt, &expected_h);
    if (!mem.eql(u8, h, &expected_h)) return error.SignatureVerificationFailed;
}

test "RSA public key DER requires positive minimal integers and exact length" {
    const valid = "\x30\x07\x02\x02\x00\x80\x02\x01\x03";
    var reader: DerReader = .{ .bytes = valid };
    const sequence = try reader.read(.sequence);
    var components: DerReader = .{ .bytes = reader.content(sequence) };
    try std.testing.expectEqualSlices(u8, "\x80", try positiveInteger(&components));
    try std.testing.expectEqualSlices(u8, "\x03", try positiveInteger(&components));
    try std.testing.expect(components.done());

    try std.testing.expectError(error.InvalidEncoding, PublicKey.fromDer(
        "\x30\x06\x02\x01\x80\x02\x01\x03",
    ));
    try std.testing.expectError(error.InvalidEncoding, PublicKey.fromDer(
        "\x30\x07\x02\x02\x00\x01\x02\x01\x03",
    ));
}

test "RSA rejects short and unsupported modulus lengths" {
    var below_floor: [256]u8 = @splat(0);
    below_floor[0] = 1;
    below_floor[below_floor.len - 1] = 1;
    try std.testing.expectError(
        error.InvalidPublicKey,
        PublicKey.fromBytes(&below_floor, "\x01\x00\x01"),
    );
    const short: [128]u8 = @splat(0);
    try std.testing.expectError(
        error.UnsupportedModulusLength,
        PublicKey.fromBytes(&short, "\x01\x00\x01"),
    );
    const long: [513]u8 = @splat(0);
    try std.testing.expectError(
        error.UnsupportedModulusLength,
        PublicKey.fromBytes(&long, "\x01\x00\x01"),
    );
}

test "RSA-PSS rejects every non-zero padding-string octet" {
    const Sha256 = crypto.hash.sha2.Sha256;
    const em_len = 128;
    const em_bits = em_len * 8;
    const salt: [Sha256.digest_length]u8 = @splat(0x5a);
    var em: [em_len]u8 = undefined;
    try encodePss(Sha256, "pss padding octet test", &salt, &em, em_bits);
    try verifyPssEncoded(Sha256, "pss padding octet test", &em, em_bits);

    const db_len = em_len - Sha256.digest_length - 1;
    const ps_len = db_len - Sha256.digest_length - 1;
    for (0..ps_len) |i| {
        em[i] ^= 0xff;
        try std.testing.expectError(
            error.SignatureVerificationFailed,
            verifyPssEncoded(Sha256, "pss padding octet test", &em, em_bits),
        );
        em[i] ^= 0xff;
    }
}
