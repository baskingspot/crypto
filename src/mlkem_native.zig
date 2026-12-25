//! Native FIPS 203 ML-KEM with runtime-dispatched Keccak (#23).
//!
//! Derived from Zig 0.17.1 std.crypto.kem.ml_kem (MIT), with the SHA-3/SHAKE
//! seam redirected to OpenSSL's AVX2 and ARMv8 permutation kernels. The K-PKE,
//! NTT, sampling, serialization, and implicit-rejection logic retain std's
//! independently tested FIPS 203 implementation.
//!
//! Original std documentation:
//!
//! Implementation of the IND-CCA2 post-quantum secure key encapsulation mechanism (KEM)
//! ML-KEM (NIST FIPS-203 publication) and CRYSTALS-Kyber (v3.02/"draft00" CFRG draft).
//!
//! The `nist` namespace implements the FIPS 203 ML-KEM-768 and ML-KEM-1024
//! parameter sets.
//!
//! Quoting from the CFRG I-D:
//!
//! Kyber is not a Diffie-Hellman (DH) style non-interactive key
//! agreement, but instead, Kyber is a Key Encapsulation Method (KEM).
//! In essence, a KEM is a Public-Key Encryption (PKE) scheme where the
//! plaintext cannot be specified, but is generated as a random key as
//! part of the encryption. A KEM can be transformed into an unrestricted
//! PKE using HPKE (RFC9180). On its own, a KEM can be used as a key
//! agreement method in TLS.
//!
//! Kyber is an IND-CCA2 secure KEM. It is constructed by applying a
//! Fujisaki--Okamato style transformation on InnerPKE, which is the
//! underlying IND-CPA secure Public Key Encryption scheme. We cannot
//! use InnerPKE directly, as its ciphertexts are malleable.
//!
//! ```
//!                     F.O. transform
//!     InnerPKE   ---------------------->   Kyber
//!     IND-CPA                              IND-CCA2
//! ```
//!
//! Kyber is a lattice-based scheme.  More precisely, its security is
//! based on the learning-with-errors-and-rounding problem in module
//! lattices (MLWER).  The underlying polynomial ring R (defined in
//! Section 5) is chosen such that multiplication is very fast using the
//! number theoretic transform (NTT, see Section 5.1.3).
//!
//! An InnerPKE private key is a vector _s_ over R of length k which is
//! _small_ in a particular way.  Here k is a security parameter akin to
//! the size of a prime modulus.  For Kyber512, which targets AES-128's
//! security level, the value of k is 2.
//!
//! The public key consists of two values:
//!
//! * _A_ a uniformly sampled k by k matrix over R _and_
//!
//! * _t = A s + e_, where e is a suitably small masking vector.
//!
//! Distinguishing between such A s + e and a uniformly sampled t is the
//! module learning-with-errors (MLWE) problem.  If that is hard, then it
//! is also hard to recover the private key from the public key as that
//! would allow you to distinguish between those two.
//!
//! To save space in the public key, A is recomputed deterministically
//! from a seed _rho_.
//!
//! A ciphertext for a message m under this public key is a pair (c_1,
//! c_2) computed roughly as follows:
//!
//! c_1 = Compress(A^T r + e_1, d_u)
//! c_2 = Compress(t^T r + e_2 + Decompress(m, 1), d_v)
//!
//! where
//!
//! * e_1, e_2 and r are small blinds;
//!
//! * Compress(-, d) removes some information, leaving d bits per
//!   coefficient and Decompress is such that Compress after Decompress
//!   does nothing and
//!
//! * d_u, d_v are scheme parameters.
//!
//! Distinguishing such a ciphertext and uniformly sampled (c_1, c_2) is
//! an example of the full MLWER problem, see section 4.4 of [KyberV302].
//!
//! To decrypt the ciphertext, one computes
//!
//! m = Compress(Decompress(c_2, d_v) - s^T Decompress(c_1, d_u), 1).
//!
//! It it not straight-forward to see that this formula is correct.  In
//! fact, there is negligible but non-zero probability that a ciphertext
//! does not decrypt correctly given by the DFP column in Table 4.  This
//! failure probability can be computed by a careful automated analysis
//! of the probabilities involved, see kyber_failure.py of [SecEst].
//!
//! [KyberV302](https://pq-crystals.org/kyber/data/kyber-specification-round3-20210804.pdf)
//! [I-D](https://github.com/bwesterb/draft-schwabe-cfrg-kyber)
//! [SecEst](https://github.com/pq-crystals/security-estimates)

// TODO
//
// - Can we track bounds of coefficients using comptime types without
//   duplicating code?
// - Would be neater to have tests closer to the thing under test.
// - When generating a keypair, we have a copy of the inner public key with
//   its large matrix A in both the public key and the private key. In Go we
//   can just have a pointer in the private key to the public key, but
//   how do we do this elegantly in Zig?

const std = @import("std");
const builtin = @import("builtin");

const testing = std.testing;
const assert = std.debug.assert;
const Io = std.Io;
const crypto = std.crypto;
const errors = std.crypto.errors;
const math = std.math;
const mem = std.mem;
const print = std.debug.print;
const stdx = @import("stdx");
const sha3 = @import("mlkem_keccak.zig");

const RndGen = std.Random.DefaultPrng;

// Q is the modulus q ≡ 3329 = 2¹¹ + 2¹⁰ + 2⁸ + 1
// ziglint-ignore: Z006 — retain the derived std implementation.
const Q: i16 = 3329;

// Montgomery R = 2^16 mod Q (for Montgomery multiplication)
// ziglint-ignore: Z006 — retain the derived std implementation.
const R: i32 = 1 << 16;

// N is the degree of polynomials (polynomial ring dimension)
// ziglint-ignore: Z006 — retain the derived std implementation.
const N: usize = 256;

// eta2 is the size of "small" vectors used in encryption blinds
const eta2: u8 = 2;

const Params = struct {
    name: []const u8,

    // Width and height of the matrix A.
    k: u8,

    // Size of "small" vectors used in private key and encryption blinds.
    eta1: u8,

    // How many bits to retain of u, the private-key independent part
    // of the ciphertext.
    du: u8,

    // How many bits to retain of v, the private-key dependent part
    // of the ciphertext.
    dv: u8,
};

pub const nist = struct {
    // ziglint-ignore: Z032 — retain the derived std implementation.
    pub const MLKem768 = Kyber(.{
        .name = "ML-KEM-768",
        .k = 3,
        .eta1 = 2,
        .du = 10,
        .dv = 4,
    });

    // ziglint-ignore: Z032 — retain the derived std implementation.
    pub const MLKem1024 = Kyber(.{
        .name = "ML-KEM-1024",
        .k = 4,
        .eta1 = 2,
        .du = 11,
        .dv = 5,
    });
};

const modes = [_]type{
    nist.MLKem768,
    nist.MLKem1024,
};
const h_length: usize = 32;
const inner_seed_length: usize = 32;
const common_encaps_seed_length: usize = 32;
const common_shared_key_size: usize = 32;

