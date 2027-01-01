//! Crypto provider selection.
//!
//! The default `native` backend selects pure-Zig primitives and does not import
//! the facade. `auto` detects the libcrypto family from its headers.

const std = @import("std");
const assert = std.debug.assert;
const mem = std.mem;
const testing = std.testing;
const build_options = @import("build_options");

const encrypted_key = @import("backend/encrypted_key.zig");
const backend_native = @import("backend/native.zig");
const fastp = @import("fastp.zig");
const MldsaParameterSet = @import("mldsa_parameters.zig").ParameterSet;
const rsa = @import("rsa.zig");
const scrypt_params = @import("scrypt_params.zig");

pub const ParameterSet = @import("mlkem_parameters.zig").ParameterSet;
pub const AeadAlgorithm = @import("types.zig").AeadAlgorithm;
pub const CurveId = @import("types.zig").CurveId;
pub const SignatureAlgorithm = @import("types.zig").SignatureAlgorithm;

pub const native_selected = build_options.crypto == .native;
// ziglint-ignore: Z028 — native must not resolve the libcrypto module import.
const c_openssl = if (native_selected) struct {} else @import("c_openssl.zig");
// ziglint-ignore: Z028 — native must not import any libcrypto backend.
const backend_aws_lc = if (native_selected) struct {} else @import("backend/aws_lc.zig");
// ziglint-ignore: Z028 — native must not import any libcrypto backend.
const backend_boringssl = if (native_selected) struct {} else @import("backend/boringssl.zig");
// ziglint-ignore: Z028 — native must not import any libcrypto backend.
const backend_openssl = if (native_selected) struct {} else @import("backend/openssl.zig");

/// Libcrypto uses runtime dispatch. The default native backend uses
/// runtime-dispatched SHA-256 and SHA-384/SHA-512 hardware compression.
// ziglint-ignore: Z028 — the non-native arm owns the libcrypto SHA import.
pub const sha2 = if (native_selected) backend_native.sha2 else @import("sha2.zig");

pub const Backend = enum {
    native,
    openssl,
    @"aws-lc",
    boringssl,
    @"openssl-approved",
    @"aws-lc-approved",
};

/// Native selection wins without reading libcrypto headers. Auto and
/// explicit libcrypto selections resolve against the selected header family.
pub const active: Backend = if (native_selected)
    (if (approved_only)
        @compileError("-Dcrypto-approved-only=true is unsupported with native")
    else
        .native)
else
    activeLibcrypto();

fn activeLibcrypto() Backend {
    const detected: Backend = switch (c_openssl.family) {
        .openssl => if (approved_only) .@"openssl-approved" else .openssl,
        .@"aws-lc" => if (approved_only) .@"aws-lc-approved" else .@"aws-lc",
        .boringssl => if (approved_only)
            @compileError("-Dcrypto-approved-only=true is unsupported with BoringSSL")
        else
            .boringssl,
    };
    if (build_options.crypto != .auto) {
        const requested: Backend = switch (build_options.crypto) {
            .openssl => .openssl,
            .@"aws-lc" => .@"aws-lc",
            .boringssl => .boringssl,
            .auto, .native => unreachable,
        };
        const detected_family: Backend = switch (detected) {
            .openssl, .@"openssl-approved" => .openssl,
            .@"aws-lc", .@"aws-lc-approved" => .@"aws-lc",
            .boringssl => .boringssl,
            .native => unreachable,
        };
        if (requested != detected_family) {
            @compileError("-Dcrypto=" ++ @tagName(requested) ++
                " does not match the selected libcrypto headers");
        }
    }
    return detected;
}

/// True when the build restricts negotiation to approved algorithms.
///
/// This is an algorithm-policy switch, not a validation claim. This package is
/// not a FIPS 140-3 validated module: signature verification, ECDSA signing,
/// key-path code above the primitive, OS entropy from `entropy.fill`, and on OpenSSL the
/// transcript hash and EC key construction run outside the linked module.
/// `PRODUCTION_READINESS.md` lists the split.
pub const approved_only: bool = build_options.crypto_approved_only;

/// The one module the facades below read through. Selection is a build-time
/// fact, so this is a single binding rather than per-primitive tables.
const Impl = switch (active) {
    .native => backend_native,
    .openssl, .@"openssl-approved" => backend_openssl,
    .@"aws-lc", .@"aws-lc-approved" => backend_aws_lc,
    .boringssl => backend_boringssl,
};

/// The selected provider's random number generator, separate from `entropy.fill`.
pub const rng = struct {
    /// Draw and discard one byte to pay for lazy provider setup before the
    /// first request. Native does nothing. Each call on libcrypto draws again.
    /// If the provider reports failure, return `error.LibcryptoFailed`.
    pub fn warm() error{LibcryptoFailed}!void {
        if (comptime native_selected) return;
        backend_openssl.errqEnter();
        defer backend_openssl.errqExit();
        var byte: [1]u8 = undefined;
        if (c_openssl.openssl.RAND_bytes(&byte, byte.len) != 1) return error.LibcryptoFailed;
    }
};

