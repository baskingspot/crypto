//! RSA signature primitives for 2048-, 3072-, and 4096-bit moduli.
//!
//! Verification uses the variable-time public exponent operation. Signing is a
//! separate path: fixed-width secret exponentiation and multiplicative RSA
//! blinding protect the private operation. No operation allocates.

const std = @import("std");
const crypto = std.crypto;
const assert = std.debug.assert;
const mem = std.mem;
const testing = std.testing;
const build_options = @import("build_options");

const stdx = @import("stdx");
const ct = stdx.ct;

const der_codec = @import("der.zig");
const entropy = @import("entropy.zig");
const ff = @import("ff.zig");
const sha2_native = @import("sha2_native.zig");

const native_selected = build_options.crypto == .native;
// ziglint-ignore: Z028 — native must not resolve the libcrypto SHA import.
const libcrypto_sha2 = if (native_selected) struct {} else @import("sha2.zig");

pub const min_modulus_bits = 2048;
pub const max_modulus_bits = 4096;
pub const max_modulus_len = max_modulus_bits / 8;

const Uint = ff.Uint(max_modulus_bits);
const WideUint = ff.Uint(2 * max_modulus_bits);
const Modulus = ff.Modulus(max_modulus_bits);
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

pub const EncryptError = error{
    BufferTooShort,
    MessageTooLong,
    EncryptionFailed,
};

pub const DecryptError = error{
    BufferTooShort,
    DecryptionFailed,
};

const OaepHash = crypto.hash.sha2.Sha256;
pub const oaep_hash_len = OaepHash.digest_length;