fn Kyber(comptime p: Params) type {
    return struct {
        // Size of a ciphertext, in bytes.
        pub const ciphertext_length = Poly.compressedSize(p.du) * p.k + Poly.compressedSize(p.dv);

        const Self = @This();
        const V = PolyVec(p.k);
        const M = Mat(p.k);

        /// Length (in bytes) of a shared secret.
        pub const shared_length = common_shared_key_size;
        /// Length (in bytes) of a seed for deterministic encapsulation.
        pub const encaps_seed_length = common_encaps_seed_length;
        /// Length (in bytes) of a seed for key generation.
        pub const seed_length: usize = inner_seed_length + shared_length;
        /// Algorithm name.
        pub const name = p.name;

        /// A shared secret, and an encapsulated (encrypted) representation of it.
        pub const EncapsulatedSecret = struct {
            shared_secret: [shared_length]u8,
            ciphertext: [ciphertext_length]u8,
        };

        /// A Kyber public key.
        pub const PublicKey = struct {
            pk: InnerPk,

            // Cached
            hpk: [h_length]u8, // H(pk)

            /// Size of a serialized representation of the key, in bytes.
            pub const encoded_length = InnerPk.encoded_length;

            /// Generates a shared secret, encapsulated for the public key,
            /// using random bytes.
            ///
            /// This is recommended over `encapsDeterministic`.
            pub fn encaps(pk: PublicKey, io: Io) EncapsulatedSecret {
                defer crypto.secureZero(u8, mem.asBytes(@constCast(&pk)));
                var m: [inner_plaintext_length]u8 = undefined;
                defer crypto.secureZero(u8, &m);
                io.random(&m);
                var ret: EncapsulatedSecret = undefined;
                defer crypto.secureZero(u8, mem.asBytes(&ret));
                encapsInner(&pk, &m, &ret);
                return ret;
            }

            /// Generates a shared secret, encapsulated for the public key,
            /// using the provided seed.
            ///
            /// Calling `encaps` instead is recommended.
            pub fn encapsDeterministic(
                pk: PublicKey,
                seed: *const [encaps_seed_length]u8,
            ) EncapsulatedSecret {
                defer crypto.secureZero(u8, mem.asBytes(@constCast(&pk)));
                var m: [inner_plaintext_length]u8 = undefined;
                defer crypto.secureZero(u8, &m);
                @memcpy(&m, seed);
                var ret: EncapsulatedSecret = undefined;
                defer crypto.secureZero(u8, mem.asBytes(&ret));
                encapsInner(&pk, &m, &ret);
                return ret;
            }

            /// Deterministically encapsulates into caller-owned storage without
            /// copying the expanded public key.
            pub fn encapsDeterministicInto(
                pk: *const PublicKey,
                seed: *const [encaps_seed_length]u8,
                out: *EncapsulatedSecret,
            ) void {
                var m: [inner_plaintext_length]u8 = undefined;
                defer crypto.secureZero(u8, &m);
                @memcpy(&m, seed);
                encapsInner(pk, &m, out);
            }

            fn encapsInner(
                pk: *const PublicKey,
                m: *[inner_plaintext_length]u8,
                out: *EncapsulatedSecret,
            ) void {
                // (K', r) = G(m ‖ H(pk))
                var kr: [inner_plaintext_length + h_length]u8 = undefined;
                defer crypto.secureZero(u8, &kr);
                var g: sha3.Sha3_512 = .init(.{});
                defer crypto.secureZero(u8, mem.asBytes(&g));
                g.update(m);
                g.update(&pk.hpk);
                g.final(&kr);

                // c = innerEncrypt(pk, m, r)
                pk.pk.encryptInto(m, kr[32..64], &out.ciphertext);

                @memcpy(&out.shared_secret, kr[0..shared_length]); // ML-KEM: K = K'
            }

            /// Serializes the key into a byte array.
            pub fn toBytes(pk: PublicKey) [encoded_length]u8 {
                return pk.pk.toBytes();
            }

            /// Deserializes the key from a byte array.
            pub fn fromBytes(buf: *const [encoded_length]u8) errors.NonCanonicalError!PublicKey {
                var ret: PublicKey = undefined;
                ret.pk = try InnerPk.fromBytes(buf[0..InnerPk.encoded_length]);
                sha3.Sha3_256.hash(buf, &ret.hpk, .{});
                return ret;
            }
        };

        /// A Kyber secret key.
        pub const SecretKey = struct {
            sk: InnerSk,
            pk: InnerPk,
            hpk: [h_length]u8, // H(pk)
            z: [shared_length]u8,

            /// Size of a serialized representation of the key, in bytes.
            pub const encoded_length: usize =
                InnerSk.encoded_length + InnerPk.encoded_length + h_length + shared_length;

            /// Decapsulates the shared secret within ct using the private key.
            pub fn decaps(sk: SecretKey, ct: *const [ciphertext_length]u8) ![shared_length]u8 {
                defer crypto.secureZero(u8, mem.asBytes(@constCast(&sk)));
                var ret: [shared_length]u8 = undefined;
                defer crypto.secureZero(u8, &ret);
                try decapsInner(&sk, ct, &ret);
                return ret;
            }

            /// Decapsulates into caller-owned storage without copying the
            /// expanded secret key.
            pub fn decapsInto(
                sk: *const SecretKey,
                ct: *const [ciphertext_length]u8,
                out: *[shared_length]u8,
            ) !void {
                try decapsInner(sk, ct, out);
            }

            fn decapsInner(
                sk: *const SecretKey,
                ct: *const [ciphertext_length]u8,
                out: *[shared_length]u8,
            ) !void {
                // m' = innerDec(ct)
                var m2: [inner_plaintext_length]u8 = undefined;
                defer crypto.secureZero(u8, &m2);
                sk.sk.decrypt(ct, &m2);

                // (K'', r') = G(m' ‖ H(pk))
                var kr2: [64]u8 = undefined;
                defer crypto.secureZero(u8, &kr2);
                var g: sha3.Sha3_512 = .init(.{});
                defer crypto.secureZero(u8, mem.asBytes(&g));
                g.update(&m2);
                g.update(&sk.hpk);
                g.final(&kr2);

                // ct' = innerEnc(pk, m', r')
                var ct2: [ciphertext_length]u8 = undefined;
                defer crypto.secureZero(u8, &ct2);
                sk.pk.encryptInto(&m2, kr2[32..64], &ct2);

                // ML-KEM: K = K'' if ct == ct', else K = J(z || c) per FIPS 203
                var k_bar: [shared_length]u8 = undefined;
                defer crypto.secureZero(u8, &k_bar);
                var j: sha3.Shake256 = .init(.{});
                defer crypto.secureZero(u8, mem.asBytes(&j));
                j.update(&sk.z);
                j.update(ct);
                j.squeeze(&k_bar);
                cmov(
                    shared_length,
                    kr2[0..shared_length],
                    &k_bar,
                    ctneqMask(ciphertext_length, ct, &ct2),
                );
                @memcpy(out, kr2[0..shared_length]);
            }

            /// Serializes the key into a byte array.
            pub fn toBytes(sk: SecretKey) [encoded_length]u8 {
                defer crypto.secureZero(u8, mem.asBytes(@constCast(&sk)));
                var ret = sk.sk.toBytes() ++ sk.pk.toBytes() ++ sk.hpk ++ sk.z;
                defer crypto.secureZero(u8, &ret);
                return ret;
            }

            /// Deserializes the key from a byte array.
            ///
            /// FIPS 203 section 7.3 checks: dk_PKE must be the canonical
            /// encoding of hat(s), and the stored H(ek) must equal the hash of
            /// the stored encapsulation key.
            pub fn fromBytes(buf: *const [encoded_length]u8) errors.NonCanonicalError!SecretKey {
                var ret: SecretKey = undefined;
                defer crypto.secureZero(u8, mem.asBytes(&ret));
                comptime var s: usize = 0;
                const sk_bytes = buf[s .. s + InnerSk.encoded_length];
                ret.sk = InnerSk.fromBytes(sk_bytes);
                var reencoded = ret.sk.toBytes();
                defer crypto.secureZero(u8, &reencoded);
                if (ctneqMask(InnerSk.encoded_length, &reencoded, sk_bytes) != 0)
                    return error.NonCanonical;
                s += InnerSk.encoded_length;
                ret.pk = try InnerPk.fromBytes(buf[s .. s + InnerPk.encoded_length]);
                s += InnerPk.encoded_length;
                ret.hpk = buf[s..][0..h_length].*;
                s += h_length;
                ret.z = buf[s..][0..shared_length].*;
                const pk_bytes = ret.pk.toBytes();
                var hpk: [h_length]u8 = undefined;
                defer crypto.secureZero(u8, &hpk);
                sha3.Sha3_256.hash(&pk_bytes, &hpk, .{});
                if (!mem.eql(u8, &ret.hpk, &hpk)) return error.NonCanonical;
                return ret;
            }
        };

        /// A Kyber key pair.
        pub const KeyPair = struct {
            secret_key: SecretKey,
            public_key: PublicKey,

            /// Deterministically derive a key pair from a cryptograpically secure secret seed.
            ///
            /// Except in tests, applications should generally call `generate()` instead
            /// of this function.
            pub fn generateDeterministic(seed: [seed_length]u8) !KeyPair {
                defer crypto.secureZero(u8, @constCast(&seed));
                var ret: KeyPair = undefined;
                defer crypto.secureZero(u8, mem.asBytes(&ret));
                try generateDeterministicInto(&seed, &ret);
                return ret;
            }

            /// Deterministically derives a key pair in caller-owned storage.
            pub fn generateDeterministicInto(seed: *const [seed_length]u8, out: *KeyPair) !void {
                errdefer crypto.secureZero(u8, mem.asBytes(out));

                // Generate inner key
                innerKeyFromSeed(
                    seed[0..inner_seed_length],
                    &out.public_key.pk,
                    &out.secret_key.sk,
                );
                out.secret_key.pk = out.public_key.pk;

                // Copy over z without materializing an array temporary.
                @memcpy(&out.secret_key.z, seed[inner_seed_length..seed_length]);

                // Compute H(pk)
                sha3.Sha3_256.hash(&out.public_key.pk.toBytes(), &out.secret_key.hpk, .{});
                out.public_key.hpk = out.secret_key.hpk;
            }

            /// Generate a new, random key pair.
            pub fn generate(io: Io) KeyPair {
                var random_seed: [seed_length]u8 = undefined;
                defer crypto.secureZero(u8, &random_seed);
                var ret: KeyPair = undefined;
                defer crypto.secureZero(u8, mem.asBytes(&ret));
                while (true) {
                    io.random(&random_seed);
                    generateDeterministicInto(&random_seed, &ret) catch {
                        @branchHint(.unlikely);
                        continue;
                    };
                    return ret;
                }
            }
        };

        // Size of plaintexts of the in
        const inner_plaintext_length: usize = Poly.compressedSize(1);

        const InnerPk = struct {
            rho: [32]u8, // ρ, the seed for the matrix A
            th: V, // NTT(t), normalized

            // Cached values
            aT: M,

            const encoded_length = V.encoded_length + 32;

            fn encryptInto(
                pk: *const InnerPk,
                pt: *const [inner_plaintext_length]u8,
                seed: *const [32]u8,
                out: *[ciphertext_length]u8,
            ) void {
                // Sample r, e₁ and e₂ appropriately.
                var rh: V = undefined;
                defer crypto.secureZero(u8, mem.asBytes(&rh));
                V.noiseInto(p.eta1, 0, seed, &rh);
                rh.ntt();
                rh.barrettReduce();
                var e1: V = undefined;
                defer crypto.secureZero(u8, mem.asBytes(&e1));
                V.noiseInto(eta2, p.k, seed, &e1);
                var e2: Poly = undefined;
                defer crypto.secureZero(u8, mem.asBytes(&e2));
                Poly.noiseInto(eta2, 2 * p.k, seed, &e2);

                // Next we compute u = Aᵀ r + e₁.  First Aᵀ.
                var u: V = undefined;
                defer crypto.secureZero(u8, mem.asBytes(&u));
                for (0..p.k) |i| {
                    // Note that coefficients of r are bounded by q and those of Aᵀ
                    // are bounded by 4.5q and so their product is bounded by 2¹⁵q
                    // as required for multiplication.
                    pk.aT.rows[i].dotHatInto(&rh, &u.ps[i]);
                }

                // Aᵀ and r were not in Montgomery form, so the Montgomery
                // multiplications in the inner product added a factor R⁻¹ which
                // the InvNTT cancels out.
                u.barrettReduce();
                u.invNTT();
                u.add(&e1);
                u.normalize();

                // Next, compute v = <t, r> + e₂ + Decompress_q(m, 1).
                var v: Poly = undefined;
                defer crypto.secureZero(u8, mem.asBytes(&v));
                pk.th.dotHatInto(&rh, &v);
                v.barrettReduce();
                v.invNTT();
                var message: Poly = undefined;
                defer crypto.secureZero(u8, mem.asBytes(&message));
                Poly.decompressInto(1, pt, &message);
                v.add(&message);
                v.add(&e2);
                v.normalize();

                const vu_size = comptime V.compressedSize(p.du);
                u.compressInto(p.du, out[0..vu_size]);
                v.compressInto(p.dv, out[vu_size..ciphertext_length]);
            }

            fn toBytes(pk: InnerPk) [encoded_length]u8 {
                return pk.th.toBytes() ++ pk.rho;
            }

            fn fromBytes(buf: *const [encoded_length]u8) errors.NonCanonicalError!InnerPk {
                var ret: InnerPk = undefined;

                const th_bytes = buf[0..V.encoded_length];
                ret.th = V.fromBytes(th_bytes);
                ret.th.normalize();

                // Verify that the coefficients used a canonical representation.
                if (!mem.eql(u8, &ret.th.toBytes(), th_bytes)) {
                    return error.NonCanonical;
                }

                ret.rho = buf[V.encoded_length..encoded_length].*;
                ret.aT = M.uniform(ret.rho, true);
                return ret;
            }
        };

        // Private key of the inner PKE
        const InnerSk = struct {
            sh: V, // NTT(s), normalized
            const encoded_length = V.encoded_length;

            fn decrypt(
                sk: *const InnerSk,
                ct: *const [ciphertext_length]u8,
                out: *[inner_plaintext_length]u8,
            ) void {
                var u: V = undefined;
                defer crypto.secureZero(u8, mem.asBytes(&u));
                V.decompressInto(p.du, ct[0..comptime V.compressedSize(p.du)], &u);
                var message: Poly = undefined;
                defer crypto.secureZero(u8, mem.asBytes(&message));
                Poly.decompressInto(
                    p.dv,
                    ct[comptime V.compressedSize(p.du)..ciphertext_length],
                    &message,
                );

                // Compute m = v - <s, NTT(u)> without return-value copies.
                u.ntt();
                var su: Poly = undefined;
                defer crypto.secureZero(u8, mem.asBytes(&su));
                sk.sh.dotHatInto(&u, &su);
                su.barrettReduce();
                su.invNTT();
                message.sub(&su);
                message.normalize();
                message.compressInto(1, out);
            }

            fn toBytes(sk: InnerSk) [encoded_length]u8 {
                defer crypto.secureZero(u8, mem.asBytes(@constCast(&sk)));
                var ret = sk.sh.toBytes();
                defer crypto.secureZero(u8, &ret);
                return ret;
            }

            fn fromBytes(buf: *const [encoded_length]u8) InnerSk {
                var ret: InnerSk = undefined;
                defer crypto.secureZero(u8, mem.asBytes(&ret));
                ret.sh = V.fromBytes(buf);
                ret.sh.normalize();
                return ret;
            }
        };

        // Derives inner PKE keypair from given seed.
        fn innerKeyFromSeed(seed: *const [inner_seed_length]u8, pk: *InnerPk, sk: *InnerSk) void {
            var expanded_seed: [64]u8 = undefined;
            defer crypto.secureZero(u8, &expanded_seed);
            var h: sha3.Sha3_512 = .init(.{});
            defer crypto.secureZero(u8, mem.asBytes(&h));
            h.update(seed);
            h.update(&[1]u8{p.k});
            h.final(&expanded_seed);
            pk.rho = expanded_seed[0..32].*;
            const sigma = expanded_seed[32..64];
            pk.aT = M.uniform(pk.rho, false); // Expand ρ to A; we'll transpose later on

            // Sample secret vector s.
            var sh: V = undefined;
            defer crypto.secureZero(u8, mem.asBytes(&sh));
            V.noiseInto(p.eta1, 0, sigma, &sh);
            sh.ntt();
            sh.normalize();
            sk.sh = sh;

            var eh: V = undefined; // sample blind e.
            defer crypto.secureZero(u8, mem.asBytes(&eh));
            V.noiseInto(p.eta1, p.k, sigma, &eh);
            eh.ntt();
            var th: V = undefined;
            defer crypto.secureZero(u8, mem.asBytes(&th));

            // Next, we compute t = A s + e.
            for (0..p.k) |i| {
                // Note that coefficients of s are bounded by q and those of A
                // are bounded by 4.5q and so their product is bounded by 2¹⁵q
                // as required for multiplication.
                // A and s were not in Montgomery form, so the Montgomery
                // multiplications in the inner product added a factor R⁻¹ which
                // we'll cancel out with toMont().  This will also ensure the
                // coefficients of th are bounded in absolute value by q.
                pk.aT.rows[i].dotHatInto(&sk.sh, &th.ps[i]);
                th.ps[i].toMont();
            }

            th.add(&eh);
            th.normalize();
            pk.th = th; // bounded by 8q
            pk.aT = pk.aT.transpose();
        }
    };
}

