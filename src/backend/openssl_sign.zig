//! Libcrypto private-key loading, certificate pairing, and signing wrappers.
//!
//! Shared across the OpenSSL, AWS-LC, and BoringSSL backends through
//! `openssl.zig`. Every outermost public entry point brackets its libcrypto
//! calls with `errqEnter`/`errqExit` (see `openssl.zig` for the error-queue
//! hygiene contract).

const std = @import("std");

const c = @import("../c_openssl.zig").openssl;
const der_codec = @import("../der.zig");
const ecdsa = @import("../ecdsa.zig");
const p521 = @import("../p521.zig");
const SignatureAlgorithm = @import("../types.zig").SignatureAlgorithm;
const encrypted_key = @import("encrypted_key.zig");
const compat = @import("openssl.zig");
const errqEnter = compat.errqEnter;
const errqExit = compat.errqExit;
const pkey = compat.pkey;

pub const SignatureError = error{
    BufferTooShort,
    InvalidEncoding,
    LibcryptoFailed,
    SignatureVerificationFailed,
    UnsupportedSignatureAlgorithm,
};

/// `signatureSign`-only extension: verification and key loading can never
/// fail this way, so the deterministic-nonce error stays out of their error
/// sets.
pub const SignError = SignatureError || error{DeterministicNonceUnsupported};

/// ECDSA nonce strategy for the sign seam: `.random` (default) or
/// `.deterministic` RFC 6979 deterministic-k.
pub const NonceMode = ecdsa.NonceMode;

pub const KeySchemeError = error{UnsupportedKeyScheme};

fn signatureDigest(scheme: SignatureAlgorithm) SignatureError!*const c.EVP_MD {
    return switch (scheme) {
        .ecdsa_p256_sha256, .rsa_pss_sha256 => c.EVP_sha256(),
        .ecdsa_p384_sha384, .rsa_pss_sha384 => c.EVP_sha384(),
        .ecdsa_p521_sha512, .rsa_pss_sha512 => c.EVP_sha512(),
        else => return error.UnsupportedSignatureAlgorithm,
    } orelse return error.LibcryptoFailed;
}

fn configureRsaPss(
    ctx: ?*c.EVP_PKEY_CTX,
    scheme: SignatureAlgorithm,
    md: *const c.EVP_MD,
) SignatureError!void {
    switch (scheme) {
        .rsa_pss_sha256, .rsa_pss_sha384, .rsa_pss_sha512 => {
            if (c.EVP_PKEY_CTX_set_rsa_padding(ctx, c.RSA_PKCS1_PSS_PADDING) != 1)
                return error.LibcryptoFailed;
            if (c.EVP_PKEY_CTX_set_rsa_mgf1_md(ctx, md) != 1)
                return error.LibcryptoFailed;
            if (c.EVP_PKEY_CTX_set_rsa_pss_saltlen(ctx, c.RSA_PSS_SALTLEN_DIGEST) != 1)
                return error.LibcryptoFailed;
        },
        else => {},
    }
}

pub fn privateKeyFromDer(der: []const u8) SignatureError!*pkey {
    errqEnter();
    defer errqExit();
    const der_len: c_long = std.math.cast(c_long, der.len) orelse
        return error.LibcryptoFailed;
    var ptr: ?[*]const u8 = der.ptr;
    const key = c.d2i_AutoPrivateKey(null, &ptr, der_len) orelse
        return error.LibcryptoFailed;
    if (ptr.? != der.ptr + der.len) {
        c.EVP_PKEY_free(key);
        return error.InvalidEncoding;
    }
    return validateLoadedKey(key);
}

