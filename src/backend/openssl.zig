//! OpenSSL backend primitive wrappers.

const std = @import("std");
const Allocator = std.mem.Allocator;
const build_options = @import("build_options");

const stdx = @import("stdx");
const ct = stdx.ct;

const c_openssl = @import("../c_openssl.zig");
const c = c_openssl.openssl;
const fastp = @import("../fastp.zig");
const MldsaParameterSet = @import("../mldsa_parameters.zig").ParameterSet;
const ParameterSet = @import("../mlkem_parameters.zig").ParameterSet;
const scrypt_params = @import("../scrypt_params.zig");
const AeadAlgorithm = @import("../types.zig").AeadAlgorithm;
const CurveId = @import("../types.zig").CurveId;
const SignatureAlgorithm = @import("../types.zig").SignatureAlgorithm;
const sign_impl = @import("openssl_sign.zig");

pub fn supportsAlg(algorithm: AeadAlgorithm) bool {
    if (build_options.crypto_approved_only) return algorithm != .chacha20_poly1305;
    return true;
}

pub fn supportsCurve(curve: CurveId) bool {
    if (build_options.crypto_approved_only) return curve != .x25519;
    return true;
}

pub fn supportsScheme(scheme: SignatureAlgorithm) bool {
    return switch (scheme) {
        .ecdsa_p256_sha256,
        .ecdsa_p384_sha384,
        .rsa_pss_sha256,
        .rsa_pss_sha384,
        .rsa_pss_sha512,
        => true,
        .ed25519 => !build_options.crypto_approved_only,
        .ecdsa_p521_sha512 => fastp.compiled,
    };
}

pub fn supportsParameterSet(parameter_set: ParameterSet) bool {
    // Answers whether the primitive exists, not whether a composition above it
    // is approved. FIPS 203 approves ML-KEM itself; approval of a hybrid such
    // as RFC 10024 belongs to the layer that composes it.
    _ = parameter_set;
    return true;
}

pub const Error = error{ LibcryptoFailed, IdentityElement };

/// scrypt through the family's `EVP_PBE_scrypt`. Parameters passed preflight
/// in `backend.scrypt`; `maxmem` is the exact required scratch size.
pub fn scryptKdf(
    allocator: Allocator,
    derived_key: []u8,
    password: []const u8,
    salt: []const u8,
    params: scrypt_params.Params,
) scrypt_params.Error!void {
    _ = allocator;
    const required = scrypt_params.requiredMemory(params);
    const n: u64 = @as(u64, 1) << @intCast(params.log2_n);
    const password_ptr: [*]const u8 = if (password.len == 0) &[_]u8{} else password.ptr;
    const salt_ptr: [*]const u8 = if (salt.len == 0) &[_]u8{} else salt.ptr;
    errqEnter();
    defer errqExit();
    if (c.EVP_PBE_scrypt(
        password_ptr,
        password.len,
        salt_ptr,
        salt.len,
        n,
        @as(u64, params.r),
        @as(u64, params.p),
        @intCast(required),
        derived_key.ptr,
        derived_key.len,
    ) != 1) return error.LibcryptoFailed;
}

// ---------------------------------------------------------------------------
// Error-queue hygiene
// ---------------------------------------------------------------------------
//
// Failed libcrypto calls may push per-thread error-queue entries, and callers
// do not drain the queue after a handled failure: without a guard, every
// attacker-reachable failure (malformed key share, bad signature, failed
// record decrypt) leaves residue for the life of the thread. Every outermost
// public fallible wrapper — AEAD seal/open included — brackets its libcrypto
// calls with ERR_set_mark / ERR_pop_to_mark so it removes exactly the entries
// it pushed and preserves the caller's.
//
// Bounds, verified against the pinned err sources (OpenSSL err_mark.c:
// counted marks; aws-lc / boringssl err.c: per-entry boolean mark flag):
// - Caller entries survive only within the per-thread ring (16 slots, 15
//   usable); a queue the caller has already filled is evicted by libcrypto
//   itself, taking the caller's oldest entries.
// - DER/PEM key loads (privateKeyFromDer/Pem) cannot preserve pre-existing
//   caller entries on the BoringSSL-family backends: their d2i key parsers
//   call ERR_clear_error between parse fallbacks, destroying the caller's
//   entries and our mark before errqExit runs. The wrapper still leaves no
//   residue of its own there; pinned by a lane-dependent test.
// - A caller's pending ERR_set_mark is consumed on the BoringSSL-family
//   backends even when the wrapper pushes nothing: errqEnter re-marks the
//   caller's top entry (idempotent flag) and errqExit clears it, so the
//   caller's own later pop_to_mark then drains the caller's entries.
//   OpenSSL's counted marks are immune.
// - Nesting rule (load-bearing convention): mark/pop is safe only at an
//   outermost entry point — a nested pair on the same entry lets the outer
//   pop drain the caller's entries on the flag-marking forks. Internal
//   helpers stay unguarded, and any future public front that calls another
//   fallible wrapper must call the unguarded impl instead (the
//   privateKeyFromP256Scalar -> ecPrivateKeyFromSecretImpl split is the
//   pattern) and add the same nesting pin.
// - The guard is defer, not errdefer, as a forward-looking contract: no
//   current wrapper pushes on success, but a future one that
//   pushes-and-recovers internally must still clean up. No wrapper in the
//   exercised set distinguishes defer from errdefer today.

/// Enter a guarded public wrapper: mark the queue's current top so
/// `errqExit` can drop everything this wrapper pushes above it. On an empty
/// queue the mark is a no-op and `errqExit` then drains everything the
/// wrapper pushed — exactly the as-found (empty) state.
pub inline fn errqEnter() void {
    _ = c.ERR_set_mark();
}

/// Exit a guarded public wrapper: pop everything pushed since `errqEnter`.
pub inline fn errqExit() void {
    _ = c.ERR_pop_to_mark();
}

/// Provider-backed pure ML-KEM types. Hybrid key-exchange composition belongs
/// above this primitive layer so wire construction stays backend-neutral.
pub const KemKey = *pkey;
pub const KemPeerKey = *pkey;

fn kemName(parameter_set: ParameterSet) [*:0]const u8 {
    return switch (parameter_set) {
        .mlkem768 => "ML-KEM-768",
        .mlkem1024 => "ML-KEM-1024",
    };
}