/// The KEM module itself, exported as `crypto.kem`.
pub const kem = struct {
    pub const KemKey = Impl.KemKey;
    pub const KemPeerKey = Impl.KemPeerKey;
    pub const max_public_key_len = ParameterSet.max_public_key_len;
    pub const max_ciphertext_len = ParameterSet.max_ciphertext_len;
    pub const shared_secret_len = ParameterSet.shared_secret_len;
    pub const seed_len = ParameterSet.seed_len;
    pub const PublicKeyBuffer = [max_public_key_len]u8;
    pub const CiphertextBuffer = [max_ciphertext_len]u8;
    pub const SharedSecret = [shared_secret_len]u8;
    pub const Seed = [seed_len]u8;
    pub const kemKeygen = Impl.kemKeygen;
    pub const kemKeyFromSeed = Impl.kemKeyFromSeed;
    pub const kemPublic = Impl.kemPublic;

    pub const Error = if (native_selected) backend_native.KemError else Impl.Error;

    /// Load a peer's public key. Returns the handle by value so a failed load
    /// cannot leave a caller-held handle uninitialized and then freed.
    pub inline fn kemLoadPublic(
        parameter_set: ParameterSet,
        public_key: []const u8,
    ) Error!Impl.KemPeerKey {
        var key: Impl.KemPeerKey = undefined;
        try Impl.kemLoadPublic(parameter_set, public_key, &key);
        return key;
    }

    pub const kemEncapsulate = Impl.kemEncapsulate;
    pub const kemDecapsulate = Impl.kemDecapsulate;
    pub const freeKey = Impl.freeKey;
};

pub const ScryptParams = scrypt_params.Params;

/// scrypt over the active backend. `max_log2_n` is the caller's upper bound on
/// `log2(N)` from untrusted input; parameters above it return
/// `WorkFactorTooHigh` before any memory is allocated. A caller that accepts
/// `r` or `p` from untrusted input must bound those and the total scratch
/// memory separately; `max_log2_n` does not cap `r`, `p`, or `r * p`.
pub const scrypt = struct {
    pub const Params = ScryptParams;
    pub const Error = scrypt_params.Error;

    pub fn kdf(
        allocator: mem.Allocator,
        derived_key: []u8,
        password: []const u8,
        salt: []const u8,
        params: Params,
        max_log2_n: u8,
    ) Error!void {
        try scrypt_params.validate(derived_key.len, params, max_log2_n);
        errdefer std.crypto.secureZero(u8, derived_key);
        return Impl.scryptKdf(allocator, derived_key, password, salt, params);
    }
};

pub fn supportsAlg(algorithm: AeadAlgorithm) bool {
    return Impl.supportsAlg(algorithm);
}

pub fn supportsCurve(curve: CurveId) bool {
    return switch (curve) {
        .x25519 => Impl.supportsCurve(curve),
        .p256 => Impl.supportsCurve(curve),
        .p384 => Impl.supportsCurve(curve),
        .p521 => Impl.supportsCurve(curve),
    };
}

pub fn supportsScheme(scheme: SignatureAlgorithm) bool {
    return Impl.supportsScheme(scheme);
}

pub fn supportsParameterSet(parameter_set: ParameterSet) bool {
    return Impl.supportsParameterSet(parameter_set);
}

pub const x25519 = struct {
    pub const Error = Impl.Error;
    pub const pkey = Impl.x25519_pkey;
    pub const key_len = 32;
    pub const SecretKey = [key_len]u8;
    pub const PublicKey = [key_len]u8;
    pub const SharedSecret = [key_len]u8;

    pub inline fn privateKeyFromSecret(secret: *const SecretKey) Error!pkey {
        return Impl.privateKeyFromSecret(secret);
    }

    pub inline fn publicKeyFromRaw(public_key: *const PublicKey) Error!pkey {
        return Impl.publicKeyFromRaw(public_key);
    }

    pub inline fn rawPublicKeyFromPrivate(key: *const pkey) Error!PublicKey {
        return Impl.rawPublicKeyFromPrivate(key);
    }

    pub inline fn sharedSecretDerive(
        ours: *const pkey,
        peer: *const pkey,
        out: *SharedSecret,
    ) Error!void {
        return Impl.sharedSecretDerive(ours, peer, out);
    }

    pub inline fn freeKey(key: *pkey) void {
        Impl.x25519FreeKey(key);
    }
};