/// Declining `pem_password_cb` for every unencrypted PEM private-key load. A
/// NULL callback makes libcrypto fall back to `PEM_def_callback`, which
/// prompts on the controlling terminal (OpenSSL, AWS-LC) or consumes process
/// stdin instead of failing — unacceptable for unattended startup. Encrypted
/// keys use `privateKeyFromPemWithPassword`, so this callback always declines:
/// -1 is the provider-family convention for "no password available"
/// (BoringSSL's `openssl/pem.h`: "on error ... it should return -1"), and
/// all three lanes abort the decrypt without reading input on a non-positive
/// return (measured; 0 and -1 both decline). The parameter list matches
/// `pem_password_cb`, and `?[*]u8` accepts the headers' C pointer type, so all
/// three backends compile against this one implementation.
fn declinePemPassword(
    password: ?[*]u8,
    max_len: c_int,
    decrypting: c_int,
    userdata: ?*anyopaque,
) callconv(.c) c_int {
    _ = password;
    _ = max_len;
    _ = decrypting;
    _ = userdata;
    return -1;
}

pub fn privateKeyFromPem(pem: []const u8) SignatureError!*pkey {
    errqEnter();
    defer errqExit();
    const pem_len: c_int = std.math.cast(c_int, pem.len) orelse
        return error.LibcryptoFailed;
    const bio = c.BIO_new_mem_buf(pem.ptr, pem_len) orelse
        return error.LibcryptoFailed;
    defer _ = c.BIO_free(bio);
    const key = c.PEM_read_bio_PrivateKey(bio, null, declinePemPassword, null) orelse
        return error.LibcryptoFailed;
    return validateLoadedKey(key);
}

const PasswordState = struct {
    password: []const u8,
};

fn pemPasswordCallback(
    password: ?[*]u8,
    max_len: c_int,
    decrypting: c_int,
    userdata: ?*anyopaque,
) callconv(.c) c_int {
    _ = decrypting;
    const out = password orelse return -1;
    const state: *const PasswordState = @ptrCast(@alignCast(userdata orelse return -1));
    if (max_len <= 0) return -1;
    if (state.password.len > @as(usize, @intCast(max_len))) return -1;
    const len = @min(@as(usize, @intCast(max_len)), state.password.len);
    @memcpy(out[0..len], state.password[0..len]);
    return @intCast(len);
}

pub fn privateKeyFromPemWithPassword(
    pem: []const u8,
    password: []const u8,
) SignatureError!*pkey {
    errqEnter();
    defer errqExit();
    const pem_len: c_int = std.math.cast(c_int, pem.len) orelse
        return error.LibcryptoFailed;
    const bio = c.BIO_new_mem_buf(pem.ptr, pem_len) orelse
        return error.LibcryptoFailed;
    defer _ = c.BIO_free(bio);
    var state: PasswordState = .{ .password = password };
    const key = c.PEM_read_bio_PrivateKey(bio, null, pemPasswordCallback, &state) orelse
        return error.LibcryptoFailed;
    return validateLoadedKey(key);
}

fn keyBits(key: *const pkey) c_int {
    if (@hasDecl(c, "EVP_PKEY_get_bits")) return c.EVP_PKEY_get_bits(key);
    return c.EVP_PKEY_bits(key);
}

/// Same key policy as the native loader: RSA 2048-4096 bits, P-256, P-384 or
/// P-521, or Ed25519. Keeps a peer from getting a weaker answer on one lane.
fn validateLoadedKey(key: *pkey) SignatureError!*pkey {
    errdefer c.EVP_PKEY_free(key);
    switch (c.EVP_PKEY_id(key)) {
        c.EVP_PKEY_RSA => {
            const bits = keyBits(key);
            if (bits < 2048 or bits > 4096) return error.InvalidEncoding;
            return key;
        },
        c.EVP_PKEY_ED25519 => return key,
        c.EVP_PKEY_EC => switch (ecCurveNid(key) orelse return error.InvalidEncoding) {
            c.NID_X9_62_prime256v1, c.NID_secp384r1, c.NID_secp521r1 => {
                if (!ecKeyConsistent(key)) return error.InvalidEncoding;
                return key;
            },
            else => return error.InvalidEncoding,
        },
        else => return error.InvalidEncoding,
    }
}

