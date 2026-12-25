//! HPKE base mode (RFC 9180) for the three age recipient KEM suites.
//!
//! The cipher suite is fixed: HKDF-SHA256 (KDF ID 0x0001) and
//! ChaCha20-Poly1305 (AEAD ID 0x0003). The KEM suites are:
//!
//! - `mlkem768x25519`: MLKEM768-X25519 (X-Wing), KEM ID 0x647a.
//! - `p256`: DHKEM(P-256, HKDF-SHA256), KEM ID 0x0010.
//! - `mlkem768p256`: MLKEM768-P256, KEM ID 0x0050.
//!
//! The hybrid KEM definitions follow `draft-ietf-hpke-pq` and
//! `filippo.io/hpke-pq`: SHA3-256 over `ss_PQ || ss_T || ct_T || ek_T ||
//! label`, with MLKEM768-X25519 using label `\.//^\` and MLKEM768-P256 using
//! `MLKEM768-P256`. Key generation uses the active backend for ML-KEM, P-256,
//! and X25519 so the native lane runs the in-tree hardened kernels and the
//! libcrypto lanes run the selected provider.
//!
//! `sealBase` and `openBase` are one-shot: RFC 9180 sequence number 0 with
//! the derived base nonce. They take caller buffers and never allocate.

const std = @import("std");
const crypto = std.crypto;
const Shake256 = crypto.hash.sha3.Shake256;
const StdMlKem768 = crypto.kem.ml_kem.MLKem768;
const assert = std.debug.assert;
const mem = std.mem;
const testing = std.testing;

const stdx = @import("stdx");
const ct = stdx.ct;

const backend = @import("backend.zig");
const aead = backend.aead;
const kem_backend = backend.kem;
const p256 = backend.p256;
const x25519 = backend.x25519;
const entropy = @import("entropy.zig");
const hmac = @import("hmac.zig");
const HmacSha256 = hmac.HmacSha256;

const mlkem_pub_len = 1184;
const mlkem_ct_len = 1088;
const mlkem_seed_len = 64;
const shared_secret_len = 32;
const xwing_label = "\\.//^\\";
const p256_hybrid_label = "MLKEM768-P256";
const hpke_kdf_id: u16 = 0x0001;
const hpke_aead_id: u16 = 0x0003;

pub const Suite = enum {
    mlkem768x25519,
    p256,
    mlkem768p256,

    pub fn kemId(self: Suite) u16 {
        return switch (self) {
            .mlkem768x25519 => 0x647a,
            .p256 => 0x0010,
            .mlkem768p256 => 0x0050,
        };
    }

    pub fn publicKeyLen(self: Suite) usize {
        return switch (self) {
            .mlkem768x25519 => 1216,
            .p256 => 65,
            .mlkem768p256 => 1249,
        };
    }

    pub fn secretKeyLen(self: Suite) usize {
        _ = self;
        return 32;
    }

    pub fn encLen(self: Suite) usize {
        return switch (self) {
            .mlkem768x25519 => 1120,
            .p256 => 65,
            .mlkem768p256 => 1153,
        };
    }

    pub fn sharedSecretLen(self: Suite) usize {
        _ = self;
        return shared_secret_len;
    }
};

pub const max_public_key_len: usize = 1249;
pub const max_enc_len: usize = 1153;
pub const secret_key_len: usize = 32;
pub const shared_secret_len_public: usize = shared_secret_len;
pub const tag_len: usize = aead.tag_len;

pub const Error = error{
    BufferTooShort,
    InvalidEncoding,
    InvalidPublicKey,
    InvalidPrivateKey,
    DecryptionFailed,
    EncryptionFailed,
    RejectionSamplingFailed,
    LibcryptoFailed,
};

pub const KeyPair = struct {
    public_key: []const u8,
    secret_key: []const u8,
};

pub const Encapsulated = struct {
    enc: []const u8,
    shared_secret: []const u8,
};

pub const Sealed = struct {
    enc: []const u8,
    ciphertext: []const u8,
};

pub fn supports(suite: Suite) bool {
    _ = suite;
    return !backend.approved_only;
}

fn wipe(comptime T: type, value: *T) void {
    crypto.secureZero(u8, mem.asBytes(value));
}

fn suiteIdHpke(suite: Suite, out: *[10]u8) []const u8 {
    @memcpy(out[0..4], "HPKE");
    mem.writeInt(u16, out[4..6], suite.kemId(), .big);
    mem.writeInt(u16, out[6..8], hpke_kdf_id, .big);
    mem.writeInt(u16, out[8..10], hpke_aead_id, .big);
    return out;
}

fn suiteIdKem(suite: Suite, out: *[5]u8) []const u8 {
    @memcpy(out[0..3], "KEM");
    mem.writeInt(u16, out[3..5], suite.kemId(), .big);
    return out;
}

fn labeledExtract(
    suite_id: []const u8,
    salt: []const u8,
    label: []const u8,
    ikm: []const u8,
    out: *[32]u8,
) void {
    const parts = [_][]const u8{ "HPKE-v1", suite_id, label, ikm };
    HmacSha256.createSlices(out, &parts, salt);
}

fn labeledExpand(
    suite_id: []const u8,
    prk: *const [32]u8,
    label: []const u8,
    info: []const u8,
    out: []u8,
) void {
    // Every output in this module is at most one SHA-256 block.
    assert(out.len > 0);
    assert(out.len <= 32);
    var length_prefix: [2]u8 = undefined;
    mem.writeInt(u16, &length_prefix, @intCast(out.len), .big);
    const counter = [_]u8{1};
    const parts = [_][]const u8{
        &length_prefix,
        "HPKE-v1",
        suite_id,
        label,
        info,
        &counter,
    };
    var block: [32]u8 = undefined;
    defer wipe([32]u8, &block);
    HmacSha256.createSlices(&block, &parts, prk);
    @memcpy(out, block[0..out.len]);
}

/// P-256 group order n, big-endian (SEC 2 §2.4.2).
const p256_order_be: [32]u8 = .{
    0xff, 0xff, 0xff, 0xff, 0x00, 0x00, 0x00, 0x00,
    0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff,
    0xbc, 0xe6, 0xfa, 0xad, 0xa7, 0x17, 0x9e, 0x84,
    0xf3, 0xb9, 0xca, 0xc2, 0xfc, 0x63, 0x25, 0x51,
};

/// Constant-time check for `1 <= bytes < n` (big-endian), reading the
/// caller's bytes directly instead of materialising a scalar temporary.
fn p256ValidScalar(bytes: *const [32]u8) bool {
    var borrow: u8 = 0;
    var i: usize = bytes.len;
    while (i > 0) {
        i -= 1;
        const diff = @as(i16, bytes[i]) - @as(i16, p256_order_be[i]) - @as(i16, borrow);
        borrow = @intCast(ct.valueBarrier(@as(u16, @bitCast(diff)) >> 15));
    }
    const lt_order: u8 = borrow & 1;
    const non_zero: u8 = ct.isNonZero(bytes) & 1;
    return (lt_order & non_zero) != 0;
}

fn p256ScalarFromStream(bytes: []const u8, out: *[32]u8) bool {
    var offset: usize = 0;
    while (offset + 32 <= bytes.len) : (offset += 32) {
        var candidate: [32]u8 = bytes[offset..][0..32].*;
        defer wipe([32]u8, &candidate);
        if (p256ValidScalar(&candidate)) {
            out.* = candidate;
            return true;
        }
    }
    return false;
}

fn randomP256Scalar(out: *[32]u8) void {
    while (true) {
        var candidate: [32]u8 = undefined;
        defer wipe([32]u8, &candidate);
        entropy.fill(&candidate);
        if (p256ValidScalar(&candidate)) {
            out.* = candidate;
            return;
        }
    }
}

fn expandHybridSeed(
    suite: Suite,
    seed: *const [32]u8,
    pq_seed: *[mlkem_seed_len]u8,
    group_secret: *[32]u8,
) Error!void {
    const group_seed_len: usize = switch (suite) {
        .mlkem768x25519 => 32,
        .mlkem768p256 => 128,
        else => unreachable,
    };
    var shake = Shake256.init(.{});
    defer crypto.secureZero(u8, mem.asBytes(&shake));
    shake.update(seed);
    var expanded: [mlkem_seed_len + 128]u8 = undefined;
    defer wipe([mlkem_seed_len + 128]u8, &expanded);
    shake.squeeze(expanded[0 .. mlkem_seed_len + group_seed_len]);
    @memcpy(pq_seed, expanded[0..mlkem_seed_len]);
    switch (suite) {
        .mlkem768x25519 => group_secret.* = expanded[mlkem_seed_len..][0..32].*,
        .mlkem768p256 => {
            if (!p256ScalarFromStream(expanded[mlkem_seed_len..][0..128], group_secret))
                return error.RejectionSamplingFailed;
        },
        else => unreachable,
    }
}

fn hybridLabel(suite: Suite) []const u8 {
    return switch (suite) {
        .mlkem768x25519 => xwing_label,
        .mlkem768p256 => p256_hybrid_label,
        else => unreachable,
    };
}