/// Generate a pure ML-KEM keypair. Caller must freeKey the result.
pub fn kemKeygen(parameter_set: ParameterSet) Error!KemKey {
    errqEnter();
    defer errqExit();
    return c.EVP_PKEY_Q_keygen(null, null, kemName(parameter_set)) orelse
        error.LibcryptoFailed;
}

/// Deterministic FIPS 203 ML-KEM keypair from a 64-byte `d || z` seed.
pub fn kemKeyFromSeed(parameter_set: ParameterSet, seed: *const [64]u8) Error!KemKey {
    if (comptime !@hasDecl(c, "OSSL_PKEY_PARAM_ML_KEM_SEED")) return error.LibcryptoFailed;
    errqEnter();
    defer errqExit();
    const ctx = c.EVP_PKEY_CTX_new_from_name(null, kemName(parameter_set), null) orelse
        return error.LibcryptoFailed;
    defer c.EVP_PKEY_CTX_free(ctx);
    if (c.EVP_PKEY_fromdata_init(ctx) != 1) return error.LibcryptoFailed;
    var key: ?*pkey = null;
    var params = [2]c.OSSL_PARAM{
        c.OSSL_PARAM_construct_octet_string(
            c.OSSL_PKEY_PARAM_ML_KEM_SEED,
            @constCast(seed),
            seed.len,
        ),
        c.OSSL_PARAM_construct_end(),
    };
    if (c.EVP_PKEY_fromdata(ctx, &key, c.EVP_PKEY_KEYPAIR, &params) != 1 or key == null)
        return error.LibcryptoFailed;
    return key.?;
}

/// Extract the raw ML-KEM encapsulation key.
pub fn kemPublic(key: *const KemKey, out: []u8) Error![]u8 {
    errqEnter();
    defer errqExit();
    var len: usize = out.len;
    if (c.EVP_PKEY_get_raw_public_key(key.*, out.ptr, &len) != 1)
        return error.LibcryptoFailed;
    return out[0..len];
}

/// Load a peer's raw ML-KEM encapsulation key.
pub fn kemLoadPublic(
    parameter_set: ParameterSet,
    public_key: []const u8,
    out: *KemPeerKey,
) Error!void {
    errqEnter();
    defer errqExit();
    out.* = c.EVP_PKEY_new_raw_public_key_ex(
        null,
        kemName(parameter_set),
        null,
        public_key.ptr,
        public_key.len,
    ) orelse return error.LibcryptoFailed;
}

/// Encapsulate using the peer's pure ML-KEM public key.
pub fn kemEncapsulate(
    parameter_set: ParameterSet,
    peer_key: *const KemPeerKey,
    ciphertext_out: []u8,
    secret_out: []u8,
) Error!struct { ciphertext: []u8, secret: []u8 } {
    _ = parameter_set;
    errqEnter();
    defer errqExit();
    const ctx = c.EVP_PKEY_CTX_new(peer_key.*, null) orelse
        return error.LibcryptoFailed;
    defer c.EVP_PKEY_CTX_free(ctx);
    if (c.EVP_PKEY_encapsulate_init(ctx, null) != 1)
        return error.LibcryptoFailed;

    var ciphertext_len: usize = ciphertext_out.len;
    var secret_len: usize = secret_out.len;
    if (c.EVP_PKEY_encapsulate(
        ctx,
        ciphertext_out.ptr,
        &ciphertext_len,
        secret_out.ptr,
        &secret_len,
    ) != 1) return error.LibcryptoFailed;
    if (ciphertext_len > ciphertext_out.len or secret_len > secret_out.len)
        return error.LibcryptoFailed;
    return .{
        .ciphertext = ciphertext_out[0..ciphertext_len],
        .secret = secret_out[0..secret_len],
    };
}

/// Decapsulate a pure ML-KEM ciphertext.
pub fn kemDecapsulate(
    parameter_set: ParameterSet,
    our_key: *const KemKey,
    ciphertext: []const u8,
    secret_out: []u8,
) Error![]u8 {
    _ = parameter_set;
    errqEnter();
    defer errqExit();
    const ctx = c.EVP_PKEY_CTX_new(our_key.*, null) orelse
        return error.LibcryptoFailed;
    defer c.EVP_PKEY_CTX_free(ctx);
    if (c.EVP_PKEY_decapsulate_init(ctx, null) != 1)
        return error.LibcryptoFailed;

    var secret_len: usize = secret_out.len;
    if (c.EVP_PKEY_decapsulate(
        ctx,
        secret_out.ptr,
        &secret_len,
        ciphertext.ptr,
        ciphertext.len,
    ) != 1) return error.LibcryptoFailed;
    if (secret_len > secret_out.len) return error.LibcryptoFailed;
    return secret_out[0..secret_len];
}

/// FIPS 204 verification. The fail-closed capability rule from the seam memo:
/// the header must name all three sets, because the loader is selected by
/// name and a runtime library older than the headers fails at load time.
const mldsa_supported = @hasDecl(c, "EVP_PKEY_ML_DSA_44") and
    @hasDecl(c, "EVP_PKEY_ML_DSA_65") and
    @hasDecl(c, "EVP_PKEY_ML_DSA_87");

pub fn mldsaSupports(parameter_set: MldsaParameterSet) bool {
    _ = parameter_set;
    return mldsa_supported;
}

fn mldsaName(comptime set: MldsaParameterSet) [*:0]const u8 {
    return switch (set) {
        .mldsa44 => "ML-DSA-44",
        .mldsa65 => "ML-DSA-65",
        .mldsa87 => "ML-DSA-87",
    };
}

pub const MldsaError = error{
    InvalidEncoding,
    SignatureVerificationFailed,
    LibcryptoFailed,
};

pub const MldsaSignError = error{
    BufferTooShort,
    LibcryptoFailed,
};

/// FIPS 204 ML-DSA.Verify, pure mode with the empty context string.
/// The loader string selects the set; the key and the MD_CTX are freed on
/// every path inside the error-queue guard.
pub fn mldsaVerify(
    parameter_set: MldsaParameterSet,
    public_key: []const u8,
    message: []const u8,
    signature: []const u8,
    context: []const u8,
) MldsaError!void {
    errqEnter();
    defer errqExit();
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
    const key = c.EVP_PKEY_new_raw_public_key_ex(
        null,
        mldsaName(set),
        null,
        public_key.ptr,
        public_key.len,
    ) orelse return error.LibcryptoFailed;
    defer c.EVP_PKEY_free(key);
    return digestVerifyOnce(key, message, signature, context);
}