/// OpenSSL's decoder accepts EC private keys whose scalar is out of range or
/// does not match the embedded public point. Native, AWS-LC, and BoringSSL
/// reject those, so check the scalar range and pairing here too.
fn ecKeyConsistent(key: *const pkey) bool {
    const ec = c.EVP_PKEY_get0_EC_KEY(key) orelse return false;
    const group = c.EC_KEY_get0_group(ec) orelse return false;
    if (c.EC_KEY_get0_private_key(ec)) |private| {
        const order = c.EC_GROUP_get0_order(group) orelse return false;
        if (c.BN_is_zero(private) == 1 or c.BN_cmp(private, order) >= 0) return false;
    }
    return c.EC_KEY_check_key(ec) == 1;
}

const oid_ec_public_key = [_]u8{ 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x02, 0x01 };
const oid_p256 = [_]u8{ 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x03, 0x01, 0x07 };
const oid_p384 = [_]u8{ 0x2b, 0x81, 0x04, 0x00, 0x22 };
const oid_p521 = [_]u8{ 0x2b, 0x81, 0x04, 0x00, 0x23 };

/// RFC 5480 SPKI policy shared with the native loader: an id-ecPublicKey
/// AlgorithmIdentifier carries a named-curve OID, and the BIT STRING is one
/// uncompressed SEC1 point of the curve's exact size. RSA and Ed25519 keys
/// pass through to the provider unchanged.
fn checkSpkiPolicy(der: []const u8) SignatureError!void {
    var spki = der_codec.Reader.sequenceBody(der) catch return error.InvalidEncoding;
    const algorithm_element = spki.read(.sequence) catch return error.InvalidEncoding;
    const bit_string_element = spki.read(.bitstring) catch return error.InvalidEncoding;
    if (!spki.done()) return error.InvalidEncoding;

    var algorithm = spki.nested(algorithm_element);
    const oid_element = algorithm.read(.object_identifier) catch return error.InvalidEncoding;
    if (!std.mem.eql(u8, algorithm.content(oid_element), &oid_ec_public_key)) return;

    const curve_element = algorithm.read(.object_identifier) catch return error.InvalidEncoding;
    if (!algorithm.done()) return error.InvalidEncoding;
    const curve_oid = algorithm.content(curve_element);
    const expected_len: usize = if (std.mem.eql(u8, curve_oid, &oid_p256))
        65
    else if (std.mem.eql(u8, curve_oid, &oid_p384))
        97
    else if (std.mem.eql(u8, curve_oid, &oid_p521))
        133
    else
        return error.InvalidEncoding;

    const bit_string = spki.content(bit_string_element);
    if (bit_string.len != 1 + expected_len or
        bit_string[0] != 0 or
        bit_string[1] != 0x04) return error.InvalidEncoding;
}

fn checkSpkiPemPolicy(pem: []const u8) SignatureError!void {
    var position: usize = 0;
    var der: [encrypted_key.max_private_key_der_len]u8 = undefined;
    while (true) {
        const block = (encrypted_key.parsePemBlock(pem, position) catch
            return error.InvalidEncoding) orelse return error.InvalidEncoding;
        position = block.next;
        if (!std.mem.eql(u8, block.label, "PUBLIC KEY")) continue;
        const der_len = encrypted_key.decodeBase64(&der, block.body) catch
            return error.InvalidEncoding;
        return checkSpkiPolicy(der[0..der_len]);
    }
}

pub fn publicKeyFromSpkiDer(der: []const u8) SignatureError!*pkey {
    try checkSpkiPolicy(der);
    errqEnter();
    defer errqExit();
    const der_len: c_long = std.math.cast(c_long, der.len) orelse
        return error.InvalidEncoding;
    var ptr: ?[*]const u8 = der.ptr;
    const key = c.d2i_PUBKEY(null, &ptr, der_len) orelse
        return error.InvalidEncoding;
    if (ptr.? != der.ptr + der.len) {
        c.EVP_PKEY_free(key);
        return error.InvalidEncoding;
    }
    return validateLoadedKey(key);
}