pub const p256 = struct {
    pub const Error = Impl.Error;
    /// A libcrypto pointer or an inline native key, depending on the backend.
    pub const pkey = Impl.EcKey;
    pub const scalar_len = 32;
    pub const public_key_len = 65;
    pub const shared_secret_len = 32;
    pub const Scalar = [scalar_len]u8;
    pub const PublicKey = [public_key_len]u8;
    pub const SharedSecret = [shared_secret_len]u8;

    pub inline fn privateKeyFromSecret(secret: *const Scalar) Error!pkey {
        return Impl.p256PrivateKeyFromSecret(secret);
    }

    pub inline fn publicKeyFromRaw(public_key: *const PublicKey) Error!pkey {
        return Impl.p256PublicKeyFromRaw(public_key);
    }

    pub inline fn rawPublicKeyFromPrivate(key: *const pkey) Error!PublicKey {
        if (comptime native_selected) return Impl.p256RawPublicKeyFromPrivate(key);
        return Impl.p256RawPublicKeyFromPrivate(key.*);
    }

    /// One fixed-base multiplication, SEC1-encoded.
    pub inline fn publicFromSecret(secret: *const Scalar) Error!PublicKey {
        return Impl.p256PublicFromSecret(secret);
    }

    /// The scalar alone, for ECDH.
    pub inline fn ecdhKeyFromSecret(secret: *const Scalar) Error!pkey {
        return Impl.p256EcdhKeyFromSecret(secret);
    }

    pub inline fn sharedSecretDerive(
        ours: *const pkey,
        peer: *const pkey,
        out: *SharedSecret,
    ) Error!void {
        if (comptime native_selected) return Impl.p256SharedSecretDerive(ours, peer, out);
        return Impl.p256SharedSecretDerive(ours.*, peer.*, out);
    }

    pub inline fn freeKey(key: *pkey) void {
        Impl.freeEcKey(key);
    }
};

pub const p384 = struct {
    pub const Error = Impl.Error;
    /// A libcrypto pointer or an inline native key, depending on the backend.
    pub const pkey = Impl.EcKey;
    pub const scalar_len = 48;
    pub const public_key_len = 97;
    pub const shared_secret_len = 48;
    pub const Scalar = [scalar_len]u8;
    pub const PublicKey = [public_key_len]u8;
    pub const SharedSecret = [shared_secret_len]u8;

    pub inline fn privateKeyFromSecret(secret: *const Scalar) Error!pkey {
        return Impl.p384PrivateKeyFromSecret(secret);
    }

    pub inline fn publicKeyFromRaw(public_key: *const PublicKey) Error!pkey {
        return Impl.p384PublicKeyFromRaw(public_key);
    }

    pub inline fn rawPublicKeyFromPrivate(key: *const pkey) Error!PublicKey {
        if (comptime native_selected) return Impl.p384RawPublicKeyFromPrivate(key);
        return Impl.p384RawPublicKeyFromPrivate(key.*);
    }

    pub inline fn sharedSecretDerive(
        ours: *const pkey,
        peer: *const pkey,
        out: *SharedSecret,
    ) Error!void {
        if (comptime native_selected) return Impl.p384SharedSecretDerive(ours, peer, out);
        return Impl.p384SharedSecretDerive(ours.*, peer.*, out);
    }

    pub inline fn freeKey(key: *pkey) void {
        Impl.freeEcKey(key);
    }
};

pub const p521 = struct {
    pub const Error = Impl.Error;
    /// A libcrypto pointer or an inline native key, depending on the backend.
    pub const pkey = Impl.EcKey;
    pub const scalar_len = 66;
    pub const public_key_len = 133;
    pub const shared_secret_len = 66;
    pub const Scalar = [scalar_len]u8;
    pub const PublicKey = [public_key_len]u8;
    pub const SharedSecret = [shared_secret_len]u8;

    pub inline fn privateKeyFromSecret(secret: *const Scalar) Error!pkey {
        return Impl.p521PrivateKeyFromSecret(secret);
    }

    pub inline fn publicKeyFromRaw(public_key: *const PublicKey) Error!pkey {
        return Impl.p521PublicKeyFromRaw(public_key);
    }

    pub inline fn rawPublicKeyFromPrivate(key: *const pkey) Error!PublicKey {
        if (comptime native_selected) return Impl.p521RawPublicKeyFromPrivate(key);
        return Impl.p521RawPublicKeyFromPrivate(key.*);
    }

    pub inline fn sharedSecretDerive(
        ours: *const pkey,
        peer: *const pkey,
        out: *SharedSecret,
    ) Error!void {
        if (comptime native_selected) return Impl.p521SharedSecretDerive(ours, peer, out);
        return Impl.p521SharedSecretDerive(ours.*, peer.*, out);
    }

    pub inline fn freeKey(key: *pkey) void {
        Impl.freeEcKey(key);
    }
};

fn slicesOverlap(a: []const u8, b: []const u8) bool {
    if (a.len == 0 or b.len == 0) return false;
    const a_start = @intFromPtr(a.ptr);
    const b_start = @intFromPtr(b.ptr);
    return a_start < b_start + b.len and b_start < a_start + a.len;
}