/// Comptime-known. The seed parameter is the one ML-DSA signing knob the
/// OpenSSL 3.x provider exposes by name; the header must carry it for the
/// `OSSL_PARAM` load below to compile and run.
pub fn mldsaSignSupports(parameter_set: MldsaParameterSet) bool {
    _ = parameter_set;
    return mldsa_supported and @hasDecl(c, "OSSL_PKEY_PARAM_ML_DSA_SEED");
}

pub fn mldsaPublicFromSeed(
    parameter_set: MldsaParameterSet,
    seed: *const [32]u8,
    out: []u8,
) MldsaSignError![]const u8 {
    errqEnter();
    defer errqExit();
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

    const ctx = c.EVP_PKEY_CTX_new_from_name(null, mldsaName(set), null) orelse
        return error.LibcryptoFailed;
    defer c.EVP_PKEY_CTX_free(ctx);
    if (c.EVP_PKEY_fromdata_init(ctx) != 1) return error.LibcryptoFailed;

    var key: ?*pkey = null;
    defer c.EVP_PKEY_free(key);
    var params = [2]c.OSSL_PARAM{
        c.OSSL_PARAM_construct_octet_string(
            c.OSSL_PKEY_PARAM_ML_DSA_SEED,
            @constCast(seed),
            seed.len,
        ),
        c.OSSL_PARAM_construct_end(),
    };
    if (c.EVP_PKEY_fromdata(ctx, &key, c.EVP_PKEY_KEYPAIR, &params) != 1 or key == null)
        return error.LibcryptoFailed;
    var len: usize = expected;
    if (c.EVP_PKEY_get_raw_public_key(key.?, out.ptr, &len) != 1 or len != expected)
        return error.LibcryptoFailed;
    return out[0..len];
}

/// FIPS 204 ML-DSA.Sign, pure mode with the empty context string. `seed` is
/// the 32-byte FIPS 204 private seed, loaded through the provider API; the
/// provider RNG hedges each signature, so the output is not deterministic.
pub fn mldsaSign(
    parameter_set: MldsaParameterSet,
    seed: *const [32]u8,
    message: []const u8,
    context: []const u8,
    out: []u8,
) MldsaSignError![]const u8 {
    errqEnter();
    defer errqExit();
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
    const ctx = c.EVP_PKEY_CTX_new_from_name(null, mldsaName(set), null) orelse
        return error.LibcryptoFailed;
    defer c.EVP_PKEY_CTX_free(ctx);
    if (c.EVP_PKEY_fromdata_init(ctx) != 1) return error.LibcryptoFailed;

    var key: ?*pkey = null;
    defer c.EVP_PKEY_free(key);
    var params = [2]c.OSSL_PARAM{
        c.OSSL_PARAM_construct_octet_string(
            c.OSSL_PKEY_PARAM_ML_DSA_SEED,
            @constCast(seed),
            seed.len,
        ),
        c.OSSL_PARAM_construct_end(),
    };
    if (c.EVP_PKEY_fromdata(ctx, &key, c.EVP_PKEY_KEYPAIR, &params) != 1 or key == null)
        return error.LibcryptoFailed;
    return digestSignOnce(key.?, message, context, out);
}

/// FIPS 204 context strings differ by family: BoringSSL and AWS-LC use
/// `set1_signature_context_string`, OpenSSL 3.x uses `set1_id`.
fn setSignatureContext(
    pctx: ?*c.EVP_PKEY_CTX,
    context: []const u8,
) error{LibcryptoFailed}!void {
    if (context.len == 0) return;
    const ctx = pctx orelse return error.LibcryptoFailed;
    if (@hasDecl(c, "EVP_PKEY_CTX_set1_signature_context_string")) {
        if (c.EVP_PKEY_CTX_set1_signature_context_string(ctx, context.ptr, context.len) != 1)
            return error.LibcryptoFailed;
    } else if (@hasDecl(c, "OSSL_SIGNATURE_PARAM_CONTEXT_STRING") and
        @hasDecl(c, "EVP_PKEY_CTX_set_params"))
    {
        var params = [2]c.OSSL_PARAM{
            c.OSSL_PARAM_construct_octet_string(
                c.OSSL_SIGNATURE_PARAM_CONTEXT_STRING,
                @constCast(context.ptr),
                context.len,
            ),
            c.OSSL_PARAM_construct_end(),
        };
        if (c.EVP_PKEY_CTX_set_params(ctx, &params) != 1)
            return error.LibcryptoFailed;
    } else {
        // `EVP_PKEY_CTX_set1_id` is the SM2 distinguishing-ID control, not the
        // FIPS 204 context. A family without the signature-context API fails
        // rather than silently binding the empty context.
        return error.LibcryptoFailed;
    }
}

/// One-shot `EVP_DigestSign` with a NULL digest: the only signing form the
/// three libcrypto families share for ML-DSA. Unguarded — the ML-DSA wrappers
/// are the outermost entry points and own the `errqEnter`/`errqExit` pair,
/// and a nested guard would drain the caller's entries on the BoringSSL-family
/// queues (#88 finding 2).
pub fn digestSignOnce(
    key: *pkey,
    message: []const u8,
    context: []const u8,
    out: []u8,
) MldsaSignError![]const u8 {
    const ctx = c.EVP_MD_CTX_new() orelse return error.LibcryptoFailed;
    defer c.EVP_MD_CTX_free(ctx);
    var pctx: ?*c.EVP_PKEY_CTX = null;
    if (c.EVP_DigestSignInit(ctx, &pctx, null, null, key) != 1)
        return error.LibcryptoFailed;
    try setSignatureContext(pctx, context);
    var len: usize = out.len;
    if (c.EVP_DigestSign(ctx, out.ptr, &len, message.ptr, message.len) != 1)
        return error.LibcryptoFailed;
    if (len != out.len) return error.LibcryptoFailed;
    return out[0..len];
}