pub fn publicKeyFromPem(pem: []const u8) SignatureError!*pkey {
    try checkSpkiPemPolicy(pem);
    errqEnter();
    defer errqExit();
    const pem_len: c_int = std.math.cast(c_int, pem.len) orelse
        return error.InvalidEncoding;
    const bio = c.BIO_new_mem_buf(pem.ptr, pem_len) orelse
        return error.LibcryptoFailed;
    defer _ = c.BIO_free(bio);
    const key = c.PEM_read_bio_PUBKEY(bio, null, declinePemPassword, null) orelse
        return error.InvalidEncoding;
    return validateLoadedKey(key);
}

/// Infer the signature algorithm from a loaded private key. Uses the exact
/// key type (`EVP_PKEY_id`), not the base type. RFC 8446 §4.2.3 assigns
/// rsassaPss-OID keys to `rsa_pss_pss_*`, which this package does not
/// advertise; preserving `EVP_PKEY_RSA_PSS` therefore rejects those keys
/// instead of mislabeling them `rsa_pss_rsae_*`. Ed25519 and P-521 map to
/// their schemes here; whether the active backend can sign them is a separate
/// capability question (`supportsScheme`).
/// Outermost guarded wrapper: `EVP_PKEY_get0_EC_KEY` can push error-queue
/// entries on OpenSSL when a provider-held EC key has no legacy export, and
/// every mapping failure must leave no residue.
pub fn keyScheme(key: *const pkey) KeySchemeError!SignatureAlgorithm {
    errqEnter();
    defer errqExit();
    return switch (c.EVP_PKEY_id(key)) {
        c.EVP_PKEY_RSA => .rsa_pss_sha256,
        c.EVP_PKEY_EC => switch (ecCurveNid(key) orelse return error.UnsupportedKeyScheme) {
            c.NID_X9_62_prime256v1 => .ecdsa_p256_sha256,
            c.NID_secp384r1 => .ecdsa_p384_sha384,
            c.NID_secp521r1 => .ecdsa_p521_sha512,
            else => error.UnsupportedKeyScheme,
        },
        c.EVP_PKEY_ED25519 => .ed25519,
        else => error.UnsupportedKeyScheme,
    };
}

fn ecCurveNid(key: *const pkey) ?c_int {
    const ec = c.EVP_PKEY_get0_EC_KEY(key) orelse return null;
    const group = c.EC_KEY_get0_group(ec) orelse return null;
    return c.EC_GROUP_get_curve_name(group);
}

/// Check whether a private key matches one exact DER certificate. The X509 is
/// provider-owned and freed before returning. Trailing bytes are rejected.
pub fn privateKeyPairsWithCertificate(
    key: *const pkey,
    leaf_cert_der: []const u8,
) error{InvalidEncoding}!bool {
    errqEnter();
    defer errqExit();
    var ptr: ?[*]const u8 = leaf_cert_der.ptr;
    const x509 = c.d2i_X509(null, &ptr, @intCast(leaf_cert_der.len)) orelse
        return error.InvalidEncoding;
    defer c.X509_free(x509);
    if (ptr.? != leaf_cert_der.ptr + leaf_cert_der.len) return error.InvalidEncoding;
    return c.X509_check_private_key(x509, key) == 1;
}

/// Outermost entry point (key load for signing): guards on its own and calls
/// the unguarded EC impl — a guard in the impl would nest behind this one.
pub fn privateKeyFromP256Scalar(scalar: *const [32]u8) SignatureError!*pkey {
    errqEnter();
    defer errqExit();
    return compat.p256PrivateKeyFromSecretUnguarded(scalar) catch |err| switch (err) {
        error.LibcryptoFailed, error.IdentityElement => error.LibcryptoFailed,
    };
}

