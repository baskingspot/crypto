//! BoringSSL backend primitive wrappers.
//!
//! X25519 and AEAD come from `boringssl_common.zig` (flat `curve25519.h` and
//! `EVP_AEAD` APIs). EC key handling, ECDH, and RSA-PSS signing delegate to
//! the OpenSSL-compatible legacy API in `openssl.zig`, because BoringSSL does
//! not expose OpenSSL 3.x provider APIs (`EVP_PKEY_fromdata`, `OSSL_PARAM`).
//! ECDSA signs in-tree. Pure ML-KEM uses BoringSSL's `EVP_PKEY_ALG` and
//! `EVP_KEM` interfaces.

const c = @import("../c_openssl.zig").openssl;
const MldsaParameterSet = @import("../mldsa_parameters.zig").ParameterSet;
const ParameterSet = @import("../mlkem_parameters.zig").ParameterSet;
const common = @import("boringssl_common.zig");
const compat = @import("openssl.zig");

pub const KemKey = common.KemKey;
pub const KemPeerKey = common.KemPeerKey;
pub const kemPublic = common.kemPublic;
pub const EcKey = compat.EcKey;
pub const Error = compat.Error;
pub const pkey = compat.pkey;
pub const scryptKdf = compat.scryptKdf;
pub const supportsAlg = compat.supportsAlg;
pub const supportsCurve = compat.supportsCurve;
pub const supportsParameterSet = compat.supportsParameterSet;
pub const supportsScheme = compat.supportsScheme;

fn kemAlgorithm(parameter_set: ParameterSet) *const c.EVP_PKEY_ALG {
    return switch (parameter_set) {
        .mlkem768 => c.EVP_pkey_ml_kem_768() orelse unreachable,
        .mlkem1024 => c.EVP_pkey_ml_kem_1024() orelse unreachable,
    };
}

fn kemImplementation(parameter_set: ParameterSet) *const c.EVP_KEM {
    return switch (parameter_set) {
        .mlkem768 => c.EVP_kem_ml_kem_768() orelse unreachable,
        .mlkem1024 => c.EVP_kem_ml_kem_1024() orelse unreachable,
    };
}

pub fn kemKeygen(parameter_set: ParameterSet) Error!KemKey {
    compat.errqEnter();
    defer compat.errqExit();
    return c.EVP_PKEY_generate_from_alg(kemAlgorithm(parameter_set)) orelse
        error.LibcryptoFailed;
}

/// Deterministic FIPS 203 ML-KEM keypair from a 64-byte `d || z` seed.
pub fn kemKeyFromSeed(parameter_set: ParameterSet, seed: *const [64]u8) Error!KemKey {
    compat.errqEnter();
    defer compat.errqExit();
    return c.EVP_PKEY_from_private_seed(
        kemAlgorithm(parameter_set),
        seed,
        seed.len,
    ) orelse error.LibcryptoFailed;
}

pub fn kemLoadPublic(
    parameter_set: ParameterSet,
    public_key: []const u8,
    out: *KemPeerKey,
) Error!void {
    compat.errqEnter();
    defer compat.errqExit();
    out.* = c.EVP_PKEY_from_raw_public_key(
        kemAlgorithm(parameter_set),
        public_key.ptr,
        public_key.len,
    ) orelse return error.LibcryptoFailed;
}

pub fn kemEncapsulate(
    parameter_set: ParameterSet,
    peer: *const KemPeerKey,
    ciphertext_out: []u8,
    secret_out: []u8,
) Error!struct { ciphertext: []u8, secret: []u8 } {
    compat.errqEnter();
    defer compat.errqExit();
    const kem = kemImplementation(parameter_set);
    const ciphertext_len = c.EVP_KEM_ciphertext_len(kem);
    const secret_len = c.EVP_KEM_secret_len(kem);
    if (ciphertext_out.len < ciphertext_len or secret_out.len < secret_len)
        return error.LibcryptoFailed;
    if (c.EVP_KEM_encap(
        kem,
        ciphertext_out.ptr,
        ciphertext_len,
        secret_out.ptr,
        secret_len,
        peer.*,
    ) != 1) return error.LibcryptoFailed;
    return .{
        .ciphertext = ciphertext_out[0..ciphertext_len],
        .secret = secret_out[0..secret_len],
    };
}

pub fn kemDecapsulate(
    parameter_set: ParameterSet,
    key: *const KemKey,
    ciphertext: []const u8,
    secret_out: []u8,
) Error![]u8 {
    compat.errqEnter();
    defer compat.errqExit();
    const kem = kemImplementation(parameter_set);
    const secret_len = c.EVP_KEM_secret_len(kem);
    if (secret_out.len < secret_len) return error.LibcryptoFailed;
    if (c.EVP_KEM_decap(
        kem,
        secret_out.ptr,
        secret_len,
        ciphertext.ptr,
        ciphertext.len,
        key.*,
    ) != 1) return error.LibcryptoFailed;
    return secret_out[0..secret_len];
}