// R mod q
const r_mod_q: i32 = @rem(@as(i32, R), Q);

// R² mod q
const r2_mod_q: i32 = @rem(r_mod_q * r_mod_q, Q);

// ζ is the degree 256 primitive root of unity used for the NTT.
const zeta: i16 = 17;

// (128)⁻¹ R². Used in inverse NTT.
const r2_over_128: i32 = @mod(invertMod(128, Q) * r2_mod_q, Q);

// zetas lists precomputed powers of the primitive root of unity in
// Montgomery representation used for the NTT:
//
//  zetas[i] = ζᵇʳᵛ⁽ⁱ⁾ R mod q
//
// where ζ = 17, brv(i) is the bitreversal of a 7-bit number and R=2¹⁶ mod q.
const zetas = computeZetas();

// invNTTReductions keeps track of which coefficients to apply Barrett
// reduction to in Poly.invNTT().
//
// Generated lazily: once a butterfly is computed which is about to
// overflow the i16, the largest coefficient is reduced.  If that is
// not enough, the other coefficient is reduced as well.
//
// This is actually optimal, as proven in https://eprint.iacr.org/2020/1377.pdf
const inv_ntt_reductions = [_]i16{
    -1, // after layer 1
    -1, // after layer 2
    16,
    17,
    48,
    49,
    80,
    81,
    112,
    113,
    144,
    145,
    176,
    177,
    208,
    209,
    240, 241, -1, // after layer 3
    0,   1,   32,
    33,  34,  35,
    64,  65,  96,
    97,  98,  99,
    128, 129,
    160, 161, 162, 163, 192, 193, 224, 225, 226, 227, -1, // after layer 4
    2,   3,   66,  67,  68,  69,  70,  71,  130, 131, 194,
    195, 196, 197,
    198, 199, -1, // after layer 5
    4,   5,   6,
    7,   132, 133,
    134, 135, 136,
    137, 138, 139,
    140, 141,
    142, 143, -1, // after layer 6
    -1, //  after layer 7
};

test "invNTTReductions bounds" {
    // Checks whether the reductions proposed by invNTTReductions
    // don't overflow during invNTT().
    var xs: [256]i32 = @splat(1); // start at |x| ≤ q

    var r: usize = 0;
    var layer: math.Log2Int(usize) = 1;
    while (layer < 8) : (layer += 1) {
        const w = @as(usize, 1) << layer;
        var i: usize = 0;

        while (i + w < 256) {
            xs[i] = xs[i] + xs[i + w];
            try testing.expect(xs[i] <= 9); // we can't exceed 9q
            xs[i + w] = 1;
            i += 1;
            if (@mod(i, w) == 0) {
                i += w;
            }
        }

        while (true) {
            const j = inv_ntt_reductions[r];
            r += 1;
            if (j < 0) {
                break;
            }
            xs[@as(usize, @intCast(j))] = 1;
        }
    }
}

fn invertMod(a: anytype, p: @TypeOf(a)) @TypeOf(a) {
    const r = extendedEuclidean(@TypeOf(a), a, p);
    assert(r.gcd == 1);
    return r.x;
}

// Reduce mod q for testing.
fn modQ32(x: i32) i16 {
    var y = @as(i16, @intCast(@rem(x, @as(i32, Q))));
    if (y < 0) {
        y += Q;
    }
    return y;
}

// Given -2¹⁵ q ≤ x < 2¹⁵ q, returns -q < y < q with x 2⁻¹⁶ = y (mod q).
const q_inv = invertMod(@as(i32, Q), R);
const I16x8 = @Vector(8, i16);
const I32x8 = @Vector(8, i32);

fn montReduceVec(comptime lanes: usize, x: @Vector(lanes, i32)) @Vector(lanes, i16) {
    const Wide = @Vector(lanes, i32);
    const m: @Vector(lanes, i16) = @truncate(x *% @as(Wide, @splat(q_inv)));
    const m_wide: Wide = m;
    const y_r = x - m_wide * @as(Wide, @splat(Q));
    const bits: @Vector(lanes, u32) = @bitCast(y_r);
    const shifted: @Vector(lanes, u16) = @truncate(bits >> @as(@Vector(lanes, u5), @splat(16)));
    return @bitCast(shifted);
}

fn montReduce8(x: I32x8) I16x8 {
    return montReduceVec(8, x);
}

fn montReduce(x: i32) i16 {
    // ziglint-ignore: Z006 — retain the derived std implementation.
    const qInv = comptime invertMod(@as(i32, Q), R);
    // This is Montgomery reduction with R=2¹⁶.
    //
    // Note gcd(2¹⁶, q) = 1 as q is prime.  Write q' := 62209 = q⁻¹ mod R.
    // First we compute
    //
    // m := ((x mod R) q') mod R
    //         = x q' mod R
    //    = int16(x q')
    //    = int16(int32(x) * int32(q'))
    //
    // Note that x q' might be as big as 2³² and could overflow the int32
    // multiplication in the last line.  However for any int32s a and b,
    // we have int32(int64(a)*int64(b)) = int32(a*b) and so the result is ok.
    const m: i16 = @truncate(@as(i32, @truncate(x *% qInv)));

    // Note that x - m q is divisible by R; indeed modulo R we have
    //
    //  x - m q ≡ x - x q' q ≡ x - x q⁻¹ q ≡ x - x = 0.
    //
    // We return y := (x - m q) / R.  Note that y is indeed correct as
    // modulo q we have
    //
    //  y ≡ x R⁻¹ - m q R⁻¹ = x R⁻¹
    //
    // and as both 2¹⁵ q ≤ m q, x < 2¹⁵ q, we have
    // 2¹⁶ q ≤ x - m q < 2¹⁶ and so q ≤ (x - m q) / R < q as desired.
    // ziglint-ignore: Z006 — retain the derived std implementation.
    const yR = x - @as(i32, m) * @as(i32, Q);
    return @bitCast(@as(u16, @truncate(@as(u32, @bitCast(yR)) >> 16)));
}

test "Test montReduce" {
    var rnd: RndGen = .init(0);
    for (0..1000) |_| {
        const bound = comptime @as(i32, Q) * (1 << 15);
        const x = rnd.random().intRangeLessThan(i32, -bound, bound);
        const y = montReduce(x);
        try testing.expect(-Q < y and y < Q);
        try testing.expectEqual(modQ32(x), modQ32(@as(i32, y) * R));
    }
}

// Given any x, return x R mod q where R=2¹⁶.
fn feToMont(x: i16) i16 {
    // Note |1353 x| ≤ 1353 2¹⁵ ≤ 13318 q ≤ 2¹⁵ q and so we're within
    // the bounds of montReduce.
    return montReduce(@as(i32, x) * r2_mod_q);
}

test "Test feToMont" {
    var x: i32 = -(1 << 15);
    while (x < 1 << 15) : (x += 1) {
        // ziglint-ignore: Z029 — retain the derived std implementation.
        const y = feToMont(@as(i16, @intCast(x)));
        // ziglint-ignore: Z029 — retain the derived std implementation.
        try testing.expectEqual(modQ32(@as(i32, y)), modQ32(x * r_mod_q));
    }
}

// Given any x, compute 0 ≤ y ≤ q with x = y (mod q).
//
// Beware: we might have feBarrettReduce(x) = q ≠ 0 for some x.  In fact,
// this happens if and only if x = -nq for some positive integer n.
fn feBarrettReduce8(x: I16x8) I16x8 {
    const wide: I32x8 = x;
    const quotient: I16x8 = @truncate(
        (wide * @as(I32x8, @splat(20159))) >> @as(@Vector(8, u5), @splat(26)),
    );
    return x -% quotient *% @as(I16x8, @splat(Q));
}

fn csubq8(x: I16x8) I16x8 {
    const subtracted = x - @as(I16x8, @splat(Q));
    return subtracted + ((subtracted >> @as(@Vector(8, u4), @splat(15))) & @as(I16x8, @splat(Q)));
}

fn feBarrettReduce(x: i16) i16 {
    // This is standard Barrett reduction.
    //
    // For any x we have x mod q = x - ⌊x/q⌋ q.  We will use 20159/2²⁶ as
    // an approximation of 1/q. Note that  0 ≤ 20159/2²⁶ - 1/q ≤ 0.135/2²⁶
    // and so | x 20156/2²⁶ - x/q | ≤ 2⁻¹⁰ for |x| ≤ 2¹⁶.  For all x
    // not a multiple of q, the number x/q is further than 1/q from any integer
    // and so ⌊x 20156/2²⁶⌋ = ⌊x/q⌋.  If x is a multiple of q and x is positive,
    // then x 20156/2²⁶ is larger than x/q so ⌊x 20156/2²⁶⌋ = ⌊x/q⌋ as well.
    // Finally, if x is negative multiple of q, then ⌊x 20156/2²⁶⌋ = ⌊x/q⌋-1.
    // Thus
    //                        [ q        if x=-nq for pos. integer n
    //  x - ⌊x 20156/2²⁶⌋ q = [
    //                        [ x mod q  otherwise
    //
    // To actually compute this, note that
    //
    //  ⌊x 20156/2²⁶⌋ = (20159 x) >> 26.
    return x -% @as(i16, @intCast((@as(i32, x) * 20159) >> 26)) *% Q;
}

test "Test Barrett reduction" {
    var x: i32 = -(1 << 15);
    while (x < 1 << 15) : (x += 1) {
        // ziglint-ignore: Z029 — retain the derived std implementation.
        var y1 = feBarrettReduce(@as(i16, @intCast(x)));
        const y2 = @mod(@as(i16, @intCast(x)), Q);
        if (x < 0 and @rem(-x, Q) == 0) {
            y1 -= Q;
        }
        try testing.expectEqual(y1, y2);
    }
}

// Returns x if x < q and x - q otherwise.  Assumes x ≥ -29439.
fn csubq(x: i16) i16 {
    var r = x;
    r -= Q;
    r += (r >> 15) & Q;
    return r;
}