pub const aead = struct {
    pub const Error = Impl.AeadError || error{
        InputAliasesOutput,
        InputOutputLengthMismatch,
        MessageTooLong,
    };
    const max_message_len: usize = @min(16 * ((1 << 32) - 2), std.math.maxInt(c_int));
    pub const Context = Impl.AeadContext;
    pub const max_key_len = 32;
    pub const tag_len = Impl.aead_tag_len;
    pub const nonce_len = Impl.aead_nonce_len;
    pub const KeyBuffer = [max_key_len]u8;
    pub const Tag = [tag_len]u8;
    pub const Nonce = [nonce_len]u8;

    /// Shared facade validation for one AEAD call: equal output and input
    /// lengths, the 32-bit counter bound, the libcrypto `c_int` AAD bound,
    /// and partial overlap. Exact in-place aliasing is allowed.
    fn checkSlices(output: []const u8, input: []const u8, ad: []const u8) Error!void {
        if (output.len != input.len) return error.InputOutputLengthMismatch;
        if (output.len > max_message_len) return error.MessageTooLong;
        // libcrypto lanes narrow the AAD length to c_int as well.
        if (ad.len > max_message_len) return error.MessageTooLong;
        if (input.ptr != output.ptr and slicesOverlap(input, output))
            return error.InputAliasesOutput;
    }

    pub inline fn init(suite: AeadAlgorithm, key_bytes: []const u8) Error!Context {
        return Impl.aeadInit(suite, key_bytes);
    }

    /// Initialise caller-owned context storage in place, avoiding a by-value
    /// copy of the expanded key schedule and tables.
    pub inline fn initInto(ctx: *Context, suite: AeadAlgorithm, key_bytes: []const u8) Error!void {
        return Impl.aeadInitInto(ctx, suite, key_bytes);
    }

    pub inline fn deinit(ctx: *Context) void {
        Impl.aeadDeinit(ctx);
        ctx.* = undefined;
    }

    pub inline fn encrypt(
        ctx: *Context,
        ciphertext: []u8,
        tag: *Tag,
        plaintext: []const u8,
        ad: []const u8,
        npub: *const Nonce,
    ) Error!void {
        try checkSlices(ciphertext, plaintext, ad);
        return Impl.aeadEncrypt(ctx, ciphertext, tag, plaintext, ad, npub);
    }

    pub inline fn encrypt2(
        ctx: *Context,
        ciphertext: []u8,
        tag: *Tag,
        head: []const u8,
        body: []const u8,
        ad: []const u8,
        npub: *const Nonce,
    ) Error!void {
        const total = std.math.add(usize, head.len, body.len) catch return error.MessageTooLong;
        if (ciphertext.len != total) return error.InputOutputLengthMismatch;
        if (ciphertext.len > max_message_len) return error.MessageTooLong;
        if (ad.len > max_message_len) return error.MessageTooLong;
        if (slicesOverlap(head, ciphertext) or slicesOverlap(body, ciphertext) or
            slicesOverlap(head, tag) or slicesOverlap(body, tag) or
            slicesOverlap(ad, ciphertext) or slicesOverlap(ad, mem.asBytes(tag)))
            return error.InputAliasesOutput;
        return Impl.aeadEncrypt2(ctx, ciphertext, tag, head, body, ad, npub);
    }

    pub inline fn decrypt(
        ctx: *Context,
        plaintext: []u8,
        ciphertext: []const u8,
        tag: *const Tag,
        ad: []const u8,
        npub: *const Nonce,
    ) Error!void {
        try checkSlices(plaintext, ciphertext, ad);
        if (slicesOverlap(plaintext, mem.asBytes(tag))) return error.InputAliasesOutput;
        return Impl.aeadDecrypt(ctx, plaintext, ciphertext, tag, ad, npub);
    }

    /// A unidirectional encrypt context. OpenSSL allocates a single
    /// `EVP_CIPHER_CTX`; AWS-LC, BoringSSL, and native wrap the same context
    /// storage as `Context`.
    pub const EncryptContext = struct {
        inner: Impl.AeadEncryptContext,

        pub inline fn init(suite: AeadAlgorithm, key_bytes: []const u8) Error!EncryptContext {
            return .{ .inner = try Impl.aeadEncryptInit(suite, key_bytes) };
        }

        /// Initialise caller-owned encrypt context storage in place, avoiding
        /// a by-value copy of the expanded key schedule and tables.
        pub inline fn initInto(
            self: *EncryptContext,
            suite: AeadAlgorithm,
            key_bytes: []const u8,
        ) Error!void {
            return Impl.aeadEncryptInitInto(&self.inner, suite, key_bytes);
        }

        pub inline fn deinit(self: *EncryptContext) void {
            Impl.aeadEncryptDeinit(&self.inner);
            self.* = undefined;
        }

        pub inline fn encrypt(
            self: *EncryptContext,
            ciphertext: []u8,
            tag: *Tag,
            plaintext: []const u8,
            ad: []const u8,
            npub: *const Nonce,
        ) Error!void {
            try checkSlices(ciphertext, plaintext, ad);
            return Impl.aeadEncryptOnly(&self.inner, ciphertext, tag, plaintext, ad, npub);
        }

        pub inline fn encrypt2(
            self: *EncryptContext,
            ciphertext: []u8,
            tag: *Tag,
            head: []const u8,
            body: []const u8,
            ad: []const u8,
            npub: *const Nonce,
        ) Error!void {
            const total = std.math.add(usize, head.len, body.len) catch return error.MessageTooLong;
            if (ciphertext.len != total) return error.InputOutputLengthMismatch;
            if (ciphertext.len > max_message_len) return error.MessageTooLong;
            if (ad.len > max_message_len) return error.MessageTooLong;
            if (slicesOverlap(head, ciphertext) or slicesOverlap(body, ciphertext) or
                slicesOverlap(head, tag) or slicesOverlap(body, tag) or
                slicesOverlap(ad, ciphertext) or slicesOverlap(ad, mem.asBytes(tag)))
                return error.InputAliasesOutput;
            return Impl.aeadEncryptOnly2(&self.inner, ciphertext, tag, head, body, ad, npub);
        }
    };

    /// A unidirectional decrypt context. OpenSSL allocates a single
    /// `EVP_CIPHER_CTX`; AWS-LC, BoringSSL, and native wrap the same context
    /// storage as `Context`. Authentication failure zeroes the output.
    pub const DecryptContext = struct {
        inner: Impl.AeadDecryptContext,

        pub inline fn init(suite: AeadAlgorithm, key_bytes: []const u8) Error!DecryptContext {
            return .{ .inner = try Impl.aeadDecryptInit(suite, key_bytes) };
        }

        /// Initialise caller-owned decrypt context storage in place, avoiding
        /// a by-value copy of the expanded key schedule and tables.
        pub inline fn initInto(
            self: *DecryptContext,
            suite: AeadAlgorithm,
            key_bytes: []const u8,
        ) Error!void {
            return Impl.aeadDecryptInitInto(&self.inner, suite, key_bytes);
        }

        pub inline fn deinit(self: *DecryptContext) void {
            Impl.aeadDecryptDeinit(&self.inner);
            self.* = undefined;
        }

        pub inline fn decrypt(
            self: *DecryptContext,
            plaintext: []u8,
            ciphertext: []const u8,
            tag: *const Tag,
            ad: []const u8,
            npub: *const Nonce,
        ) Error!void {
            try checkSlices(plaintext, ciphertext, ad);
            if (slicesOverlap(plaintext, mem.asBytes(tag))) return error.InputAliasesOutput;
            return Impl.aeadDecryptOnly(&self.inner, plaintext, ciphertext, tag, ad, npub);
        }
    };
};