/// One-shot `EVP_DigestVerify` with a NULL digest: the only verify form the
/// three libcrypto families share for ML-DSA. Unguarded — the ML-DSA wrappers
/// are the outermost entry points and own the `errqEnter`/`errqExit` pair,
/// and a nested guard would drain the caller's entries on the BoringSSL-family
/// queues (#88 finding 2).
pub fn digestVerifyOnce(
    key: *pkey,
    message: []const u8,
    signature: []const u8,
    context: []const u8,
) MldsaError!void {
    const ctx = c.EVP_MD_CTX_new() orelse return error.LibcryptoFailed;
    defer c.EVP_MD_CTX_free(ctx);
    var pctx: ?*c.EVP_PKEY_CTX = null;
    if (c.EVP_DigestVerifyInit(ctx, &pctx, null, null, key) != 1)
        return error.LibcryptoFailed;
    try setSignatureContext(pctx, context);
    return switch (c.EVP_DigestVerify(
        ctx,
        signature.ptr,
        signature.len,
        message.ptr,
        message.len,
    )) {
        1 => {},
        0 => error.SignatureVerificationFailed,
        else => error.LibcryptoFailed,
    };
}

pub fn freeKey(key: anytype) void {
    comptime switch (@typeInfo(@TypeOf(key))) {
        .pointer => {},
        else => @compileError("KEM freeKey takes a pointer to the handle"),
    };
    c.EVP_PKEY_free(key.*);
    key.* = undefined;
}

pub const pkey = c.EVP_PKEY;
pub const EcKey = *pkey;

pub fn freeEcKey(key: *EcKey) void {
    c.EVP_PKEY_free(key.*);
    key.* = undefined;
}

pub const x25519_pkey = *pkey;

pub fn privateKeyFromSecret(secret: *const [32]u8) Error!x25519_pkey {
    errqEnter();
    defer errqExit();
    return c.EVP_PKEY_new_raw_private_key(
        c.EVP_PKEY_X25519,
        null,
        secret,
        secret.len,
    ) orelse error.LibcryptoFailed;
}

pub fn publicKeyFromRaw(public_key: *const [32]u8) Error!x25519_pkey {
    errqEnter();
    defer errqExit();
    return c.EVP_PKEY_new_raw_public_key(
        c.EVP_PKEY_X25519,
        null,
        public_key,
        public_key.len,
    ) orelse error.LibcryptoFailed;
}

pub fn rawPublicKeyFromPrivate(key: *const x25519_pkey) Error![32]u8 {
    errqEnter();
    defer errqExit();
    var public_key: [32]u8 = undefined;
    var len: usize = public_key.len;
    if (c.EVP_PKEY_get_raw_public_key(key.*, &public_key, &len) != 1) return error.LibcryptoFailed;
    if (len != public_key.len) return error.LibcryptoFailed;
    return public_key;
}

pub fn sharedSecretDerive(
    ours: *const x25519_pkey,
    peer: *const x25519_pkey,
    out: *[32]u8,
) Error!void {
    errqEnter();
    defer errqExit();
    const ctx = c.EVP_PKEY_CTX_new(ours.*, null) orelse return error.LibcryptoFailed;
    defer c.EVP_PKEY_CTX_free(ctx);
    if (c.EVP_PKEY_derive_init(ctx) != 1) return error.LibcryptoFailed;
    if (c.EVP_PKEY_derive_set_peer(ctx, peer.*) != 1) return error.LibcryptoFailed;

    var len: usize = out.len;
    if (c.EVP_PKEY_derive(ctx, out, &len) != 1) return error.IdentityElement;
    if (len != out.len) return error.LibcryptoFailed;

    // RFC 7748 §6.1 — all-zero X25519 output is a low-order peer public key.
    var is_zero = ct.isZero(out);
    ct.declassify(&is_zero);
    if (is_zero != 0) return error.IdentityElement;
}

const EcCurveSpec = struct {
    nid: c_int,
    scalar_len: usize,
    public_len: usize,
};

const p256_spec: EcCurveSpec = .{
    .nid = c.NID_X9_62_prime256v1,
    .scalar_len = 32,
    .public_len = 65,
};

const p384_spec: EcCurveSpec = .{
    .nid = c.NID_secp384r1,
    .scalar_len = 48,
    .public_len = 97,
};

const p521_spec: EcCurveSpec = .{
    .nid = c.NID_secp521r1,
    .scalar_len = 66,
    .public_len = 133,
};

/// The scalar as a BIGNUM, range-checked to [1, n-1] (SEC 1 §3.2.1) before
/// any point math. `IdentityElement` can only mean an invalid scalar; a
/// library failure is `LibcryptoFailed` and not retryable. The caller frees it
/// with `BN_clear_free`.
fn ecScalar(group: *const c.EC_GROUP, secret: []const u8) Error!*c.BIGNUM {
    const priv = c.BN_bin2bn(secret.ptr, @intCast(secret.len), null) orelse
        return error.LibcryptoFailed;
    errdefer c.BN_clear_free(priv);
    const order = c.EC_GROUP_get0_order(group) orelse return error.LibcryptoFailed;
    if (c.BN_is_zero(priv) == 1 or c.BN_cmp(priv, order) >= 0)
        return error.IdentityElement;
    return priv;
}

/// Unguarded impl shared by `p256PrivateKeyFromSecret`, `p384PrivateKeyFromSecret`,
/// `privateKeyFromP256Scalar`, and the approved-only P-256 paths. Outermost public
/// entry points own the `errqEnter`/`errqExit` pair; a guard here would nest behind
/// theirs and drain caller entries on the flag-marking BoringSSL-family queues.
fn ecPrivateKeyFromSecretImpl(
    comptime spec: EcCurveSpec,
    secret: *const [spec.scalar_len]u8,
) Error!*pkey {
    const group = c.EC_GROUP_new_by_curve_name(spec.nid) orelse
        return error.LibcryptoFailed;
    defer c.EC_GROUP_free(group);

    const priv = try ecScalar(group, secret);
    defer c.BN_clear_free(priv);

    const public = c.EC_POINT_new(group) orelse return error.LibcryptoFailed;
    defer c.EC_POINT_free(public);
    if (c.EC_POINT_mul(group, public, priv, null, null, null) != 1)
        return error.LibcryptoFailed;

    const ec = c.EC_KEY_new_by_curve_name(spec.nid) orelse
        return error.LibcryptoFailed;
    errdefer c.EC_KEY_free(ec);
    // The scalar is already range-checked, so these three can only fail on
    // the library side (they allocate internally) — never a retry signal.
    if (c.EC_KEY_set_private_key(ec, priv) != 1) return error.LibcryptoFailed;
    if (c.EC_KEY_set_public_key(ec, public) != 1) return error.LibcryptoFailed;
    if (c.EC_KEY_check_key(ec) != 1) return error.LibcryptoFailed;

    const key = c.EVP_PKEY_new() orelse return error.LibcryptoFailed;
    errdefer c.EVP_PKEY_free(key);
    if (c.EVP_PKEY_assign_EC_KEY(key, ec) != 1) return error.LibcryptoFailed;
    return key;
}