pub fn privateKeyFromP384Scalar(scalar: *const [48]u8) SignatureError!*pkey {
    errqEnter();
    defer errqExit();
    return compat.p384PrivateKeyFromSecretUnguarded(scalar) catch |err| switch (err) {
        error.LibcryptoFailed, error.IdentityElement => error.LibcryptoFailed,
    };
}

pub fn privateKeyFromP521Scalar(scalar: *const [66]u8) SignatureError!*pkey {
    errqEnter();
    defer errqExit();
    return compat.p521PrivateKeyFromSecretUnguarded(scalar) catch |err| switch (err) {
        error.LibcryptoFailed, error.IdentityElement => error.LibcryptoFailed,
    };
}

/// RFC 8410 §7 — Ed25519 private keys carry the 32-byte seed, not an expanded
/// secret scalar. The provider derives and stores the corresponding public key.
pub fn privateKeyFromEd25519Seed(seed: *const [32]u8) SignatureError!*pkey {
    errqEnter();
    defer errqExit();
    return c.EVP_PKEY_new_raw_private_key(
        c.EVP_PKEY_ED25519,
        null,
        seed,
        seed.len,
    ) orelse error.LibcryptoFailed;
}

pub fn publicKeyFromEd25519Raw(public_key: *const [32]u8) SignatureError!*pkey {
    errqEnter();
    defer errqExit();
    return c.EVP_PKEY_new_raw_public_key(
        c.EVP_PKEY_ED25519,
        null,
        public_key,
        public_key.len,
    ) orelse error.LibcryptoFailed;
}

pub fn ed25519RawPublicKeyFromPrivate(key: *const pkey) SignatureError![32]u8 {
    errqEnter();
    defer errqExit();
    var public_key: [32]u8 = undefined;
    var len: usize = public_key.len;
    if (c.EVP_PKEY_get_raw_public_key(key, &public_key, &len) != 1)
        return error.LibcryptoFailed;
    if (len != public_key.len) return error.LibcryptoFailed;
    return public_key;
}

/// ECDSA uses the in-tree signer on every backend. Libcrypto still owns key
/// parsing and storage; this call borrows its scalar and checks the curve
/// before handing fixed-width bytes to the signer. The Zig copy is wiped when
/// signing returns, while the loaded `EVP_PKEY` retains its existing lifetime
/// and libcrypto cleanse semantics.
fn signatureSignEcdsa(
    comptime Curve: type,
    comptime Hash: type,
    expected_nid: c_int,
    key: *pkey,
    msg: []const u8,
    out: []u8,
    nonce_mode: NonceMode,
) SignError![]const u8 {
    const ec = c.EVP_PKEY_get0_EC_KEY(key) orelse return error.LibcryptoFailed;
    const group = c.EC_KEY_get0_group(ec) orelse return error.LibcryptoFailed;
    if (c.EC_GROUP_get_curve_name(group) != expected_nid) return error.LibcryptoFailed;
    const private = c.EC_KEY_get0_private_key(ec) orelse return error.LibcryptoFailed;

    var scalar: [Curve.scalar.encoded_length]u8 = undefined;
    defer std.crypto.secureZero(u8, &scalar);
    if (c.BN_bn2binpad(private, &scalar, @intCast(scalar.len)) != scalar.len)
        return error.LibcryptoFailed;
    return ecdsa.Ecdsa(Curve, Hash).sign(&scalar, msg, out, nonce_mode) catch |err| switch (err) {
        error.BufferTooShort => error.BufferTooShort,
        error.InvalidPrivateKey => error.LibcryptoFailed,
    };
}