pub const sign = struct {
    pub const Error = Impl.SignatureError;
    pub const max_ecdsa_p256_signature_len =
        std.crypto.sign.ecdsa.EcdsaP256Sha256.Signature.der_encoded_length_max;
    pub const max_ecdsa_p384_signature_len =
        std.crypto.sign.ecdsa.EcdsaP384Sha384.Signature.der_encoded_length_max;
    pub const max_ecdsa_p521_signature_len = 141;
    pub const ed25519_seed_len = 32;
    pub const ed25519_public_key_len = 32;
    pub const ed25519_signature_len = 64;
    pub const max_signature_len = @max(
        @max(max_ecdsa_p384_signature_len, max_ecdsa_p521_signature_len),
        rsa.max_modulus_len,
    );
    pub const EcdsaP256SignatureBuffer = [max_ecdsa_p256_signature_len]u8;
    pub const EcdsaP384SignatureBuffer = [max_ecdsa_p384_signature_len]u8;
    pub const EcdsaP521SignatureBuffer = [max_ecdsa_p521_signature_len]u8;
    pub const Ed25519Seed = [ed25519_seed_len]u8;
    pub const Ed25519PublicKey = [ed25519_public_key_len]u8;
    pub const Ed25519SignatureBuffer = [ed25519_signature_len]u8;
    pub const SignatureBuffer = [max_signature_len]u8;
    /// A private key loaded from a file or from raw scalar bytes, minus what
    /// only one backend can name.
    pub const LoadError = if (native_selected)
        backend_native.KeyLoadError
    else
        Error;
    /// `privateKeyFromP256Scalar` only: native can name an out-of-range scalar,
    /// and libcrypto reports the same input as a provider failure.
    pub const ScalarKeyError = if (native_selected)
        backend_native.ScalarKeyError
    else
        Error;
    pub const SignError = Impl.SignError;
    pub const NonceMode = Impl.NonceMode;

    /// A libcrypto pointer or an inline native key, depending on the backend.
    pub const pkey = Impl.EcKey;
    pub inline fn privateKeyFromDer(der: []const u8) LoadError!pkey {
        return Impl.privateKeyFromDer(der);
    }

    pub inline fn privateKeyFromPem(pem: []const u8) LoadError!pkey {
        return Impl.privateKeyFromPem(pem);
    }

    pub inline fn publicKeyFromSpkiDer(der: []const u8) LoadError!pkey {
        return Impl.publicKeyFromSpkiDer(der);
    }

    pub inline fn publicKeyFromPem(pem: []const u8) LoadError!pkey {
        return Impl.publicKeyFromPem(pem);
    }

    /// PBES2/PBKDF2 encrypted PKCS#8 PEM. A wrong password is
    /// `InvalidPassword` on native and `LibcryptoFailed` on the providers.
    /// A zero or greater-than-1,000,000 PBKDF2 iteration count, malformed PBES2
    /// parameters, and every non-PBKDF2 KDF return `InvalidDer` before any
    /// provider derives a key.
    pub const PasswordLoadError = LoadError || error{ InvalidPassword, InvalidDer };

    pub inline fn privateKeyFromPemWithPassword(
        pem: []const u8,
        password: []const u8,
    ) PasswordLoadError!pkey {
        if (comptime native_selected) {
            // The native implementation uses this same parser. Preflighting it
            // here gives every lane one rejection point without changing the
            // native loader's detailed PEM errors.
            try encrypted_key.checkPem(pem);
        } else {
            encrypted_key.checkPem(pem) catch |err| switch (err) {
                error.InvalidDer => return error.InvalidDer,
                // An encrypted key too large to preflight cannot be bounded:
                // fail closed rather than hand an unchecked work factor to the
                // provider.
                error.PrivateKeyTooLarge => return error.InvalidDer,
                // Preserve libcrypto's existing armor and unsupported-algorithm
                // errors.
                error.EncryptedPrivateKeyUnsupported,
                error.InvalidPemEncoding,
                error.PemLabelMismatch,
                => {},
            };
        }
        return Impl.privateKeyFromPemWithPassword(pem, password);
    }

    pub const KeySchemeError = Impl.KeySchemeError;

    pub inline fn keyScheme(key: *const pkey) KeySchemeError!SignatureAlgorithm {
        if (comptime native_selected) return Impl.keyScheme(key);
        return Impl.keyScheme(key.*);
    }

    pub inline fn privateKeyPairsWithCertificate(
        key: *const pkey,
        leaf_cert_der: []const u8,
    ) error{InvalidEncoding}!bool {
        if (comptime native_selected)
            return Impl.privateKeyPairsWithCertificate(key, leaf_cert_der);
        return Impl.privateKeyPairsWithCertificate(key.*, leaf_cert_der);
    }

    pub inline fn privateKeyFromP256Scalar(scalar: *const p256.Scalar) ScalarKeyError!pkey {
        return Impl.privateKeyFromP256Scalar(scalar);
    }

    pub inline fn privateKeyFromP384Scalar(scalar: *const p384.Scalar) ScalarKeyError!pkey {
        return Impl.privateKeyFromP384Scalar(scalar);
    }

    pub inline fn privateKeyFromP521Scalar(scalar: *const p521.Scalar) ScalarKeyError!pkey {
        return Impl.privateKeyFromP521Scalar(scalar);
    }

    /// RFC 8410 §7 — construct an Ed25519 key directly from its 32-byte seed.
    pub inline fn privateKeyFromEd25519Seed(seed: *const Ed25519Seed) Error!pkey {
        return Impl.privateKeyFromEd25519Seed(seed);
    }

    /// Construct a verification key from the RFC 8032 raw public encoding.
    pub inline fn publicKeyFromEd25519Raw(public_key: *const Ed25519PublicKey) Error!pkey {
        return Impl.publicKeyFromEd25519Raw(public_key);
    }

    pub inline fn ed25519RawPublicKeyFromPrivate(key: *const pkey) Error!Ed25519PublicKey {
        if (comptime native_selected) return Impl.ed25519RawPublicKeyFromPrivate(key);
        return Impl.ed25519RawPublicKeyFromPrivate(key.*);
    }

    pub inline fn freeKey(key: *pkey) void {
        Impl.freeEcKey(key);
    }

    pub inline fn sign(
        key: *const pkey,
        scheme: SignatureAlgorithm,
        msg: []const u8,
        out: []u8,
        nonce_mode: NonceMode,
    ) SignError![]const u8 {
        if (comptime native_selected) return Impl.signatureSign(key, scheme, msg, out, nonce_mode);
        return Impl.signatureSign(key.*, scheme, msg, out, nonce_mode);
    }

    /// Verify a signature with a public key (or a private key where supported).
    /// ECDSA P-256/P-384/P-521, RSA-PSS SHA-256/384/512, and Ed25519 verify on
    /// every lane.
    /// Every lane uses the strict std Ed25519 verifier, including its rejection
    /// of identity and small-order results.
    pub inline fn verify(
        key: *const pkey,
        scheme: SignatureAlgorithm,
        msg: []const u8,
        signature: []const u8,
    ) Error!void {
        if (comptime native_selected) return Impl.signatureVerify(key, scheme, msg, signature);
        return Impl.signatureVerify(key.*, scheme, msg, signature);
    }
};