fn hybridGroupPublic(
    suite: Suite,
    group_secret: *const [32]u8,
    out: *[65]u8,
) Error!usize {
    switch (suite) {
        .mlkem768x25519 => {
            var key = x25519.privateKeyFromSecret(group_secret) catch
                return error.InvalidPrivateKey;
            defer x25519.freeKey(&key);
            const public = x25519.rawPublicKeyFromPrivate(&key) catch
                return error.InvalidPrivateKey;
            @memcpy(out[0..32], &public);
            return 32;
        },
        .mlkem768p256 => {
            const public = p256.publicFromSecret(group_secret) catch
                return error.InvalidPrivateKey;
            out.* = public;
            return 65;
        },
        else => unreachable,
    }
}

fn hybridPublicFromSecret(
    suite: Suite,
    seed: *const [32]u8,
    out: []u8,
) Error!void {
    if (out.len < suite.publicKeyLen()) return error.BufferTooShort;
    var pq_seed: [mlkem_seed_len]u8 = undefined;
    defer wipe([mlkem_seed_len]u8, &pq_seed);
    var group_secret: [32]u8 = undefined;
    defer wipe([32]u8, &group_secret);
    try expandHybridSeed(suite, seed, &pq_seed, &group_secret);

    var mlkem_key = kem_backend.kemKeyFromSeed(.mlkem768, &pq_seed) catch |err|
        return mapKemError(err);
    defer kem_backend.freeKey(&mlkem_key);
    const public = kem_backend.kemPublic(&mlkem_key, out[0..mlkem_pub_len]) catch |err|
        return mapKemError(err);
    if (public.len != mlkem_pub_len) return error.LibcryptoFailed;

    var group_public: [65]u8 = undefined;
    const group_len = try hybridGroupPublic(suite, &group_secret, &group_public);
    @memcpy(out[mlkem_pub_len..][0..group_len], group_public[0..group_len]);
}

fn mapKemError(err: anyerror) Error {
    return switch (err) {
        error.IdentityElement,
        error.InvalidEncoding,
        error.InvalidPublicKey,
        => error.InvalidPublicKey,
        error.InvalidPrivateKey => error.InvalidPrivateKey,
        else => error.LibcryptoFailed,
    };
}

fn combineHybrid(
    suite: Suite,
    ss_pq: *const [32]u8,
    ss_t: *const [32]u8,
    ct_t: []const u8,
    ek_t: []const u8,
    out: *[32]u8,
) void {
    var hasher = crypto.hash.sha3.Sha3_256.init(.{});
    defer wipe(@TypeOf(hasher), &hasher);
    hasher.update(ss_pq);
    hasher.update(ss_t);
    hasher.update(ct_t);
    hasher.update(ek_t);
    hasher.update(hybridLabel(suite));
    hasher.final(out);
}

fn hybridEncapsulateWithRandomness(
    suite: Suite,
    public_key: []const u8,
    randomness: []const u8,
    enc_out: []u8,
    shared_out: *[32]u8,
) Error!void {
    if (randomness.len < 32) return error.InvalidEncoding;
    var ct_pq: [mlkem_ct_len]u8 = undefined;
    var ss_pq: [32]u8 = undefined;
    defer wipe([32]u8, &ss_pq);

    const pk_pq: *const [mlkem_pub_len]u8 = public_key[0..mlkem_pub_len];
    const pk_deterministic: *const [32]u8 = randomness[0..32];
    const std_pk = StdMlKem768.PublicKey.fromBytes(pk_pq) catch
        return error.InvalidPublicKey;
    var encapsulated = std_pk.encapsDeterministic(pk_deterministic);
    defer wipe(@TypeOf(encapsulated), &encapsulated);
    ct_pq = encapsulated.ciphertext;
    ss_pq = encapsulated.shared_secret;

    try hybridEncapsulateGroup(
        suite,
        public_key[mlkem_pub_len..],
        randomness[32..],
        &ct_pq,
        &ss_pq,
        enc_out,
        shared_out,
    );
}

fn hybridEncapsulate(
    suite: Suite,
    public_key: []const u8,
    randomness: ?[]const u8,
    enc_out: []u8,
    shared_out: *[32]u8,
) Error!void {
    if (public_key.len != suite.publicKeyLen()) return error.InvalidEncoding;
    if (enc_out.len < suite.encLen()) return error.BufferTooShort;
    if (randomness) |r| return hybridEncapsulateWithRandomness(
        suite,
        public_key,
        r,
        enc_out,
        shared_out,
    );

    var ct_pq: [mlkem_ct_len]u8 = undefined;
    var ss_pq: [32]u8 = undefined;
    defer wipe([32]u8, &ss_pq);

    // Validate the ML-KEM modulus check before provider dispatch so a
    // malformed peer key returns the same error on every lane.
    _ = StdMlKem768.PublicKey.fromBytes(public_key[0..mlkem_pub_len]) catch
        return error.InvalidPublicKey;
    var peer = kem_backend.kemLoadPublic(.mlkem768, public_key[0..mlkem_pub_len]) catch
        return error.InvalidPublicKey;
    defer kem_backend.freeKey(&peer);
    const encapsulated = kem_backend.kemEncapsulate(
        .mlkem768,
        &peer,
        &ct_pq,
        &ss_pq,
    ) catch |err| return mapKemError(err);
    if (encapsulated.ciphertext.len != mlkem_ct_len or
        encapsulated.secret.len != 32) return error.LibcryptoFailed;
    // The backend wrote into ct_pq and ss_pq and returned slices into them.

    var group_randomness: [128]u8 = undefined;
    defer wipe([128]u8, &group_randomness);
    const needed: usize = switch (suite) {
        .mlkem768x25519 => 32,
        .mlkem768p256 => 128,
        else => unreachable,
    };
    while (true) {
        entropy.fill(group_randomness[0..needed]);
        if (suite == .mlkem768x25519) break;
        var candidate: [32]u8 = undefined;
        defer wipe([32]u8, &candidate);
        if (p256ScalarFromStream(group_randomness[0..needed], &candidate)) break;
    }
    try hybridEncapsulateGroup(
        suite,
        public_key[mlkem_pub_len..],
        group_randomness[0..needed],
        &ct_pq,
        &ss_pq,
        enc_out,
        shared_out,
    );
}

fn hybridEncapsulateGroup(
    suite: Suite,
    ek_t: []const u8,
    randomness: []const u8,
    ct_pq: *const [mlkem_ct_len]u8,
    ss_pq: *const [32]u8,
    enc_out: []u8,
    shared_out: *[32]u8,
) Error!void {
    var ss_t: [32]u8 = undefined;
    defer wipe([32]u8, &ss_t);
    var ct_t: [65]u8 = undefined;
    var ct_t_len: usize = undefined;

    switch (suite) {
        .mlkem768x25519 => {
            if (ek_t.len != 32 or randomness.len < 32) return error.InvalidEncoding;
            var sk_e: [32]u8 = randomness[0..32].*;
            defer wipe([32]u8, &sk_e);
            var our = x25519.privateKeyFromSecret(&sk_e) catch
                return error.InvalidPrivateKey;
            defer x25519.freeKey(&our);
            const public = x25519.rawPublicKeyFromPrivate(&our) catch
                return error.InvalidPrivateKey;
            @memcpy(ct_t[0..32], &public);
            ct_t_len = 32;

            const ek_arr: *const [32]u8 = ek_t[0..32];
            var peer = x25519.publicKeyFromRaw(ek_arr) catch
                return error.InvalidPublicKey;
            defer x25519.freeKey(&peer);
            x25519.sharedSecretDerive(&our, &peer, &ss_t) catch
                return error.InvalidPublicKey;
        },
        .mlkem768p256 => {
            if (ek_t.len != 65) return error.InvalidEncoding;
            var sk_e: [32]u8 = undefined;
            if (!p256ScalarFromStream(randomness, &sk_e))
                return error.RejectionSamplingFailed;
            defer wipe([32]u8, &sk_e);
            var our = p256.privateKeyFromSecret(&sk_e) catch
                return error.InvalidPrivateKey;
            defer p256.freeKey(&our);
            const public = p256.rawPublicKeyFromPrivate(&our) catch
                return error.InvalidPrivateKey;
            ct_t = public;
            ct_t_len = 65;

            const ek_arr: *const [65]u8 = ek_t[0..65];
            var peer = p256.publicKeyFromRaw(ek_arr) catch
                return error.InvalidPublicKey;
            defer p256.freeKey(&peer);
            p256.sharedSecretDerive(&our, &peer, &ss_t) catch
                return error.InvalidPublicKey;
        },
        else => unreachable,
    }

    combineHybrid(suite, ss_pq, &ss_t, ct_t[0..ct_t_len], ek_t, shared_out);
    @memcpy(enc_out[0..mlkem_ct_len], ct_pq);
    @memcpy(enc_out[mlkem_ct_len..][0..ct_t_len], ct_t[0..ct_t_len]);
}