pub const MldsaError = compat.MldsaError;

const mldsa_supported = @hasDecl(c, "EVP_pkey_ml_dsa_44") and
    @hasDecl(c, "EVP_pkey_ml_dsa_65") and
    @hasDecl(c, "EVP_pkey_ml_dsa_87");

pub fn mldsaSupports(parameter_set: MldsaParameterSet) bool {
    _ = parameter_set;
    return mldsa_supported;
}

fn mldsaAlgorithm(comptime set: MldsaParameterSet) *const c.EVP_PKEY_ALG {
    return switch (set) {
        .mldsa44 => c.EVP_pkey_ml_dsa_44() orelse unreachable,
        .mldsa65 => c.EVP_pkey_ml_dsa_65() orelse unreachable,
        .mldsa87 => c.EVP_pkey_ml_dsa_87() orelse unreachable,
    };
}

/// FIPS 204 ML-DSA.Verify, pure mode, with the caller's context string.
/// BoringSSL loads ML-DSA keys from the `EVP_PKEY_ALG` constructor and
/// verifies through the same one-shot EVP sequence as OpenSSL.
pub fn mldsaVerify(
    parameter_set: MldsaParameterSet,
    public_key: []const u8,
    message: []const u8,
    signature: []const u8,
    context: []const u8,
) MldsaError!void {
    compat.errqEnter();
    defer compat.errqExit();
    return switch (parameter_set) {
        inline .mldsa44, .mldsa65, .mldsa87 => |set| if (comptime mldsaSupports(set))
            mldsaVerifySet(set, public_key, message, signature, context)
        else
            error.LibcryptoFailed,
    };
}

fn mldsaVerifySet(
    comptime set: MldsaParameterSet,
    public_key: []const u8,
    message: []const u8,
    signature: []const u8,
    context: []const u8,
) MldsaError!void {
    const key = c.EVP_PKEY_from_raw_public_key(
        mldsaAlgorithm(set),
        public_key.ptr,
        public_key.len,
    ) orelse return error.LibcryptoFailed;
    defer c.EVP_PKEY_free(key);
    return compat.digestVerifyOnce(key, message, signature, context);
}

pub const MldsaSignError = compat.MldsaSignError;

pub fn mldsaSignSupports(parameter_set: MldsaParameterSet) bool {
    _ = parameter_set;
    return mldsa_supported and @hasDecl(c, "EVP_PKEY_from_private_seed");
}

pub fn mldsaPublicFromSeed(
    parameter_set: MldsaParameterSet,
    seed: *const [32]u8,
    out: []u8,
) MldsaSignError![]const u8 {
    compat.errqEnter();
    defer compat.errqExit();
    return switch (parameter_set) {
        inline .mldsa44, .mldsa65, .mldsa87 => |set| if (comptime mldsaSignSupports(set))
            mldsaPublicFromSeedSet(set, seed, out)
        else
            error.LibcryptoFailed,
    };
}

fn mldsaPublicFromSeedSet(
    comptime set: MldsaParameterSet,
    seed: *const [32]u8,
    out: []u8,
) MldsaSignError![]const u8 {
    const expected = @as(usize, set.publicKeyLen());
    if (out.len < expected) return error.BufferTooShort;
    const key = c.EVP_PKEY_from_private_seed(
        mldsaAlgorithm(set),
        seed,
        seed.len,
    ) orelse return error.LibcryptoFailed;
    defer c.EVP_PKEY_free(key);
    var len: usize = expected;
    if (c.EVP_PKEY_get_raw_public_key(key, out.ptr, &len) != 1 or len != expected)
        return error.LibcryptoFailed;
    return out[0..len];
}

/// FIPS 204 ML-DSA.Sign, pure mode, with the caller's context string.
/// BoringSSL loads the 32-byte seed through the `EVP_PKEY_ALG` constructor and
/// signs through the same one-shot EVP sequence as OpenSSL. The library RNG
/// hedges each signature, so the output is not deterministic.
pub fn mldsaSign(
    parameter_set: MldsaParameterSet,
    seed: *const [32]u8,
    message: []const u8,
    context: []const u8,
    out: []u8,
) MldsaSignError![]const u8 {
    compat.errqEnter();
    defer compat.errqExit();
    return switch (parameter_set) {
        inline .mldsa44, .mldsa65, .mldsa87 => |set| if (comptime mldsaSignSupports(set))
            mldsaSignSet(set, seed, message, context, out)
        else
            error.LibcryptoFailed,
    };
}