fn ecPublicKeyFromRawImpl(
    comptime spec: EcCurveSpec,
    public_key: *const [spec.public_len]u8,
) Error!*pkey {
    if (public_key[0] != 0x04) return error.IdentityElement;

    var ec: ?*c.EC_KEY = c.EC_KEY_new_by_curve_name(spec.nid) orelse
        return error.LibcryptoFailed;
    errdefer c.EC_KEY_free(ec);

    var ptr: ?[*]const u8 = public_key;
    if (c.o2i_ECPublicKey(&ec, &ptr, public_key.len) == null)
        return error.IdentityElement;
    if (c.EC_KEY_check_key(ec) != 1) return error.IdentityElement;

    const key = c.EVP_PKEY_new() orelse return error.LibcryptoFailed;
    errdefer c.EVP_PKEY_free(key);
    if (c.EVP_PKEY_assign_EC_KEY(key, ec) != 1) return error.LibcryptoFailed;
    return key;
}

fn ecRawPublicKeyFromPrivateImpl(
    comptime spec: EcCurveSpec,
    key: *pkey,
) Error![spec.public_len]u8 {
    const ec = c.EVP_PKEY_get1_EC_KEY(key) orelse return error.LibcryptoFailed;
    defer c.EC_KEY_free(ec);

    const group = c.EC_KEY_get0_group(ec) orelse return error.LibcryptoFailed;
    const public = c.EC_KEY_get0_public_key(ec) orelse return error.LibcryptoFailed;
    var public_key: [spec.public_len]u8 = undefined;
    const len = c.EC_POINT_point2oct(
        group,
        public,
        c.POINT_CONVERSION_UNCOMPRESSED,
        &public_key,
        public_key.len,
        null,
    );
    if (len != spec.public_len) return error.LibcryptoFailed;
    if (public_key[0] != 0x04) return error.LibcryptoFailed;
    return public_key;
}

fn ecSharedSecretDeriveImpl(
    comptime spec: EcCurveSpec,
    ours: *pkey,
    peer: *pkey,
    out: *[spec.scalar_len]u8,
) Error!void {
    const ctx = c.EVP_PKEY_CTX_new(ours, null) orelse return error.LibcryptoFailed;
    defer c.EVP_PKEY_CTX_free(ctx);
    if (c.EVP_PKEY_derive_init(ctx) != 1) return error.LibcryptoFailed;
    if (c.EVP_PKEY_derive_set_peer(ctx, peer) != 1) return error.IdentityElement;

    var len: usize = out.len;
    if (c.EVP_PKEY_derive(ctx, out, &len) != 1) return error.IdentityElement;
    if (len != out.len) return error.LibcryptoFailed;
}

/// Unguarded P-256 scalar key constructor for `openssl_sign.zig` (which owns
/// its own outermost `errqEnter`/`errqExit` guard).
pub fn p256PrivateKeyFromSecretUnguarded(secret: *const [32]u8) Error!*pkey {
    return ecPrivateKeyFromSecretImpl(p256_spec, secret);
}

pub fn p256PrivateKeyFromSecret(secret: *const [32]u8) Error!*pkey {
    errqEnter();
    defer errqExit();
    return ecPrivateKeyFromSecretImpl(p256_spec, secret);
}

/// The SEC1 uncompressed public point of a scalar: one fixed-base
/// multiplication, no EC_KEY, no check. `EC_KEY_check_key` on a private key
/// recomputes priv·G against the stored point, and here the stored point is
/// that very product. Approved-only builds keep the checked construction:
/// there the recomputation is the pairwise-consistency test.
pub fn p256PublicFromSecret(secret: *const [32]u8) Error![65]u8 {
    errqEnter();
    defer errqExit();
    if (build_options.crypto_approved_only) {
        const key = try ecPrivateKeyFromSecretImpl(p256_spec, secret);
        defer c.EVP_PKEY_free(key);
        return ecRawPublicKeyFromPrivateImpl(p256_spec, key);
    }
    const group = c.EC_GROUP_new_by_curve_name(p256_spec.nid) orelse
        return error.LibcryptoFailed;
    defer c.EC_GROUP_free(group);
    const priv = try ecScalar(group, secret);
    defer c.BN_clear_free(priv);
    const public = c.EC_POINT_new(group) orelse return error.LibcryptoFailed;
    defer c.EC_POINT_free(public);
    if (c.EC_POINT_mul(group, public, priv, null, null, null) != 1)
        return error.LibcryptoFailed;
    var out: [65]u8 = undefined;
    const form = c.POINT_CONVERSION_UNCOMPRESSED;
    const len = c.EC_POINT_point2oct(group, public, form, &out, out.len, null);
    if (len != out.len or out[0] != 0x04) return error.LibcryptoFailed;
    return out;
}

/// A private key for ECDH alone: the range-checked scalar and no public point.
/// ECDH reads only our scalar and the peer's point, so building our point here
/// would cost a fixed-base multiplication and its check a second. Approved-only
/// builds keep the checked construction.
pub fn p256EcdhKeyFromSecret(secret: *const [32]u8) Error!*pkey {
    errqEnter();
    defer errqExit();
    if (build_options.crypto_approved_only) return ecPrivateKeyFromSecretImpl(p256_spec, secret);
    const group = c.EC_GROUP_new_by_curve_name(p256_spec.nid) orelse
        return error.LibcryptoFailed;
    defer c.EC_GROUP_free(group);
    const priv = try ecScalar(group, secret);
    defer c.BN_clear_free(priv);
    const ec = c.EC_KEY_new_by_curve_name(p256_spec.nid) orelse
        return error.LibcryptoFailed;
    errdefer c.EC_KEY_free(ec);
    // The scalar is range-checked, so this can fail only on the library side.
    if (c.EC_KEY_set_private_key(ec, priv) != 1) return error.LibcryptoFailed;
    const key = c.EVP_PKEY_new() orelse return error.LibcryptoFailed;
    errdefer c.EVP_PKEY_free(key);
    if (c.EVP_PKEY_assign_EC_KEY(key, ec) != 1) return error.LibcryptoFailed;
    return key;
}