fn hybridDecapsulate(
    suite: Suite,
    secret_key: *const [32]u8,
    enc: []const u8,
    shared_out: *[32]u8,
) Error!void {
    if (enc.len != suite.encLen()) return error.InvalidEncoding;
    var pq_seed: [mlkem_seed_len]u8 = undefined;
    defer wipe([mlkem_seed_len]u8, &pq_seed);
    var group_secret: [32]u8 = undefined;
    defer wipe([32]u8, &group_secret);
    try expandHybridSeed(suite, secret_key, &pq_seed, &group_secret);

    var group_public: [65]u8 = undefined;
    const group_public_len = try hybridGroupPublic(suite, &group_secret, &group_public);

    var mlkem_key = kem_backend.kemKeyFromSeed(.mlkem768, &pq_seed) catch |err|
        return mapKemError(err);
    defer kem_backend.freeKey(&mlkem_key);
    var ss_pq: [32]u8 = undefined;
    defer wipe([32]u8, &ss_pq);
    const ss_pq_slice = kem_backend.kemDecapsulate(
        .mlkem768,
        &mlkem_key,
        enc[0..mlkem_ct_len],
        &ss_pq,
    ) catch |err| return mapKemError(err);
    if (ss_pq_slice.len != 32) return error.LibcryptoFailed;
    // The backend wrote into ss_pq and returned a slice into it.

    var ss_t: [32]u8 = undefined;
    defer wipe([32]u8, &ss_t);
    const ct_t = enc[mlkem_ct_len..];
    switch (suite) {
        .mlkem768x25519 => {
            var our = x25519.privateKeyFromSecret(&group_secret) catch
                return error.InvalidPrivateKey;
            defer x25519.freeKey(&our);
            const ct_arr: *const [32]u8 = ct_t[0..32];
            var peer = x25519.publicKeyFromRaw(ct_arr) catch
                return error.InvalidPublicKey;
            defer x25519.freeKey(&peer);
            x25519.sharedSecretDerive(&our, &peer, &ss_t) catch
                return error.InvalidPublicKey;
        },
        .mlkem768p256 => {
            var our = p256.privateKeyFromSecret(&group_secret) catch
                return error.InvalidPrivateKey;
            defer p256.freeKey(&our);
            const ct_arr: *const [65]u8 = ct_t[0..65];
            var peer = p256.publicKeyFromRaw(ct_arr) catch
                return error.InvalidPublicKey;
            defer p256.freeKey(&peer);
            p256.sharedSecretDerive(&our, &peer, &ss_t) catch
                return error.InvalidPublicKey;
        },
        else => unreachable,
    }

    combineHybrid(
        suite,
        &ss_pq,
        &ss_t,
        ct_t,
        group_public[0..group_public_len],
        shared_out,
    );
}

// ---------------------------------------------------------------------------
// DHKEM(P-256, HKDF-SHA256), RFC 9180 section 4.1.
// ---------------------------------------------------------------------------

fn dhkemP256ExtractAndExpand(
    dh: *const [32]u8,
    enc: *const [65]u8,
    pk_r: *const [65]u8,
    out: *[32]u8,
) void {
    var suite_buf: [5]u8 = undefined;
    const suite_id = suiteIdKem(.p256, &suite_buf);
    var eae_prk: [32]u8 = undefined;
    defer wipe([32]u8, &eae_prk);
    labeledExtract(suite_id, "", "eae_prk", dh, &eae_prk);
    var context: [130]u8 = undefined;
    defer wipe([130]u8, &context);
    @memcpy(context[0..65], enc);
    @memcpy(context[65..130], pk_r);
    labeledExpand(suite_id, &eae_prk, "shared_secret", &context, out);
}

fn dhkemP256DeriveSecret(ikm: []const u8, out: *[32]u8) Error!void {
    var suite_buf: [5]u8 = undefined;
    const suite_id = suiteIdKem(.p256, &suite_buf);
    var prk: [32]u8 = undefined;
    defer wipe([32]u8, &prk);
    labeledExtract(suite_id, "", "dkp_prk", ikm, &prk);

    var counter: u8 = 0;
    while (counter < 4) : (counter += 1) {
        const counter_bytes = [_]u8{counter};
        var candidate: [32]u8 = undefined;
        defer wipe([32]u8, &candidate);
        labeledExpand(suite_id, &prk, "candidate", &counter_bytes, &candidate);
        if (p256ValidScalar(&candidate)) {
            out.* = candidate;
            return;
        }
    }
    return error.RejectionSamplingFailed;
}

fn dhkemP256PublicFromSecret(secret: *const [32]u8, out: *[65]u8) Error!void {
    if (!p256ValidScalar(secret)) return error.InvalidPrivateKey;
    out.* = p256.publicFromSecret(secret) catch return error.InvalidPrivateKey;
}

fn dhkemP256Encapsulate(
    public_key: []const u8,
    randomness: ?[]const u8,
    enc_out: []u8,
    shared_out: *[32]u8,
) Error!void {
    if (public_key.len != 65) return error.InvalidEncoding;
    const pk_r: *const [65]u8 = public_key[0..65];
    var peer = p256.publicKeyFromRaw(pk_r) catch return error.InvalidPublicKey;
    defer p256.freeKey(&peer);

    var sk_e: [32]u8 = undefined;
    defer wipe([32]u8, &sk_e);
    if (randomness) |r| {
        if (r.len != 32) return error.InvalidEncoding;
        try dhkemP256DeriveSecret(r, &sk_e);
    } else {
        randomP256Scalar(&sk_e);
    }

    var our = p256.privateKeyFromSecret(&sk_e) catch
        return error.InvalidPrivateKey;
    defer p256.freeKey(&our);
    var pk_e: [65]u8 = undefined;
    try dhkemP256PublicFromSecret(&sk_e, &pk_e);

    var dh: [32]u8 = undefined;
    defer wipe([32]u8, &dh);
    p256.sharedSecretDerive(&our, &peer, &dh) catch return error.InvalidPublicKey;
    dhkemP256ExtractAndExpand(&dh, &pk_e, pk_r, shared_out);
    @memcpy(enc_out[0..65], &pk_e);
}

fn dhkemP256Decapsulate(
    secret_key: *const [32]u8,
    enc: []const u8,
    shared_out: *[32]u8,
) Error!void {
    if (enc.len != 65) return error.InvalidEncoding;
    const enc_arr: *const [65]u8 = enc[0..65];
    var pk_r: [65]u8 = undefined;
    try dhkemP256PublicFromSecret(secret_key, &pk_r);
    var our = p256.privateKeyFromSecret(secret_key) catch
        return error.InvalidPrivateKey;
    defer p256.freeKey(&our);
    var peer = p256.publicKeyFromRaw(enc_arr) catch return error.InvalidPublicKey;
    defer p256.freeKey(&peer);

    var dh: [32]u8 = undefined;
    defer wipe([32]u8, &dh);
    p256.sharedSecretDerive(&our, &peer, &dh) catch return error.InvalidPublicKey;
    dhkemP256ExtractAndExpand(&dh, enc_arr, &pk_r, shared_out);
}

fn hybridDeriveSecret(suite: Suite, ikm: []const u8, out: *[32]u8) Error!void {
    var suite_buf: [5]u8 = undefined;
    const suite_id = suiteIdKem(suite, &suite_buf);
    const label = "DeriveKeyPair";
    var label_len: [2]u8 = undefined;
    mem.writeInt(u16, &label_len, @intCast(label.len), .big);
    var out_len: [2]u8 = undefined;
    mem.writeInt(u16, &out_len, @intCast(out.len), .big);

    var shake = Shake256.init(.{});
    defer crypto.secureZero(u8, mem.asBytes(&shake));
    shake.update(ikm);
    shake.update("HPKE-v1");
    shake.update(suite_id);
    shake.update(&label_len);
    shake.update(label);
    shake.update(&out_len);
    shake.squeeze(out);
}

fn deriveKeyPairImpl(
    suite: Suite,
    ikm: []const u8,
    public_out: []u8,
    secret_out: []u8,
) Error!KeyPair {
    const public_len = suite.publicKeyLen();
    if (public_out.len < public_len or secret_out.len < 32) return error.BufferTooShort;
    const secret: *[32]u8 = secret_out[0..32];
    switch (suite) {
        .p256 => {
            try dhkemP256DeriveSecret(ikm, secret);
            const public: *[65]u8 = public_out[0..65];
            try dhkemP256PublicFromSecret(secret, public);
        },
        .mlkem768x25519, .mlkem768p256 => {
            try hybridDeriveSecret(suite, ikm, secret);
            try hybridPublicFromSecret(suite, secret, public_out);
        },
    }
    return .{
        .public_key = public_out[0..public_len],
        .secret_key = secret_out[0..32],
    };
}

fn publicFromSecretImpl(suite: Suite, secret: []const u8, public_out: []u8) Error![]const u8 {
    if (secret.len != 32) return error.InvalidPrivateKey;
    const public_len = suite.publicKeyLen();
    if (public_out.len < public_len) return error.BufferTooShort;
    const seed: *const [32]u8 = secret[0..32];
    switch (suite) {
        .p256 => {
            const public: *[65]u8 = public_out[0..65];
            try dhkemP256PublicFromSecret(seed, public);
        },
        .mlkem768x25519, .mlkem768p256 => try hybridPublicFromSecret(suite, seed, public_out),
    }
    return public_out[0..public_len];
}