pub const PublicKey = struct {
    n: Modulus,
    e: Fe,
    modulus_len: u16,

    /// RFC 8017 §A.1.2 RSAPublicKey, as carried in an X.509
    /// SubjectPublicKeyInfo BIT STRING.
    pub fn fromDer(der: []const u8) KeyError!PublicKey {
        var reader = der_codec.Reader.sequenceBody(der) catch
            return error.InvalidEncoding;
        const modulus = reader.readPositiveInteger() catch
            return error.InvalidEncoding;
        const exponent = reader.readPositiveInteger() catch
            return error.InvalidEncoding;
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
        // The modulus must use its full modulus_len bytes; a zero-padded
        // modulus would break the em_len invariant asserted in PSS.
        if (modulus[0] == 0) return error.InvalidPublicKey;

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
                    signature[0..modulus_len],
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
                    signature[0..modulus_len],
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

    /// RFC 8017 §7.1.1 RSAES-OAEP encryption with SHA-256 and MGF1-SHA-256.
    ///
    /// `random` is the 32-byte OAEP seed. `dst` must hold the modulus length,
    /// which is 256, 384, or 512 bytes. The returned slice has that length.
    pub fn encryptOaep(
        self: *const PublicKey,
        dst: []u8,
        msg: []const u8,
        label: []const u8,
        random: *const [oaep_hash_len]u8,
    ) EncryptError![]const u8 {
        switch (self.modulus_len) {
            inline 256, 384, 512 => |modulus_len| {
                if (dst.len < modulus_len) return error.BufferTooShort;
                var encoded: [modulus_len]u8 = undefined;
                defer crypto.secureZero(u8, &encoded);
                try encodeOaep(modulus_len, msg, label, random, &encoded);
                const ciphertext = applyPublic(modulus_len, &encoded, self) catch
                    return error.EncryptionFailed;
                @memcpy(dst[0..modulus_len], &ciphertext);
                return dst[0..modulus_len];
            },
            else => unreachable,
        }
    }
};

pub const PrivateKey = struct {
    n: Modulus,
    e: Fe,
    d: Fe,
    // Pre-encoded fixed-width secret exponents for constant-time `powSecret`
    // without re-encoding or null-exponent branching on every signature.
    d_bytes: [max_modulus_len]u8,
    // phi(n) - 1, used only to invert the random blinding factor. Euler's
    // theorem gives r^(phi(n)-1) = r^-1 mod n when gcd(r, n) = 1.
    phi_minus_one_bytes: [max_modulus_len]u8,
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
        var d = Fe.fromBytes(public.n, private_exponent, .big) catch
            return error.InvalidPrivateKey;
        defer crypto.secureZero(u8, mem.asBytes(&d));
        if (d.isZero()) return error.InvalidPrivateKey;

        var p = Uint.fromBytes(prime1, .big) catch return error.InvalidPrivateKey;
        defer crypto.secureZero(u8, mem.asBytes(&p));
        var q = Uint.fromBytes(prime2, .big) catch return error.InvalidPrivateKey;
        defer crypto.secureZero(u8, mem.asBytes(&q));
        if (p.isZero() or q.isZero() or !p.isOdd() or !q.isOdd() or p.eql(q))
            return error.InvalidPrivateKey;
        const n_uint = public.n.toUint();
        if (p.compare(n_uint) != .lt or q.compare(n_uint) != .lt)
            return error.InvalidPrivateKey;

        // Check the factors before using them to derive the blinding inverse
        // exponent. A malformed PKCS#1 file must not become a signing oracle
        // with an inverse modulo a different integer.
        var p_wide = WideUint.fromBytes(prime1, .big) catch
            return error.InvalidPrivateKey;
        defer crypto.secureZero(u8, mem.asBytes(&p_wide));
        var q_wide = WideUint.fromBytes(prime2, .big) catch
            return error.InvalidPrivateKey;
        defer crypto.secureZero(u8, mem.asBytes(&q_wide));
        const n_wide = WideUint.fromBytes(modulus, .big) catch
            return error.InvalidPrivateKey;
        var product: WideUint = .zero;
        if (product.mulAddWithOverflow(p_wide, q_wide) != 0 or
            !product.eql(n_wide)) return error.InvalidPrivateKey;
        var phi_uint = n_uint;
        defer crypto.secureZero(u8, mem.asBytes(&phi_uint));
        if (phi_uint.subWithOverflow(p) != 0 or
            phi_uint.subWithOverflow(q) != 0) return error.InvalidPrivateKey;
        const one_uint = Uint.fromPrimitive(u8, 1) catch unreachable;
        if (phi_uint.addWithOverflow(one_uint) != 0)
            return error.InvalidPrivateKey;
        var phi_bytes: [max_modulus_len]u8 = undefined;
        defer crypto.secureZero(u8, &phi_bytes);
        phi_uint.toBytes(&phi_bytes, .big) catch return error.InvalidPrivateKey;
        var phi = Fe.fromBytes(public.n, &phi_bytes, .big) catch
            return error.InvalidPrivateKey;
        defer crypto.secureZero(u8, mem.asBytes(&phi));
        if (phi.isZero()) return error.InvalidPrivateKey;
        var phi_minus_one = public.n.sub(phi, public.n.one());
        defer crypto.secureZero(u8, mem.asBytes(&phi_minus_one));
        if (phi_minus_one.isZero()) return error.InvalidPrivateKey;

        var ret: PrivateKey = .{
            .n = public.n,
            .e = public.e,
            .d = d,
            .d_bytes = @splat(0),
            .phi_minus_one_bytes = @splat(0),
            .modulus_len = public.modulus_len,
        };
        errdefer crypto.secureZero(u8, mem.asBytes(&ret));
        d.toBytes(ret.d_bytes[0..public.modulus_len], .big) catch
            return error.InvalidPrivateKey;
        phi_minus_one.toBytes(ret.phi_minus_one_bytes[0..public.modulus_len], .big) catch
            return error.InvalidPrivateKey;
        return ret;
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

    /// RFC 8017 §7.1.2 RSAES-OAEP decryption with SHA-256 and MGF1-SHA-256.
    ///
    /// `out` must hold the maximum OAEP message length for the modulus,
    /// 190 bytes for a 2048-bit key, 446 for 4096. Every ciphertext and
    /// padding failure returns `DecryptionFailed`; the padding check does not
    /// branch on decrypted bytes.
    pub fn decryptOaep(
        self: *const PrivateKey,
        out: []u8,
        ciphertext: []const u8,
        label: []const u8,
    ) DecryptError![]const u8 {
        switch (self.modulus_len) {
            inline 256, 384, 512 => |modulus_len| {
                if (out.len < oaepMaxMessageLen(modulus_len)) return error.BufferTooShort;
                if (ciphertext.len != modulus_len) return error.DecryptionFailed;
                var encoded: [modulus_len]u8 = undefined;
                defer crypto.secureZero(u8, &encoded);
                applyPrivateRaw(
                    modulus_len,
                    self,
                    ciphertext[0..modulus_len],
                    encoded[0..],
                ) catch return error.DecryptionFailed;
                return decodeOaep(modulus_len, out, &encoded, label);
            },
            else => unreachable,
        }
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
    signature: *const [modulus_len]u8,
    public_key: *const PublicKey,
) VerifyError![modulus_len]u8 {
    var signature_element = Fe.fromBytes(public_key.n, signature, .big) catch
        return error.SignatureVerificationFailed;
    defer crypto.secureZero(u8, mem.asBytes(&signature_element));
    var decoded = public_key.n.powPublic(signature_element, public_key.e) catch
        return error.SignatureVerificationFailed;
    defer crypto.secureZero(u8, mem.asBytes(&decoded));
    var out: [modulus_len]u8 = undefined;
    decoded.toBytes(&out, .big) catch return error.SignatureVerificationFailed;
    return out;
}

/// RSASP1 with multiplicative blinding. Both secret exponents use ff's
/// fixed-width constant-time path; the variable-time public operation is never
/// used with d or with the blinded private input. The output is declassified
/// because a signature is public.
fn applyPrivate(
    comptime modulus_len: usize,
    key: *const PrivateKey,
    encoded: *const [modulus_len]u8,
    out: []u8,
) SignError!void {
    try applyPrivateRaw(modulus_len, key, encoded, out);
    const out_array: *[modulus_len]u8 = @ptrCast(out.ptr);
    ct.declassify(out_array);
}

/// RSADP without declassifying the encoded message. OAEP decryption uses this
/// so the padding check stays under constant-time analysis.
fn applyPrivateRaw(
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

    // Mask the top byte so a modulus that is not a whole number of bytes keeps
    // an acceptable candidate rate; n is public, so the mask is too.
    const top_bits = key.n.bits() % 8;
    const top_mask: u8 = if (top_bits == 0) 0xff else @truncate(
        (@as(u16, 1) << @intCast(top_bits)) - 1,
    );

    var found_inverse = false;
    for (0..2) |_| {
        // Reject out-of-range encodings without spending an exponentiation.
        // This sampling bound is independent of the two inverse attempts.
        var candidate: Fe = key.n.zero;
        var found_candidate = false;
        for (0..128) |_| {
            entropy.fill(&random);
            random[0] &= top_mask;
            candidate = Fe.fromBytes(key.n, &random, .big) catch continue;
            if (candidate.isZero()) continue;
            found_candidate = true;
            break;
        }
        if (!found_candidate) return error.SigningFailed;
        const inverse = key.n.powSecret(candidate, key.phi_minus_one_bytes[0..modulus_len]);
        // A non-coprime candidate has no inverse and Euler's theorem yields
        // zero. Check the inverse as well, then retry with a fresh factor;
        // the attempt bound is explicit.
        if (ct.declassifyValue(inverse.isZero())) continue;
        if (!ct.declassifyValue(key.n.mul(candidate, inverse).eql(key.n.one()))) continue;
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
    var blinded_signature = key.n.powSecret(blinded, key.d_bytes[0..modulus_len]);
    defer crypto.secureZero(u8, mem.asBytes(&blinded_signature));
    var signature = key.n.mul(blinded_signature, r_inverse);
    defer crypto.secureZero(u8, mem.asBytes(&signature));
    signature.toBytesFixedCt(out, .big);
}

fn isSha256(comptime Hash: type) bool {
    if (Hash == OaepHash or Hash == sha2_native.Sha256) return true;
    return !native_selected and Hash == libcrypto_sha2.Sha256;
}

fn isSha384(comptime Hash: type) bool {
    if (Hash == crypto.hash.sha2.Sha384 or Hash == sha2_native.Sha384) return true;
    return !native_selected and Hash == libcrypto_sha2.Sha384;
}

fn isSha512(comptime Hash: type) bool {
    if (Hash == crypto.hash.sha2.Sha512 or Hash == sha2_native.Sha512) return true;
    return !native_selected and Hash == libcrypto_sha2.Sha512;
}

fn digestInfoPrefix(comptime Hash: type) []const u8 {
    if (comptime isSha256(Hash)) return &[_]u8{
        0x30, 0x31, 0x30, 0x0d, 0x06, 0x09, 0x60, 0x86,
        0x48, 0x01, 0x65, 0x03, 0x04, 0x02, 0x01, 0x05,
        0x00, 0x04, 0x20,
    };
    if (comptime isSha384(Hash)) return &[_]u8{
        0x30, 0x41, 0x30, 0x0d, 0x06, 0x09, 0x60, 0x86,
        0x48, 0x01, 0x65, 0x03, 0x04, 0x02, 0x02, 0x05,
        0x00, 0x04, 0x30,
    };
    if (comptime isSha512(Hash)) return &[_]u8{
        0x30, 0x51, 0x30, 0x0d, 0x06, 0x09, 0x60, 0x86,
        0x48, 0x01, 0x65, 0x03, 0x04, 0x02, 0x03, 0x05,
        0x00, 0x04, 0x40,
    };
    @compileError("RSA supports SHA-256, SHA-384, and SHA-512");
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
    assert(out.len <= max_modulus_len);
    var offset: usize = 0;
    var counter: u32 = 0;
    while (offset < out.len) {
        var counter_bytes: [4]u8 = undefined;
        mem.writeInt(u32, &counter_bytes, counter, .big);
        var hasher: Hash = .init(.{});
        defer crypto.secureZero(u8, mem.asBytes(&hasher));
        hasher.update(seed);
        hasher.update(&counter_bytes);
        var digest: [Hash.digest_length]u8 = undefined;
        defer crypto.secureZero(u8, &digest);
        hasher.final(&digest);
        const take = @min(Hash.digest_length, out.len - offset);
        @memcpy(out[offset..][0..take], digest[0..take]);
        offset += take;
        counter += 1;
    }
}

fn oaepMaxMessageLen(comptime modulus_len: usize) usize {
    return modulus_len - 2 * oaep_hash_len - 2;
}

fn encodeOaep(
    comptime modulus_len: usize,
    msg: []const u8,
    label: []const u8,
    random: *const [oaep_hash_len]u8,
    em: *[modulus_len]u8,
) EncryptError!void {
    if (msg.len > oaepMaxMessageLen(modulus_len)) return error.MessageTooLong;
    em.* = @splat(0);

    var l_hash: [oaep_hash_len]u8 = undefined;
    defer crypto.secureZero(u8, &l_hash);
    OaepHash.hash(label, &l_hash, .{});

    const db_len = modulus_len - oaep_hash_len - 1;
    var db: [modulus_len]u8 = undefined;
    defer crypto.secureZero(u8, &db);
    @memset(&db, 0);
    @memcpy(db[0..oaep_hash_len], &l_hash);
    const ps_len = db_len - oaep_hash_len - 1 - msg.len;
    db[oaep_hash_len + ps_len] = 0x01;
    @memcpy(db[oaep_hash_len + ps_len + 1 ..][0..msg.len], msg);

    var db_mask: [modulus_len]u8 = undefined;
    defer crypto.secureZero(u8, &db_mask);
    mgf1(OaepHash, random, db_mask[0..db_len]);
    const masked_db = em[1 + oaep_hash_len ..][0..db_len];
    for (0..db_len) |i| masked_db[i] = db[i] ^ db_mask[i];

    var seed_mask: [oaep_hash_len]u8 = undefined;
    defer crypto.secureZero(u8, &seed_mask);
    mgf1(OaepHash, masked_db, &seed_mask);
    const masked_seed = em[1 .. 1 + oaep_hash_len];
    for (0..oaep_hash_len) |i| masked_seed[i] = random[i] ^ seed_mask[i];
}

fn decodeOaep(
    comptime modulus_len: usize,
    out: []u8,
    em: *const [modulus_len]u8,
    label: []const u8,
) DecryptError![]const u8 {
    if (out.len < oaepMaxMessageLen(modulus_len)) return error.BufferTooShort;

    var l_hash: [oaep_hash_len]u8 = undefined;
    defer crypto.secureZero(u8, &l_hash);
    OaepHash.hash(label, &l_hash, .{});

    const db_len = modulus_len - oaep_hash_len - 1;
    const masked_seed = em[1 .. 1 + oaep_hash_len];
    const masked_db = em[1 + oaep_hash_len ..][0..db_len];

    var seed_mask: [oaep_hash_len]u8 = undefined;
    defer crypto.secureZero(u8, &seed_mask);
    mgf1(OaepHash, masked_db, &seed_mask);

    var seed: [oaep_hash_len]u8 = undefined;
    defer crypto.secureZero(u8, &seed);
    for (0..oaep_hash_len) |i| seed[i] = masked_seed[i] ^ seed_mask[i];

    var db_mask: [modulus_len]u8 = undefined;
    defer crypto.secureZero(u8, &db_mask);
    mgf1(OaepHash, &seed, db_mask[0..db_len]);

    var db: [modulus_len]u8 = undefined;
    defer crypto.secureZero(u8, &db);
    for (0..db_len) |i| db[i] = masked_db[i] ^ db_mask[i];

    const y_ok: u8 = ct.isZero(em[0]);
    const lhash_ok: u8 = ct.eq(db[0..oaep_hash_len], &l_hash);

    const tail = db[oaep_hash_len..db_len];
    var seen: u8 = 0;
    var bad: u8 = 0;
    var sep_index: usize = 0;
    for (tail, 0..) |byte, i| {
        const is_one: u8 = ct.eq(byte, @as(u8, 1));
        const is_zero: u8 = ct.isZero(byte);
        const before: u8 = ~seen;
        const found: u8 = before & is_one;
        seen |= found;
        bad |= before & ~is_zero & ~is_one;
        const found_mask: usize = @as(usize, 0) -% @as(usize, found & 1);
        sep_index = ct.select(found_mask, i, sep_index);
    }
    bad |= ~seen;

    const valid: u8 = y_ok & lhash_ok & ~bad;
    if ((ct.declassifyValue(valid) & 1) == 0) return error.DecryptionFailed;

    const msg_len: usize = tail.len - sep_index - 1;
    const len = ct.declassifyValue(msg_len);
    @memcpy(out[0..len], db[db_len - len ..][0..len]);
    return out[0..len];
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
    var components: der_codec.Reader = try .sequenceBody(valid);
    try testing.expectEqualSlices(u8, "\x80", try components.readPositiveInteger());
    try testing.expectEqualSlices(u8, "\x03", try components.readPositiveInteger());
    try testing.expect(components.done());

    try testing.expectError(error.InvalidEncoding, PublicKey.fromDer(
        "\x30\x06\x02\x01\x80\x02\x01\x03",
    ));
    try testing.expectError(error.InvalidEncoding, PublicKey.fromDer(
        "\x30\x07\x02\x02\x00\x01\x02\x01\x03",
    ));
}

test "RSA rejects non-minimal zero-padded moduli" {
    var modulus: [256]u8 = @splat(0);
    modulus[0] = 0x80;
    modulus[modulus.len - 1] = 1;
    // A minimal 2048-bit modulus is accepted.
    _ = try PublicKey.fromBytes(&modulus, "\x01\x00\x01");
    // The same values zero-padded to 384 bytes must be rejected.
    var padded: [384]u8 = @splat(0);
    @memcpy(padded[padded.len - modulus.len ..], &modulus);
    try testing.expectError(
        error.InvalidPublicKey,
        PublicKey.fromBytes(&padded, "\x01\x00\x01"),
    );
}

test "RSA rejects short and unsupported modulus lengths" {
    var below_floor: [256]u8 = @splat(0);
    below_floor[0] = 1;
    below_floor[below_floor.len - 1] = 1;
    try testing.expectError(
        error.InvalidPublicKey,
        PublicKey.fromBytes(&below_floor, "\x01\x00\x01"),
    );
    const short: [128]u8 = @splat(0);
    try testing.expectError(
        error.UnsupportedModulusLength,
        PublicKey.fromBytes(&short, "\x01\x00\x01"),
    );
    const long: [513]u8 = @splat(0);
    try testing.expectError(
        error.UnsupportedModulusLength,
        PublicKey.fromBytes(&long, "\x01\x00\x01"),
    );
}

test "RSA-PSS rejects every non-zero padding-string octet" {
    const Sha256 = OaepHash;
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
        try testing.expectError(
            error.SignatureVerificationFailed,
            verifyPssEncoded(Sha256, "pss padding octet test", &em, em_bits),
        );
        em[i] ^= 0xff;
    }
}

test "RSA PKCS#1 DigestInfo accepts std, native, and libcrypto SHA-2 types" {
    try testing.expectEqualSlices(
        u8,
        digestInfoPrefix(OaepHash),
        digestInfoPrefix(sha2_native.Sha256),
    );
    try testing.expectEqualSlices(
        u8,
        digestInfoPrefix(crypto.hash.sha2.Sha384),
        digestInfoPrefix(sha2_native.Sha384),
    );
    try testing.expectEqualSlices(
        u8,
        digestInfoPrefix(crypto.hash.sha2.Sha512),
        digestInfoPrefix(sha2_native.Sha512),
    );
    if (comptime !native_selected) {
        try testing.expectEqualSlices(
            u8,
            digestInfoPrefix(OaepHash),
            digestInfoPrefix(libcrypto_sha2.Sha256),
        );
        try testing.expectEqualSlices(
            u8,
            digestInfoPrefix(crypto.hash.sha2.Sha384),
            digestInfoPrefix(libcrypto_sha2.Sha384),
        );
    }
}