pub fn p256PublicKeyFromRaw(public_key: *const [65]u8) Error!*pkey {
    errqEnter();
    defer errqExit();
    return ecPublicKeyFromRawImpl(p256_spec, public_key);
}

pub fn p256RawPublicKeyFromPrivate(key: *pkey) Error![65]u8 {
    errqEnter();
    defer errqExit();
    return ecRawPublicKeyFromPrivateImpl(p256_spec, key);
}

pub fn p256SharedSecretDerive(ours: *pkey, peer: *pkey, out: *[32]u8) Error!void {
    errqEnter();
    defer errqExit();
    return ecSharedSecretDeriveImpl(p256_spec, ours, peer, out);
}

/// Unguarded P-384 private-key builder for outermost wrappers in `openssl_sign`.
pub fn p384PrivateKeyFromSecretUnguarded(secret: *const [48]u8) Error!*pkey {
    return ecPrivateKeyFromSecretImpl(p384_spec, secret);
}

// RFC 8446 §4.2.8.2 — secp384r1 (P-384) ECDHE. The uncompressed public key is
// 0x04 || X(48) || Y(48) = 97 bytes; the shared secret is the 48-byte
// x-coordinate.
pub fn p384PrivateKeyFromSecret(secret: *const [48]u8) Error!*pkey {
    errqEnter();
    defer errqExit();
    return ecPrivateKeyFromSecretImpl(p384_spec, secret);
}

pub fn p384PublicKeyFromRaw(public_key: *const [97]u8) Error!*pkey {
    errqEnter();
    defer errqExit();
    return ecPublicKeyFromRawImpl(p384_spec, public_key);
}

pub fn p384RawPublicKeyFromPrivate(key: *pkey) Error![97]u8 {
    errqEnter();
    defer errqExit();
    return ecRawPublicKeyFromPrivateImpl(p384_spec, key);
}

pub fn p384SharedSecretDerive(ours: *pkey, peer: *pkey, out: *[48]u8) Error!void {
    errqEnter();
    defer errqExit();
    return ecSharedSecretDeriveImpl(p384_spec, ours, peer, out);
}

/// Unguarded P-521 private-key builder for outermost wrappers in `openssl_sign`.
pub fn p521PrivateKeyFromSecretUnguarded(secret: *const [66]u8) Error!*pkey {
    return ecPrivateKeyFromSecretImpl(p521_spec, secret);
}

pub fn p521PrivateKeyFromSecret(secret: *const [66]u8) Error!*pkey {
    errqEnter();
    defer errqExit();
    return ecPrivateKeyFromSecretImpl(p521_spec, secret);
}

pub fn p521PublicKeyFromRaw(public_key: *const [133]u8) Error!*pkey {
    errqEnter();
    defer errqExit();
    return ecPublicKeyFromRawImpl(p521_spec, public_key);
}

pub fn p521RawPublicKeyFromPrivate(key: *pkey) Error![133]u8 {
    errqEnter();
    defer errqExit();
    return ecRawPublicKeyFromPrivateImpl(p521_spec, key);
}

pub fn p521SharedSecretDerive(ours: *pkey, peer: *pkey, out: *[66]u8) Error!void {
    errqEnter();
    defer errqExit();
    return ecSharedSecretDeriveImpl(p521_spec, ours, peer, out);
}

pub fn x25519FreeKey(key: *x25519_pkey) void {
    c.EVP_PKEY_free(key.*);
    key.* = undefined;
}

pub const AeadError = error{
    AuthenticationFailed,
    AeadSetupFailed,
    AeadEncryptFailed,
};

/// One unidirectional encrypt handle: a single `EVP_CIPHER_CTX` configured
/// with the cipher, key, and AEAD IV length. Unidirectional traffic keys
/// (TLS 1.3, QUIC) never need the decrypt half.
pub const AeadEncryptContext = struct {
    ctx: *c.EVP_CIPHER_CTX,
};

/// One unidirectional decrypt handle: a single `EVP_CIPHER_CTX` configured
/// with the cipher, key, and AEAD IV length.
pub const AeadDecryptContext = struct {
    ctx: *c.EVP_CIPHER_CTX,
};

/// Bidirectional handle composed from the two directional halves. Both
/// directions share every OpenSSL call path with the directional contexts.
pub const AeadContext = struct {
    enc: AeadEncryptContext,
    dec: AeadDecryptContext,
};

pub const aead_tag_len = 16;
pub const aead_nonce_len = 12;

fn aeadCipher(suite: AeadAlgorithm) *const c.EVP_CIPHER {
    return switch (suite) {
        .aes_128_gcm => c.EVP_aes_128_gcm(),
        .aes_256_gcm => c.EVP_aes_256_gcm(),
        .chacha20_poly1305 => c.EVP_chacha20_poly1305(),
    } orelse unreachable;
}

fn aeadCipherForKey(suite: AeadAlgorithm, key_bytes: []const u8) AeadError!*const c.EVP_CIPHER {
    const cipher = aeadCipher(suite);
    const key_len: usize = @intCast(c.EVP_CIPHER_key_length(cipher));
    if (key_bytes.len != key_len) return error.AeadSetupFailed;
    return cipher;
}

// The init and operation helpers below are unguarded: each public wrapper is
// an outermost entry point and owns the `errqEnter`/`errqExit` pair, so a
// nested mark/pop must not appear here (see the hygiene notes above).
fn aeadEncryptInitImpl(
    ctx: *AeadEncryptContext,
    suite: AeadAlgorithm,
    key_bytes: []const u8,
) AeadError!void {
    const cipher = try aeadCipherForKey(suite, key_bytes);
    const enc = c.EVP_CIPHER_CTX_new() orelse return error.AeadSetupFailed;
    errdefer c.EVP_CIPHER_CTX_free(enc);
    if (c.EVP_EncryptInit_ex(enc, cipher, null, null, null) != 1)
        return error.AeadSetupFailed;
    if (c.EVP_CIPHER_CTX_ctrl(enc, c.EVP_CTRL_AEAD_SET_IVLEN, aead_nonce_len, null) != 1)
        return error.AeadSetupFailed;
    if (c.EVP_EncryptInit_ex(enc, null, null, key_bytes.ptr, null) != 1)
        return error.AeadSetupFailed;
    ctx.* = .{ .ctx = enc };
}