fn encapsulateImpl(
    suite: Suite,
    public_key: []const u8,
    enc_out: []u8,
    shared_out: []u8,
) Error!Encapsulated {
    if (public_key.len != suite.publicKeyLen()) return error.InvalidEncoding;
    if (enc_out.len < suite.encLen() or shared_out.len < 32) return error.BufferTooShort;
    var shared: [32]u8 = undefined;
    defer wipe([32]u8, &shared);
    switch (suite) {
        .p256 => try dhkemP256Encapsulate(public_key, null, enc_out, &shared),
        .mlkem768x25519, .mlkem768p256 => try hybridEncapsulate(
            suite,
            public_key,
            null,
            enc_out,
            &shared,
        ),
    }
    @memcpy(shared_out[0..32], &shared);
    return .{
        .enc = enc_out[0..suite.encLen()],
        .shared_secret = shared_out[0..32],
    };
}

fn encapsulateWithRandomness(
    suite: Suite,
    public_key: []const u8,
    randomness: []const u8,
    enc_out: []u8,
    shared_out: *[32]u8,
) Error!void {
    if (public_key.len != suite.publicKeyLen()) return error.InvalidEncoding;
    if (enc_out.len < suite.encLen()) return error.BufferTooShort;
    switch (suite) {
        .p256 => try dhkemP256Encapsulate(public_key, randomness, enc_out, shared_out),
        .mlkem768x25519, .mlkem768p256 => try hybridEncapsulate(
            suite,
            public_key,
            randomness,
            enc_out,
            shared_out,
        ),
    }
}

fn decapsulateImpl(
    suite: Suite,
    secret_key: []const u8,
    enc: []const u8,
    shared_out: []u8,
) Error![]const u8 {
    if (secret_key.len != 32) return error.InvalidPrivateKey;
    if (enc.len != suite.encLen()) return error.InvalidEncoding;
    if (shared_out.len < 32) return error.BufferTooShort;
    const secret: *const [32]u8 = secret_key[0..32];
    var shared: [32]u8 = undefined;
    defer wipe([32]u8, &shared);
    switch (suite) {
        .p256 => try dhkemP256Decapsulate(secret, enc, &shared),
        .mlkem768x25519, .mlkem768p256 => try hybridDecapsulate(
            suite,
            secret,
            enc,
            &shared,
        ),
    }
    @memcpy(shared_out[0..32], &shared);
    return shared_out[0..32];
}

// ---------------------------------------------------------------------------
// HPKE key schedule and one-shot base mode (RFC 9180 sections 5.1 and 6.1).
// ---------------------------------------------------------------------------

const Schedule = struct {
    context: [65]u8,
    secret: [32]u8,
    key: [32]u8,
    base_nonce: [12]u8,
    exporter_secret: [32]u8,
};

fn keySchedule(
    suite: Suite,
    shared_secret: *const [32]u8,
    info: []const u8,
    out: *Schedule,
) void {
    var suite_buf: [10]u8 = undefined;
    const suite_id = suiteIdHpke(suite, &suite_buf);

    var psk_id_hash: [32]u8 = undefined;
    defer wipe([32]u8, &psk_id_hash);
    labeledExtract(suite_id, "", "psk_id_hash", "", &psk_id_hash);
    var info_hash: [32]u8 = undefined;
    defer wipe([32]u8, &info_hash);
    labeledExtract(suite_id, "", "info_hash", info, &info_hash);

    var context: [65]u8 = undefined;
    context[0] = 0; // mode_base
    @memcpy(context[1..33], &psk_id_hash);
    @memcpy(context[33..65], &info_hash);

    var secret: [32]u8 = undefined;
    defer wipe([32]u8, &secret);
    labeledExtract(suite_id, shared_secret, "secret", "", &secret);

    out.* = .{
        .context = context,
        .secret = secret,
        .key = undefined,
        .base_nonce = undefined,
        .exporter_secret = undefined,
    };
    labeledExpand(suite_id, &secret, "key", &context, &out.key);
    labeledExpand(suite_id, &secret, "base_nonce", &context, &out.base_nonce);
    labeledExpand(suite_id, &secret, "exp", &context, &out.exporter_secret);
}

fn sealBaseImpl(
    suite: Suite,
    public_key: []const u8,
    info: []const u8,
    aad: []const u8,
    plaintext: []const u8,
    enc_out: []u8,
    ciphertext_out: []u8,
    randomness: ?[]const u8,
) Error!Sealed {
    if (public_key.len != suite.publicKeyLen()) return error.InvalidEncoding;
    if (enc_out.len < suite.encLen()) return error.BufferTooShort;
    const ciphertext_len = std.math.add(usize, plaintext.len, tag_len) catch
        return error.BufferTooShort;
    if (ciphertext_out.len < ciphertext_len) return error.BufferTooShort;

    var shared_secret: [32]u8 = undefined;
    defer wipe([32]u8, &shared_secret);
    if (randomness) |r| {
        try encapsulateWithRandomness(suite, public_key, r, enc_out, &shared_secret);
    } else {
        _ = try encapsulateImpl(suite, public_key, enc_out, &shared_secret);
    }

    var schedule: Schedule = undefined;
    defer wipe(Schedule, &schedule);
    keySchedule(suite, &shared_secret, info, &schedule);

    var ctx: aead.Context = undefined;
    aead.initInto(&ctx, .chacha20_poly1305, &schedule.key) catch
        return error.EncryptionFailed;
    defer aead.deinit(&ctx);
    var tag: aead.Tag = undefined;
    aead.encrypt(
        &ctx,
        ciphertext_out[0..plaintext.len],
        &tag,
        plaintext,
        aad,
        &schedule.base_nonce,
    ) catch return error.EncryptionFailed;
    @memcpy(ciphertext_out[plaintext.len..][0..tag_len], &tag);
    return .{
        .enc = enc_out[0..suite.encLen()],
        .ciphertext = ciphertext_out[0..ciphertext_len],
    };
}

pub const kem = struct {
    pub fn deriveKeyPair(
        suite: Suite,
        ikm: []const u8,
        public_out: []u8,
        secret_out: []u8,
    ) Error!KeyPair {
        return deriveKeyPairImpl(suite, ikm, public_out, secret_out);
    }

    pub fn publicFromSecret(
        suite: Suite,
        secret: []const u8,
        public_out: []u8,
    ) Error![]const u8 {
        return publicFromSecretImpl(suite, secret, public_out);
    }

    pub fn encapsulate(
        suite: Suite,
        public_key: []const u8,
        enc_out: []u8,
        shared_out: []u8,
    ) Error!Encapsulated {
        return encapsulateImpl(suite, public_key, enc_out, shared_out);
    }

    pub fn decapsulate(
        suite: Suite,
        secret_key: []const u8,
        enc: []const u8,
        shared_out: []u8,
    ) Error![]const u8 {
        return decapsulateImpl(suite, secret_key, enc, shared_out);
    }
};

pub fn sealBase(
    suite: Suite,
    public_key: []const u8,
    info: []const u8,
    aad: []const u8,
    plaintext: []const u8,
    enc_out: []u8,
    ciphertext_out: []u8,
) Error!Sealed {
    return sealBaseImpl(
        suite,
        public_key,
        info,
        aad,
        plaintext,
        enc_out,
        ciphertext_out,
        null,
    );
}

pub fn openBase(
    suite: Suite,
    secret_key: []const u8,
    enc: []const u8,
    info: []const u8,
    aad: []const u8,
    ciphertext: []const u8,
    plaintext_out: []u8,
) Error![]const u8 {
    if (secret_key.len != 32) return error.InvalidPrivateKey;
    if (enc.len != suite.encLen()) return error.DecryptionFailed;
    if (ciphertext.len < tag_len) return error.DecryptionFailed;
    const body_len = ciphertext.len - tag_len;
    if (plaintext_out.len < body_len) return error.BufferTooShort;

    var shared_secret: [32]u8 = undefined;
    defer wipe([32]u8, &shared_secret);
    const secret: *const [32]u8 = secret_key[0..32];
    switch (suite) {
        .p256 => dhkemP256Decapsulate(secret, enc, &shared_secret) catch
            return error.DecryptionFailed,
        .mlkem768x25519, .mlkem768p256 => hybridDecapsulate(
            suite,
            secret,
            enc,
            &shared_secret,
        ) catch return error.DecryptionFailed,
    }

    var schedule: Schedule = undefined;
    defer wipe(Schedule, &schedule);
    keySchedule(suite, &shared_secret, info, &schedule);

    var ctx: aead.Context = undefined;
    aead.initInto(&ctx, .chacha20_poly1305, &schedule.key) catch
        return error.DecryptionFailed;
    defer aead.deinit(&ctx);
    const tag: *const aead.Tag = @ptrCast(ciphertext[body_len..][0..tag_len]);
    aead.decrypt(
        &ctx,
        plaintext_out[0..body_len],
        ciphertext[0..body_len],
        tag,
        aad,
        &schedule.base_nonce,
    ) catch return error.DecryptionFailed;
    return plaintext_out[0..body_len];
}
// ---- generated vector constants ----
const rfc_p256_info =
    "4f6465206f6e2061204772656369616e2055726e";