test "Test csubq" {
    var x: i32 = -29439;
    while (x < 1 << 15) : (x += 1) {
        // ziglint-ignore: Z029 — retain the derived std implementation.
        const y1 = csubq(@as(i16, @intCast(x)));
        var y2 = @as(i16, @intCast(x));
        if (@as(i16, @intCast(x)) >= Q) {
            y2 -= Q;
        }
        try testing.expectEqual(y1, y2);
    }
}

// Computes zetas table used by ntt and invNTT.
fn computeZetas() [128]i16 {
    @setEvalBranchQuota(10000);
    var ret: [128]i16 = undefined;
    for (&ret, 0..) |*r, i| {
        const t = @as(i16, @intCast(modularPow(i32, zeta, @bitReverse(@as(u7, @intCast(i))), Q)));
        r.* = csubq(feBarrettReduce(feToMont(t)));
    }
    return ret;
}

// An element of our base ring R which are polynomials over ℤ_q
// modulo the equation Xᴺ = -1, where q=3329 and N=256.
//
// This type is also used to store NTT-transformed polynomials,
// see Poly.NTT().
//
// Coefficients aren't always reduced.  See Normalize().
const Poly = struct {
    cs: [N]i16,

    const encoded_length = N / 2 * 3;
    const zero: Poly = .{ .cs = @splat(0) };

    // Add b to a in place (coefficients not normalized).
    fn add(a: *Poly, b: *const Poly) void {
        for (0..N) |i| {
            a.cs[i] += b.cs[i];
        }
    }

    // Subtract b from a in place (coefficients not normalized).
    fn sub(a: *Poly, b: *const Poly) void {
        for (0..N) |i| {
            a.cs[i] -= b.cs[i];
        }
    }

    // Executes a forward "NTT" on p.
    //
    // Assumes the coefficients are in absolute value ≤q.  The resulting
    // coefficients are in absolute value ≤7q.  If the input is in Montgomery
    // form, then the result is in Montgomery form and so (by linearity of the NTT)
    // if the input is in regular form, then the result is also in regular form.
    fn ntt(p: *Poly) void {
        // Note that ℤ_q does not have a primitive 512ᵗʰ root of unity (as 512
        // does not divide into q-1) and so we cannot do a regular NTT.  ℤ_q
        // does have a primitive 256ᵗʰ root of unity, the smallest of which
        // is ζ := 17.
        //
        // Recall that our base ring R := ℤ_q[x] / (x²⁵⁶ + 1).  The polynomial
        // x²⁵⁶+1 will not split completely (as its roots would be 512ᵗʰ roots
        // of unity.)  However, it does split almost (using ζ¹²⁸ = -1):
        //
        // x²⁵⁶ + 1 = (x²)¹²⁸ - ζ¹²⁸
        //          = ((x²)⁶⁴ - ζ⁶⁴)((x²)⁶⁴ + ζ⁶⁴)
        //          = ((x²)³² - ζ³²)((x²)³² + ζ³²)
        //            ((x²)³² - ζ⁹⁶)((x²)³² + ζ⁹⁶)
        //          ⋮
        //          = (x² - ζ)(x² + ζ)(x² - ζ⁶⁵)(x² + ζ⁶⁵) … (x² + ζ¹²⁷)
        //
        // Note that the powers of ζ that appear (from the second line down) are
        // in binary
        //
        // 0100000 1100000
        // 0010000 1010000 0110000 1110000
        // 0001000 1001000 0101000 1101000 0011000 1011000 0111000 1111000
        //         …
        //
        // That is: brv(2), brv(3), brv(4), …, where brv(x) denotes the 7-bit
        // bitreversal of x.  These powers of ζ are given by the Zetas array.
        //
        // The polynomials x² ± ζⁱ are irreducible and coprime, hence by
        // the Chinese Remainder Theorem we know
        //
        //  ℤ_q[x]/(x²⁵⁶+1) → ℤ_q[x]/(x²-ζ) x … x  ℤ_q[x]/(x²+ζ¹²⁷)
        //
        // given by a ↦ ( a mod x²-ζ, …, a mod x²+ζ¹²⁷ )
        // is an isomorphism, which is the "NTT".  It can be efficiently computed by
        //
        //
        //  a ↦ ( a mod (x²)⁶⁴ - ζ⁶⁴, a mod (x²)⁶⁴ + ζ⁶⁴ )
        //    ↦ ( a mod (x²)³² - ζ³², a mod (x²)³² + ζ³²,
        //        a mod (x²)⁹⁶ - ζ⁹⁶, a mod (x²)⁹⁶ + ζ⁹⁶ )
        //
        //      et cetera
        // If N was 8 then this can be pictured in the following diagram:
        //
        //  https://cnx.org/resources/17ee4dfe517a6adda05377b25a00bf6e6c93c334/File0026.png
        //
        // Each cross is a Cooley-Tukey butterfly: it's the map
        //
        //  (a, b) ↦ (a + ζb, a - ζb)
        //
        // for the appropriate power ζ for that column and row group.
        var k: usize = 0; // index into zetas

        var l = N >> 1;
        while (l > 1) : (l >>= 1) {
            // On the nᵗʰ iteration of the l-loop, the absolute value of the
            // coefficients are bounded by nq.

            // offset effectively loops over the row groups in this column; it is
            // the first row in the row group.
            var offset: usize = 0;
            while (offset < N - l) : (offset += 2 * l) {
                k += 1;
                const z = @as(i32, zetas[k]);

                // j loops over each butterfly in the row group. Every layer
                // uses SIMD; the final two layers use four and two lanes.
                var j = offset;
                inline for (.{ 8, 4, 2 }) |width| {
                    if (l == width or (width == 8 and l > 8)) {
                        const Narrow = @Vector(width, i16);
                        const Wide = @Vector(width, i32);
                        while (j < offset + l) : (j += width) {
                            const even: Narrow = p.cs[j..][0..width].*;
                            const odd: Narrow = p.cs[j + l ..][0..width].*;
                            const odd_wide: Wide = odd;
                            const t = montReduceVec(width, @as(Wide, @splat(z)) * odd_wide);
                            p.cs[j..][0..width].* = even + t;
                            p.cs[j + l ..][0..width].* = even - t;
                        }
                    }
                }
            }
        }
    }

    // Executes an inverse "NTT" on p and multiply by the Montgomery factor R.
    //
    // Assumes the coefficients are in absolute value ≤q.  The resulting
    // coefficients are in absolute value ≤q.  If the input is in Montgomery
    // form, then the result is in Montgomery form and so (by linearity)
    // if the input is in regular form, then the result is also in regular form.
    // ziglint-ignore: Z032 — retain the derived std implementation.
    fn invNTT(p: *Poly) void {
        var k: usize = 127; // index into zetas
        var r: usize = 0; // index into invNTTReductions

        // We basically do the oppposite of NTT, but postpone dividing by 2 in the
        // inverse of the Cooley-Tukey butterfly and accumulate that into a big
        // division by 2⁷ at the end.  See the comments in the ntt() function.

        var l: usize = 2;
        while (l < N) : (l <<= 1) {
            var offset: usize = 0;
            while (offset < N - l) : (offset += 2 * l) {
                // As we're inverting, we need powers of ζ⁻¹ (instead of ζ).
                // To be precise, we need ζᵇʳᵛ⁽ᵏ⁾⁻¹²⁸.
                // As ζ⁻¹²⁸ = -1, we can use the existing zetas table instead
                // of a separate invZetas table, as in Dilithium.

                // ziglint-ignore: Z006 — retain the derived std implementation.
                const minZeta = @as(i32, zetas[k]);
                k -= 1;

                var j = offset;
                inline for (.{ 8, 4, 2 }) |width| {
                    if (l == width or (width == 8 and l > 8)) {
                        const Narrow = @Vector(width, i16);
                        const Wide = @Vector(width, i32);
                        while (j < offset + l) : (j += width) {
                            const even: Narrow = p.cs[j..][0..width].*;
                            const odd: Narrow = p.cs[j + l ..][0..width].*;
                            const difference = odd - even;
                            const difference_wide: Wide = difference;
                            p.cs[j..][0..width].* = even + odd;
                            p.cs[j + l ..][0..width].* = montReduceVec(
                                width,
                                @as(Wide, @splat(minZeta)) * difference_wide,
                            );

                            // If we had |a| < αq and |b| < βq before the
                            // butterfly, now |a| < (α+β)q and |b| < q.
                        }
                    }
                }
            }

            // We let the invNTTReductions instruct us which coefficients to
            // Barrett reduce.
            while (true) {
                const i = inv_ntt_reductions[r];
                r += 1;
                if (i < 0) {
                    break;
                }
                p.cs[@as(usize, @intCast(i))] = feBarrettReduce(p.cs[@as(usize, @intCast(i))]);
            }
        }

        for (0..N / 8) |j| {
            const coefficients: I16x8 = p.cs[8 * j ..][0..8].*;
            const wide: I32x8 = coefficients;
            // Note 1441 = (128)⁻¹ R².  The coefficients are bounded by 9q, so
            // as 1441 * 9 ≈ 2¹⁴ < 2¹⁵, we're within the required bounds
            // for montReduce().
            p.cs[8 * j ..][0..8].* = montReduce8(@as(I32x8, @splat(r2_over_128)) * wide);
        }
    }

    // Normalizes coefficients.
    //
    // Ensures each coefficient is in {0, …, q-1}.
    fn normalize(a: *Poly) void {
        for (0..N / 8) |i| {
            const coefficients: I16x8 = a.cs[8 * i ..][0..8].*;
            a.cs[8 * i ..][0..8].* = csubq8(feBarrettReduce8(coefficients));
        }
    }

    // Put p in Montgomery form.
    fn toMont(a: *Poly) void {
        for (0..N / 8) |i| {
            const coefficients: I16x8 = a.cs[8 * i ..][0..8].*;
            const wide: I32x8 = coefficients;
            a.cs[8 * i ..][0..8].* = montReduce8(wide * @as(I32x8, @splat(r2_mod_q)));
        }
    }

    // Barret reduce coefficients.
    //
    // Beware, this does not fully normalize coefficients.
    fn barrettReduce(a: *Poly) void {
        for (0..N / 8) |i| {
            const coefficients: I16x8 = a.cs[8 * i ..][0..8].*;
            a.cs[8 * i ..][0..8].* = feBarrettReduce8(coefficients);
        }
    }

    fn compressedSize(comptime d: u8) usize {
        return @divTrunc(N * d, 8);
    }

    // Returns packed Compress_q(p, d).
    //
    // Assumes p is normalized.
    fn compress(p: Poly, comptime d: u8) [compressedSize(d)]u8 {
        var out: [compressedSize(d)]u8 = undefined;
        compressInto(&p, d, &out);
        return out;
    }

    fn compressInto(p: *const Poly, comptime d: u8, out: *[compressedSize(d)]u8) void {
        @setEvalBranchQuota(10000);
        const q_over_2: u32 = comptime @divTrunc(Q, 2); // (q-1)/2
        const two_d_min_1: u32 = comptime (1 << d) - 1; // 2ᵈ-1
        var in_off: usize = 0;
        var out_off: usize = 0;

        const batch_size: usize = comptime math.lcm(d, 8);
        const in_batch_size: usize = comptime batch_size / d;
        const out_batch_size: usize = comptime batch_size / 8;

        const out_length: usize = comptime @divTrunc(N * d, 8);
        comptime assert(out_length * 8 == d * N);
        out.* = @splat(0);

        while (in_off < N) {
            // First we compress into in.
            var in: [in_batch_size]u16 = undefined;
            defer crypto.secureZero(u8, mem.asBytes(&in));
            inline for (0..in_batch_size) |i| {
                // Compress_q(x, d) = ⌈(2ᵈ/q)x⌋ mod⁺ 2ᵈ
                //                  = ⌊(2ᵈ/q)x+½⌋ mod⁺ 2ᵈ
                //                  = ⌊((x << d) + q/2) / q⌋ mod⁺ 2ᵈ
                //                  = DIV((x << d) + q/2, q) & ((1<<d) - 1)
                const t = @as(u24, @intCast(p.cs[in_off + i])) << d;
                // Division by invariant multiplication, equivalent to DIV(t + q/2, q).
                // A division may not be a constant-time operation, even with a
                // constant denominator. Here, side channels would leak information
                // about the shared secret, see https://kyberslash.cr.yp.to.
                // Multiplication, on the other hand, is a constant-time operation
                // on the CPUs we currently support.
                comptime assert(d <= 11);
                comptime assert(((20642679 * @as(u64, Q)) >> 36) == 1);
                const u: u32 = @intCast((@as(u64, t + q_over_2) * 20642679) >> 36);
                in[i] = @intCast(u & two_d_min_1);
            }

            // Now we pack the d-bit integers from `in' into out as bytes.
            comptime var in_shift: usize = 0;
            comptime var j: usize = 0;
            comptime var i: usize = 0;
            inline while (i < in_batch_size) : (j += 1) {
                comptime var todo: usize = 8;
                inline while (todo > 0) {
                    const out_shift = comptime 8 - todo;
                    out[out_off + j] |= @as(u8, @truncate((in[i] >> in_shift) << out_shift));

                    const done = comptime @min(@min(d, todo), d - in_shift);
                    todo -= done;
                    in_shift += done;

                    if (in_shift == d) {
                        in_shift = 0;
                        i += 1;
                    }
                }
            }

            in_off += in_batch_size;
            out_off += out_batch_size;
        }
    }

    // Set out to Decompress_q(m, d).
    fn decompressInto(comptime d: u8, in: *const [compressedSize(d)]u8, out: *Poly) void {
        @setEvalBranchQuota(10000);
        const in_len = comptime @divTrunc(N * d, 8);
        comptime assert(in_len * 8 == d * N);
        var in_off: usize = 0;
        var out_off: usize = 0;

        const batch_size: usize = comptime math.lcm(d, 8);
        const in_batch_size: usize = comptime batch_size / 8;
        const out_batch_size: usize = comptime batch_size / d;

        while (out_off < N) {
            comptime var in_shift: usize = 0;
            comptime var j: usize = 0;
            comptime var i: usize = 0;
            inline while (i < out_batch_size) : (i += 1) {
                // First, unpack next coefficient.
                comptime var todo = d;
                var coefficient: u16 = 0;

                inline while (todo > 0) {
                    const out_shift = comptime d - todo;
                    const m = comptime (1 << d) - 1;
                    coefficient |= (@as(u16, in[in_off + j] >> in_shift) << out_shift) & m;

                    const done = comptime @min(@min(8, todo), 8 - in_shift);
                    todo -= done;
                    in_shift += done;

                    if (in_shift == 8) {
                        in_shift = 0;
                        j += 1;
                    }
                }

                // Decompress_q(x, d) = ⌈(q/2ᵈ)x⌋
                //                    = ⌊(q/2ᵈ)x+½⌋
                //                    = ⌊(qx + 2ᵈ⁻¹)/2ᵈ⌋
                //                    = (qx + (1<<(d-1))) >> d
                const qx = @as(u32, coefficient) * @as(u32, Q);
                out.cs[out_off + i] = @as(i16, @intCast((qx + (1 << (d - 1))) >> d));
            }

            in_off += in_batch_size;
            out_off += out_batch_size;
        }
    }

    // Returns the "pointwise" multiplication a o b.
    //
    // That is: invNTT(a o b) = invNTT(a) * invNTT(b).  Assumes a and b are in
    // Montgomery form.  Products between coefficients of a and b must be strictly
    // bounded in absolute value by 2¹⁵q.  a o b will be in Montgomery form and
    // bounded in absolute value by 2q.
    fn mulHatInto(a: *const Poly, b: *const Poly, out: *Poly) void {
        // Recall from the discussion in ntt(), that a transformed polynomial is
        // an element of ℤ_q[x]/(x²-ζ) x … x  ℤ_q[x]/(x²+ζ¹²⁷);
        // that is: 128 degree-one polynomials instead of simply 256 elements
        // from ℤ_q as in the regular NTT.  So instead of pointwise multiplication,
        // we multiply the 128 pairs of degree-one polynomials modulo the
        // right equation:
        //
        //  (a₁ + a₂x)(b₁ + b₂x) = a₁b₁ + a₂b₂ζ' + (a₁b₂ + a₂b₁)x,
        //
        // where ζ' is the appropriate power of ζ.

        var k: usize = 64;
        var i: usize = 0;
        while (i < N) : (i += 8) {
            const av: I16x8 = a.cs[i..][0..8].*;
            const bv: I16x8 = b.cs[i..][0..8].*;
            const b_swapped = @shuffle(i16, bv, undefined, [8]i32{ 1, 0, 3, 2, 5, 4, 7, 6 });
            const av_wide: I32x8 = av;
            const bv_wide: I32x8 = bv;
            const b_swapped_wide: I32x8 = b_swapped;
            const products = montReduce8(av_wide * bv_wide);
            const cross = montReduce8(av_wide * b_swapped_wide);
            const z: I32x8 = .{ 0, zetas[k], 0, zetas[k], 0, zetas[k + 1], 0, zetas[k + 1] };
            k += 2;
            const products_wide: I32x8 = products;
            const odd_z = montReduce8(products_wide * z);

            out.cs[i] = odd_z[1] + products[0];
            out.cs[i + 1] = cross[0] + cross[1];
            out.cs[i + 2] = products[2] - odd_z[3];
            out.cs[i + 3] = cross[2] + cross[3];
            out.cs[i + 4] = odd_z[5] + products[4];
            out.cs[i + 5] = cross[4] + cross[5];
            out.cs[i + 6] = products[6] - odd_z[7];
            out.cs[i + 7] = cross[6] + cross[7];
        }
    }

    // Sample p from a centered binomial distribution with n=2η and p=½ - viz:
    // coefficients are in {-η, …, η} with probabilities
    //
    //  {ncr(0, 2η)/2^2η, ncr(1, 2η)/2^2η, …, ncr(2η,2η)/2^2η}
    fn noise(comptime eta: u8, nonce: u8, seed: *const [32]u8) Poly {
        var ret: Poly = undefined;
        defer crypto.secureZero(u8, mem.asBytes(&ret));
        noiseInto(eta, nonce, seed, &ret);
        return ret;
    }

    fn noiseInto(comptime eta: u8, nonce: u8, seed: *const [32]u8, out: *Poly) void {
        var h: sha3.Shake256 = .init(.{});
        defer crypto.secureZero(u8, mem.asBytes(&h));
        const suffix: [1]u8 = .{nonce};
        h.update(seed);
        h.update(&suffix);

        // The distribution at hand is exactly the same as that
        // of (a₁ + a₂ + … + a_η) - (b₁ + … + b_η) where a_i,b_i~U(1).
        // Thus we need 2η bits per coefficient.
        const buf_len = comptime 2 * eta * N / 8;
        var buf: [buf_len]u8 = undefined;
        defer crypto.secureZero(u8, &buf);
        h.squeeze(&buf);

        // buf is interpreted as a₁…a_ηb₁…b_ηa₁…a_ηb₁…b_η…. We process
        // multiple coefficients in one batch.

        const T = switch (builtin.target.cpu.arch) {
            .x86_64, .x86 => u32, // Generates better code on Intel CPUs
            else => u64, // u128 might be faster on some other CPUs.
        };

        comptime var batch_count: usize = undefined;
        comptime var batch_bytes: usize = undefined;
        comptime var mask: T = 0;
        comptime {
            batch_count = @bitSizeOf(T) / @as(usize, 2 * eta);
            while (@rem(N, batch_count) != 0 and batch_count > 0) : (batch_count -= 1) {}
            assert(batch_count > 0);
            assert(@rem(2 * eta * batch_count, 8) == 0);
            batch_bytes = 2 * eta * batch_count / 8;

            for (0..2 * eta * batch_count) |_| {
                mask <<= eta;
                mask |= 1;
            }
        }

        for (0..comptime N / batch_count) |i| {
            // Read coefficients into t. In the case of η=3,
            // we have t = a₁ + 2a₂ + 4a₃ + 8b₁ + 16b₂ + …
            var t: T = 0;
            inline for (0..batch_bytes) |j| {
                t |= @as(T, buf[batch_bytes * i + j]) << (8 * j);
            }

            // Accumulate `a's and `b's together by masking them out, shifting
            // and adding. For η=3, we have  d = a₁ + a₂ + a₃ + 8(b₁ + b₂ + b₃) + …
            var d: T = 0;
            inline for (0..eta) |j| {
                d += (t >> j) & mask;
            }

            // Extract each a and b separately and set coefficient in polynomial.
            inline for (0..batch_count) |j| {
                const mask2 = comptime (1 << eta) - 1;
                const a = @as(i16, @intCast((d >> (comptime (2 * j * eta))) & mask2));
                const b = @as(i16, @intCast((d >> (comptime ((2 * j + 1) * eta))) & mask2));
                out.cs[batch_count * i + j] = a - b;
            }
        }
    }

    fn uniform(seed: [32]u8, x: u8, y: u8) Poly {
        const domain_sep: [2]u8 = .{ x, y };
        return sampleUniformRejection(
            Poly,
            Q,
            12,
            N,
            &seed,
            &domain_sep,
        );
    }

    // Packs p.
    //
    // Assumes p is normalized (and not just Barrett reduced).
    fn toBytes(p: Poly) [encoded_length]u8 {
        defer crypto.secureZero(u8, mem.asBytes(@constCast(&p)));
        var ret: [encoded_length]u8 = undefined;
        defer crypto.secureZero(u8, &ret);
        for (0..comptime N / 2) |i| {
            const t0 = @as(u16, @intCast(p.cs[2 * i]));
            const t1 = @as(u16, @intCast(p.cs[2 * i + 1]));
            ret[3 * i] = @as(u8, @truncate(t0));
            ret[3 * i + 1] = @as(u8, @truncate((t0 >> 8) | (t1 << 4)));
            ret[3 * i + 2] = @as(u8, @truncate(t1 >> 4));
        }
        return ret;
    }

    // Unpacks a Poly from buf.
    //
    // p will not be normalized; instead 0 ≤ p[i] < 4096.
    fn fromBytes(buf: *const [encoded_length]u8) Poly {
        var ret: Poly = undefined;
        defer crypto.secureZero(u8, mem.asBytes(&ret));
        for (0..comptime N / 2) |i| {
            const b0 = @as(i16, buf[3 * i]);
            const b1 = @as(i16, buf[3 * i + 1]);
            const b2 = @as(i16, buf[3 * i + 2]);
            ret.cs[2 * i] = b0 | ((b1 & 0xf) << 8);
            ret.cs[2 * i + 1] = (b1 >> 4) | b2 << 4;
        }
        return ret;
    }
};

