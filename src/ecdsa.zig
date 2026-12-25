//! ECDSA signing over Zig's curve arithmetic, with RFC 6979 nonces.
//!
//! The supported TLS schemes have qlen == hlen: P-256/SHA-256 and
//! P-384/SHA-384. `random` adds fresh OS entropy as RFC 6979 §3.6 additional
//! data. `deterministic` omits it and produces the RFC's published answers.

const std = @import("std");
const crypto = std.crypto;
const assert = std.debug.assert;
const mem = std.mem;
const testing = std.testing;
const build_options = @import("build_options");

const stdx = @import("stdx");
const ct = stdx.ct;

const entropy = @import("entropy.zig");
const fastp = @import("fastp.zig");
const p256_nistz = @import("p256_nistz.zig");

pub const NonceMode = enum {
    random,
    deterministic,
};

pub const Error = error{ BufferTooShort, InvalidPrivateKey };

pub fn Ecdsa(comptime Curve: type, comptime Hash: type) type {
    comptime assert(Hash.digest_length == Curve.scalar.encoded_length);

    return struct {
        const Scheme = crypto.sign.ecdsa.Ecdsa(Curve, Hash);
        const Scalar = Curve.scalar.Scalar;
        const Prf = crypto.auth.hmac.Hmac(Hash);
        const scalar_length = Curve.scalar.encoded_length;
        pub const der_length_max = Scheme.Signature.der_encoded_length_max;
        pub const DerSignatureBuffer = [der_length_max]u8;

        const order_be = blk: {
            var bytes: [scalar_length]u8 = undefined;
            mem.writeInt(
                @Int(.unsigned, scalar_length * 8),
                &bytes,
                Curve.scalar.field_order,
                .big,
            );
            break :blk bytes;
        };

        /// Constant-time check for `1 <= bytes < q` (big-endian).
        fn isValidScalarBe(bytes: *const [scalar_length]u8) bool {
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

        const mont_r = blk: {
            const R = (1 << (scalar_length * 8)) % Curve.scalar.field_order;
            var r_bytes: [scalar_length]u8 = undefined;
            mem.writeInt(@Int(.unsigned, scalar_length * 8), &r_bytes, R, .big);
            break :blk Scalar.fromBytes(r_bytes, .big) catch unreachable;
        };

        /// Load a big-endian scalar already known to satisfy `0 <= bytes < q`
        /// directly into Montgomery form without calling `std`'s branching
        /// `rejectNonCanonical`.
        fn scalarFromCanonicalBe(bytes: [scalar_length]u8) Scalar {
            const limb_count = scalar_length / 8;
            comptime assert(@TypeOf(Scalar.zero.fe.limbs) == [limb_count]u64);
            var limbs: [limb_count]u64 = undefined;
            inline for (0..limb_count) |i| {
                const start = scalar_length - (i + 1) * 8;
                limbs[i] = mem.readInt(u64, bytes[start..][0..8], .big);
            }
            return (Scalar{ .fe = .{ .limbs = limbs } }).mul(mont_r);
        }

        fn wipe(value: anytype) void {
            crypto.secureZero(u8, mem.asBytes(value));
        }

        fn mac(out: *[Hash.digest_length]u8, key: []const u8, parts: anytype) void {
            var h: Prf = .init(key);
            defer wipe(&h);
            inline for (parts) |part| h.update(part);
            h.final(out);
        }

        /// RFC 6979 §3.2 HMAC_DRBG state. The seed carries the optional §3.6
        /// additional data after bits2octets(H(m)); no added data is the exact
        /// deterministic construction. K, V, and candidates are secret.
        const NonceGenerator = struct {
            k: [Hash.digest_length]u8,
            v: [Hash.digest_length]u8,

            fn init(
                secret_key: *const [scalar_length]u8,
                reduced_hash: *const [scalar_length]u8,
                noise: ?*const [scalar_length]u8,
            ) NonceGenerator {
                var self: NonceGenerator = .{
                    .k = @splat(0),
                    .v = @splat(1),
                };
                self.rekey(0, secret_key, reduced_hash, noise);
                self.rekey(1, secret_key, reduced_hash, noise);
                return self;
            }

            fn rekey(
                self: *NonceGenerator,
                separator: u8,
                secret_key: *const [scalar_length]u8,
                reduced_hash: *const [scalar_length]u8,
                noise: ?*const [scalar_length]u8,
            ) void {
                const additional: []const u8 = if (noise) |n| n else "";
                mac(&self.k, &self.k, .{
                    &self.v,
                    &[_]u8{separator},
                    secret_key,
                    reduced_hash,
                    additional,
                });
                mac(&self.v, &self.k, .{&self.v});
            }

            fn reject(self: *NonceGenerator) void {
                mac(&self.k, &self.k, .{ &self.v, &[_]u8{0} });
                mac(&self.v, &self.k, .{&self.v});
            }

            /// Reject zero and non-canonical candidates instead of reducing
            /// them, per RFC 6979 §3.2 step h.3.
            fn next(self: *NonceGenerator) Scalar {
                while (true) {
                    mac(&self.v, &self.k, .{&self.v});
                    // RFC 6979 rejection bit (probability ~2^-32 for P-256)
                    // reveals only whether the DRBG candidate fell outside
                    // [1, q-1], not its value.
                    if (!ct.declassifyValue(isValidScalarBe(&self.v))) {
                        self.reject();
                        continue;
                    }
                    return scalarFromCanonicalBe(self.v);
                }
            }
        };

        /// RFC 6979 §2.3.2/§2.3.4 — for these schemes the hash and scalar
        /// widths match, so reduction is the only bits2int/bits2octets step.
        fn reduce(bytes: [scalar_length]u8) Scalar {
            if (scalar_length >= 48) {
                var wide: [64]u8 = @splat(0);
                @memcpy(wide[wide.len - bytes.len ..], &bytes);
                return Scalar.fromBytes64(wide, .big);
            }
            var wide: [48]u8 = @splat(0);
            @memcpy(wide[wide.len - bytes.len ..], &bytes);
            return Scalar.fromBytes48(wide, .big);
        }

        /// Sign with a private scalar in [1, q-1]. DER goes directly into
        /// the caller's buffer when it can hold the largest encoding. A short
        /// buffer needs a bounded temporary because `Signature.toDer` takes a
        /// fixed-size array and the actual DER length depends on INTEGER pads.
        pub fn sign(
            secret_key: *const [scalar_length]u8,
            msg: []const u8,
            out: []u8,
            nonce_mode: NonceMode,
        ) Error![]const u8 {
            // RFC 6979 §2.2 — x is non-zero and below the group order.
            if (!ct.declassifyValue(isValidScalarBe(secret_key))) return error.InvalidPrivateKey;
            var x = scalarFromCanonicalBe(secret_key.*);
            defer wipe(&x);

            var digest: [Hash.digest_length]u8 = undefined;
            Hash.hash(msg, &digest, .{});
            const h = reduce(digest);
            const reduced_hash = h.toBytes(.big);

            var noise: [scalar_length]u8 = @splat(0);
            defer wipe(&noise);
            const noise_arg: ?*const [scalar_length]u8 = switch (nonce_mode) {
                .deterministic => null,
                .random => blk: {
                    entropy.fill(&noise);
                    break :blk &noise;
                },
            };

            var generator: NonceGenerator = .init(secret_key, &reduced_hash, noise_arg);
            defer wipe(&generator);
            while (true) {
                var k = generator.next();
                defer wipe(&k);
                var k_bytes = k.toBytes(.big);
                defer wipe(&k_bytes);
                if (comptime build_options.crypto == .native and
                    Curve == crypto.ecc.P384 and fastp.compiled)
                {
                    if (!@inComptime()) {
                        var raw: [96]u8 = undefined;
                        const ok = ct.declassifyValue(
                            fastp.sign(secret_key, &k_bytes, &digest, &raw),
                        );
                        if (ok) {
                            ct.declassify(&raw);
                            const signature: Scheme.Signature = .{
                                .r = raw[0..48].*,
                                .s = raw[48..96].*,
                            };
                            return writeDer(signature, out);
                        }
                    }
                }
                var xs = blk: {
                    if (comptime build_options.crypto == .native and
                        Curve == crypto.ecc.P256 and p256_nistz.compiled)
                    {
                        if (!@inComptime() and p256_nistz.available()) {
                            var x_out: [32]u8 = undefined;
                            p256_nistz.baseMulX(&k_bytes, &x_out) catch unreachable;
                            break :blk x_out;
                        }
                    }
                    const p = Curve.basePoint.mul(k_bytes, .big) catch unreachable;
                    break :blk p.affineCoordinates().x.toBytes(.big);
                };
                // `xs` is the affine x-coordinate of the public nonce commitment
                // `R = k*G` whose reduction mod q is emitted directly as `r`.
                ct.declassify(&xs);
                const r = reduce(xs);
                if (ct.declassifyValue(r.isZero())) {
                    generator.reject();
                    continue;
                }
                var k_inv = k.invert();
                defer wipe(&k_inv);
                var zrs = h.add(r.mul(x));
                defer wipe(&zrs);
                const s = k_inv.mul(zrs);
                if (ct.declassifyValue(s.isZero())) {
                    generator.reject();
                    continue;
                }
                var r_bytes = r.toBytes(.big);
                var s_bytes = s.toBytes(.big);
                ct.declassify(&r_bytes);
                ct.declassify(&s_bytes);
                const signature: Scheme.Signature = .{
                    .r = r_bytes,
                    .s = s_bytes,
                };
                return writeDer(signature, out);
            }
        }

        fn writeDer(signature: Scheme.Signature, out: []u8) Error![]const u8 {
            if (out.len >= der_length_max) {
                const buffer: *[der_length_max]u8 = @ptrCast(out.ptr);
                return signature.toDer(buffer);
            }
            var buffer: [der_length_max]u8 = undefined;
            const der = signature.toDer(&buffer);
            if (out.len < der.len) return error.BufferTooShort;
            @memcpy(out[0..der.len], der);
            return out[0..der.len];
        }

        pub const VerifyError = error{ InvalidEncoding, SignatureVerificationFailed };

        /// Strict RFC 3279 DER: SEQUENCE of two positive minimal INTEGERs.
        /// std's `Signature.fromDer` accepts extra leading zeroes and missing
        /// sign pads, which would let the same signature verify under several
        /// byte strings and diverge from the libcrypto lanes.
        pub fn isCanonicalDer(der: []const u8) bool {
            if (der.len < 8 or der.len > 127) return false;
            if (der[0] != 0x30 or der[1] != der.len - 2) return false;
            var i: usize = 2;
            for (0..2) |_| {
                if (i + 2 > der.len or der[i] != 0x02) return false;
                const len: usize = der[i + 1];
                i += 2;
                if (len == 0 or len > scalar_length + 1 or i + len > der.len) return false;
                const body = der[i..][0..len];
                if (body[0] & 0x80 != 0) return false;
                if (len > 1 and body[0] == 0 and body[1] & 0x80 == 0) return false;
                i += len;
            }
            return i == der.len;
        }

        /// RFC 8446 §4.2.3 — verify DER ECDSA over a SEC1 key on the named
        /// curve. A malformed key and a bad signature stay distinguishable.
        pub fn verify(
            public_key: []const u8,
            msg: []const u8,
            encoded_signature: []const u8,
        ) VerifyError!void {
            const key = Scheme.PublicKey.fromSec1(public_key) catch
                return error.InvalidEncoding;
            key.p.rejectIdentity() catch return error.InvalidEncoding;
            if (!isCanonicalDer(encoded_signature)) return error.InvalidEncoding;
            const signature = Scheme.Signature.fromDer(encoded_signature) catch
                return error.InvalidEncoding;

            if (comptime build_options.crypto == .native and
                Curve == crypto.ecc.P256 and p256_nistz.compiled)
            {
                if (!@inComptime() and p256_nistz.available()) {
                    if (!isValidScalarBe(&signature.r) or !isValidScalarBe(&signature.s))
                        return error.SignatureVerificationFailed;
                    const r = scalarFromCanonicalBe(signature.r);
                    const s = scalarFromCanonicalBe(signature.s);
                    const s_inv = s.invert();

                    var digest: [Hash.digest_length]u8 = undefined;
                    Hash.hash(msg, &digest, .{});
                    const z = reduce(digest);
                    // Preserve std's verifier behavior for a zero reduced digest.
                    if (z.isZero()) return error.SignatureVerificationFailed;
                    const v1 = z.mul(s_inv).toBytes(.big);
                    const v2 = r.mul(s_inv).toBytes(.big);
                    var x: [32]u8 = undefined;
                    p256_nistz.doubleScalarMulX(&v1, key.p, &v2, &x) catch
                        return error.SignatureVerificationFailed;
                    const v = reduce(x).toBytes(.big);
                    if (!mem.eql(u8, &v, &signature.r))
                        return error.SignatureVerificationFailed;
                    return;
                }
            }
            if (comptime build_options.crypto == .native and
                Curve == crypto.ecc.P384 and fastp.compiled)
            {
                if (!@inComptime()) {
                    if (!isValidScalarBe(&signature.r) or !isValidScalarBe(&signature.s))
                        return error.SignatureVerificationFailed;
                    var digest: [Hash.digest_length]u8 = undefined;
                    Hash.hash(msg, &digest, .{});
                    const z = reduce(digest);
                    if (z.isZero()) return error.SignatureVerificationFailed;
                    var raw_sig: [96]u8 = undefined;
                    @memcpy(raw_sig[0..48], &signature.r);
                    @memcpy(raw_sig[48..96], &signature.s);
                    // SEC 1 §2.3.3 — accept compressed and uncompressed keys.
                    const uncompressed = key.p.toUncompressedSec1();
                    const xy: *const [96]u8 = uncompressed[1..];
                    if (!fastp.verify(xy, &digest, &raw_sig))
                        return error.SignatureVerificationFailed;
                    return;
                }
            }
            signature.verify(msg, key) catch return error.SignatureVerificationFailed;
        }
    };
}

// RFC 6979 §2.2 — the private scalar must be in [1, q-1].
test "ECDSA rejects zero and non-canonical private scalars" {
    const P256 = Ecdsa(crypto.ecc.P256, crypto.hash.sha2.Sha256);
    var out: P256.DerSignatureBuffer = undefined;
    const zero: [crypto.ecc.P256.scalar.encoded_length]u8 = @splat(0);
    try testing.expectError(
        error.InvalidPrivateKey,
        P256.sign(&zero, "sample", &out, .deterministic),
    );
    const too_large: [crypto.ecc.P256.scalar.encoded_length]u8 = @splat(0xff);
    try testing.expectError(
        error.InvalidPrivateKey,
        P256.sign(&too_large, "sample", &out, .deterministic),
    );
}