const rfc_p256_ikm_e =
    "f1f1a3bc95416871539ecb51c3a8f0cf608afb40fbbe305c0a72819d35c33f1f";
const rfc_p256_ikm_r =
    "61092f3f56994dd424405899154a9918353e3e008171517ad576b900ddb275e7";
const rfc_p256_sk_r =
    "a4d1c55836aa30f9b3fbb6ac98d338c877c2867dd3a77396d13f68d3ab150d3b";
const rfc_p256_pk_r =
    "04a697bffde9405c992883c5c439d6cc358170b51af72812333b015621dc0f40" ++
    "bad9bb726f68a5c013806a790ec716ab8669f84f6b694596c2987cf35baba2a0" ++
    "06";
const rfc_p256_enc =
    "04c07836a0206e04e31d8ae99bfd549380b072a1b1b82e563c935c095827824f" ++
    "c1559eac6fb9e3c70cd3193968994e7fe9781aa103f5b50e934b5b2f387e3812" ++
    "91";
const xwing_info =
    "3466363436353230366636653230363132303437373236353633363936313665" ++
    "3230353537323665";
const xwing_ikm_e =
    "a3a869097e0241158eca5dc6c9e695f9e0d2ee5db51c09c435aab69d56509a43" ++
    "d94ff76d7d47cf79ecf75394261236cec024bd849cc782e14f7f0738af83daed";
const xwing_ikm_r =
    "0379761fa4f6869592b0d1f9a71eb92b122dc030a7a8858132109f6b1a4bbde4";
const xwing_sk_r =
    "b3f98b03126a431ccecc62ae0f68e102c2d8e1cc7b21ba85d821d8e31761e0f8";
const xwing_pk_r =
    "3c282de306815eb40990929aeee0839bb37a71a052a9e5242cf15f4c4aa366e5" ++
    "142da0bb8da49e83840972355000288edfacce195826d1da5fff509dc5694d8a" ++
    "e6590fa763bd7213ece64e74c82134e3b8bb571c841967e44a500c2acfc7c1ab" ++
    "a59273a5bb326ef52aa43471a9ecb54ad5c12d19bc05797d59980ae788039c26" ++
    "5978586bbf92ce4c4b9013f3853f501a0a7b834f4843324b9bd3a07ff7f954d9" ++
    "7aadb7d8621c58c75bc47995d02a2f70cc3d2bc519a8606fc0c9eca0b30a998b" ++
    "d237297dbc0298b106dc00c2a541bdfa9a26c95ba67167acb81ac705f1952fd1" ++
    "73e6e23331c56db6913305384d52c51ef7facb92c08024a69e26437e1c289f77" ++
    "d455d08a1500c4a703acb376f424d57234fccaae84b3ae8d000ea8b128c4e259" ++
    "b6a976ffe650a5d9063c83996cbb00b30220ae43170eda370d623f481b24e469" ++
    "2e07a10777ab703d4b4a73c71e7a33a6f52b2aae7a4423aa5b69f58480b7acb0" ++
    "4a6dac780a345317b40b171ae0264fb057810bce9c6b5a58027e3ef851e02cce" ++
    "85718c396824e3986a35e12873ba1ee6ec4c2cf0a767234baa61367af5a85f44" ++
    "3272fc1e8c338769b8c2b9f1c58859cf920a9c26f71da71a60abf1c3e1824775" ++
    "b12e9608c711938475801036281e8d45a06942ba1164573ee1077b7a40ec213f" ++
    "e79575556bcab9f6823cab8c23297d67897bbec17b4ba6752c8913d0b781b993" ++
    "2a6df03505e3aa25fb6f75c20286b08b375bced9613cad18cbd42ac4063827af" ++
    "e5680e3cacaa96ba8f6c523236ca69da4475999abf18a25a433c94792988945d" ++
    "dfbb8413d367d3ac1315705797aa74632704b936cc96e689969118fac11b4f4c" ++
    "927a66aa670b4d8147a23a42aa6a309dc5f204902726c7ea6f1c6231a2623081" ++
    "48c2d2ac81123050188b44a80aa8153bc5915aa8c207b22895a8339549d281c0" ++
    "14162200d63cb2015a265ac48f0a3c93b9c71e05986e780c18f38c8fc5734fb7" ++
    "b22f34cc851413a3d17090021eef6b7019b5b93012753b150ffec031a038602f" ++
    "f62ffc6713c290a33ef86dbce641d579aa92c5aa1b4a6520b921efbc3c95156b" ++
    "34658dd14a7cead366a351c7a173907bd403c0cbc9b562281ed3712a4b6233d6" ++
    "0f09d80e38e67a01c1660bc02a31303560632db6c63bdbb0bdda46b4faa77ba4" ++
    "cabfdf0789185c295c40220f65689675882fcc452b802a4baa895ebc50a93117" ++
    "8d442c857ccfd503b678864a83565fec19c7ab782484877144745fc7227d5822" ++
    "37498916a03a4ada6321b62abda04674f39338078ac087b1a52b77781d5574d4" ++
    "1a2d320802b9d9bda34c8e356a5725fbae10599b83b97114c6cefca08f8d0480" ++
    "9b8a79f9f0a26f2b9007f501a81679f0104c67f244cf514067e04f1aac0c823a" ++
    "6e2cb9517d5722eb3a8326a7b23ed62266f04acca740adb142bac5ba66c5a6b1" ++
    "22a3180b97ccd6cf9bfc77a639515bb861a5cbbcc7f53d19b0cd66a0b64df56a" ++
    "15a98bff77182b7751ecc703bc947f516279a3b566485931415c4a9264bd7fcc" ++
    "36f1c4a1e15c3c8c17cab12805d9f585f4cba9bd496805f04c2d930a8e25248c" ++
    "02a362f8a56109cf263a0591ec4bb8bc6604d30dec4c71510626696865368628" ++
    "9d7ff82e53d504f85fae5d4f64210866450ad272b3e4849b83de72a2e3b9fcf1" ++
    "5ff88bc7348a401a95215ca1b16cbbfe5e082dd66029e768dadf2e52e283ce5d";
const xwing_enc =
    "b440cb006466e8ee9d161b371b6fa1ec419d6a7589492378dc678fedbcf9e7de" ++
    "bfb47f7e0b5368b0e77ef5b5866686b65231dbd1c1a42e0af9b0abb06c795a1a" ++
    "f0734b450dbb60fe0486b1497d7b09d0c46617a40c5f8c8ab51c2e8e1f48023f" ++
    "73b7c4716bba2e905d5fb42c3dedff166553ecf033305a57bf436317e6513dee" ++
    "a2f65537065bb5d82dc4b8a965c3e939b910dc6b027e01673a6e1399b9397629" ++
    "2ef9fd81120ef2f6c47d94a1c77d9fe16ba7107a8a6a4ce9ce0d302847d60216" ++
    "7de077e17dbb7e0154202f76c381c4b6d8bca51680dab4dbf373da8f09aa23d2" ++
    "174fb36681ce42108f7baadcb35626baf30a416bd79b3e249585079c277b79b7" ++
    "b31108ef061f25b5d4e548f6f5cc3d4c24fa0f1716843bb63ad00a78f37d2e2b" ++
    "81517810abe9853829bed7b3ba309ad697d8a5f66af4dd237c25725e9c626374" ++
    "4bf8641d475d4792ab0535d2b4fdfcf0c5d95118f5779521023016d49751794a" ++
    "1ce66f2a652436843978937562a4a5e8628d2b720890d7f3b21c151399ba7db0" ++
    "3cd15516c6a94b84f6d01a37ba92cc7ac6c480dc9f67c3a066378180bcd2922d" ++
    "3f5c65d69fd0b96aadc055d6b05ebb1105acc609f200e0c945a10e4e11371e23" ++
    "369de2069ccd7175a652c3cd09eb7f17c9b65b4aa79b26468f9b21f8c0aa8f74" ++
    "71d5cfbf3697d3eedea9351597ce981e7cf745c2950070c1f82f132b48584d03" ++
    "ba1262cb856ff6b5ae25992df8612d24f068b4325d3360673ed3ef6e2a57de29" ++
    "7d5482c5cc355bc07f1d975fc6d60cd7109bf5a77a0ff7b2c5d9f4a276d30cb4" ++
    "9da48b8b90b644b15a5b68fcc67c25f09a8e567cbe4fa2e2ba11c02993e9e9b4" ++
    "116a7c60da64a71932800aec2fb4d2eceef57c6fc2308f3adcd9b46a28748516" ++
    "284bdb4b3a36851512c5e0e6ed37ef5f00b07dc3c42667cf95cad764e47f48a9" ++
    "94d17c103f8225755c76008013897c03c31043df0eb39a603e09caeaa41ae244" ++
    "88fe96e4d83b4ae5481045f4a7cfd7c80b31ce9eeb8fdecd34be1245f368ab5a" ++
    "3215cbcdfbe0529e1fbc4ba0041cfaba09836c25dd6219e75fbc6f143e74d686" ++
    "ecd9e1a416881bc21a9129fb865e82332985798f701f7952c4e69e7b4e6bd03b" ++
    "ffdc0c65e2a2fde89f73b8659fd2cc7dfb070d3e95581d1bc587a2d9c4bf142f" ++
    "dc1f20856d3cfb64d35744ee279b829184723221e9fb19f012ab99c4bb1a904a" ++
    "116727b667c5a11a0e11f3e31682b0c114345ecc3ee153bccd884654bd5a8a02" ++
    "3aa3db878148736f6a090f92785423a9ba2b037b3b90ee91657ba48a125360da" ++
    "e75a6fddfea406ca823a5e4fbb54aa8909fbd85d95d2ed256ed5d6a9194fad0d" ++
    "81a44d3172abf6b90cecd1ed2080762d670db4d3437ef8e9e7d39db4b4215c33" ++
    "f8d19240ed4bf2de8b1076b345707043a735bf9e96e16c8b670cf2df0ce8db63" ++
    "8c7d84a13ee7b35266c7f0e60d2cb2e5734e9d646a871d0dfd8b4ee5f825bf79" ++
    "9a1251ed21e54510e9c605bc83a0bd9673aee80e8d064a95c3c3151ffd276081" ++
    "73637fb9de30b3c02d96eecac05dbf7c2fbc98b4a1f6972ce928322a22e2b75c";