// A vector of k polynomials.
fn PolyVec(comptime k: u8) type {
    return struct {
        ps: [k]Poly,

        const Self = @This();
        const encoded_length = k * Poly.encoded_length;

        fn compressedSize(comptime d: u8) usize {
            return Poly.compressedSize(d) * k;
        }

        /// Apply a unary in-place operation to each polynomial.
        fn map(v: *Self, comptime op: fn (*Poly) void) void {
            inline for (0..k) |i| {
                op(&v.ps[i]);
            }
        }

        /// Apply a binary operation pairwise, mutating a.
        fn mapBinary(a: *Self, b: *const Self, comptime op: fn (*Poly, *const Poly) void) void {
            inline for (0..k) |i| {
                op(&a.ps[i], &b.ps[i]);
            }
        }

        fn ntt(v: *Self) void {
            map(v, Poly.ntt);
        }

        fn invNTT(v: *Self) void {
            map(v, Poly.invNTT);
        }

        fn normalize(v: *Self) void {
            map(v, Poly.normalize);
        }

        fn barrettReduce(v: *Self) void {
            map(v, Poly.barrettReduce);
        }

        fn add(a: *Self, b: *const Self) void {
            mapBinary(a, b, Poly.add);
        }

        fn sub(a: *Self, b: *const Self) void {
            mapBinary(a, b, Poly.sub);
        }

        // Samples v[i] from centered binomial distribution with the given η,
        // seed and nonce+i.
        fn noise(comptime eta: u8, nonce: u8, seed: *const [32]u8) Self {
            var ret: Self = undefined;
            defer crypto.secureZero(u8, mem.asBytes(&ret));
            noiseInto(eta, nonce, seed, &ret);
            return ret;
        }

        fn noiseInto(comptime eta: u8, nonce: u8, seed: *const [32]u8, out: *Self) void {
            for (0..k) |i| {
                Poly.noiseInto(eta, nonce + @as(u8, @intCast(i)), seed, &out.ps[i]);
            }
        }

        // Sets p to the inner product of a and b using "pointwise" multiplication.
        //
        // See MulHat() and NTT() for a description of the multiplication.
        // Assumes a and b are in Montgomery form.  p will be in Montgomery form,
        // and its coefficients will be bounded in absolute value by 2kq.
        // If a and b are not in Montgomery form, then the action is the same
        // as "pointwise" multiplication followed by multiplying by R⁻¹, the inverse
        // of the Montgomery factor.
        fn dotHatInto(a: *const Self, b: *const Self, out: *Poly) void {
            out.* = Poly.zero;
            for (0..k) |i| {
                var product: Poly = undefined;
                defer crypto.secureZero(u8, mem.asBytes(&product));
                Poly.mulHatInto(&a.ps[i], &b.ps[i], &product);
                out.add(&product);
            }
        }

        fn compress(v: Self, comptime d: u8) [compressedSize(d)]u8 {
            var ret: [compressedSize(d)]u8 = undefined;
            compressInto(&v, d, &ret);
            return ret;
        }

        fn compressInto(v: *const Self, comptime d: u8, out: *[compressedSize(d)]u8) void {
            const cs = comptime Poly.compressedSize(d);
            inline for (0..k) |i| {
                v.ps[i].compressInto(d, out[i * cs .. (i + 1) * cs]);
            }
        }

        fn decompressInto(comptime d: u8, buf: *const [compressedSize(d)]u8, out: *Self) void {
            const cs = comptime Poly.compressedSize(d);
            inline for (0..k) |i| {
                Poly.decompressInto(d, buf[i * cs .. (i + 1) * cs], &out.ps[i]);
            }
        }

        /// Serializes the key into a byte array.
        fn toBytes(v: Self) [encoded_length]u8 {
            defer crypto.secureZero(u8, mem.asBytes(@constCast(&v)));
            var ret: [encoded_length]u8 = undefined;
            defer crypto.secureZero(u8, &ret);
            inline for (0..k) |i| {
                ret[i * Poly.encoded_length .. (i + 1) * Poly.encoded_length].* = v.ps[i].toBytes();
            }
            return ret;
        }

        /// Deserializes the key from a byte array.
        fn fromBytes(buf: *const [encoded_length]u8) Self {
            var ret: Self = undefined;
            defer crypto.secureZero(u8, mem.asBytes(&ret));
            inline for (0..k) |i| {
                ret.ps[i] = Poly.fromBytes(
                    buf[i * Poly.encoded_length .. (i + 1) * Poly.encoded_length],
                );
            }
            return ret;
        }
    };
}