fn aeadDecryptInitImpl(
    ctx: *AeadDecryptContext,
    suite: AeadAlgorithm,
    key_bytes: []const u8,
) AeadError!void {
    const cipher = try aeadCipherForKey(suite, key_bytes);
    const dec = c.EVP_CIPHER_CTX_new() orelse return error.AeadSetupFailed;
    errdefer c.EVP_CIPHER_CTX_free(dec);
    if (c.EVP_DecryptInit_ex(dec, cipher, null, null, null) != 1)
        return error.AeadSetupFailed;
    if (c.EVP_CIPHER_CTX_ctrl(dec, c.EVP_CTRL_AEAD_SET_IVLEN, aead_nonce_len, null) != 1)
        return error.AeadSetupFailed;
    if (c.EVP_DecryptInit_ex(dec, null, null, key_bytes.ptr, null) != 1)
        return error.AeadSetupFailed;
    ctx.* = .{ .ctx = dec };
}

fn aeadEncryptImpl(
    ctx: *AeadEncryptContext,
    ciphertext: []u8,
    tag: *[aead_tag_len]u8,
    plaintext: []const u8,
    ad: []const u8,
    npub: *const [aead_nonce_len]u8,
) AeadError!void {
    var len: c_int = 0;
    var out_len: c_int = 0;
    if (c.EVP_EncryptInit_ex(ctx.ctx, null, null, null, npub) != 1)
        return error.AeadEncryptFailed;
    if (c.EVP_EncryptUpdate(ctx.ctx, null, &len, ad.ptr, @intCast(ad.len)) != 1)
        return error.AeadEncryptFailed;
    if (c.EVP_EncryptUpdate(
        ctx.ctx,
        ciphertext.ptr,
        &len,
        plaintext.ptr,
        @intCast(plaintext.len),
    ) != 1) return error.AeadEncryptFailed;
    out_len += len;
    if (c.EVP_EncryptFinal_ex(
        ctx.ctx,
        ciphertext.ptr + @as(usize, @intCast(out_len)),
        &len,
    ) != 1) return error.AeadEncryptFailed;
    if (c.EVP_CIPHER_CTX_ctrl(ctx.ctx, c.EVP_CTRL_AEAD_GET_TAG, aead_tag_len, tag) != 1)
        return error.AeadEncryptFailed;
}

fn aeadDecryptImpl(
    ctx: *AeadDecryptContext,
    plaintext: []u8,
    ciphertext: []const u8,
    tag: *const [aead_tag_len]u8,
    ad: []const u8,
    npub: *const [aead_nonce_len]u8,
) AeadError!void {
    // EVP_DecryptUpdate writes unauthenticated plaintext before the tag check.
    errdefer std.crypto.secureZero(u8, plaintext);
    var len: c_int = 0;
    var out_len: c_int = 0;
    if (c.EVP_DecryptInit_ex(ctx.ctx, null, null, null, npub) != 1)
        return error.AuthenticationFailed;
    if (c.EVP_DecryptUpdate(ctx.ctx, null, &len, ad.ptr, @intCast(ad.len)) != 1)
        return error.AuthenticationFailed;
    if (c.EVP_DecryptUpdate(
        ctx.ctx,
        plaintext.ptr,
        &len,
        ciphertext.ptr,
        @intCast(ciphertext.len),
    ) != 1) return error.AuthenticationFailed;
    out_len += len;
    if (c.EVP_CIPHER_CTX_ctrl(
        ctx.ctx,
        c.EVP_CTRL_AEAD_SET_TAG,
        aead_tag_len,
        // OpenSSL's control API takes a mutable pointer, but SET_TAG reads it.
        @constCast(tag),
    ) != 1) return error.AuthenticationFailed;
    if (c.EVP_DecryptFinal_ex(
        ctx.ctx,
        plaintext.ptr + @as(usize, @intCast(out_len)),
        &len,
    ) != 1) return error.AuthenticationFailed;
}

pub fn aeadEncryptInitInto(
    ctx: *AeadEncryptContext,
    suite: AeadAlgorithm,
    key_bytes: []const u8,
) AeadError!void {
    errqEnter();
    defer errqExit();
    return aeadEncryptInitImpl(ctx, suite, key_bytes);
}

pub fn aeadEncryptInit(
    suite: AeadAlgorithm,
    key_bytes: []const u8,
) AeadError!AeadEncryptContext {
    var ctx: AeadEncryptContext = undefined;
    try aeadEncryptInitInto(&ctx, suite, key_bytes);
    return ctx;
}

pub fn aeadDecryptInitInto(
    ctx: *AeadDecryptContext,
    suite: AeadAlgorithm,
    key_bytes: []const u8,
) AeadError!void {
    errqEnter();
    defer errqExit();
    return aeadDecryptInitImpl(ctx, suite, key_bytes);
}

pub fn aeadDecryptInit(
    suite: AeadAlgorithm,
    key_bytes: []const u8,
) AeadError!AeadDecryptContext {
    var ctx: AeadDecryptContext = undefined;
    try aeadDecryptInitInto(&ctx, suite, key_bytes);
    return ctx;
}

pub fn aeadInitInto(ctx: *AeadContext, suite: AeadAlgorithm, key_bytes: []const u8) AeadError!void {
    errqEnter();
    defer errqExit();
    try aeadEncryptInitImpl(&ctx.enc, suite, key_bytes);
    errdefer aeadEncryptDeinit(&ctx.enc);
    try aeadDecryptInitImpl(&ctx.dec, suite, key_bytes);
}

pub fn aeadInit(suite: AeadAlgorithm, key_bytes: []const u8) AeadError!AeadContext {
    var ctx: AeadContext = undefined;
    try aeadInitInto(&ctx, suite, key_bytes);
    return ctx;
}

// The backend boundary rejects slices that cannot satisfy the cipher's
// implicit fixed-size key read.
test "OpenSSL AEAD initialization rejects wrong key length" {
    if (comptime c_openssl.family != .boringssl) {
        const testing = std.testing;
        const wrong_key: [1]u8 = @splat(0);
        var ctx = aeadInit(.aes_256_gcm, &wrong_key) catch |err| {
            try testing.expect(err == error.AeadSetupFailed);
            return;
        };
        defer aeadDeinit(&ctx);
        return error.TestUnexpectedResult;
    } else return error.SkipZigTest;
}