const xwing_shared_secret =
    "b90cf181d95351d1091569487caaf6c3434eeb181a2c4c04631980ce139afa67";
const xwing_key =
    "4a4c042267e8ec360c83b2baf0d5e3dcca73a86531cdf67ec41d95bccfe12387";
const xwing_base_nonce =
    "5ddfaaee10a4dfd0d8e1b49f";
const xwing_exporter_secret =
    "145e4b99cabeaa6f5a380367d140d308746ea25d96f937288f85403b5c4384ae";
const p256h_ikm_r =
    "eeae80edb6af9026dcbd638fcef2f4a19e03ef68ed699e507780f2c7d167ca53";
const p256h_sk_r =
    "dfa3a04d54a0ec2f7edec57185e3df94063855fc7af64f25b815417a2c6eb0e4";
const p256h_pk_r =
    "ecab6a5f147046838ef641bf65f52fcce29e6130038573128e839a1ad7cb1a35" ++
    "a9c95c3a41d7464b365a3043b17a153c6a09382c580fcec41f38940d33630963" ++
    "6c775bb20461f9814be668deea4d07623f545241445b72bc15125c8b90a7c41c" ++
    "da17292f93ab55659fdeab787340011e5c3de9e4a699660ff5256db96224b258" ++
    "6fecf6475fa76bc0978fd25b1099603053f48023baa119074011e01ca3f92a09" ++
    "ca088c2a9af0697416e661eebc46a2069c31042c570678cc229f6e502121112f" ++
    "4a148acc59990d6c378db26f97398bd2929a19d0c50b5713400b70f9d50c7938" ++
    "8510c13bdf975f4b4c60f7fa643f059afaa580b61975fd59aa98b4c5f2cac342" ++
    "2b9f89f73d14a18a15942a5567c4baa09359a45d1ed35177959bbfe196c7314f" ++
    "95f0a40d24c6668b10de95a7e08cafb46873c99611bbdb8e1d5cb0c8c2beff0b" ++
    "41fae1000ec9cea1032a3a6838c3605397d59fb28c9975aa5f958725598a0c82" ++
    "b788f7fa22dd741a0e673497617043374e47f69903c891f47787ad069132a93e" ++
    "b6f9b15ff9923318a5c382c0fc7b432d8a00652197941684a9567a92515c71da" ++
    "a8daf80f2e425488f88bffea0ca2a6c682d8aa68264ef00241f0ba62e2d529ad" ++
    "d964129997f51a4a0d195b6d5b0c31634ae81cad7fa53442c76646a996b60c3e" ++
    "5f1818fdfa1895c0aa8cf393f91baeef237861e48bbb236c3460b949800ae4c3" ++
    "255454582a04abc3777c94f3ba0f3a4b4309024d117e5a3597e53a6655e17524" ++
    "805dbb4386af689609310f8c85c101bcbdca7c9fbec251a4f62e18b839bf46a1" ++
    "da5034a8887683a2b56133b7909665c5a097b7f40be725131156396bd60ff602" ++
    "1f17672795a375eefc66ce667e2d861a03242a2c67ab845301b2882cc62b54ba" ++
    "040a425611f8599744b741e55643bbeb0851b30ba7ca922d0078407396272355" ++
    "ee3c08a91670f2b8488b3c9c8791778a000aa263a75322831468679f79557886" ++
    "3e67e149ccab053b39497be4ca149133a2e91cabc8390119900fda90d7b2413d" ++
    "a2bcd9d244600178b7164446fb3a3dc433a415a8001085b45bbad32843835464" ++
    "999717ef180f51fc8660e63b400c957c609dc2bb6e43326fb33ab6c6c66dfe78" ++
    "a70bf5394c9262d65a395f857989854b95f99481d1862a5a3b5555ab9d44b1cb" ++
    "0bc9df89395b192bf4c43dde2bbb610850c6024c8591a7e6933746921421575d" ++
    "703a45e2bc08f86376c2a1cb2d133cf0346ccaeaadb81929c2d6126091c06ca8" ++
    "1f95e413507b91e0f0cf548a5e79c344fd962c56c895238395abfa90bb27b7b6" ++
    "46707120a894c3c947411ba11255f5a6a032cb3dbd06b80d1229e9dbcaa3fc84" ++
    "fe65561c3c4a8333cb7d1b4df823466041123fb604c14349ff8bc4b02ba1de71" ++
    "303cb99cfb3649f16703cea12780688cab0529a4a8cf1b09b5ed705231964a74" ++
    "622718248be25234add881a02a7572cb5ded432ef95a078f626c0006a0a0cc4e" ++
    "7992b08b52c552d80b1c71c3906b32ae52974b10447cf6ac6dc3a3dd53151611" ++
    "288dac5dddd98679b611d0c805d48aa5069451a03c3e9e880228e581901a5cc4" ++
    "5c34cfc1cd258a7f7a10b90c281dd3da315a0b3a5c9669f3640c27d33028f922" ++
    "764585f8ae61cd138197f7f30615fcf00c2413dd168044c9a4e65e5f68e93f4b" ++
    "04edadc409f9fdbacde2f03203b08d8f35d316fc7e0a2fc57799c2ca8332a514" ++
    "c58c4260f57f980a241a6f98942c92c8c90f33541460657dde1040a84055924a" ++
    "69";
const p256h_enc =
    "ed5b96e04d48095bed5a54589775ee4979362198c7727fdcd62fbd6d0d4552aa" ++
    "5ae2a30283049bcbde84dd6e4c8a330bdf9ccf04190fbde2c63c0c9026740d5d" ++
    "00750e4c6244ac0e7b6a6edb8782f0ac040b4161d3a9f6500ffd1cfe6e93298c" ++
    "caae1dc04a6519f52d96e43c4e7477cbdefdd17b65e002e2b04d1f3d5715dfa3" ++
    "a0014faba0eee73a2f30d9a71dfa4ef9a0a37ee45a7f67c9209efff17badd21d" ++
    "452bbae583b046a602614ffe168bdd8ec27048dc5d95f58f8b70134c16128281" ++
    "6dffbf9f88db63f28b39ed958cae9b5ea26f0ee54927d1483b644f338be3cb6b" ++
    "20157fd4b91b4fa7266b32bacbd73e12afe877181d0123f02212902b1eb436c0" ++
    "970c395355ce6d92568014da811cd369ac68cb3d4be48318a2072965358bf079" ++
    "9f1320ee1a98268d8a5796c965bbc19d8b5ec7322e5390bd93aa85103e4dfbe3" ++
    "5f16331afa21a128c62a0f9bdd04e321d266187413263fdc40522ca665df0272" ++
    "ac2a0418b692148fc3c2aa9273aaf424f9ddff17fb714e40be0595e6f3cc2d4e" ++
    "82732622ef545218ddbde8b902ff2df9150dd4a3d6af2300f57e9b72b6eccf95" ++
    "bfe26ced55081e01d4723a81abd0f00d44a40020d85d9c7c73ad4b129f7ebbba" ++
    "4d6c57e6251c58e824b47624e2e2a78c734cf21e76f0d7faaceba8b7b1ad1d66" ++
    "3d8edc09b20d475fe79c6947f6a56fa371bb0c80625ba85fe475812137e21670" ++
    "9fe99bb1a8d63ea38b34c89c1bde2b8685b146bf185537e53df86bae6dad3950" ++
    "fc946fd47893f48fdd1066a5fef1aeeb75144f0966717e12b092fd96a30503d7" ++
    "ffb84d1125bfb6422f296c1ef82701e5cca93a79a440a4b29a9de5961b582237" ++
    "fb7d71e5380df2bb8861c5dc2c6bead3ba60a35f6104bb50481e1436cac28287" ++
    "98011b9ba20a39017576be7a49559a3eb9b1212bfede28f72beffe5b40254df4" ++
    "90ce0cbcc9110159d24cbe6b48227c5d0bc91c70d7f5204693122d06abee77b9" ++
    "9fce86e12c51e6a460d5b47a0f19dfc5e0b6fbdb454abd151efbea1bc5140744" ++
    "05497308a7278da302e9f64b033f78df23a31ecf071bf1f9cb30d9a7ea1cc87d" ++
    "d0066f3c1aaa0222caa580f8333ddffbdcb795da1869882ba55497b33ea610e3" ++
    "8031de9923e1ef1f2cd48af494507a7765c7e67734e81a4d3683823dc7d15e83" ++
    "64280f255b8bdc7972c6d5f1385d11ea8bd5d7225fc5987a3a6d65bcd20b5334" ++
    "fb7036785950dda89bbcfd337ac286d87bf5447f3c7d16930a07995236970a65" ++
    "acb5c0cb56cb6294046296711b7bf3d7c1d40d26efb9550a50d653cea6844caf" ++
    "567dde9e78786b91a21eca728ef80f4b066962edd50144f2a0e7f7a36934a6ad" ++
    "42ccb51bfe75c66839af77456a126d71f09b40640fbc3eca319b16c525f422fe" ++
    "fc83e4a2c9c2ae18f1c967a77660dc3acb57bc12e1f6692fdf1ee034fe8e0f58" ++
    "08143c4f342c5e6a37c520dc3a4c14e77ffe260e1027ec91bb4682417cfcd505" ++
    "b5c45e01e1532e8925eeeaa48ab5fd80e28dad7034aab8afdf96c6234842aca0" ++
    "04f0aced6022c4e2f067b928d4908de20aa3f2d14307bacc6ec685b026858d06" ++
    "f5e98da3f120d5e8ab830248c49c3c4a4f0830298100999cbae5419d5ef0e557" ++
    "f0";