// A matrix of k vectors
fn Mat(comptime k: u8) type {
    return struct {
        const Self = @This();
        rows: [k]PolyVec(k),

        fn uniform(seed: [32]u8, comptime transposed: bool) Self {
            var ret: Self = undefined;
            var i: u8 = 0;
            while (i < k) : (i += 1) {
                var j: u8 = 0;
                while (j < k) : (j += 1) {
                    ret.rows[i].ps[j] = Poly.uniform(
                        seed,
                        if (transposed) i else j,
                        if (transposed) j else i,
                    );
                }
            }
            return ret;
        }

        // Returns transpose of A
        fn transpose(m: Self) Self {
            var ret: Self = undefined;
            for (0..k) |i| {
                for (0..k) |j| {
                    ret.rows[i].ps[j] = m.rows[j].ps[i];
                }
            }
            return ret;
        }
    };
}

// Returns 0xff if a != b, 0x00 if a == b, behind stdx.ct.valueBarrier so the
// optimizer cannot lower the implicit-rejection select into a branch.
fn ctneqMask(comptime len: usize, a: *const [len]u8, b: *const [len]u8) u8 {
    var difference: u8 = 0;
    for (0..len) |i| difference |= a[i] ^ b[i];
    return stdx.ct.valueBarrier(stdx.ct.ne(difference, @as(u8, 0)));
}

// Copy src into dst given mask = 0xff (leave dst unchanged given mask = 0x00).
fn cmov(comptime len: usize, dst: *[len]u8, src: *const [len]u8, mask: u8) void {
    stdx.ct.selectBytes(mask, dst, src, dst);
}

// Test helper: generates a random polynomial with each coefficient |x| ≤ q
fn randPolyAbsLeqQ(rnd: anytype) Poly {
    var ret: Poly = undefined;
    for (0..N) |i| {
        ret.cs[i] = rnd.random().intRangeAtMost(i16, -Q, Q);
    }
    return ret;
}

// Test helper: generates a random normalized polynomial
fn randPolyNormalized(rnd: anytype) Poly {
    var ret: Poly = undefined;
    for (0..N) |i| {
        ret.cs[i] = rnd.random().intRangeLessThan(i16, 0, Q);
    }
    return ret;
}

test "MulHat" {
    var rnd: RndGen = .init(0);

    for (0..100) |_| {
        const a = randPolyAbsLeqQ(&rnd);
        const b = randPolyAbsLeqQ(&rnd);

        var ah = a;
        var bh = b;
        ah.ntt();
        bh.ntt();
        var p2: Poly = undefined;
        ah.mulHatInto(&bh, &p2);
        p2.barrettReduce();
        p2.invNTT();
        p2.normalize();
        var p: Poly = undefined;

        @memset(&p.cs, 0);

        for (0..N) |i| {
            for (0..N) |j| {
                var v = montReduce(@as(i32, a.cs[i]) * @as(i32, b.cs[j]));
                var k = i + j;
                if (k >= N) {
                    // Recall Xᴺ = -1.
                    k -= N;
                    v = -v;
                }
                p.cs[k] = feBarrettReduce(v + p.cs[k]);
            }
        }

        p.toMont();
        p.normalize();

        try testing.expectEqual(p, p2);
    }
}

test "NTT" {
    var rnd: RndGen = .init(0);

    for (0..1000) |_| {
        var p = randPolyAbsLeqQ(&rnd);
        var q = p;
        q.toMont();
        q.normalize();
        p.ntt();

        for (0..N) |i| {
            try testing.expect(p.cs[i] <= 7 * Q and -7 * Q <= p.cs[i]);
        }

        p.normalize();
        p.invNTT();
        for (0..N) |i| {
            try testing.expect(p.cs[i] <= Q and -Q <= p.cs[i]);
        }

        p.normalize();

        try testing.expectEqual(p, q);
    }
}

test "Compression" {
    var rnd: RndGen = .init(0);
    inline for (.{ 1, 4, 5, 10, 11 }) |d| {
        for (0..1000) |_| {
            const p = randPolyNormalized(&rnd);
            const pp = p.compress(d);
            var decompressed: Poly = undefined;
            Poly.decompressInto(d, &pp, &decompressed);
            const pq = decompressed.compress(d);
            try testing.expectEqual(pp, pq);
        }
    }
}

test "noise" {
    var seed: [32]u8 = undefined;
    for (&seed, 0..) |*s, i| {
        s.* = @as(u8, @intCast(i));
    }
    try testing.expectEqual(Poly.noise(3, 37, &seed).cs, .{
        0,  0,  1,  -1, 0,  2,  0,  -1, -1, 3,  0,  1,  -2, -2, 0,  1,  -2,
        1,  0,  -2, 3,  0,  0,  0,  1,  3,  1,  1,  2,  1,  -1, -1, -1, 0,
        1,  0,  1,  0,  2,  0,  1,  -2, 0,  -1, -1, -2, 1,  -1, -1, 2,  -1,
        1,  1,  2,  -3, -1, -1, 0,  0,  0,  0,  1,  -1, -2, -2, 0,  -2, 0,
        0,  0,  1,  0,  -1, -1, 1,  -2, 2,  0,  0,  2,  -2, 0,  1,  0,  1,
        1,  1,  0,  1,  -2, -1, -2, -1, 1,  0,  0,  0,  0,  0,  1,  0,  -1,
        -1, 0,  -1, 1,  0,  1,  0,  -1, -1, 0,  -2, 2,  0,  -2, 1,  -1, 0,
        1,  -1, -1, 2,  1,  0,  0,  -2, -1, 2,  0,  0,  0,  -1, -1, 3,  1,
        0,  1,  0,  1,  0,  2,  1,  0,  0,  1,  0,  1,  0,  0,  -1, -1, -1,
        0,  1,  3,  1,  0,  1,  0,  1,  -1, -1, -1, -1, 0,  0,  -2, -1, -1,
        2,  0,  1,  0,  1,  0,  2,  -2, 0,  1,  1,  -3, -1, -2, -1, 0,  1,
        0,  1,  -2, 2,  2,  1,  1,  0,  -1, 0,  -1, -1, 1,  0,  -1, 2,  1,
        -1, 1,  2,  -2, 1,  2,  0,  1,  2,  1,  0,  0,  2,  1,  2,  1,  0,
        2,  1,  0,  0,  -1, -1, 1,  -1, 0,  1,  -1, 2,  2,  0,  0,  -1, 1,
        1,  1,  1,  0,  0,  -2, 0,  -1, 1,  2,  0,  0,  1,  1,  -1, 1,  0,
        1,
    });
    try testing.expectEqual(Poly.noise(2, 37, &seed).cs, .{
        1,  0,  1,  -1, -1, -2, -1, -1, 2,  0,  -1, 0,  0,  -1,
        1,  1,  -1, 1,  0,  2,  -2, 0,  1,  2,  0,  0,  -1, 1,
        0,  -1, 1,  -1, 1,  2,  1,  1,  0,  -1, 1,  -1, -2, -1,
        1,  -1, -1, -1, 2,  -1, -1, 0,  0,  1,  1,  -1, 1,  1,
        1,  1,  -1, -2, 0,  1,  0,  0,  2,  1,  -1, 2,  0,  0,
        1,  1,  0,  -1, 0,  0,  -1, -1, 2,  0,  1,  -1, 2,  -1,
        -1, -1, -1, 0,  -2, 0,  2,  1,  0,  0,  0,  -1, 0,  0,
        0,  -1, -1, 0,  -1, -1, 0,  -1, 0,  0,  -2, 1,  1,  0,
        1,  0,  1,  0,  1,  1,  -1, 2,  0,  1,  -1, 1,  2,  0,
        0,  0,  0,  -1, -1, -1, 0,  1,  0,  -1, 2,  0,  0,  1,
        1,  1,  0,  1,  -1, 1,  2,  1,  0,  2,  -1, 1,  -1, -2,
        -1, -2, -1, 1,  0,  -2, -2, -1, 1,  0,  0,  0,  0,  1,
        0,  0,  0,  2,  2,  0,  1,  0,  -1, -1, 0,  2,  0,  0,
        -2, 1,  0,  2,  1,  -1, -2, 0,  0,  -1, 1,  1,  0,  0,
        2,  0,  1,  1,  -2, 1,  -2, 1,  1,  0,  2,  0,  -1, 0,
        -1, 0,  1,  2,  0,  1,  0,  -2, 1,  -2, -2, 1,  -1, 0,
        -1, 1,  1,  0,  0,  0,  1,  0,  -1, 1,  1,  0,  0,  0,
        0,  1,  0,  1,  -1, 0,  1,  -1, -1, 2,  0,  0,  1,  -1,
        0,  1,  -1, 0,
    });
}