/// FIPS 204 ML-DSA verification over raw public-key bytes.
///
/// One stateless call: no key handle crosses this seam, and the backend frees
/// its `EVP_PKEY` and `EVP_MD_CTX` inside the call. Every set is pure ML-DSA.
/// The `*WithContext` calls take the FIPS 204 context string, at most 255
/// bytes; the plain calls use the empty context.
pub const mldsa = struct {
    pub const ParameterSet = MldsaParameterSet;

    /// FIPS 204 §3.2 — every parameter set takes a 32-byte private seed.
    pub const seed_len = 32;
    pub const Seed = [seed_len]u8;
    pub const PublicKeyBuffer = [MldsaParameterSet.max_public_key_len]u8;
    pub const SignatureBuffer = [MldsaParameterSet.max_signature_len]u8;

    /// FIPS 204 §5.2 and §5.3 — the context string is at most 255 bytes.
    pub const max_context_len = 255;

    pub const VerifyError = error{
        ContextTooLong,
        InvalidEncoding,
        SignatureVerificationFailed,
        LibcryptoFailed,
    };

    pub const SignError = error{
        ContextTooLong,
        BufferTooShort,
        LibcryptoFailed,
    };

    /// Comptime-known. False when the selected headers lack the symbols.
    pub inline fn supports(parameter_set: MldsaParameterSet) bool {
        return Impl.mldsaSupports(parameter_set);
    }

    /// Comptime-known. False when the selected headers lack the signing
    /// loader or its seed parameter.
    pub inline fn supportsSign(parameter_set: MldsaParameterSet) bool {
        return Impl.mldsaSignSupports(parameter_set);
    }

    pub const PublicKeyError = error{
        BufferTooShort,
        LibcryptoFailed,
    };

    /// FIPS 204 ML-DSA.KeyGen_internal public key derivation from a 32-byte seed.
    /// Deterministic across every backend.
    pub fn publicFromSeed(
        parameter_set: MldsaParameterSet,
        seed: *const Seed,
        out: []u8,
    ) PublicKeyError![]const u8 {
        const pub_len = @as(usize, parameter_set.publicKeyLen());
        if (out.len < pub_len) return error.BufferTooShort;
        return Impl.mldsaPublicFromSeed(parameter_set, seed, out[0..pub_len]);
    }

    /// FIPS 204 ML-DSA.Sign, pure mode, empty context string.
    pub fn sign(
        parameter_set: MldsaParameterSet,
        seed: *const Seed,
        message: []const u8,
        out: []u8,
    ) SignError![]const u8 {
        return signWithContext(parameter_set, seed, message, "", out);
    }

    /// FIPS 204 ML-DSA.Sign, pure mode, with a context string.
    /// `seed` is the 32-byte FIPS 204 private seed. Every backend hedges:
    /// libcrypto uses the provider RNG and native draws from the entropy
    /// seam, so signatures are interoperable but not byte-identical across
    /// calls or backends. The signature length is checked here before any
    /// backend call; the returned slice is exactly `signatureLen(parameter_set)`.
    pub fn signWithContext(
        parameter_set: MldsaParameterSet,
        seed: *const Seed,
        message: []const u8,
        context: []const u8,
        out: []u8,
    ) SignError![]const u8 {
        if (context.len > max_context_len) return error.ContextTooLong;
        const signature_len = @as(usize, parameter_set.signatureLen());
        if (out.len < signature_len) return error.BufferTooShort;
        return Impl.mldsaSign(parameter_set, seed, message, context, out[0..signature_len]);
    }

    /// FIPS 204 ML-DSA.Verify, pure mode, empty context string.
    pub fn verify(
        parameter_set: MldsaParameterSet,
        public_key: []const u8,
        message: []const u8,
        signature: []const u8,
    ) VerifyError!void {
        return verifyWithContext(parameter_set, public_key, message, signature, "");
    }

    /// FIPS 204 ML-DSA.Verify, pure mode, with a context string.
    /// The two encoded lengths are checked here before any backend call, so a
    /// backend never sees an input that cannot name a FIPS 204 encoding.
    pub fn verifyWithContext(
        parameter_set: MldsaParameterSet,
        public_key: []const u8,
        message: []const u8,
        signature: []const u8,
        context: []const u8,
    ) VerifyError!void {
        if (context.len > max_context_len) return error.ContextTooLong;
        if (public_key.len != @as(usize, parameter_set.publicKeyLen()) or
            signature.len != @as(usize, parameter_set.signatureLen()))
            return error.InvalidEncoding;
        return Impl.mldsaVerify(parameter_set, public_key, message, signature, context);
    }
};