fn signatureSignP521(
    key: *pkey,
    msg: []const u8,
    out: []u8,
    nonce_mode: NonceMode,
) SignError![]const u8 {
    const ec = c.EVP_PKEY_get0_EC_KEY(key) orelse return error.LibcryptoFailed;
    const group = c.EC_KEY_get0_group(ec) orelse return error.LibcryptoFailed;
    if (c.EC_GROUP_get_curve_name(group) != c.NID_secp521r1) return error.LibcryptoFailed;
    const private = c.EC_KEY_get0_private_key(ec) orelse return error.LibcryptoFailed;
    var scalar: [66]u8 = undefined;
    defer std.crypto.secureZero(u8, &scalar);
    if (c.BN_bn2binpad(private, &scalar, @intCast(scalar.len)) != scalar.len)
        return error.LibcryptoFailed;
    return p521.sign(&scalar, msg, out, nonce_mode) catch |err| switch (err) {
        error.BufferTooShort => error.BufferTooShort,
        error.InvalidPrivateKey, error.LibcryptoFailed => error.LibcryptoFailed,
    };
}

pub fn signatureSign(
    key: *pkey,
    scheme: SignatureAlgorithm,
    msg: []const u8,
    out: []u8,
    nonce_mode: NonceMode,
) SignError![]const u8 {
    errqEnter();
    defer errqExit();
    switch (scheme) {
        .ecdsa_p256_sha256 => return signatureSignEcdsa(
            std.crypto.ecc.P256,
            std.crypto.hash.sha2.Sha256,
            c.NID_X9_62_prime256v1,
            key,
            msg,
            out,
            nonce_mode,
        ),
        .ecdsa_p384_sha384 => return signatureSignEcdsa(
            std.crypto.ecc.P384,
            std.crypto.hash.sha2.Sha384,
            c.NID_secp384r1,
            key,
            msg,
            out,
            nonce_mode,
        ),
        .ecdsa_p521_sha512 => return signatureSignP521(
            key,
            msg,
            out,
            nonce_mode,
        ),
        .ed25519 => {
            // RFC 8032 PureEdDSA is deterministic and uses a one-shot NULL-md
            // EVP operation; DigestSignUpdate/Final are not valid for Ed25519.
            // A NULL md lets OpenSSL pick the key's default digest, so reject
            // a non-Ed25519 key here instead of signing with it.
            if (c.EVP_PKEY_id(key) != c.EVP_PKEY_ED25519) return error.LibcryptoFailed;
            if (out.len < 64) return error.BufferTooShort;
            return compat.digestSignOnce(key, msg, "", out[0..64]);
        },
        else => {},
    }

    const md = try signatureDigest(scheme);
    if (nonce_mode == .deterministic) return error.DeterministicNonceUnsupported;
    const ctx = c.EVP_MD_CTX_new() orelse return error.LibcryptoFailed;
    defer c.EVP_MD_CTX_free(ctx);

    var pctx: ?*c.EVP_PKEY_CTX = null;
    if (c.EVP_DigestSignInit(ctx, &pctx, md, null, key) != 1) return error.LibcryptoFailed;
    try configureRsaPss(pctx, scheme, md);
    if (c.EVP_DigestSignUpdate(ctx, msg.ptr, msg.len) != 1) return error.LibcryptoFailed;

    var required_len: usize = 0;
    if (c.EVP_DigestSignFinal(ctx, null, &required_len) != 1) return error.LibcryptoFailed;
    if (out.len < required_len) return error.BufferTooShort;

    var len: usize = out.len;
    if (c.EVP_DigestSignFinal(ctx, out.ptr, &len) != 1) return error.LibcryptoFailed;
    return out[0..len];
}