test "uniform sampling" {
    var seed: [32]u8 = undefined;
    for (&seed, 0..) |*s, i| {
        s.* = @as(u8, @intCast(i));
    }
    try testing.expectEqual(Poly.uniform(seed, 1, 0).cs, .{
        797,  993,  161,  6,    2608, 2385, 2096, 2661, 1676, 247,  2440,
        342,  634,  194,  1570, 2848, 986,  684,  3148, 3208, 2018, 351,
        2288, 612,  1394, 170,  1521, 3119, 58,   596,  2093, 1549, 409,
        2156, 1934, 1730, 1324, 388,  446,  418,  1719, 2202, 1812, 98,
        1019, 2369, 214,  2699, 28,   1523, 2824, 273,  402,  2899, 246,
        210,  1288, 863,  2708, 177,  3076, 349,  44,   949,  854,  1371,
        957,  292,  2502, 1617, 1501, 254,  7,    1761, 2581, 2206, 2655,
        1211, 629,  1274, 2358, 816,  2766, 2115, 2985, 1006, 2433, 856,
        2596, 3192, 1,    1378, 2345, 707,  1891, 1669, 536,  1221, 710,
        2511, 120,  1176, 322,  1897, 2309, 595,  2950, 1171, 801,  1848,
        695,  2912, 1396, 1931, 1775, 2904, 893,  2507, 1810, 2873, 253,
        1529, 1047, 2615, 1687, 831,  1414, 965,  3169, 1887, 753,  3246,
        1937, 115,  2953, 586,  545,  1621, 1667, 3187, 1654, 1988, 1857,
        512,  1239, 1219, 898,  3106, 391,  1331, 2228, 3169, 586,  2412,
        845,  768,  156,  662,  478,  1693, 2632, 573,  2434, 1671, 173,
        969,  364,  1663, 2701, 2169, 813,  1000, 1471, 720,  2431, 2530,
        3161, 733,  1691, 527,  2634, 335,  26,   2377, 1707, 767,  3020,
        950,  502,  426,  1138, 3208, 2607, 2389, 44,   1358, 1392, 2334,
        875,  2097, 173,  1697, 2578, 942,  1817, 974,  1165, 2853, 1958,
        2973, 3282, 271,  1236, 1677, 2230, 673,  1554, 96,   242,  1729,
        2518, 1884, 2272, 71,   1382, 924,  1807, 1610, 456,  1148, 2479,
        2152, 238,  2208, 2329, 713,  1175, 1196, 757,  1078, 3190, 3169,
        708,  3117, 154,  1751, 3225, 1364, 154,  23,   2842, 1105, 1419,
        79,   5,    2013,
    });
}

test "Polynomial packing" {
    var rnd: RndGen = .init(0);

    for (0..1000) |_| {
        const p = randPolyNormalized(&rnd);
        try testing.expectEqual(Poly.fromBytes(&p.toBytes()), p);
    }
}

test "Test inner PKE" {
    var seed: [32]u8 = undefined;
    var pt: [32]u8 = undefined;
    for (&seed, &pt, 0..) |*s, *p, i| {
        s.* = @as(u8, @intCast(i));
        p.* = @as(u8, @intCast(i + 32));
    }
    inline for (modes) |mode| {
        for (0..10) |i| {
            var pk: mode.InnerPk = undefined;
            var sk: mode.InnerSk = undefined;
            seed[0] = @as(u8, @intCast(i));
            mode.innerKeyFromSeed(&seed, &pk, &sk);
            for (0..10) |j| {
                seed[1] = @as(u8, @intCast(j));
                var ciphertext: [mode.ciphertext_length]u8 = undefined;
                pk.encryptInto(&pt, &seed, &ciphertext);
                var decrypted: [mode.inner_plaintext_length]u8 = undefined;
                sk.decrypt(&ciphertext, &decrypted);
                try testing.expectEqual(decrypted, pt);
            }
        }
    }
}

fn residueStackPointer() usize {
    if (comptime builtin.target.cpu.arch == .x86_64) {
        return asm volatile ("mov %%rsp, %[ret]"
            : [ret] "=r" (-> usize),
        );
    }
    if (comptime builtin.target.cpu.arch == .aarch64) {
        return asm volatile ("mov %[ret], sp"
            : [ret] "=r" (-> usize),
        );
    }
    unreachable;
}

noinline fn residueKeygenInto(
    comptime Kem: type,
    seed: *const [Kem.seed_length]u8,
    out: *Kem.KeyPair,
) !void {
    try Kem.KeyPair.generateDeterministicInto(seed, out);
}

noinline fn residueKeygenByValue(
    comptime Kem: type,
    seed: *const [Kem.seed_length]u8,
    out: *Kem.KeyPair,
) !void {
    out.* = try Kem.KeyPair.generateDeterministic(seed.*);
}

noinline fn residueEncapsInto(
    comptime Kem: type,
    pair: *const Kem.KeyPair,
    m: *const [Kem.encaps_seed_length]u8,
    out: *Kem.EncapsulatedSecret,
) void {
    pair.public_key.encapsDeterministicInto(m, out);
}

noinline fn residueEncapsByValue(
    comptime Kem: type,
    pair: *const Kem.KeyPair,
    m: *const [Kem.encaps_seed_length]u8,
    out: *Kem.EncapsulatedSecret,
) void {
    out.* = pair.public_key.encapsDeterministic(m);
}

noinline fn residueDecapsInto(
    comptime Kem: type,
    pair: *const Kem.KeyPair,
    encapsulated: *const Kem.EncapsulatedSecret,
    out: *[Kem.shared_length]u8,
) !void {
    try pair.secret_key.decapsInto(&encapsulated.ciphertext, out);
}

noinline fn residueDecapsByValue(
    comptime Kem: type,
    pair: *const Kem.KeyPair,
    encapsulated: *const Kem.EncapsulatedSecret,
    out: *[Kem.shared_length]u8,
) !void {
    out.* = try pair.secret_key.decaps(&encapsulated.ciphertext);
}

fn expectStackAbsent(haystack: []const u8, label: []const u8, needle: []const u8) !void {
    if (mem.find(u8, haystack, needle)) |offset| {
        print("ML-KEM stack residue: {s} at {d}\n", .{ label, offset });
        return error.SecretResidue;
    }
}

fn expectPolysAbsent(haystack: []const u8, label: []const u8, polys: anytype) !void {
    for (polys) |*poly| {
        try expectStackAbsent(haystack, label, mem.asBytes(poly));
    }
}

test "ML-KEM keygen, encaps, and decaps leave no secret stack residue" {
    @setEvalBranchQuota(100000);
    if (comptime builtin.target.cpu.arch != .x86_64 and
        builtin.target.cpu.arch != .aarch64) return error.SkipZigTest;

    const Operation = enum {
        keygen_into,
        keygen_by_value,
        encaps_into,
        encaps_by_value,
        decaps_into,
        decaps_by_value,
    };
    inline for (modes) |Kem| {
        var seed: [Kem.seed_length]u8 = undefined;
        defer crypto.secureZero(u8, &seed);
        for (&seed, 0..) |*byte, i| byte.* = @truncate(i *% 197 +% 31);
        var m: [Kem.encaps_seed_length]u8 = undefined;
        defer crypto.secureZero(u8, &m);
        for (&m, 0..) |*byte, i| byte.* = @truncate(i *% 109 +% 17);

        var pair: Kem.KeyPair = undefined;
        defer crypto.secureZero(u8, mem.asBytes(&pair));
        try Kem.KeyPair.generateDeterministicInto(&seed, &pair);
        var encapsulated: Kem.EncapsulatedSecret = undefined;
        defer crypto.secureZero(u8, mem.asBytes(&encapsulated));
        pair.public_key.encapsDeterministicInto(&m, &encapsulated);
        var opened: [Kem.shared_length]u8 = undefined;
        defer crypto.secureZero(u8, &opened);
        var by_value_pair: Kem.KeyPair = undefined;
        defer crypto.secureZero(u8, mem.asBytes(&by_value_pair));
        const expected_ciphertext = encapsulated.ciphertext;
        var forged = encapsulated;
        forged.ciphertext[0] ^= 1;

        var hash_input: [inner_seed_length + 1]u8 = undefined;
        defer crypto.secureZero(u8, &hash_input);
        @memcpy(hash_input[0..inner_seed_length], seed[0..inner_seed_length]);
        hash_input[inner_seed_length] = @intCast(pair.secret_key.sk.sh.ps.len);
        var expanded_seed: [64]u8 = undefined;
        defer crypto.secureZero(u8, &expanded_seed);
        crypto.hash.sha3.Sha3_512.hash(&hash_input, &expanded_seed, .{});
        const sigma = expanded_seed[32..];
        var raw_s: Kem.V = undefined;
        defer crypto.secureZero(u8, mem.asBytes(&raw_s));
        Kem.V.noiseInto(2, 0, sigma, &raw_s);
        var raw_e: Kem.V = undefined;
        defer crypto.secureZero(u8, mem.asBytes(&raw_e));
        Kem.V.noiseInto(2, @intCast(raw_s.ps.len), sigma, &raw_e);

        var kr_input: [Kem.inner_plaintext_length + h_length]u8 = undefined;
        defer crypto.secureZero(u8, &kr_input);
        @memcpy(kr_input[0..Kem.inner_plaintext_length], &m);
        @memcpy(kr_input[Kem.inner_plaintext_length..], &pair.public_key.hpk);
        var kr: [64]u8 = undefined;
        defer crypto.secureZero(u8, &kr);
        crypto.hash.sha3.Sha3_512.hash(&kr_input, &kr, .{});
        const r_seed = kr[32..];
        var raw_r: Kem.V = undefined;
        defer crypto.secureZero(u8, mem.asBytes(&raw_r));
        Kem.V.noiseInto(2, 0, r_seed, &raw_r);
        var ntt_r = raw_r;
        defer crypto.secureZero(u8, mem.asBytes(&ntt_r));
        ntt_r.ntt();
        ntt_r.barrettReduce();
        var raw_e1: Kem.V = undefined;
        defer crypto.secureZero(u8, mem.asBytes(&raw_e1));
        Kem.V.noiseInto(eta2, @intCast(raw_r.ps.len), r_seed, &raw_e1);
        var raw_e2: Poly = undefined;
        defer crypto.secureZero(u8, mem.asBytes(&raw_e2));
        Poly.noiseInto(eta2, @intCast(2 * raw_r.ps.len), r_seed, &raw_e2);
        var decompressed_m: Poly = undefined;
        defer crypto.secureZero(u8, mem.asBytes(&decompressed_m));
        Poly.decompressInto(1, &m, &decompressed_m);

        // Allocate before painting. Each operation gets a fresh painted frame
        // and an immediate snapshot; even the equality checks run afterwards.
        const region_len = 256 * 1024;
        const snapshot = try testing.allocator.alloc(u8, region_len);
        defer testing.allocator.free(snapshot);
        const preserved = 128;
        const sp = residueStackPointer();
        const start = sp - preserved - region_len;
        const region: [*]volatile u8 = @ptrFromInt(start);
        inline for (@typeInfo(Operation).@"enum".field_values) |value| {
            const operation: Operation = @fromBackingInt(@intCast(value));
            for (0..region_len) |i| region[i] = 0xa5;
            switch (operation) {
                .keygen_into => try residueKeygenInto(Kem, &seed, &pair),
                .keygen_by_value => try residueKeygenByValue(Kem, &seed, &by_value_pair),
                .encaps_into => residueEncapsInto(Kem, &pair, &m, &encapsulated),
                .encaps_by_value => residueEncapsByValue(Kem, &pair, &m, &encapsulated),
                .decaps_into => try residueDecapsInto(Kem, &pair, &forged, &opened),
                .decaps_by_value => try residueDecapsByValue(Kem, &pair, &forged, &opened),
            }
            for (snapshot, 0..) |*byte, i| byte.* = region[i];

            if (operation == .decaps_into or operation == .decaps_by_value) {
                try testing.expect(!mem.eql(u8, &encapsulated.shared_secret, &opened));
            }
            if (operation != .keygen_by_value) {
                try expectStackAbsent(snapshot, "d", seed[0..inner_seed_length]);
            }
            try expectStackAbsent(snapshot, "sigma", sigma);
            try expectStackAbsent(snapshot, "m", &m);
            try expectStackAbsent(snapshot, "kr r", kr[32..]);
            try expectPolysAbsent(snapshot, "raw s", &raw_s.ps);
            try expectPolysAbsent(snapshot, "raw e", &raw_e.ps);
            try expectPolysAbsent(snapshot, "raw r", &raw_r.ps);
            try expectPolysAbsent(snapshot, "raw e1", &raw_e1.ps);
            try expectStackAbsent(snapshot, "raw e2", mem.asBytes(&raw_e2));
            try expectPolysAbsent(snapshot, "NTT(r)", &ntt_r.ps);
            try expectStackAbsent(snapshot, "Decompress(m)", mem.asBytes(&decompressed_m));
            if (operation == .decaps_into or operation == .decaps_by_value) {
                try expectStackAbsent(snapshot, "ct2", &expected_ciphertext);
                try expectStackAbsent(snapshot, "ct", &forged.ciphertext);
            }
            if (operation != .keygen_by_value and operation != .decaps_by_value) {
                try expectStackAbsent(snapshot, "z", seed[inner_seed_length..]);
                try expectPolysAbsent(snapshot, "NTT(s)", &pair.secret_key.sk.sh.ps);
            }
            if (operation != .keygen_by_value) {
                try expectStackAbsent(snapshot, "seed", &seed);
            }
            if (operation != .keygen_by_value and operation != .encaps_by_value and
                operation != .decaps_by_value)
            {
                try expectStackAbsent(snapshot, "kr K", kr[0..32]);
            }
        }
    }
}