// The selected headers identify the libcrypto family. The explicit
// approved-only option narrows OpenSSL or AWS-LC to its approved capability
// identity without changing the linked library.
test "active backend matches the crypto option and selected libcrypto headers" {
    if (comptime native_selected) {
        try testing.expectEqual(Backend.native, active);
    } else {
        switch (c_openssl.family) {
            .openssl => try testing.expect(active == .openssl or active == .@"openssl-approved"),
            .@"aws-lc" => try testing.expect(active == .@"aws-lc" or active == .@"aws-lc-approved"),
            .boringssl => try testing.expectEqual(Backend.boringssl, active),
        }
    }

    // Field names remain stable public metadata values.
    try testing.expectEqualStrings("native", @tagName(@as(@TypeOf(active), .native)));
    try testing.expectEqualStrings("openssl", @tagName(@as(@TypeOf(active), .openssl)));
    try testing.expectEqualStrings("aws-lc", @tagName(@as(@TypeOf(active), .@"aws-lc")));
    try testing.expectEqualStrings("boringssl", @tagName(@as(@TypeOf(active), .boringssl)));
    try testing.expectEqualStrings(
        "openssl-approved",
        @tagName(@as(@TypeOf(active), .@"openssl-approved")),
    );
    try testing.expectEqualStrings(
        "aws-lc-approved",
        @tagName(@as(@TypeOf(active), .@"aws-lc-approved")),
    );
}