const p256h_shared_secret =
    "3688931682c215e9e06ad620eba7faa70dd0d38081b4ea3d5b636ee062578991";
const xwing_pt =
    "3432363536313735373437393230363937333230373437323735373436383263" ++
    "3230373437323735373436383230363236353631373537343739";
const xwing_aad =
    "436f756e742d30";
const xwing_ct =
    "ac355d192158cd54250e1702be51e9d2eafe5f9292a9f153e02a2323e1ff071a" ++
    "30947836c38c63c986c28ccf05e00d4e5fe066a48ab8d5b39c69d32da80c93dc" ++
    "868daa0f853a6cbdd640";
const p256h_ikm_e =
    "93f347b9b3d83b860c47c6abc515490bf0d50775db3ebb660ecaf9ae5d6c3094" ++
    "41bc577accfd8e9d87791ae51b05b01ac8727672c01f71776d0698b02a8059f4" ++
    "6a17533a410438058744866e0ff78b7220d4ce4d96e130d30b65eb35011ed134" ++
    "a5c606031a8e93afa8a760b491fbc084b0622a28d430f3211b14b340396616dd";
const rfc_p256_shared_secret =
    "806520f82ef0b03c823b7fc524b6b55a088f566b9751b89551c170f4113bd850";
const rfc_p256_context =
    "00b738cd703db7b4106e93b4621e9a19c89c838e55964240e5d3f331aaf8b0d5" ++
    "8b2e986ea1c671b61cf45eec134dac0bae58ec6f63e790b1400b47c33038b026" ++
    "9c";
const rfc_p256_secret =
    "fe891101629aa355aad68eff3cc5170d057eca0c7573f6575e91f9783e1d4506";
const rfc_p256_key =
    "a8f45490a92a3b04d1dbf6cf2c3939ad8bfc9bfcb97c04bffe116730c9dfe3fc";
const rfc_p256_base_nonce =
    "726b4390ed2209809f58c693";
const rfc_p256_exporter_secret =
    "4f9bd9b3a8db7d7c3a5b9d44fdc1f6e37d5d77689ade5ec44a7242016e6aa205";
const rfc_p256_pt =
    "4265617574792069732074727574682c20747275746820626561757479";
const rfc_p256_aad =
    "436f756e742d30";
const rfc_p256_ct =
    "6469c41c5c81d3aa85432531ecf6460ec945bde1eb428cb2fedf7a29f5a685b4" ++
    "ccb0d057f03ea2952a27bb458b";

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

fn loadHex(comptime N: usize, text: []const u8) [N]u8 {
    var out: [N]u8 = undefined;
    const decoded = std.fmt.hexToBytes(&out, text) catch unreachable;
    assert(decoded.len == N);
    return out;
}

test "hpke: RFC 9180 A.5 DHKEM(P-256) base vector" {
    if (!supports(.p256)) return error.SkipZigTest;
    const info = loadHex(20, rfc_p256_info);
    const ikm_e = loadHex(32, rfc_p256_ikm_e);
    const ikm_r = loadHex(32, rfc_p256_ikm_r);
    const sk_r = loadHex(32, rfc_p256_sk_r);
    const pk_r = loadHex(65, rfc_p256_pk_r);
    const enc_expected = loadHex(65, rfc_p256_enc);
    const shared_expected = loadHex(32, rfc_p256_shared_secret);
    const context_expected = loadHex(65, rfc_p256_context);
    const secret_expected = loadHex(32, rfc_p256_secret);
    const key_expected = loadHex(32, rfc_p256_key);
    const nonce_expected = loadHex(12, rfc_p256_base_nonce);
    const exporter_expected = loadHex(32, rfc_p256_exporter_secret);
    const pt = loadHex(29, rfc_p256_pt);
    const aad = loadHex(7, rfc_p256_aad);
    const ct_expected = loadHex(45, rfc_p256_ct);

    var pk_buf: [65]u8 = undefined;
    var sk_buf: [32]u8 = undefined;
    const derived = try kem.deriveKeyPair(.p256, &ikm_r, &pk_buf, &sk_buf);
    try testing.expectEqualSlices(u8, &sk_r, derived.secret_key);
    try testing.expectEqualSlices(u8, &pk_r, derived.public_key);

    var pk_again: [65]u8 = undefined;
    const pk_from_secret = try kem.publicFromSecret(.p256, &sk_r, &pk_again);
    try testing.expectEqualSlices(u8, &pk_r, pk_from_secret);

    var enc_buf: [65]u8 = undefined;
    var shared: [32]u8 = undefined;
    try encapsulateWithRandomness(.p256, &pk_r, &ikm_e, &enc_buf, &shared);
    try testing.expectEqualSlices(u8, &enc_expected, &enc_buf);
    try testing.expectEqualSlices(u8, &shared_expected, &shared);

    var decapped: [32]u8 = undefined;
    const decapped_slice = try kem.decapsulate(.p256, &sk_r, &enc_buf, &decapped);
    try testing.expectEqualSlices(u8, &shared_expected, decapped_slice);

    var schedule: Schedule = undefined;
    defer wipe(Schedule, &schedule);
    keySchedule(.p256, &shared, &info, &schedule);
    try testing.expectEqualSlices(u8, &context_expected, &schedule.context);
    try testing.expectEqualSlices(u8, &secret_expected, &schedule.secret);
    try testing.expectEqualSlices(u8, &key_expected, &schedule.key);
    try testing.expectEqualSlices(u8, &nonce_expected, &schedule.base_nonce);
    try testing.expectEqualSlices(u8, &exporter_expected, &schedule.exporter_secret);

    var enc_out: [65]u8 = undefined;
    var ct_out: [45]u8 = undefined;
    const sealed = try sealBaseImpl(
        .p256,
        &pk_r,
        &info,
        &aad,
        &pt,
        &enc_out,
        &ct_out,
        &ikm_e,
    );
    try testing.expectEqualSlices(u8, &enc_expected, sealed.enc);
    try testing.expectEqualSlices(u8, &ct_expected, sealed.ciphertext);

    var opened: [29]u8 = undefined;
    const plaintext = try openBase(
        .p256,
        &sk_r,
        sealed.enc,
        &info,
        &aad,
        sealed.ciphertext,
        &opened,
    );
    try testing.expectEqualSlices(u8, &pt, plaintext);
    try testing.expectError(
        error.DecryptionFailed,
        openBase(.p256, &sk_r, sealed.enc, "wrong info", &aad, sealed.ciphertext, &opened),
    );
    var bad_ct = ct_out;
    bad_ct[bad_ct.len - 1] ^= 1;
    try testing.expectError(
        error.DecryptionFailed,
        openBase(.p256, &sk_r, sealed.enc, &info, &aad, &bad_ct, &opened),
    );
}