pub fn aeadEncryptDeinit(ctx: *AeadEncryptContext) void {
    c.EVP_CIPHER_CTX_free(ctx.ctx);
    ctx.* = undefined;
}

pub fn aeadDecryptDeinit(ctx: *AeadDecryptContext) void {
    c.EVP_CIPHER_CTX_free(ctx.ctx);
    ctx.* = undefined;
}

pub fn aeadDeinit(ctx: *AeadContext) void {
    aeadEncryptDeinit(&ctx.enc);
    aeadDecryptDeinit(&ctx.dec);
    ctx.* = undefined;
}

pub fn aeadEncrypt(
    ctx: *AeadContext,
    ciphertext: []u8,
    tag: *[aead_tag_len]u8,
    plaintext: []const u8,
    ad: []const u8,
    npub: *const [aead_nonce_len]u8,
) AeadError!void {
    errqEnter();
    defer errqExit();
    return aeadEncryptImpl(&ctx.enc, ciphertext, tag, plaintext, ad, npub);
}

fn aeadEncrypt2Impl(
    ctx: *AeadEncryptContext,
    ciphertext: []u8,
    tag: *[aead_tag_len]u8,
    head: []const u8,
    body: []const u8,
    ad: []const u8,
    npub: *const [aead_nonce_len]u8,
) AeadError!void {
    var len: c_int = 0;
    var out_len: usize = 0;
    if (c.EVP_EncryptInit_ex(ctx.ctx, null, null, null, npub) != 1)
        return error.AeadEncryptFailed;
    if (ad.len > 0 and
        c.EVP_EncryptUpdate(ctx.ctx, null, &len, ad.ptr, @intCast(ad.len)) != 1)
        return error.AeadEncryptFailed;
    if (head.len > 0) {
        if (c.EVP_EncryptUpdate(
            ctx.ctx,
            ciphertext.ptr,
            &len,
            head.ptr,
            @intCast(head.len),
        ) != 1) return error.AeadEncryptFailed;
        out_len += @intCast(len);
    }
    if (body.len > 0) {
        if (c.EVP_EncryptUpdate(
            ctx.ctx,
            ciphertext.ptr + out_len,
            &len,
            body.ptr,
            @intCast(body.len),
        ) != 1) return error.AeadEncryptFailed;
        out_len += @intCast(len);
    }
    if (c.EVP_EncryptFinal_ex(ctx.ctx, ciphertext.ptr + out_len, &len) != 1)
        return error.AeadEncryptFailed;
    if (c.EVP_CIPHER_CTX_ctrl(ctx.ctx, c.EVP_CTRL_AEAD_GET_TAG, aead_tag_len, tag) != 1)
        return error.AeadEncryptFailed;
}

pub fn aeadEncrypt2(
    ctx: *AeadContext,
    ciphertext: []u8,
    tag: *[aead_tag_len]u8,
    head: []const u8,
    body: []const u8,
    ad: []const u8,
    npub: *const [aead_nonce_len]u8,
) AeadError!void {
    errqEnter();
    defer errqExit();
    return aeadEncrypt2Impl(&ctx.enc, ciphertext, tag, head, body, ad, npub);
}

pub fn aeadEncryptOnly(
    ctx: *AeadEncryptContext,
    ciphertext: []u8,
    tag: *[aead_tag_len]u8,
    plaintext: []const u8,
    ad: []const u8,
    npub: *const [aead_nonce_len]u8,
) AeadError!void {
    errqEnter();
    defer errqExit();
    return aeadEncryptImpl(ctx, ciphertext, tag, plaintext, ad, npub);
}

pub fn aeadEncryptOnly2(
    ctx: *AeadEncryptContext,
    ciphertext: []u8,
    tag: *[aead_tag_len]u8,
    head: []const u8,
    body: []const u8,
    ad: []const u8,
    npub: *const [aead_nonce_len]u8,
) AeadError!void {
    errqEnter();
    defer errqExit();
    return aeadEncrypt2Impl(ctx, ciphertext, tag, head, body, ad, npub);
}

pub fn aeadDecrypt(
    ctx: *AeadContext,
    plaintext: []u8,
    ciphertext: []const u8,
    tag: *const [aead_tag_len]u8,
    ad: []const u8,
    npub: *const [aead_nonce_len]u8,
) AeadError!void {
    errqEnter();
    defer errqExit();
    return aeadDecryptImpl(&ctx.dec, plaintext, ciphertext, tag, ad, npub);
}

pub fn aeadDecryptOnly(
    ctx: *AeadDecryptContext,
    plaintext: []u8,
    ciphertext: []const u8,
    tag: *const [aead_tag_len]u8,
    ad: []const u8,
    npub: *const [aead_nonce_len]u8,
) AeadError!void {
    errqEnter();
    defer errqExit();
    return aeadDecryptImpl(ctx, plaintext, ciphertext, tag, ad, npub);
}

pub const SignatureError = sign_impl.SignatureError;
pub const SignError = sign_impl.SignError;
pub const NonceMode = sign_impl.NonceMode;
pub const KeySchemeError = sign_impl.KeySchemeError;
pub const privateKeyFromDer = sign_impl.privateKeyFromDer;
pub const privateKeyFromPem = sign_impl.privateKeyFromPem;
pub const privateKeyFromPemWithPassword = sign_impl.privateKeyFromPemWithPassword;
pub const publicKeyFromSpkiDer = sign_impl.publicKeyFromSpkiDer;
pub const publicKeyFromPem = sign_impl.publicKeyFromPem;
pub const keyScheme = sign_impl.keyScheme;
pub const privateKeyPairsWithCertificate = sign_impl.privateKeyPairsWithCertificate;
pub const privateKeyFromP256Scalar = sign_impl.privateKeyFromP256Scalar;
pub const privateKeyFromP384Scalar = sign_impl.privateKeyFromP384Scalar;
pub const privateKeyFromP521Scalar = sign_impl.privateKeyFromP521Scalar;
pub const privateKeyFromEd25519Seed = sign_impl.privateKeyFromEd25519Seed;
pub const publicKeyFromEd25519Raw = sign_impl.publicKeyFromEd25519Raw;
pub const ed25519RawPublicKeyFromPrivate = sign_impl.ed25519RawPublicKeyFromPrivate;
pub const signatureSign = sign_impl.signatureSign;
pub const signatureVerify = sign_impl.signatureVerify;