test "Test happy flow" {
    var seed: [64]u8 = undefined;
    for (&seed, 0..) |*s, i| {
        s.* = @as(u8, @intCast(i));
    }
    inline for (modes) |mode| {
        for (0..10) |i| {
            seed[0] = @intCast(i);
            const kp = try mode.KeyPair.generateDeterministic(seed);
            const sk = try mode.SecretKey.fromBytes(&kp.secret_key.toBytes());
            try testing.expectEqual(sk, kp.secret_key);
            const pk = try mode.PublicKey.fromBytes(&kp.public_key.toBytes());
            try testing.expectEqual(pk, kp.public_key);
            for (0..10) |j| {
                seed[1] = @intCast(j);
                const e = pk.encapsDeterministic(seed[0..32]);
                try testing.expectEqual(e.shared_secret, try sk.decaps(&e.ciphertext));
            }
        }
    }
}

test "SecretKey.fromBytes rejects non-canonical dk and mismatched H(ek)" {
    var seed: [64]u8 = undefined;
    for (&seed, 0..) |*s, i| s.* = @intCast(i);
    inline for (modes) |mode| {
        const kp = try mode.KeyPair.generateDeterministic(seed);
        const bytes = kp.secret_key.toBytes();
        _ = try mode.SecretKey.fromBytes(&bytes);
        // FIPS 203 section 7.3: the stored H(ek) must hash the stored pk.
        var bad_hpk = bytes;
        bad_hpk[bad_hpk.len - 64] ^= 1;
        try testing.expectError(error.NonCanonical, mode.SecretKey.fromBytes(&bad_hpk));
        // A dk_PKE coefficient at 0xFFF is not a canonical NTT coefficient.
        var bad_sk = bytes;
        bad_sk[0] = 0xff;
        bad_sk[1] = (bad_sk[1] & 0xf0) | 0x0f;
        try testing.expectError(error.NonCanonical, mode.SecretKey.fromBytes(&bad_sk));
    }
}

/// Extended Euclidian Algorithm
/// Only meant to be used on comptime values; correctness matters, performance doesn't.
fn extendedEuclidean(
    comptime T: type,
    comptime a_: T,
    comptime b_: T,
) struct { gcd: T, x: T, y: T } {
    var a = a_;
    var b = b_;
    var x0: T = 1;
    var x1: T = 0;
    var y0: T = 0;
    var y1: T = 1;

    while (b != 0) {
        const q = @divTrunc(a, b);
        const temp_a = a;
        a = b;
        b = temp_a - q * b;

        const temp_x = x0;
        x0 = x1;
        x1 = temp_x - q * x1;

        const temp_y = y0;
        y0 = y1;
        y1 = temp_y - q * y1;
    }

    return .{ .gcd = a, .x = x0, .y = y0 };
}

/// Modular exponentiation: computes a^s mod p using square-and-multiply algorithm.
fn modularPow(comptime T: type, comptime a: T, s: T, comptime p: T) T {
    const type_info = @typeInfo(T);
    const bits = type_info.int.bits;
    const WideT = @Int(.unsigned, bits * 2);

    var ret: T = 1;
    var base: T = a;
    var exp = s;

    while (exp > 0) {
        if (exp & 1 == 1) {
            ret = @intCast((@as(WideT, ret) * @as(WideT, base)) % p);
        }
        base = @intCast((@as(WideT, base) * @as(WideT, base)) % p);
        exp >>= 1;
    }

    return ret;
}

/// Creates an all-ones or all-zeros mask from a single bit value.
/// Returns all 1s (0xFF...FF) if bit == 1, all 0s if bit == 0.
fn bitMask(comptime T: type, bit: T) T {
    const type_info = @typeInfo(T);
    if (type_info != .int or type_info.int.signedness != .unsigned) {
        @compileError("bitMask requires an unsigned integer type");
    }
    return -%bit;
}

/// Creates a mask from the sign bit of a signed integer.
/// Returns all 1s (0xFF...FF) if x < 0, all 0s if x >= 0.
fn signMask(comptime T: type, x: T) @Int(.unsigned, @typeInfo(T).int.bits) {
    const type_info = @typeInfo(T);
    if (type_info != .int) {
        @compileError("signMask requires an integer type");
    }

    const bits = type_info.int.bits;
    const SignedT = @Int(.signed, bits);

    // Convert to signed if needed, arithmetic right shift to propagate sign bit
    const x_signed: SignedT = if (type_info.int.signedness == .signed) x else @bitCast(x);
    const shifted = x_signed >> (bits - 1);
    return @bitCast(shifted);
}

test "bitMask and signMask helpers" {
    try testing.expectEqual(@as(u32, 0x00000000), bitMask(u32, 0));
    try testing.expectEqual(@as(u32, 0xFFFFFFFF), bitMask(u32, 1));
    try testing.expectEqual(@as(u8, 0x00), bitMask(u8, 0));
    try testing.expectEqual(@as(u8, 0xFF), bitMask(u8, 1));
    try testing.expectEqual(@as(u64, 0x0000000000000000), bitMask(u64, 0));
    try testing.expectEqual(@as(u64, 0xFFFFFFFFFFFFFFFF), bitMask(u64, 1));

    try testing.expectEqual(@as(u32, 0xFFFFFFFF), signMask(i32, -1));
    try testing.expectEqual(@as(u32, 0xFFFFFFFF), signMask(i32, -100));
    try testing.expectEqual(@as(u32, 0x00000000), signMask(i32, 0));
    try testing.expectEqual(@as(u32, 0x00000000), signMask(i32, 1));
    try testing.expectEqual(@as(u32, 0x00000000), signMask(i32, 100));

    try testing.expectEqual(@as(u32, 0xFFFFFFFF), signMask(u32, 0x80000000)); // MSB set
    try testing.expectEqual(@as(u32, 0x00000000), signMask(u32, 0x7FFFFFFF)); // MSB clear
}

/// Uniform sampling using SHAKE-128 with rejection sampling.
/// Samples polynomial coefficients uniformly from [0, q) using rejection sampling.
///
/// Parameters:
/// - PolyType: The polynomial type to return
/// - q: Modulus
/// - bits_per_coef: Number of bits per coefficient (12 or 23)
/// - n: Number of coefficients
/// - seed: Random seed
/// - domain_sep: Domain separation bytes (appended to seed)
fn sampleUniformRejection(
    comptime PolyType: type,
    comptime q: comptime_int,
    comptime bits_per_coef: comptime_int,
    comptime n: comptime_int,
    seed: []const u8,
    domain_sep: []const u8,
) PolyType {
    var h: sha3.Shake128 = .init(.{});
    h.update(seed);
    h.update(domain_sep);

    const buf_len = sha3.Shake128.block_length; // 168 bytes
    var buf: [buf_len]u8 = undefined;

    var ret: PolyType = undefined;
    var coef_idx: usize = 0;

    if (bits_per_coef == 12) {
        // ML-KEM path: pack 2 coefficients per 3 bytes (12 bits each)
        outer: while (true) {
            h.squeeze(&buf);

            var j: usize = 0;
            while (j < buf_len) : (j += 3) {
                const b0 = @as(u16, buf[j]);
                const b1 = @as(u16, buf[j + 1]);
                const b2 = @as(u16, buf[j + 2]);

                const ts: [2]u16 = .{
                    b0 | ((b1 & 0xf) << 8),
                    (b1 >> 4) | (b2 << 4),
                };

                inline for (ts) |t| {
                    if (t < q) {
                        ret.cs[coef_idx] = @intCast(t);
                        coef_idx += 1;
                        if (coef_idx == n) break :outer;
                    }
                }
            }
        }
    } else if (bits_per_coef == 23) {
        // ML-DSA path: 1 coefficient per 3 bytes (23 bits)
        while (coef_idx < n) {
            h.squeeze(&buf);

            var j: usize = 0;
            while (j < buf_len and coef_idx < n) : (j += 3) {
                const t = (@as(u32, buf[j]) |
                    (@as(u32, buf[j + 1]) << 8) |
                    (@as(u32, buf[j + 2]) << 16)) & 0x7fffff;

                if (t < q) {
                    ret.cs[coef_idx] = @intCast(t);
                    coef_idx += 1;
                }
            }
        }
    } else {
        @compileError("bits_per_coef must be 12 or 23");
    }

    return ret;
}