// The AWS-LC and BoringSSL X25519 paths use their flat curve25519 API with a
// value handle; keep it from silently regressing to the OpenSSL EVP_PKEY
// pointer shape.
test "x25519 handle shape matches active backend" {
    const evp_pointer_size = @sizeOf(*anyopaque);
    switch (active) {
        .openssl, .@"openssl-approved" => try testing.expectEqual(
            evp_pointer_size,
            @sizeOf(x25519.pkey),
        ),
        .native, .@"aws-lc", .@"aws-lc-approved", .boringssl => {
            try testing.expect(@sizeOf(x25519.pkey) > evp_pointer_size);
        },
    }
}

test "aead context shape matches active backend" {
    if (comptime native_selected) {
        try testing.expectEqual(@sizeOf(backend_native.AeadContext), @sizeOf(aead.Context));
        return;
    }
    switch (active) {
        .openssl, .@"openssl-approved" => try testing.expectEqual(
            @sizeOf(backend_openssl.AeadContext),
            @sizeOf(aead.Context),
        ),
        .@"aws-lc", .@"aws-lc-approved", .boringssl => try testing.expect(
            @sizeOf(aead.Context) != @sizeOf(backend_openssl.AeadContext),
        ),
        .native => unreachable,
    }
}

test "boringssl-family aead ABI matches provider and round trips" {
    // Auto lanes retain the comptime assertion but do not link the explicit
    // AWS-LC/BoringSSL shim. OpenSSL and native have no EVP_AEAD_CTX storage.
    if (comptime build_options.crypto != .@"aws-lc" and
        build_options.crypto != .boringssl) return error.SkipZigTest;

    try testing.expectEqual(
        c_openssl.openssl.baskingspot_evp_aead_ctx_size(),
        @sizeOf(aead.Context),
    );
    try testing.expectEqual(
        c_openssl.openssl.baskingspot_evp_aead_ctx_align(),
        @alignOf(aead.Context),
    );

    const key: [16]u8 = @splat(0xab);
    const nonce: aead.Nonce = @splat(0x24);
    const plaintext = "EVP_AEAD_CTX provider ABI round trip";
    var ciphertext: [plaintext.len]u8 = undefined;
    var decrypted: [plaintext.len]u8 = undefined;
    var tag: aead.Tag = undefined;
    var ctx = try aead.init(.aes_128_gcm, &key);
    defer aead.deinit(&ctx);
    try aead.encrypt(&ctx, &ciphertext, &tag, plaintext, "associated data", &nonce);
    try aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, "associated data", &nonce);
    try testing.expectEqualSlices(u8, plaintext, &decrypted);
}

test "aws-lc aead deinit clears inline context" {
    if (comptime native_selected) return error.SkipZigTest;
    if (active != .@"aws-lc" and active != .@"aws-lc-approved") return error.SkipZigTest;

    const key: [16]u8 = @splat(0xab);
    var ctx = try backend_aws_lc.aeadInit(.aes_128_gcm, &key);
    backend_aws_lc.aeadDeinit(&ctx);

    for (mem.asBytes(&ctx)) |byte| try testing.expectEqual(@as(u8, 0), byte);

    var enc = try backend_aws_lc.aeadEncryptInit(.aes_128_gcm, &key);
    backend_aws_lc.aeadEncryptDeinit(&enc);
    for (mem.asBytes(&enc)) |byte| try testing.expectEqual(@as(u8, 0), byte);

    var dec = try backend_aws_lc.aeadDecryptInit(.aes_128_gcm, &key);
    backend_aws_lc.aeadDecryptDeinit(&dec);
    for (mem.asBytes(&dec)) |byte| try testing.expectEqual(@as(u8, 0), byte);
}

test "primitive availability follows the active provider" {
    const key: [32]u8 = @splat(0xab);
    for (std.enums.values(AeadAlgorithm)) |algorithm| {
        try testing.expectEqual(
            !approved_only or algorithm != .chacha20_poly1305,
            supportsAlg(algorithm),
        );
        if (supportsAlg(algorithm)) {
            var ctx = try aead.init(algorithm, key[0..algorithm.keyLen()]);
            defer aead.deinit(&ctx);
        }
    }
    for (std.enums.values(CurveId)) |curve| {
        const expected = if (curve == .p521)
            if (native_selected) backend_native.supportsCurve(curve) else true
        else
            !approved_only or curve != .x25519;
        try testing.expectEqual(expected, supportsCurve(curve));
    }
    for (std.enums.values(SignatureAlgorithm)) |scheme| {
        const expected = switch (scheme) {
            .ecdsa_p256_sha256, .ecdsa_p384_sha384 => true,
            .ecdsa_p521_sha512 => fastp.compiled,
            .rsa_pss_sha256, .rsa_pss_sha384, .rsa_pss_sha512 => true,
            .ed25519 => !approved_only,
        };
        try testing.expectEqual(expected, supportsScheme(scheme));
    }
    for (std.enums.values(ParameterSet)) |parameter_set| {
        // Both sets are implemented on every backend.
        try testing.expect(supportsParameterSet(parameter_set));
    }
}