fn mldsaSignSet(
    comptime set: MldsaParameterSet,
    seed: *const [32]u8,
    message: []const u8,
    context: []const u8,
    out: []u8,
) MldsaSignError![]const u8 {
    const key = c.EVP_PKEY_from_private_seed(
        mldsaAlgorithm(set),
        seed,
        seed.len,
    ) orelse return error.LibcryptoFailed;
    defer c.EVP_PKEY_free(key);
    return compat.digestSignOnce(key, message, context, out);
}

pub const freeKey = compat.freeKey;
pub const freeEcKey = compat.freeEcKey;

pub const x25519_pkey = common.x25519_pkey;
pub const privateKeyFromSecret = common.privateKeyFromSecret;
pub const publicKeyFromRaw = common.publicKeyFromRaw;
pub const rawPublicKeyFromPrivate = common.rawPublicKeyFromPrivate;
pub const sharedSecretDerive = common.sharedSecretDerive;
pub const x25519FreeKey = common.x25519FreeKey;

pub const p256PrivateKeyFromSecret = compat.p256PrivateKeyFromSecret;
pub const p256PublicKeyFromRaw = compat.p256PublicKeyFromRaw;
pub const p256RawPublicKeyFromPrivate = compat.p256RawPublicKeyFromPrivate;
pub const p256PublicFromSecret = compat.p256PublicFromSecret;
pub const p256EcdhKeyFromSecret = compat.p256EcdhKeyFromSecret;
pub const p256SharedSecretDerive = compat.p256SharedSecretDerive;
pub const p384PrivateKeyFromSecret = compat.p384PrivateKeyFromSecret;
pub const p384PublicKeyFromRaw = compat.p384PublicKeyFromRaw;
pub const p384RawPublicKeyFromPrivate = compat.p384RawPublicKeyFromPrivate;
pub const p384SharedSecretDerive = compat.p384SharedSecretDerive;
pub const p521PrivateKeyFromSecret = compat.p521PrivateKeyFromSecret;
pub const p521PublicKeyFromRaw = compat.p521PublicKeyFromRaw;
pub const p521RawPublicKeyFromPrivate = compat.p521RawPublicKeyFromPrivate;
pub const p521SharedSecretDerive = compat.p521SharedSecretDerive;

pub const AeadError = common.AeadError;
pub const AeadContext = common.AeadContext;
pub const AeadEncryptContext = common.AeadEncryptContext;
pub const AeadDecryptContext = common.AeadDecryptContext;
pub const aead_tag_len = common.aead_tag_len;
pub const aead_nonce_len = common.aead_nonce_len;
pub const aeadInit = common.aeadInit;
pub const aeadInitInto = common.aeadInitInto;
pub const aeadDeinit = common.aeadDeinit;
pub const aeadEncrypt = common.aeadEncrypt;
pub const aeadEncrypt2 = common.aeadEncrypt2;
pub const aeadDecrypt = common.aeadDecrypt;
pub const aeadEncryptInit = common.aeadEncryptInit;
pub const aeadEncryptInitInto = common.aeadEncryptInitInto;
pub const aeadEncryptDeinit = common.aeadEncryptDeinit;
pub const aeadEncryptOnly = common.aeadEncryptOnly;
pub const aeadEncryptOnly2 = common.aeadEncryptOnly2;
pub const aeadDecryptInit = common.aeadDecryptInit;
pub const aeadDecryptInitInto = common.aeadDecryptInitInto;
pub const aeadDecryptDeinit = common.aeadDecryptDeinit;
pub const aeadDecryptOnly = common.aeadDecryptOnly;

pub const SignatureError = compat.SignatureError;
pub const SignError = compat.SignError;
pub const NonceMode = compat.NonceMode;
pub const KeySchemeError = compat.KeySchemeError;
pub const privateKeyFromDer = compat.privateKeyFromDer;
pub const privateKeyFromPem = compat.privateKeyFromPem;
pub const privateKeyFromPemWithPassword = compat.privateKeyFromPemWithPassword;
pub const publicKeyFromSpkiDer = compat.publicKeyFromSpkiDer;
pub const publicKeyFromPem = compat.publicKeyFromPem;
pub const keyScheme = compat.keyScheme;
pub const privateKeyPairsWithCertificate = compat.privateKeyPairsWithCertificate;
pub const privateKeyFromP256Scalar = compat.privateKeyFromP256Scalar;
pub const privateKeyFromP384Scalar = compat.privateKeyFromP384Scalar;
pub const privateKeyFromP521Scalar = compat.privateKeyFromP521Scalar;
pub const privateKeyFromEd25519Seed = compat.privateKeyFromEd25519Seed;
pub const publicKeyFromEd25519Raw = compat.publicKeyFromEd25519Raw;
pub const ed25519RawPublicKeyFromPrivate = compat.ed25519RawPublicKeyFromPrivate;
pub const signatureSign = compat.signatureSign;
pub const signatureVerify = compat.signatureVerify;