/// ECDSA and RSA-PSS use the one-shot digest EVP sequence on all three
/// libcrypto families. Ed25519 retains the strict std verifier so every lane
/// rejects identity and small-order results.
pub fn signatureVerify(
    key: *pkey,
    scheme: SignatureAlgorithm,
    msg: []const u8,
    signature: []const u8,
) SignatureError!void {
    errqEnter();
    defer errqExit();
    switch (scheme) {
        .ed25519 => {
            if (c.EVP_PKEY_id(key) != c.EVP_PKEY_ED25519) return error.LibcryptoFailed;
            if (signature.len != 64) return error.InvalidEncoding;
            // The OpenSSL-family verifier accepts the identity and other
            // small-order results. Use the same std verifier as the native
            // lane so a peer cannot get a weaker answer through libcrypto.
            var raw_public: [32]u8 = undefined;
            var raw_len: usize = raw_public.len;
            if (c.EVP_PKEY_get_raw_public_key(key, &raw_public, &raw_len) != 1 or
                raw_len != raw_public.len) return error.LibcryptoFailed;
            const public_key = std.crypto.sign.Ed25519.PublicKey.fromBytes(raw_public) catch
                return error.InvalidEncoding;
            const sig = std.crypto.sign.Ed25519.Signature.fromBytes(signature[0..64].*);
            sig.verify(msg, public_key) catch return error.SignatureVerificationFailed;
            return;
        },
        .ecdsa_p256_sha256 => {
            if (c.EVP_PKEY_id(key) != c.EVP_PKEY_EC or
                (ecCurveNid(key) orelse return error.LibcryptoFailed) != c.NID_X9_62_prime256v1)
                return error.LibcryptoFailed;
            if (!ecdsa.Ecdsa(
                std.crypto.ecc.P256,
                std.crypto.hash.sha2.Sha256,
            ).isCanonicalDer(signature)) return error.InvalidEncoding;
        },
        .ecdsa_p384_sha384 => {
            if (c.EVP_PKEY_id(key) != c.EVP_PKEY_EC or
                (ecCurveNid(key) orelse return error.LibcryptoFailed) != c.NID_secp384r1)
                return error.LibcryptoFailed;
            if (!ecdsa.Ecdsa(
                std.crypto.ecc.P384,
                std.crypto.hash.sha2.Sha384,
            ).isCanonicalDer(signature)) return error.InvalidEncoding;
        },
        .ecdsa_p521_sha512 => {
            if (c.EVP_PKEY_id(key) != c.EVP_PKEY_EC or
                (ecCurveNid(key) orelse return error.LibcryptoFailed) != c.NID_secp521r1)
                return error.LibcryptoFailed;
            if (!p521.isCanonicalDer(signature)) return error.InvalidEncoding;
        },
        .rsa_pss_sha256, .rsa_pss_sha384, .rsa_pss_sha512 => {
            if (c.EVP_PKEY_id(key) != c.EVP_PKEY_RSA) return error.LibcryptoFailed;
            const key_size = if (@hasDecl(c, "EVP_PKEY_get_size"))
                c.EVP_PKEY_get_size(key)
            else
                c.EVP_PKEY_size(key);
            if (key_size <= 0) return error.LibcryptoFailed;
            if (signature.len != @as(usize, @intCast(key_size))) return error.InvalidEncoding;
        },
    }

    const md = try signatureDigest(scheme);
    const ctx = c.EVP_MD_CTX_new() orelse return error.LibcryptoFailed;
    defer c.EVP_MD_CTX_free(ctx);
    var pctx: ?*c.EVP_PKEY_CTX = null;
    if (c.EVP_DigestVerifyInit(ctx, &pctx, md, null, key) != 1)
        return error.LibcryptoFailed;
    try configureRsaPss(pctx, scheme, md);
    const result = c.EVP_DigestVerify(ctx, signature.ptr, signature.len, msg.ptr, msg.len);
    if (result == 1) return;
    switch (scheme) {
        // Setup succeeded, so OpenSSL's negative return is the verifier
        // rejecting a crafted signature, not a library failure.
        .ecdsa_p256_sha256, .ecdsa_p384_sha384, .ecdsa_p521_sha512 => {
            return error.SignatureVerificationFailed;
        },
        else => return if (result == 0)
            error.SignatureVerificationFailed
        else
            error.LibcryptoFailed,
    }
}