test "hpke: draft-ietf-hpke-pq A.5 MLKEM768-X25519 base vector" {
    if (!supports(.mlkem768x25519)) return error.SkipZigTest;
    const info = loadHex(40, xwing_info);
    const ikm_e = loadHex(64, xwing_ikm_e);
    const ikm_r = loadHex(32, xwing_ikm_r);
    const sk_r = loadHex(32, xwing_sk_r);
    const pk_r = loadHex(1216, xwing_pk_r);
    const enc_expected = loadHex(1120, xwing_enc);
    const shared_expected = loadHex(32, xwing_shared_secret);
    const key_expected = loadHex(32, xwing_key);
    const nonce_expected = loadHex(12, xwing_base_nonce);
    const exporter_expected = loadHex(32, xwing_exporter_secret);
    const pt = loadHex(58, xwing_pt);
    const aad = loadHex(7, xwing_aad);
    const ct_expected = loadHex(74, xwing_ct);

    var pk_buf: [1216]u8 = undefined;
    var sk_buf: [32]u8 = undefined;
    const derived = try kem.deriveKeyPair(.mlkem768x25519, &ikm_r, &pk_buf, &sk_buf);
    try testing.expectEqualSlices(u8, &sk_r, derived.secret_key);
    try testing.expectEqualSlices(u8, &pk_r, derived.public_key);

    var pk_again: [1216]u8 = undefined;
    const pk_from_secret = try kem.publicFromSecret(.mlkem768x25519, &sk_r, &pk_again);
    try testing.expectEqualSlices(u8, &pk_r, pk_from_secret);

    var enc_buf: [1120]u8 = undefined;
    var shared: [32]u8 = undefined;
    try encapsulateWithRandomness(.mlkem768x25519, &pk_r, &ikm_e, &enc_buf, &shared);
    try testing.expectEqualSlices(u8, &enc_expected, &enc_buf);
    try testing.expectEqualSlices(u8, &shared_expected, &shared);

    var decapped: [32]u8 = undefined;
    const decapped_slice = try kem.decapsulate(.mlkem768x25519, &sk_r, &enc_buf, &decapped);
    try testing.expectEqualSlices(u8, &shared_expected, decapped_slice);

    var schedule: Schedule = undefined;
    defer wipe(Schedule, &schedule);
    keySchedule(.mlkem768x25519, &shared, &info, &schedule);
    try testing.expectEqualSlices(u8, &key_expected, &schedule.key);
    try testing.expectEqualSlices(u8, &nonce_expected, &schedule.base_nonce);
    try testing.expectEqualSlices(u8, &exporter_expected, &schedule.exporter_secret);

    var enc_out: [1120]u8 = undefined;
    var ct_out: [74]u8 = undefined;
    const sealed = try sealBaseImpl(
        .mlkem768x25519,
        &pk_r,
        &info,
        &aad,
        &pt,
        &enc_out,
        &ct_out,
        &ikm_e,
    );
    try testing.expectEqualSlices(u8, &enc_expected, sealed.enc);
    try testing.expectEqualSlices(u8, &ct_expected, sealed.ciphertext);

    var opened: [58]u8 = undefined;
    const plaintext = try openBase(
        .mlkem768x25519,
        &sk_r,
        sealed.enc,
        &info,
        &aad,
        sealed.ciphertext,
        &opened,
    );
    try testing.expectEqualSlices(u8, &pt, plaintext);
}

test "hpke: draft-ietf-hpke-pq A.4 MLKEM768-P256 KEM vector" {
    if (!supports(.mlkem768p256)) return error.SkipZigTest;
    const ikm_e = loadHex(128, p256h_ikm_e);
    const ikm_r = loadHex(32, p256h_ikm_r);
    const sk_r = loadHex(32, p256h_sk_r);
    const pk_r = loadHex(1249, p256h_pk_r);
    const enc_expected = loadHex(1153, p256h_enc);
    const shared_expected = loadHex(32, p256h_shared_secret);

    var pk_buf: [1249]u8 = undefined;
    var sk_buf: [32]u8 = undefined;
    const derived = try kem.deriveKeyPair(.mlkem768p256, &ikm_r, &pk_buf, &sk_buf);
    try testing.expectEqualSlices(u8, &sk_r, derived.secret_key);
    try testing.expectEqualSlices(u8, &pk_r, derived.public_key);

    var pk_again: [1249]u8 = undefined;
    const pk_from_secret = try kem.publicFromSecret(.mlkem768p256, &sk_r, &pk_again);
    try testing.expectEqualSlices(u8, &pk_r, pk_from_secret);

    var enc_buf: [1153]u8 = undefined;
    var shared: [32]u8 = undefined;
    try encapsulateWithRandomness(.mlkem768p256, &pk_r, &ikm_e, &enc_buf, &shared);
    try testing.expectEqualSlices(u8, &enc_expected, &enc_buf);
    try testing.expectEqualSlices(u8, &shared_expected, &shared);

    var decapped: [32]u8 = undefined;
    const decapped_slice = try kem.decapsulate(.mlkem768p256, &sk_r, &enc_buf, &decapped);
    try testing.expectEqualSlices(u8, &shared_expected, decapped_slice);

    // Age's ChaCha20-Poly1305 suite over this KEM round trips.
    const info = "age-encryption.org/mlkem768p256tag";
    const file_key: [16]u8 = .{
        0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15,
    };
    var enc_out: [1153]u8 = undefined;
    var ct_out: [16 + tag_len]u8 = undefined;
    const sealed = try sealBase(
        .mlkem768p256,
        &pk_r,
        info,
        "",
        &file_key,
        &enc_out,
        &ct_out,
    );
    var out: [16]u8 = undefined;
    const opened = try openBase(
        .mlkem768p256,
        &sk_r,
        sealed.enc,
        info,
        "",
        sealed.ciphertext,
        &out,
    );
    try testing.expectEqualSlices(u8, &file_key, opened);
}

test "hpke: malformed ML-KEM recipient key is InvalidPublicKey" {
    if (!supports(.mlkem768x25519)) return error.SkipZigTest;
    inline for (.{ Suite.mlkem768x25519, Suite.mlkem768p256 }) |suite| {
        const secret: [32]u8 = @splat(0x42);
        var public_buf: [max_public_key_len]u8 = undefined;
        const public_key = try kem.publicFromSecret(suite, &secret, &public_buf);
        var bad: [max_public_key_len]u8 = undefined;
        @memcpy(bad[0..public_key.len], public_key);
        bad[0] = 0xff;
        bad[1] = 0xff;
        var enc_buf: [max_enc_len]u8 = undefined;
        var ct_buf: [16 + tag_len]u8 = undefined;
        const plaintext: [16]u8 = @splat(0);
        try testing.expectError(
            error.InvalidPublicKey,
            sealBase(suite, bad[0..public_key.len], "info", "", &plaintext, &enc_buf, &ct_buf),
        );
    }
}

test "hpke: age recipient suites round trip and reject tampering" {
    if (!supports(.p256)) return error.SkipZigTest;
    const file_key: [16]u8 = .{
        0xa0, 0xa1, 0xa2, 0xa3, 0xa4, 0xa5, 0xa6, 0xa7,
        0xa8, 0xa9, 0xaa, 0xab, 0xac, 0xad, 0xae, 0xaf,
    };
    inline for (.{ Suite.mlkem768x25519, Suite.p256, Suite.mlkem768p256 }) |suite| {
        const info = switch (suite) {
            .mlkem768x25519 => "age-encryption.org/mlkem768x25519",
            .p256 => "age-encryption.org/p256tag",
            .mlkem768p256 => "age-encryption.org/mlkem768p256tag",
        };
        const secret: [32]u8 = @splat(0x42);
        var public_buf: [max_public_key_len]u8 = undefined;
        const public_key = try kem.publicFromSecret(suite, &secret, &public_buf);

        var enc_buf: [max_enc_len]u8 = undefined;
        var ct_buf: [16 + tag_len]u8 = undefined;
        const sealed = try sealBase(
            suite,
            public_key,
            info,
            "",
            &file_key,
            &enc_buf,
            &ct_buf,
        );
        try testing.expectEqual(suite.encLen(), sealed.enc.len);
        try testing.expectEqual(@as(usize, 16 + tag_len), sealed.ciphertext.len);

        var out: [16]u8 = undefined;
        const opened = try openBase(
            suite,
            &secret,
            sealed.enc,
            info,
            "",
            sealed.ciphertext,
            &out,
        );
        try testing.expectEqualSlices(u8, &file_key, opened);

        var bad_ct = ct_buf;
        bad_ct[ct_buf.len - 1] ^= 1;
        try testing.expectError(
            error.DecryptionFailed,
            openBase(suite, &secret, sealed.enc, info, "", bad_ct[0..sealed.ciphertext.len], &out),
        );
        try testing.expectError(
            error.DecryptionFailed,
            openBase(suite, &secret, sealed.enc, "wrong info", "", sealed.ciphertext, &out),
        );
        const wrong_secret: [32]u8 = @splat(0x43);
        try testing.expectError(
            error.DecryptionFailed,
            openBase(suite, &wrong_secret, sealed.enc, info, "", sealed.ciphertext, &out),
        );
        var short_out: [15]u8 = undefined;
        try testing.expectError(
            error.BufferTooShort,
            openBase(suite, &secret, sealed.enc, info, "", sealed.ciphertext, &short_out),
        );
        var short_enc: [max_enc_len - 1]u8 = undefined;
        @memcpy(short_enc[0 .. suite.encLen() - 1], sealed.enc[0 .. suite.encLen() - 1]);
        try testing.expectError(
            error.DecryptionFailed,
            openBase(
                suite,
                &secret,
                short_enc[0 .. suite.encLen() - 1],
                info,
                "",
                sealed.ciphertext,
                &out,
            ),
        );
        try testing.expectError(
            error.InvalidEncoding,
            sealBase(
                suite,
                public_key[0 .. public_key.len - 1],
                info,
                "",
                &file_key,
                &enc_buf,
                &ct_buf,
            ),
        );
    }
}
