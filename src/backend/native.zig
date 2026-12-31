//! Pure-Zig crypto primitives for the default native backend.
//!
//! The native backend is the production target. Its evidence and open limits
//! are recorded in PRODUCTION_READINESS.md. Legacy encrypted PEM remains
//! unsupported; PBES2 PKCS#8 is supported.

const std = @import("std");
const crypto = std.crypto;
const assert = std.debug.assert;
const print = std.debug.print;
const mem = std.mem;
const testing = std.testing;
const builtin = @import("builtin");

const stdx = @import("stdx");
const ct = stdx.ct;

const aes_gcm_armv8 = @import("../aes_gcm_armv8.zig");
const aes_gcm = @import("../aes_gcm_native.zig");
const aes_gcm_x86_64 = @import("../aes_gcm_x86_64.zig");
const chacha20_poly1305 = @import("../chacha20_poly1305_native.zig");
const ecdsa = @import("../ecdsa.zig");
const ed25519_native = @import("../ed25519.zig");
const entropy = @import("../entropy.zig");
const fastp = @import("../fastp.zig");
const fastpq = @import("../fastpq.zig");
const mldsa_native = @import("../mldsa_native.zig");
const MldsaParameterSet = @import("../mldsa_parameters.zig").ParameterSet;
const mlkem_keccak = @import("../mlkem_keccak.zig");
const mlkem_native = @import("../mlkem_native.zig");
const ParameterSet = @import("../mlkem_parameters.zig").ParameterSet;
const p256_nistz = @import("../p256_nistz.zig");
const p521 = @import("../p521.zig");
const rsa = @import("../rsa.zig");
const scrypt_params = @import("../scrypt_params.zig");
const sha2_native = @import("../sha2_native.zig");
const AeadAlgorithm = @import("../types.zig").AeadAlgorithm;
const CurveId = @import("../types.zig").CurveId;
const SignatureAlgorithm = @import("../types.zig").SignatureAlgorithm;
const x25519_s2n = @import("../x25519_s2n_bignum.zig");
const key_loader = @import("native_key_loader.zig");

const MlKem768 = if (mlkem_keccak.compiled)
    mlkem_native.nist.MLKem768
else
    crypto.kem.ml_kem.MLKem768;
const MlKem1024 = if (mlkem_keccak.compiled)
    mlkem_native.nist.MLKem1024
else
    crypto.kem.ml_kem.MLKem1024;
const P256 = crypto.ecc.P256;
const P384 = crypto.ecc.P384;

pub fn supportsAlg(algorithm: AeadAlgorithm) bool {
    _ = algorithm;
    return true;
}

pub fn supportsCurve(curve: CurveId) bool {
    return switch (curve) {
        .p521 => fastp.compiled,
        else => true,
    };
}

pub fn supportsScheme(scheme: SignatureAlgorithm) bool {
    return switch (scheme) {
        .ecdsa_p256_sha256,
        .ecdsa_p384_sha384,
        .rsa_pss_sha256,
        .rsa_pss_sha384,
        .rsa_pss_sha512,
        .ed25519,
        => true,
        .ecdsa_p521_sha512 => fastp.compiled,
    };
}

pub fn supportsParameterSet(parameter_set: ParameterSet) bool {
    return switch (parameter_set) {
        .mlkem768, .mlkem1024 => true,
    };
}

pub const sha2 = struct {
    pub const Sha224 = crypto.hash.sha2.Sha224;
    pub const Sha256 = sha2_native.Sha256;
    pub const Sha384 = sha2_native.Sha384;
    pub const Sha512 = sha2_native.Sha512;
    pub const Sha256T192 = crypto.hash.sha2.Sha256T192;
    pub const Sha512T224 = crypto.hash.sha2.Sha512T224;
    pub const Sha512T256 = crypto.hash.sha2.Sha512T256;
    // ziglint-ignore: Z006 — preserve the std.crypto.hash.sha2 name.
    pub const Sha512_224 = crypto.hash.sha2.Sha512_224;
    // ziglint-ignore: Z006 — preserve the std.crypto.hash.sha2 name.
    pub const Sha512_256 = crypto.hash.sha2.Sha512_256;
};
const Sha256 = sha2.Sha256;
const Sha384 = sha2.Sha384;
const Sha512 = sha2.Sha512;

pub const Error = error{ IdentityElement, LibcryptoFailed };
pub const KemError = Error || error{UnsupportedPrimitive};

/// Allocates through the caller's allocator and zeroes every block before it
/// returns to the parent. std's scrypt frees its 256 MiB scratch and the
/// intermediate `dk` without wiping them.
const WipeAllocator = struct {
    child: mem.Allocator,

    const vtable: mem.Allocator.VTable = .{
        .alloc = alloc,
        .resize = resize,
        .remap = remap,
        .free = free,
    };

    fn allocator(self: *WipeAllocator) mem.Allocator {
        return .{ .ptr = self, .vtable = &vtable };
    }

    fn alloc(ctx: *anyopaque, len: usize, alignment: mem.Alignment, ret_addr: usize) ?[*]u8 {
        const self: *WipeAllocator = @ptrCast(@alignCast(ctx));
        return self.child.rawAlloc(len, alignment, ret_addr);
    }

    // Wiping after the child has shrunk or remapped memory touches memory the
    // child owns again. Decline both so the allocator falls back to allocating
    // a copy and freeing the old buffer through `free`, which wipes first.
    fn resize(
        _: *anyopaque,
        _: []u8,
        _: mem.Alignment,
        _: usize,
        _: usize,
    ) bool {
        return false;
    }

    fn remap(
        _: *anyopaque,
        _: []u8,
        _: mem.Alignment,
        _: usize,
        _: usize,
    ) ?[*]u8 {
        return null;
    }

    fn free(
        ctx: *anyopaque,
        memory: []u8,
        alignment: mem.Alignment,
        ret_addr: usize,
    ) void {
        const self: *WipeAllocator = @ptrCast(@alignCast(ctx));
        crypto.secureZero(u8, memory);
        self.child.rawFree(memory, alignment, ret_addr);
    }
};

pub fn scryptKdf(
    allocator: mem.Allocator,
    derived_key: []u8,
    password: []const u8,
    salt: []const u8,
    params: scrypt_params.Params,
) scrypt_params.Error!void {
    var wiping: WipeAllocator = .{ .child = allocator };
    crypto.pwhash.scrypt.kdf(
        wiping.allocator(),
        derived_key,
        password,
        salt,
        .{
            .ln = @intCast(params.log2_n),
            .r = @intCast(params.r),
            .p = @intCast(params.p),
        },
    ) catch |err| switch (err) {
        error.OutOfMemory => return error.OutOfMemory,
        error.OutputTooLong => return error.OutputTooLong,
        error.WeakParameters => return error.WeakParameters,
        else => unreachable,
    };
}

// X25519 handles are values, as on the BoringSSL-family backends.
pub const x25519_pkey = union(enum) {
    private: [32]u8,
    public: [32]u8,
};

pub fn privateKeyFromSecret(secret: *const [32]u8) Error!x25519_pkey {
    return .{ .private = secret.* };
}

pub fn publicKeyFromRaw(public_key: *const [32]u8) Error!x25519_pkey {
    return .{ .public = public_key.* };
}

pub fn rawPublicKeyFromPrivate(key: *const x25519_pkey) Error![32]u8 {
    assert(std.meta.activeTag(key.*) == .private);
    if (comptime x25519_s2n.compiled) {
        if (x25519_s2n.available()) return x25519_s2n.publicFromPrivate(&key.private);
    }
    return crypto.dh.X25519.recoverPublicKey(key.private);
}

pub fn sharedSecretDerive(
    ours: *const x25519_pkey,
    peer: *const x25519_pkey,
    out: *[32]u8,
) Error!void {
    assert(std.meta.activeTag(ours.*) == .private);
    assert(std.meta.activeTag(peer.*) == .public);
    if (comptime x25519_s2n.compiled) {
        if (x25519_s2n.available()) {
            return x25519_s2n.sharedSecret(out, &ours.private, &peer.public);
        }
    }
    out.* = try crypto.dh.X25519.scalarmult(ours.private, peer.public);

    // RFC 7748 §6.1 — reject all-zero output from low-order peer public keys.
    var is_zero = ct.isZero(out);
    ct.declassify(&is_zero);
    if (is_zero != 0) return error.IdentityElement;
}

pub fn x25519FreeKey(key: *x25519_pkey) void {
    switch (key.*) {
        .private => |*private| crypto.secureZero(u8, private),
        .public => {},
    }
    key.* = undefined;
}

pub const AeadError = error{
    AuthenticationFailed,
    AeadSetupFailed,
    AeadEncryptFailed,
};

const aes128_compiled = aes_gcm_armv8.compiled or aes_gcm_x86_64.compiled;
const Aes128HardwareKey = if (aes_gcm_armv8.compiled)
    aes_gcm_armv8.AesKey
else
    aes_gcm_x86_64.AesKey;

/// A precomputed AES-128 hardware key on a supported native target.
pub const Aes128EncryptContext = struct {
    key: Aes128HardwareKey,

    /// Return a hardware context, or null when the running CPU is unsupported.
    pub fn init(key: *const [16]u8) ?Aes128EncryptContext {
        var self: Aes128EncryptContext = undefined;
        return if (self.initInto(key)) self else null;
    }

    /// Initialize a hardware context and return whether one was available.
    /// Existing state is wiped before the availability check.
    pub fn initInto(self: *Aes128EncryptContext, key: *const [16]u8) bool {
        crypto.secureZero(u8, mem.asBytes(self));
        if (comptime !aes128_compiled) return false;
        if (comptime aes_gcm_armv8.compiled) {
            if (!aes_gcm_armv8.blockAvailable()) return false;
            aes_gcm_armv8.expandKeyInto(&self.key, key);
        } else {
            if (!aes_gcm_x86_64.blockAvailable()) return false;
            aes_gcm_x86_64.expandKeyInto(&self.key, key);
        }
        return true;
    }

    /// Wipe the precomputed key.
    pub fn deinit(self: *Aes128EncryptContext) void {
        crypto.secureZero(u8, mem.asBytes(self));
        self.* = undefined;
    }

    /// Encrypt one block into caller-owned storage. Input and output may alias.
    pub fn encrypt(self: *const Aes128EncryptContext, out: *[16]u8, input: *const [16]u8) void {
        if (comptime !aes128_compiled) unreachable;
        if (comptime aes_gcm_armv8.compiled) {
            aes_gcm_armv8.encryptBlock(&self.key, input, out);
        } else {
            aes_gcm_x86_64.encryptBlock(&self.key, input, out);
        }
    }
};

comptime {
    assert(@sizeOf(Aes128EncryptContext) == 244);
    assert(@alignOf(Aes128EncryptContext) == 4);
}

/// Cached AES-GCM key-dependent state on targets with a stitched kernel, or
/// `void` when neither stitched kernel is compiled in.
const AesGcmCache = if (aes_gcm_armv8.compiled)
    aes_gcm_armv8.CachedKey
else if (aes_gcm_x86_64.compiled)
    aes_gcm_x86_64.CachedKey
else
    void;

const has_aes_gcm_cache = aes_gcm_armv8.compiled or aes_gcm_x86_64.compiled;

fn aesGcmCacheAvailable() bool {
    if (comptime aes_gcm_armv8.compiled) return aes_gcm_armv8.available();
    if (comptime aes_gcm_x86_64.compiled) return aes_gcm_x86_64.available();
    return false;
}

fn aesGcmCacheInitInto(out: *AesGcmCache, secret: anytype) void {
    if (comptime aes_gcm_armv8.compiled) {
        aes_gcm_armv8.CachedKey.initInto(out, secret);
    } else if (comptime aes_gcm_x86_64.compiled) {
        aes_gcm_x86_64.CachedKey.initInto(out, secret);
    } else {
        unreachable;
    }
}

fn aesGcmCacheEncrypt(
    comptime rounds: usize,
    cached: *AesGcmCache,
    ciphertext: []u8,
    tag: *[aead_tag_len]u8,
    plaintext: []const u8,
    ad: []const u8,
    npub: [aead_nonce_len]u8,
) void {
    if (comptime aes_gcm_armv8.compiled) {
        aes_gcm_armv8.encryptCachedMut(rounds, ciphertext, tag, plaintext, ad, npub, cached);
    } else if (comptime aes_gcm_x86_64.compiled) {
        aes_gcm_x86_64.encryptCached(ciphertext, tag, plaintext, ad, npub, cached);
    } else {
        unreachable;
    }
}

fn aesGcmCacheEncrypt2(
    comptime rounds: usize,
    cached: *AesGcmCache,
    ciphertext: []u8,
    tag: *[aead_tag_len]u8,
    head: []const u8,
    body: []const u8,
    ad: []const u8,
    npub: [aead_nonce_len]u8,
) void {
    if (comptime aes_gcm_armv8.compiled) {
        aes_gcm_armv8.encrypt2CachedMut(rounds, ciphertext, tag, head, body, ad, npub, cached);
    } else if (comptime aes_gcm_x86_64.compiled) {
        aes_gcm_x86_64.encrypt2Cached(ciphertext, tag, head, body, ad, npub, cached);
    } else {
        unreachable;
    }
}

fn aesGcmCacheDecrypt(
    comptime rounds: usize,
    cached: *AesGcmCache,
    plaintext: []u8,
    ciphertext: []const u8,
    tag: *const [aead_tag_len]u8,
    ad: []const u8,
    npub: [aead_nonce_len]u8,
) AeadError!void {
    if (comptime aes_gcm_armv8.compiled) {
        return aes_gcm_armv8.decryptCachedMut(rounds, plaintext, ciphertext, tag, ad, npub, cached);
    } else if (comptime aes_gcm_x86_64.compiled) {
        return aes_gcm_x86_64.decryptCached(plaintext, ciphertext, tag.*, ad, npub, cached);
    } else {
        unreachable;
    }
}

/// One copied key or cached AES key-dependent state, and no allocation.
/// Hardware AES-GCM stores only its cached schedule and GHASH table; the
/// software AES-GCM and ChaCha20-Poly1305 arms store only the raw key.
pub const AeadContext = union(enum) {
    aes_128_gcm_cached: AesGcmCache,
    aes_256_gcm_cached: AesGcmCache,
    aes_128_gcm_soft: [16]u8,
    aes_256_gcm_soft: [32]u8,
    chacha20_poly1305: [32]u8,
};

/// Directional wrappers over the shared native context. One key and one
/// cached AES schedule serve both directions, so each wrapper is
/// layout-identical to `AeadContext`; the distinct types keep an encrypt
/// handle from being passed where a decrypt handle is required.
pub const AeadEncryptContext = struct {
    inner: AeadContext,
};

pub const AeadDecryptContext = struct {
    inner: AeadContext,
};

comptime {
    if (@sizeOf(AeadEncryptContext) != @sizeOf(AeadContext))
        @compileError("AeadEncryptContext must not add storage over AeadContext");
    if (@sizeOf(AeadDecryptContext) != @sizeOf(AeadContext))
        @compileError("AeadDecryptContext must not add storage over AeadContext");
}

pub const aead_tag_len = 16;
pub const aead_nonce_len = 12;

fn aeadKeyLen(suite: AeadAlgorithm) usize {
    return suite.keyLen();
}

pub fn aeadInitInto(ctx: *AeadContext, suite: AeadAlgorithm, key_bytes: []const u8) AeadError!void {
    const key_len = aeadKeyLen(suite);
    if (key_bytes.len != key_len) return error.AeadSetupFailed;
    crypto.secureZero(u8, mem.asBytes(ctx));
    switch (suite) {
        .aes_128_gcm => {
            const key: *const [16]u8 = @ptrCast(key_bytes.ptr);
            if (comptime has_aes_gcm_cache) {
                if (aesGcmCacheAvailable()) {
                    ctx.* = .{ .aes_128_gcm_cached = undefined };
                    aesGcmCacheInitInto(&ctx.aes_128_gcm_cached, key);
                    return;
                }
            }
            ctx.* = .{ .aes_128_gcm_soft = key.* };
        },
        .aes_256_gcm => {
            const key: *const [32]u8 = @ptrCast(key_bytes.ptr);
            if (comptime has_aes_gcm_cache) {
                if (aesGcmCacheAvailable()) {
                    ctx.* = .{ .aes_256_gcm_cached = undefined };
                    aesGcmCacheInitInto(&ctx.aes_256_gcm_cached, key);
                    return;
                }
            }
            ctx.* = .{ .aes_256_gcm_soft = key.* };
        },
        .chacha20_poly1305 => {
            const key: *const [32]u8 = @ptrCast(key_bytes.ptr);
            ctx.* = .{ .chacha20_poly1305 = key.* };
        },
    }
}

pub fn aeadInit(suite: AeadAlgorithm, key_bytes: []const u8) AeadError!AeadContext {
    var ctx: AeadContext = undefined;
    try aeadInitInto(&ctx, suite, key_bytes);
    return ctx;
}

pub fn aeadDeinit(ctx: *AeadContext) void {
    crypto.secureZero(u8, mem.asBytes(ctx));
}

pub fn aeadEncrypt(
    ctx: *AeadContext,
    ciphertext: []u8,
    tag: *[aead_tag_len]u8,
    plaintext: []const u8,
    ad: []const u8,
    npub: *const [aead_nonce_len]u8,
) AeadError!void {
    assert(ciphertext.len == plaintext.len);
    switch (ctx.*) {
        .aes_128_gcm_cached => |*cached| {
            if (comptime has_aes_gcm_cache) {
                aesGcmCacheEncrypt(10, cached, ciphertext, tag, plaintext, ad, npub.*);
                return;
            }
            unreachable;
        },
        .aes_256_gcm_cached => |*cached| {
            if (comptime has_aes_gcm_cache) {
                aesGcmCacheEncrypt(14, cached, ciphertext, tag, plaintext, ad, npub.*);
                return;
            }
            unreachable;
        },
        .aes_128_gcm_soft => |*key| @call(.never_inline, aes_gcm.Aes128Gcm.encrypt, .{
            ciphertext,
            tag,
            plaintext,
            ad,
            npub.*,
            key,
        }),
        .aes_256_gcm_soft => |*key| @call(.never_inline, aes_gcm.Aes256Gcm.encrypt, .{
            ciphertext,
            tag,
            plaintext,
            ad,
            npub.*,
            key,
        }),
        .chacha20_poly1305 => |*key| @call(.never_inline, chacha20_poly1305.encrypt, .{
            ciphertext,
            tag,
            plaintext,
            ad,
            npub.*,
            key,
        }),
    }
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
    assert(ciphertext.len == head.len + body.len);
    switch (ctx.*) {
        .aes_128_gcm_cached => |*cached| {
            if (comptime has_aes_gcm_cache) {
                aesGcmCacheEncrypt2(10, cached, ciphertext, tag, head, body, ad, npub.*);
                return;
            }
            unreachable;
        },
        .aes_256_gcm_cached => |*cached| {
            if (comptime has_aes_gcm_cache) {
                aesGcmCacheEncrypt2(14, cached, ciphertext, tag, head, body, ad, npub.*);
                return;
            }
            unreachable;
        },
        .aes_128_gcm_soft, .aes_256_gcm_soft, .chacha20_poly1305 => {
            @memcpy(ciphertext[0..head.len], head);
            @memcpy(ciphertext[head.len..], body);
            return aeadEncrypt(ctx, ciphertext, tag, ciphertext, ad, npub);
        },
    }
}

pub fn aeadDecrypt(
    ctx: *AeadContext,
    plaintext: []u8,
    ciphertext: []const u8,
    tag: *const [aead_tag_len]u8,
    ad: []const u8,
    npub: *const [aead_nonce_len]u8,
) AeadError!void {
    assert(plaintext.len == ciphertext.len);
    errdefer crypto.secureZero(u8, plaintext);
    switch (ctx.*) {
        .aes_128_gcm_cached => |*cached| {
            if (comptime has_aes_gcm_cache) {
                return aesGcmCacheDecrypt(10, cached, plaintext, ciphertext, tag, ad, npub.*);
            }
            unreachable;
        },
        .aes_256_gcm_cached => |*cached| {
            if (comptime has_aes_gcm_cache) {
                return aesGcmCacheDecrypt(14, cached, plaintext, ciphertext, tag, ad, npub.*);
            }
            unreachable;
        },
        .aes_128_gcm_soft => |*key| return @call(.never_inline, aes_gcm.Aes128Gcm.decrypt, .{
            plaintext,
            ciphertext,
            tag.*,
            ad,
            npub.*,
            key,
        }),
        .aes_256_gcm_soft => |*key| return @call(.never_inline, aes_gcm.Aes256Gcm.decrypt, .{
            plaintext,
            ciphertext,
            tag.*,
            ad,
            npub.*,
            key,
        }),
        .chacha20_poly1305 => |*key| return @call(.never_inline, chacha20_poly1305.decrypt, .{
            plaintext,
            ciphertext,
            tag.*,
            ad,
            npub.*,
            key,
        }),
    }
}

pub fn aeadEncryptInitInto(
    ctx: *AeadEncryptContext,
    suite: AeadAlgorithm,
    key_bytes: []const u8,
) AeadError!void {
    return aeadInitInto(&ctx.inner, suite, key_bytes);
}

pub fn aeadEncryptInit(
    suite: AeadAlgorithm,
    key_bytes: []const u8,
) AeadError!AeadEncryptContext {
    var ctx: AeadEncryptContext = undefined;
    try aeadEncryptInitInto(&ctx, suite, key_bytes);
    return ctx;
}

pub fn aeadEncryptDeinit(ctx: *AeadEncryptContext) void {
    aeadDeinit(&ctx.inner);
}

pub fn aeadEncryptOnly(
    ctx: *AeadEncryptContext,
    ciphertext: []u8,
    tag: *[aead_tag_len]u8,
    plaintext: []const u8,
    ad: []const u8,
    npub: *const [aead_nonce_len]u8,
) AeadError!void {
    return aeadEncrypt(&ctx.inner, ciphertext, tag, plaintext, ad, npub);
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
    return aeadEncrypt2(&ctx.inner, ciphertext, tag, head, body, ad, npub);
}

pub fn aeadDecryptInitInto(
    ctx: *AeadDecryptContext,
    suite: AeadAlgorithm,
    key_bytes: []const u8,
) AeadError!void {
    return aeadInitInto(&ctx.inner, suite, key_bytes);
}

pub fn aeadDecryptInit(
    suite: AeadAlgorithm,
    key_bytes: []const u8,
) AeadError!AeadDecryptContext {
    var ctx: AeadDecryptContext = undefined;
    try aeadDecryptInitInto(&ctx, suite, key_bytes);
    return ctx;
}

pub fn aeadDecryptDeinit(ctx: *AeadDecryptContext) void {
    aeadDeinit(&ctx.inner);
}

pub fn aeadDecryptOnly(
    ctx: *AeadDecryptContext,
    plaintext: []u8,
    ciphertext: []const u8,
    tag: *const [aead_tag_len]u8,
    ad: []const u8,
    npub: *const [aead_nonce_len]u8,
) AeadError!void {
    return aeadDecrypt(&ctx.inner, plaintext, ciphertext, tag, ad, npub);
}

/// Raw-seed Ed25519 operations. The PKCS#8 loader uses the same constructor.
pub const ed25519 = struct {
    const Ed = crypto.sign.Ed25519;

    pub const KeyPair = Ed.KeyPair;
    pub const seed_length = Ed.KeyPair.seed_length;
    pub const public_length = Ed.PublicKey.encoded_length;
    pub const signature_length = Ed.Signature.encoded_length;

    pub const GenerateError = error{IdentityElement};
    pub const SignError = error{ BufferTooShort, SigningFailed };
    pub const VerifyError = error{ InvalidEncoding, SignatureVerificationFailed };

    pub fn keyPairFromSeed(seed: *const [seed_length]u8) GenerateError!KeyPair {
        return ed25519_native.keyPairFromSeed(seed.*);
    }

    /// RFC 8032 §5.1.6 — deterministic PureEdDSA over the complete message.
    pub fn sign(key: *const KeyPair, msg: []const u8, out: []u8) ed25519.SignError![]const u8 {
        if (out.len < signature_length) return error.BufferTooShort;
        ed25519_native.sign(key, msg, out[0..signature_length]) catch return error.SigningFailed;
        return out[0..signature_length];
    }

    /// RFC 8032 §5.1.7 — verify a raw public key and a 64-byte signature.
    pub fn verify(
        public_key: *const [public_length]u8,
        msg: []const u8,
        signature: []const u8,
    ) VerifyError!void {
        if (signature.len != signature_length) return error.InvalidEncoding;
        const pk = Ed.PublicKey.fromBytes(public_key.*) catch return error.InvalidEncoding;
        const sig = Ed.Signature.fromBytes(signature[0..signature_length].*);
        sig.verify(msg, pk) catch return error.SignatureVerificationFailed;
    }
};

pub const MldsaError = error{
    InvalidEncoding,
    SignatureVerificationFailed,
    LibcryptoFailed,
};

/// FIPS 204 ML-DSA is available for all three sets. Supported targets use the
/// fastpq engine; other targets use the in-tree implementation.
pub fn mldsaSupports(parameter_set: MldsaParameterSet) bool {
    _ = parameter_set;
    return true;
}

/// FIPS 204 ML-DSA.Verify, pure mode, with the caller's context string.
/// The facade checks the lengths before this call; the checks here keep the
/// backend safe when called directly from a differential test.
pub fn mldsaVerify(
    parameter_set: MldsaParameterSet,
    public_key: []const u8,
    message: []const u8,
    signature: []const u8,
    context: []const u8,
) MldsaError!void {
    switch (parameter_set) {
        inline .mldsa44, .mldsa65, .mldsa87 => |set| {
            const M = switch (set) {
                .mldsa44 => mldsa_native.MLDSA44,
                .mldsa65 => mldsa_native.MLDSA65,
                .mldsa87 => mldsa_native.MLDSA87,
            };
            if (public_key.len != M.public_key_length or
                signature.len != M.signature_length)
                return error.InvalidEncoding;
            if (comptime fastpq.compiled) {
                if (!fastpq.mldsaVerify(set, public_key, signature, message, context))
                    return error.SignatureVerificationFailed;
                return;
            }

            // FIPS 204 §5.5 — a signature whose encoded z or hint is invalid
            // is a verification failure, not a backend fault.
            M.verifyWithContext(
                public_key[0..M.public_key_length],
                message,
                signature[0..M.signature_length],
                context,
            ) catch return error.SignatureVerificationFailed;
        },
    }
}

pub const MldsaSignError = error{
    BufferTooShort,
    LibcryptoFailed,
};

/// Supported targets sign with fastpq; other targets use the in-tree signer.
pub fn mldsaSignSupports(parameter_set: MldsaParameterSet) bool {
    _ = parameter_set;
    return true;
}

pub fn mldsaPublicFromSeed(
    parameter_set: MldsaParameterSet,
    seed: *const [32]u8,
    out: []u8,
) MldsaSignError![]const u8 {
    switch (parameter_set) {
        inline .mldsa44, .mldsa65, .mldsa87 => |set| {
            const M = switch (set) {
                .mldsa44 => mldsa_native.MLDSA44,
                .mldsa65 => mldsa_native.MLDSA65,
                .mldsa87 => mldsa_native.MLDSA87,
            };
            if (out.len < M.public_key_length) return error.BufferTooShort;
            if (comptime fastpq.compiled) {
                var pk: [M.public_key_length]u8 = undefined;
                var sk: [fastpq.mldsaSecretKeyLength(set)]u8 = undefined;
                defer crypto.secureZero(u8, &sk);
                if (!fastpq.mldsaKeygen(set, seed, &pk, &sk))
                    return error.LibcryptoFailed;
                @memcpy(out[0..M.public_key_length], &pk);
                return out[0..M.public_key_length];
            }
            M.publicKeyFromSeedInto(seed, out[0..M.public_key_length]);
            return out[0..M.public_key_length];
        },
    }
}

/// FIPS 204 ML-DSA.Sign, pure mode, with the caller's context string. `seed`
/// is the 32-byte FIPS 204 private seed. Every backend hedges: the libcrypto
/// provider draws its own randomness, and native draws 32 bytes from the
/// entropy seam. Signatures are interoperable but not byte-identical across
/// calls or backends.
pub fn mldsaSign(
    parameter_set: MldsaParameterSet,
    seed: *const [32]u8,
    message: []const u8,
    context: []const u8,
    out: []u8,
) MldsaSignError![]const u8 {
    switch (parameter_set) {
        inline .mldsa44, .mldsa65, .mldsa87 => |set| {
            const M = switch (set) {
                .mldsa44 => mldsa_native.MLDSA44,
                .mldsa65 => mldsa_native.MLDSA65,
                .mldsa87 => mldsa_native.MLDSA87,
            };
            if (out.len < M.signature_length) return error.BufferTooShort;
            if (comptime fastpq.compiled) {
                var pk: [M.public_key_length]u8 = undefined;
                var sk: [fastpq.mldsaSecretKeyLength(set)]u8 = undefined;
                defer crypto.secureZero(u8, &sk);
                defer crypto.secureZero(u8, &pk);
                if (!fastpq.mldsaKeygen(set, seed, &pk, &sk))
                    return error.LibcryptoFailed;
                var rnd: [32]u8 = undefined;
                defer crypto.secureZero(u8, &rnd);
                entropy.fill(&rnd);
                if (!fastpq.mldsaSign(set, &sk, message, context, &rnd, out[0..M.signature_length]))
                    return error.LibcryptoFailed;
                return out[0..M.signature_length];
            }

            var noise: [M.noise_length]u8 = undefined;
            defer crypto.secureZero(u8, &noise);
            entropy.fill(&noise);
            M.signWithContext(
                seed,
                message,
                context,
                noise,
                out[0..M.signature_length],
            ) catch return error.LibcryptoFailed;
            return out[0..M.signature_length];
        },
    }
}

/// Inline keys keep native construction allocation-free. Libcrypto backends
/// use a pointer at the same facade boundary.
pub const pkey = union(enum) {
    p256_private: [32]u8,
    p256_public: [65]u8,
    p384_private: [48]u8,
    p384_public: [97]u8,
    p521_private: [66]u8,
    p521_public: [133]u8,
    ed25519_private: ed25519.KeyPair,
    ed25519_public: [ed25519.public_length]u8,
    rsa_private: rsa.PrivateKey,
    rsa_public: rsa.PublicKey,
};
pub const EcKey = pkey;

// The native KEM handle keeps the 64-byte FIPS 203 seed (`d || z`) and the
// parameter set, not the expanded key pair: 65 bytes of caller-owned state.
// Public-key derivation and decapsulation expand the seed on demand, keeping
// the expanded key pair temporary and zeroed on return. std.crypto.kem.hybrid
// implements C2PRI, not RFC 10024 concatenation, so hybrid_kex.zig remains the
// owner of the TLS construction.
pub const KemKey = struct {
    parameter_set: ParameterSet,
    seed: [ParameterSet.seed_len]u8,
};
pub const KemPeerKey = union(enum) {
    mlkem768: MlKem768.PublicKey,
    mlkem1024: MlKem1024.PublicKey,
};

// Native KEM handles own inline key material. Take the handle by pointer so
// the caller's copy is the one that gets wiped.
pub fn freeKey(key: anytype) void {
    comptime switch (@typeInfo(@TypeOf(key))) {
        .pointer => {},
        else => @compileError("native KEM freeKey takes a pointer to the handle"),
    };
    crypto.secureZero(u8, mem.asBytes(key));
    key.* = undefined;
}

pub fn freeEcKey(key: *EcKey) void {
    crypto.secureZero(u8, mem.asBytes(key));
    key.* = undefined;
}

/// SEC 1 §3.2.1 — reject zero and every scalar outside [1, n - 1]. Reads the
/// caller's bytes through the pointer without a by-value copy of the scalar.
fn validateSecret(comptime Curve: type, secret: anytype) Error!void {
    const scalar_length = Curve.scalar.encoded_length;
    const order_be = comptime blk: {
        var bytes: [scalar_length]u8 = undefined;
        mem.writeInt(
            @Int(.unsigned, scalar_length * 8),
            &bytes,
            Curve.scalar.field_order,
            .big,
        );
        break :blk bytes;
    };
    var borrow: u8 = 0;
    var i: usize = scalar_length;
    while (i > 0) {
        i -= 1;
        const diff = @as(i16, secret[i]) - @as(i16, order_be[i]) - @as(i16, borrow);
        borrow = @intCast(ct.valueBarrier(@as(u16, @bitCast(diff)) >> 15));
    }
    const lt_order: u8 = borrow & 1;
    const non_zero: u8 = ct.isNonZero(secret) & 1;
    if (!ct.declassifyValue((lt_order & non_zero) != 0)) return error.IdentityElement;
}

pub fn publicFromSecret(
    comptime Curve: type,
    secret: anytype,
) Error![1 + 2 * Curve.Fe.encoded_length]u8 {
    try validateSecret(Curve, secret);
    if (comptime Curve == P256 and p256_nistz.compiled) {
        if (!@inComptime() and p256_nistz.available()) {
            return p256_nistz.publicFromSecret(secret);
        }
    }
    if (comptime Curve == P384 and fastp.compiled) {
        if (!@inComptime()) {
            var point: [97]u8 = undefined;
            point[0] = 0x04;
            if (fastp.publicKey(secret, point[1..97])) return point;
        }
    }
    const point = Curve.basePoint.mul(secret.*, .big) catch return error.IdentityElement;
    return point.toUncompressedSec1();
}

fn decodePublic(comptime Curve: type, public_key: anytype) Error!Curve {
    if (public_key[0] != 0x04) return error.IdentityElement;
    const point = Curve.fromSec1(public_key) catch return error.IdentityElement;
    point.rejectIdentity() catch return error.IdentityElement;
    return point;
}

fn deriveShared(
    comptime Curve: type,
    secret: anytype,
    public_key: anytype,
    out: anytype,
) Error!void {
    try validateSecret(Curve, secret);
    const point = try decodePublic(Curve, public_key);
    if (comptime Curve == P256 and p256_nistz.compiled) {
        if (!@inComptime() and p256_nistz.available()) {
            return p256_nistz.sharedSecret(point, secret, out);
        }
    }
    if (comptime Curve == P384 and fastp.compiled) {
        if (!@inComptime()) {
            var seed: [32]u8 = undefined;
            entropy.fill(&seed);
            defer crypto.secureZero(u8, &seed);
            var xy: [96]u8 = undefined;
            @memcpy(&xy, public_key[1..97]);
            if (fastp.ecdh(secret, &xy, &seed, out)) return;
        }
    }
    const shared = point.mul(secret.*, .big) catch return error.IdentityElement;
    out.* = shared.affineCoordinates().x.toBytes(.big);
}

pub fn p256PrivateKeyFromSecret(secret: *const [32]u8) Error!pkey {
    try validateSecret(P256, secret);
    return .{ .p256_private = secret.* };
}

pub fn p256PublicKeyFromRaw(public_key: *const [65]u8) Error!pkey {
    _ = try decodePublic(P256, public_key);
    return .{ .p256_public = public_key.* };
}

pub fn p256RawPublicKeyFromPrivate(key: *const pkey) Error![65]u8 {
    return switch (key.*) {
        .p256_private => |*secret| publicFromSecret(P256, secret),
        else => error.LibcryptoFailed,
    };
}

pub fn p256PublicFromSecret(secret: *const [32]u8) Error![65]u8 {
    return publicFromSecret(P256, secret);
}

pub fn p256EcdhKeyFromSecret(secret: *const [32]u8) Error!pkey {
    return p256PrivateKeyFromSecret(secret);
}

pub fn p256SharedSecretDerive(
    ours: *const pkey,
    peer: *const pkey,
    out: *[32]u8,
) Error!void {
    switch (ours.*) {
        .p256_private => |*secret| switch (peer.*) {
            .p256_public => |*public_key| return deriveShared(P256, secret, public_key, out),
            else => return error.LibcryptoFailed,
        },
        else => return error.LibcryptoFailed,
    }
}

pub fn p384PrivateKeyFromSecret(secret: *const [48]u8) Error!pkey {
    try validateSecret(P384, secret);
    return .{ .p384_private = secret.* };
}

pub fn p384PublicKeyFromRaw(public_key: *const [97]u8) Error!pkey {
    _ = try decodePublic(P384, public_key);
    return .{ .p384_public = public_key.* };
}

pub fn p384RawPublicKeyFromPrivate(key: *const pkey) Error![97]u8 {
    return switch (key.*) {
        .p384_private => |*secret| publicFromSecret(P384, secret),
        else => error.LibcryptoFailed,
    };
}

pub fn p384SharedSecretDerive(
    ours: *const pkey,
    peer: *const pkey,
    out: *[48]u8,
) Error!void {
    switch (ours.*) {
        .p384_private => |*secret| switch (peer.*) {
            .p384_public => |*public_key| return deriveShared(P384, secret, public_key, out),
            else => return error.LibcryptoFailed,
        },
        else => return error.LibcryptoFailed,
    }
}

fn validateP521Secret(secret: *const [66]u8) Error!void {
    if (!ct.declassifyValue(p521.isValidScalarBe(secret))) return error.IdentityElement;
}

pub fn p521PrivateKeyFromSecret(secret: *const [66]u8) Error!pkey {
    try validateP521Secret(secret);
    return .{ .p521_private = secret.* };
}

pub fn p521PublicKeyFromRaw(public_key: *const [133]u8) Error!pkey {
    if (public_key[0] != 0x04) return error.IdentityElement;
    if (comptime !fastp.compiled) return error.LibcryptoFailed;
    const xy: *const [132]u8 = @ptrCast(public_key.ptr + 1);
    const ok = p521.checkPoint(xy) catch return error.LibcryptoFailed;
    if (!ok) return error.IdentityElement;
    return .{ .p521_public = public_key.* };
}

pub fn p521RawPublicKeyFromPrivate(key: *const pkey) Error![133]u8 {
    return switch (key.*) {
        .p521_private => |*secret| blk: {
            if (comptime !fastp.compiled) return error.LibcryptoFailed;
            var point: [133]u8 = undefined;
            point[0] = 0x04;
            const ok = fastp.p521PublicKey(secret, point[1..133]) catch
                return error.LibcryptoFailed;
            if (!ok) return error.LibcryptoFailed;
            break :blk point;
        },
        else => error.LibcryptoFailed,
    };
}

pub fn p521SharedSecretDerive(
    ours: *const pkey,
    peer: *const pkey,
    out: *[66]u8,
) Error!void {
    switch (ours.*) {
        .p521_private => |*secret| switch (peer.*) {
            .p521_public => |*public_key| {
                if (comptime !fastp.compiled) return error.LibcryptoFailed;
                var seed: [32]u8 = undefined;
                entropy.fill(&seed);
                defer crypto.secureZero(u8, &seed);
                const xy: *const [132]u8 = @ptrCast(public_key.ptr + 1);
                const ok = fastp.p521Ecdh(secret, xy, &seed, out) catch
                    return error.LibcryptoFailed;
                if (!ok) return error.LibcryptoFailed;
            },
            else => return error.LibcryptoFailed,
        },
        else => return error.LibcryptoFailed,
    }
}

fn MlKem(comptime parameter_set: ParameterSet) type {
    return switch (parameter_set) {
        .mlkem768 => MlKem768,
        .mlkem1024 => MlKem1024,
    };
}

fn kemDeriveKeyPair(
    comptime set: ParameterSet,
    seed: *const [ParameterSet.seed_len]u8,
    out: *MlKem(set).KeyPair,
) KemError!void {
    comptime assert(MlKem(set).seed_length == ParameterSet.seed_len);
    const Kem = MlKem(set);
    if (comptime mlkem_keccak.compiled) {
        Kem.KeyPair.generateDeterministicInto(seed, out) catch
            return error.LibcryptoFailed;
    } else {
        out.* = Kem.KeyPair.generateDeterministic(seed.*) catch
            return error.LibcryptoFailed;
    }
}

/// Generates an ML-KEM key directly in caller-owned storage. Only the 64-byte
/// seed is drawn here; `kemPublic` and `kemDecapsulate` expand it on demand.
pub fn kemKeygenInto(parameter_set: ParameterSet, out: *KemKey) KemError!void {
    out.parameter_set = parameter_set;
    entropy.fill(&out.seed);
}

pub fn kemKeygen(parameter_set: ParameterSet) KemError!KemKey {
    var key: KemKey = undefined;
    defer crypto.secureZero(u8, mem.asBytes(&key));
    try kemKeygenInto(parameter_set, &key);
    // The by-value public API leaves its compiler-generated return copy.
    return key;
}

/// Deterministically generates a FIPS 203 key from `d || z` in caller storage.
pub fn kemKeyFromSeedInto(
    parameter_set: ParameterSet,
    seed: *const [MlKem768.seed_length]u8,
    out: *KemKey,
) KemError!void {
    comptime assert(MlKem768.seed_length == MlKem1024.seed_length);
    comptime assert(MlKem768.seed_length == ParameterSet.seed_len);
    out.parameter_set = parameter_set;
    out.seed = seed.*;
}

/// Deterministic FIPS 203 key generation from a 64-byte `d || z` seed.
/// Prefer `kemKeyFromSeedInto` when return-slot residue is a concern.
pub fn kemKeyFromSeed(
    parameter_set: ParameterSet,
    seed: *const [MlKem768.seed_length]u8,
) KemError!KemKey {
    var key: KemKey = undefined;
    defer crypto.secureZero(u8, mem.asBytes(&key));
    try kemKeyFromSeedInto(parameter_set, seed, &key);
    // The by-value public API leaves its compiler-generated return copy.
    return key;
}

pub const kemKeygenFromSeed = kemKeyFromSeed;

fn kemPublicSet(
    comptime set: ParameterSet,
    seed: *const [ParameterSet.seed_len]u8,
    out: []u8,
) KemError![]u8 {
    const Kem = MlKem(set);
    if (out.len < Kem.PublicKey.encoded_length) return error.LibcryptoFailed;
    if (comptime fastpq.compiled) {
        var ek: [Kem.PublicKey.encoded_length]u8 = undefined;
        var dk: [Kem.SecretKey.encoded_length]u8 = undefined;
        defer crypto.secureZero(u8, &dk);
        fastpq.mlkemKeygen(set, seed, &ek, &dk);
        @memcpy(out[0..Kem.PublicKey.encoded_length], &ek);
        return out[0..Kem.PublicKey.encoded_length];
    }
    var pair: Kem.KeyPair = undefined;
    defer crypto.secureZero(u8, mem.asBytes(&pair));
    try kemDeriveKeyPair(set, seed, &pair);
    out[0..Kem.PublicKey.encoded_length].* = pair.public_key.toBytes();
    return out[0..Kem.PublicKey.encoded_length];
}

pub fn kemPublic(key: *const KemKey, out: []u8) KemError![]u8 {
    return switch (key.parameter_set) {
        .mlkem768 => kemPublicSet(.mlkem768, &key.seed, out),
        .mlkem1024 => kemPublicSet(.mlkem1024, &key.seed, out),
    };
}

pub fn kemLoadPublic(
    parameter_set: ParameterSet,
    public_key: []const u8,
    out: *KemPeerKey,
) KemError!void {
    switch (parameter_set) {
        .mlkem768 => {
            const length = MlKem768.PublicKey.encoded_length;
            if (public_key.len != length) return error.LibcryptoFailed;
            const encoded: *const [length]u8 = public_key[0..length];
            const parsed = MlKem768.PublicKey.fromBytes(encoded) catch
                return error.LibcryptoFailed;
            out.* = .{ .mlkem768 = parsed };
        },
        .mlkem1024 => {
            const length = MlKem1024.PublicKey.encoded_length;
            if (public_key.len != length) return error.LibcryptoFailed;
            const encoded: *const [length]u8 = public_key[0..length];
            const parsed = MlKem1024.PublicKey.fromBytes(encoded) catch
                return error.LibcryptoFailed;
            out.* = .{ .mlkem1024 = parsed };
        },
    }
}

pub const Encapsulated = struct { ciphertext: []u8, secret: []u8 };

fn kemEncapsulateSet(
    comptime set: ParameterSet,
    public_key: *const MlKem(set).PublicKey,
    ciphertext_out: []u8,
    secret_out: []u8,
) KemError!Encapsulated {
    const Kem = MlKem(set);
    if (ciphertext_out.len < Kem.ciphertext_length or
        secret_out.len < Kem.shared_length) return error.LibcryptoFailed;
    var seed: [Kem.encaps_seed_length]u8 = undefined;
    defer crypto.secureZero(u8, &seed);
    entropy.fill(&seed);
    if (comptime fastpq.compiled) {
        const ek_bytes = public_key.toBytes();
        var encapsulated: Kem.EncapsulatedSecret = undefined;
        defer crypto.secureZero(u8, mem.asBytes(&encapsulated));
        if (!fastpq.mlkemEncaps(
            set,
            &encapsulated.ciphertext,
            &encapsulated.shared_secret,
            &ek_bytes,
            &seed,
        )) return error.LibcryptoFailed;
        @memcpy(ciphertext_out[0..Kem.ciphertext_length], &encapsulated.ciphertext);
        @memcpy(secret_out[0..Kem.shared_length], &encapsulated.shared_secret);
        return .{
            .ciphertext = ciphertext_out[0..Kem.ciphertext_length],
            .secret = secret_out[0..Kem.shared_length],
        };
    }
    var encapsulated: Kem.EncapsulatedSecret = undefined;
    defer crypto.secureZero(u8, mem.asBytes(&encapsulated));
    if (comptime mlkem_keccak.compiled) {
        public_key.encapsDeterministicInto(&seed, &encapsulated);
    } else {
        encapsulated = public_key.encapsDeterministic(&seed);
    }
    @memcpy(ciphertext_out[0..Kem.ciphertext_length], &encapsulated.ciphertext);
    @memcpy(secret_out[0..Kem.shared_length], &encapsulated.shared_secret);
    return .{
        .ciphertext = ciphertext_out[0..Kem.ciphertext_length],
        .secret = secret_out[0..Kem.shared_length],
    };
}

pub fn kemEncapsulate(
    parameter_set: ParameterSet,
    peer_key: *const KemPeerKey,
    ciphertext_out: []u8,
    secret_out: []u8,
) KemError!Encapsulated {
    return switch (parameter_set) {
        .mlkem768 => {
            if (std.meta.activeTag(peer_key.*) != .mlkem768) return error.UnsupportedPrimitive;
            return kemEncapsulateSet(.mlkem768, &peer_key.mlkem768, ciphertext_out, secret_out);
        },
        .mlkem1024 => {
            if (std.meta.activeTag(peer_key.*) != .mlkem1024) return error.UnsupportedPrimitive;
            return kemEncapsulateSet(.mlkem1024, &peer_key.mlkem1024, ciphertext_out, secret_out);
        },
    };
}

fn kemDecapsulateSet(
    comptime set: ParameterSet,
    seed: *const [ParameterSet.seed_len]u8,
    ciphertext: []const u8,
    secret_out: []u8,
) KemError![]u8 {
    const Kem = MlKem(set);
    if (ciphertext.len != Kem.ciphertext_length or
        secret_out.len < Kem.shared_length) return error.LibcryptoFailed;
    if (comptime fastpq.compiled) {
        var ek: [Kem.PublicKey.encoded_length]u8 = undefined;
        var dk: [Kem.SecretKey.encoded_length]u8 = undefined;
        defer crypto.secureZero(u8, &dk);
        fastpq.mlkemKeygen(set, seed, &ek, &dk);
        var secret: [Kem.shared_length]u8 = undefined;
        defer crypto.secureZero(u8, &secret);
        if (!fastpq.mlkemDecaps(set, &secret, ciphertext, &dk))
            return error.LibcryptoFailed;
        @memcpy(secret_out[0..Kem.shared_length], &secret);
        return secret_out[0..Kem.shared_length];
    }
    var pair: Kem.KeyPair = undefined;
    defer crypto.secureZero(u8, mem.asBytes(&pair));
    try kemDeriveKeyPair(set, seed, &pair);
    var secret: [Kem.shared_length]u8 = undefined;
    defer crypto.secureZero(u8, &secret);
    if (comptime mlkem_keccak.compiled) {
        pair.secret_key.decapsInto(ciphertext[0..Kem.ciphertext_length], &secret) catch
            return error.LibcryptoFailed;
    } else {
        secret = pair.secret_key.decaps(ciphertext[0..Kem.ciphertext_length]) catch
            return error.LibcryptoFailed;
    }
    @memcpy(secret_out[0..Kem.shared_length], &secret);
    return secret_out[0..Kem.shared_length];
}

pub fn kemDecapsulate(
    parameter_set: ParameterSet,
    our_key: *const KemKey,
    ciphertext: []const u8,
    secret_out: []u8,
) KemError![]u8 {
    if (our_key.parameter_set != parameter_set) return error.UnsupportedPrimitive;
    return switch (parameter_set) {
        .mlkem768 => kemDecapsulateSet(.mlkem768, &our_key.seed, ciphertext, secret_out),
        .mlkem1024 => kemDecapsulateSet(.mlkem1024, &our_key.seed, ciphertext, secret_out),
    };
}

pub const SignatureError = error{
    BufferTooShort,
    InvalidEncoding,
    LibcryptoFailed,
    SignatureVerificationFailed,
    SigningFailed,
    UnsupportedPrimitive,
    UnsupportedSignatureAlgorithm,
};

/// A key constructed from raw scalar bytes: the signing seam's own errors, plus
/// key material that is not a scalar in [1, n-1]. Kept out of `SignatureError`
/// because the handshake error tables are written once for every backend, and
/// libcrypto reports the same input as a provider failure (baskingspot/tls#88).
pub const ScalarKeyError = SignatureError || error{InvalidPrivateKey};

/// signatureSign-only extension: a load never signs, so the deterministic
/// nonce error stays out of the loader set (baskingspot/tls#82).
pub const SignError = SignatureError || error{DeterministicNonceUnsupported};
pub const KeyLoadError = SignatureError || error{
    CurveMismatch,
    EncryptedPrivateKeyUnsupported,
    InvalidDer,
    InvalidPemEncoding,
    InvalidPassword,
    InvalidPrivateKey,
    PemLabelMismatch,
    PrivateKeyTooLarge,
    PublicKeyMismatch,
    RsaMultiPrimeUnsupported,
    RsaPssParametersUnsupported,
    UnsupportedModulusLength,
    UnsupportedCurve,
    UnsupportedKeyAlgorithm,
    UnsupportedPemLabel,
    UnsupportedPointFormat,
};
pub const NonceMode = ecdsa.NonceMode;
pub const KeySchemeError = error{UnsupportedKeyScheme};

pub const privateKeyFromDer = key_loader.privateKeyFromDer;
pub const privateKeyFromPem = key_loader.privateKeyFromPem;
pub const privateKeyFromPemWithPassword = key_loader.privateKeyFromPemWithPassword;
pub const publicKeyFromSpkiDer = key_loader.publicKeyFromSpkiDer;
pub const publicKeyFromPem = key_loader.publicKeyFromPem;
pub const privateKeyPairsWithCertificate = key_loader.privateKeyPairsWithCertificate;

pub fn keyScheme(key: *const pkey) KeySchemeError!SignatureAlgorithm {
    return switch (key.*) {
        .p256_private, .p256_public => .ecdsa_p256_sha256,
        .p384_private, .p384_public => .ecdsa_p384_sha384,
        .p521_private, .p521_public => .ecdsa_p521_sha512,
        .ed25519_private, .ed25519_public => .ed25519,
        .rsa_private, .rsa_public => .rsa_pss_sha256,
    };
}

pub fn privateKeyFromP256Scalar(scalar: *const [32]u8) ScalarKeyError!pkey {
    return p256PrivateKeyFromSecret(scalar) catch |err| switch (err) {
        // RFC 6979 §2.2 — a scalar of zero or at least the group order is not
        // a private key, and that is not a provider failure.
        error.IdentityElement => error.InvalidPrivateKey,
        error.LibcryptoFailed => error.LibcryptoFailed,
    };
}

pub fn privateKeyFromP384Scalar(scalar: *const [48]u8) ScalarKeyError!pkey {
    return p384PrivateKeyFromSecret(scalar) catch |err| switch (err) {
        error.IdentityElement => error.InvalidPrivateKey,
        error.LibcryptoFailed => error.LibcryptoFailed,
    };
}

pub fn privateKeyFromP521Scalar(scalar: *const [66]u8) ScalarKeyError!pkey {
    return p521PrivateKeyFromSecret(scalar) catch |err| switch (err) {
        error.IdentityElement => error.InvalidPrivateKey,
        error.LibcryptoFailed => error.LibcryptoFailed,
    };
}

pub fn privateKeyFromEd25519Seed(
    seed: *const [ed25519.seed_length]u8,
) SignatureError!pkey {
    const pair = ed25519.keyPairFromSeed(seed) catch return error.LibcryptoFailed;
    return .{ .ed25519_private = pair };
}

pub fn publicKeyFromEd25519Raw(
    public_key: *const [ed25519.public_length]u8,
) SignatureError!pkey {
    return .{ .ed25519_public = public_key.* };
}

pub fn ed25519RawPublicKeyFromPrivate(
    key: *const pkey,
) SignatureError![ed25519.public_length]u8 {
    return switch (key.*) {
        .ed25519_private => |*pair| pair.public_key.toBytes(),
        .ed25519_public => |*public| public.*,
        else => error.LibcryptoFailed,
    };
}

fn signatureSignEcdsa(
    comptime Curve: type,
    comptime Hash: type,
    secret: *const [Curve.scalar.encoded_length]u8,
    msg: []const u8,
    out: []u8,
    nonce_mode: NonceMode,
) SignError![]const u8 {
    return ecdsa.Ecdsa(Curve, Hash).sign(secret, msg, out, nonce_mode) catch |err| switch (err) {
        error.BufferTooShort => error.BufferTooShort,
        error.InvalidPrivateKey => error.LibcryptoFailed,
    };
}

fn signatureSignEcdsaP521(
    secret: *const [66]u8,
    msg: []const u8,
    out: []u8,
    nonce_mode: NonceMode,
) SignError![]const u8 {
    return p521.sign(secret, msg, out, nonce_mode) catch |err| switch (err) {
        error.BufferTooShort => error.BufferTooShort,
        error.InvalidPrivateKey, error.LibcryptoFailed => error.LibcryptoFailed,
    };
}

fn signatureSignRsaPss(
    key: *const rsa.PrivateKey,
    scheme: SignatureAlgorithm,
    msg: []const u8,
    out: []u8,
) SignError![]const u8 {
    return switch (scheme) {
        .rsa_pss_sha256 => key.signPss(Sha256, msg, out),
        .rsa_pss_sha384 => key.signPss(Sha384, msg, out),
        .rsa_pss_sha512 => key.signPss(Sha512, msg, out),
        else => error.LibcryptoFailed,
    };
}

pub fn signatureSign(
    key: *const pkey,
    scheme: SignatureAlgorithm,
    msg: []const u8,
    out: []u8,
    nonce_mode: NonceMode,
) SignError![]const u8 {
    return switch (key.*) {
        .p256_private => |*secret| switch (scheme) {
            .ecdsa_p256_sha256 => signatureSignEcdsa(
                P256,
                Sha256,
                secret,
                msg,
                out,
                nonce_mode,
            ),
            else => error.LibcryptoFailed,
        },
        .p384_private => |*secret| switch (scheme) {
            .ecdsa_p384_sha384 => signatureSignEcdsa(
                P384,
                Sha384,
                secret,
                msg,
                out,
                nonce_mode,
            ),
            else => error.LibcryptoFailed,
        },
        .p521_private => |*secret| switch (scheme) {
            .ecdsa_p521_sha512 => signatureSignEcdsaP521(
                secret,
                msg,
                out,
                nonce_mode,
            ),
            else => error.LibcryptoFailed,
        },
        .ed25519_private => |*pair| switch (scheme) {
            // PureEdDSA is deterministic; NonceMode does not alter its encoding.
            .ed25519 => ed25519.sign(pair, msg, out),
            else => error.LibcryptoFailed,
        },
        .rsa_private => |*private| signatureSignRsaPss(private, scheme, msg, out),
        else => error.LibcryptoFailed,
    };
}

fn signatureVerifyRsaPss(
    key: *const rsa.PublicKey,
    scheme: SignatureAlgorithm,
    msg: []const u8,
    signature: []const u8,
) SignatureError!void {
    return switch (scheme) {
        .rsa_pss_sha256 => key.verifyPss(Sha256, msg, signature),
        .rsa_pss_sha384 => key.verifyPss(Sha384, msg, signature),
        .rsa_pss_sha512 => key.verifyPss(Sha512, msg, signature),
        else => error.LibcryptoFailed,
    };
}

pub fn signatureVerify(
    key: *const pkey,
    scheme: SignatureAlgorithm,
    msg: []const u8,
    signature: []const u8,
) SignatureError!void {
    return switch (key.*) {
        .p256_public => |*public_key| switch (scheme) {
            .ecdsa_p256_sha256 => ecdsa.Ecdsa(P256, Sha256).verify(
                public_key,
                msg,
                signature,
            ),
            else => error.LibcryptoFailed,
        },
        .p384_public => |*public_key| switch (scheme) {
            .ecdsa_p384_sha384 => ecdsa.Ecdsa(P384, Sha384).verify(
                public_key,
                msg,
                signature,
            ),
            else => error.LibcryptoFailed,
        },
        .p521_public => |*public_key| switch (scheme) {
            .ecdsa_p521_sha512 => p521.verify(public_key, msg, signature) catch |err| switch (err) {
                error.InvalidEncoding => error.InvalidEncoding,
                error.LibcryptoFailed => error.LibcryptoFailed,
                error.SignatureVerificationFailed => error.SignatureVerificationFailed,
            },
            else => error.LibcryptoFailed,
        },
        .ed25519_private => |*pair| switch (scheme) {
            .ed25519 => {
                const public_key = pair.public_key.toBytes();
                return ed25519.verify(&public_key, msg, signature);
            },
            else => error.LibcryptoFailed,
        },
        .ed25519_public => |*public_key| switch (scheme) {
            .ed25519 => ed25519.verify(public_key, msg, signature),
            else => error.LibcryptoFailed,
        },
        .rsa_private => |*private| {
            const public = private.publicKey();
            return signatureVerifyRsaPss(&public, scheme, msg, signature);
        },
        .rsa_public => |*public| signatureVerifyRsaPss(public, scheme, msg, signature),
        else => error.LibcryptoFailed,
    };
}

// SEC 1 §2.3.3, §2.3.4 and RFC 8446 §4.2.8.2 — native ECDH validates
// peer points before scalar multiplication. Cover an off-curve point, the
// SEC1 infinity encoding, and a truncated uncompressed point on both curves.
test "native ECDH rejects off-curve, infinity, and wrong-length points" {
    inline for (.{ P256, P384 }) |Curve| {
        const secret: [Curve.scalar.encoded_length]u8 = @splat(0x42);
        const valid = try publicFromSecret(Curve, &secret);
        var off_curve: [1 + 2 * Curve.Fe.encoded_length]u8 = @splat(0);
        off_curve[0] = 0x04;
        off_curve[Curve.Fe.encoded_length] = 1; // x = 1, y = 0
        const infinity = [_]u8{0};
        const malformed = [_][]const u8{
            &off_curve,
            &infinity,
            valid[0 .. valid.len - 1],
        };
        for (malformed) |point| {
            var shared: [Curve.Fe.encoded_length]u8 = undefined;
            try testing.expectError(
                error.IdentityElement,
                deriveShared(Curve, &secret, point, &shared),
            );
        }
    }
}

// SEC 1 §2.3.3, §2.3.4 and RFC 8446 §4.4.3 — native ECDSA parses the
// certificate public key before it verifies the signature. Use a valid
// signature so each malformed key fails at the key-decoding step.
test "native ECDSA rejects off-curve, infinity, and wrong-length points" {
    inline for (.{
        .{ P256, Sha256 },
        .{ P384, Sha384 },
    }) |case| {
        const Curve, const Hash = case;
        const secret: [Curve.scalar.encoded_length]u8 = @splat(0x42);
        const valid = try publicFromSecret(Curve, &secret);
        const msg = "native malformed ECDSA point";
        const Verify = ecdsa.Ecdsa(Curve, Hash);
        var signature_buf: Verify.DerSignatureBuffer = undefined;
        const signature = try signatureSignEcdsa(
            Curve,
            Hash,
            &secret,
            msg,
            &signature_buf,
            .deterministic,
        );
        try Verify.verify(&valid, msg, signature);

        var off_curve: [1 + 2 * Curve.Fe.encoded_length]u8 = @splat(0);
        off_curve[0] = 0x04;
        off_curve[Curve.Fe.encoded_length] = 1; // x = 1, y = 0
        const infinity = [_]u8{0};
        const malformed = [_][]const u8{
            &off_curve,
            &infinity,
            valid[0 .. valid.len - 1],
        };
        for (malformed) |point| {
            try testing.expectError(
                error.InvalidEncoding,
                Verify.verify(point, msg, signature),
            );
        }
    }
}

// RFC 8446 §4.4.3 and RFC 6979 §3.2 — both advertised ECDSA curves sign and
// verify through the shared in-tree module. A wrong message, a changed
// signature, and a short output buffer are distinct failing controls.
test "native ECDSA P-256 and P-384 sign, verify, and reject invalid inputs" {
    inline for (.{
        .{ P256, SignatureAlgorithm.ecdsa_p256_sha256 },
        .{ P384, SignatureAlgorithm.ecdsa_p384_sha384 },
    }) |case| {
        const Curve, const scheme = case;
        const scalar: [Curve.scalar.encoded_length]u8 = @splat(0x42);
        var private: pkey = if (comptime Curve == P256)
            try privateKeyFromP256Scalar(&scalar)
        else
            try p384PrivateKeyFromSecret(&scalar);
        defer freeEcKey(&private);

        const public_bytes = if (comptime Curve == P256)
            try p256RawPublicKeyFromPrivate(&private)
        else
            try p384RawPublicKeyFromPrivate(&private);
        var public: pkey = if (comptime Curve == P256)
            try p256PublicKeyFromRaw(&public_bytes)
        else
            try p384PublicKeyFromRaw(&public_bytes);
        defer freeEcKey(&public);

        try testing.expectEqual(scheme, try keyScheme(&private));
        const msg = "native ECDSA differential message";
        var signature_buf: ecdsa.Ecdsa(P384, Sha384).DerSignatureBuffer = undefined;
        const signature = try signatureSign(&private, scheme, msg, &signature_buf, .deterministic);
        try signatureVerify(&public, scheme, msg, signature);
        try testing.expectError(
            error.SignatureVerificationFailed,
            signatureVerify(&public, scheme, "wrong message", signature),
        );

        signature_buf[signature.len - 1] ^= 1;
        try testing.expectError(
            error.SignatureVerificationFailed,
            signatureVerify(&public, scheme, msg, signature),
        );
        var short: [1]u8 = undefined;
        try testing.expectError(
            error.BufferTooShort,
            signatureSign(&private, scheme, msg, &short, .deterministic),
        );
    }
}

// The backend boundary rejects slices that cannot satisfy the fixed-size key.
test "native AEAD initialization rejects wrong key length" {
    inline for ([_]AeadAlgorithm{ .aes_128_gcm, .aes_256_gcm, .chacha20_poly1305 }) |suite| {
        const wrong_key: [1]u8 = @splat(0);
        try testing.expectError(error.AeadSetupFailed, aeadInit(suite, &wrong_key));
    }
}

test "native AEAD deinit clears the key and suite" {
    const key: [32]u8 = @splat(0xa5);
    var ctx = try aeadInit(.aes_256_gcm, &key);
    aeadDeinit(&ctx);
    for (mem.asBytes(&ctx)) |byte| try testing.expectEqual(@as(u8, 0), byte);

    var enc = try aeadEncryptInit(.aes_256_gcm, &key);
    aeadEncryptDeinit(&enc);
    for (mem.asBytes(&enc)) |byte| try testing.expectEqual(@as(u8, 0), byte);

    var dec = try aeadDecryptInit(.aes_256_gcm, &key);
    aeadDecryptDeinit(&dec);
    for (mem.asBytes(&dec)) |byte| try testing.expectEqual(@as(u8, 0), byte);
}

fn nativeResidueStackPointer() usize {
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

fn expectNativeStackAbsent(haystack: []const u8, label: []const u8, needle: []const u8) !void {
    if (mem.find(u8, haystack, needle)) |offset| {
        print("native facade stack residue: {s} at {d}\n", .{ label, offset });
        return error.SecretResidue;
    }
}

fn expectFacadeSecretAbsent(
    comptime set: ParameterSet,
    snapshot: []const u8,
    pair: *const MlKem(set).KeyPair,
) !void {
    try expectNativeStackAbsent(snapshot, "facade z", &pair.secret_key.z);
    for (&pair.secret_key.sk.sh.ps) |*poly| {
        try expectNativeStackAbsent(snapshot, "facade NTT(s)", mem.asBytes(poly));
    }
}

noinline fn residueFacadeFromSeedInto(set: ParameterSet, seed: *const [64]u8, out: *KemKey) !void {
    try kemKeyFromSeedInto(set, seed, out);
}

noinline fn residueFacadeFromSeedByValue(
    set: ParameterSet,
    seed: *const [64]u8,
    out: *KemKey,
) !void {
    out.* = try kemKeyFromSeed(set, seed);
}

noinline fn residueFacadePublic(
    key: *const KemKey,
    out: []u8,
) !void {
    _ = try kemPublic(key, out);
}

noinline fn residueFacadeDecapsulate(
    set: ParameterSet,
    key: *const KemKey,
    ciphertext: []const u8,
    out: []u8,
) !void {
    _ = try kemDecapsulate(set, key, ciphertext, out);
}

test "native ML-KEM facade caller storage leaves no secret stack residue" {
    if (comptime builtin.target.cpu.arch != .x86_64 and
        builtin.target.cpu.arch != .aarch64) return error.SkipZigTest;

    const Operation = enum { from_seed_into, from_seed_by_value, public_key, decapsulate };
    inline for (.{ ParameterSet.mlkem768, ParameterSet.mlkem1024 }) |set| {
        const Kem = MlKem(set);
        var seed: [64]u8 = undefined;
        defer crypto.secureZero(u8, &seed);
        for (&seed, 0..) |*byte, i| byte.* = @truncate(i *% 197 +% 31);
        var expected: KemKey = undefined;
        defer crypto.secureZero(u8, mem.asBytes(&expected));
        try kemKeyFromSeedInto(set, &seed, &expected);
        var expected_pair = try Kem.KeyPair.generateDeterministic(seed);
        defer crypto.secureZero(u8, mem.asBytes(&expected_pair));
        var key: KemKey = undefined;
        defer crypto.secureZero(u8, mem.asBytes(&key));

        var hash_input: [33]u8 = undefined;
        @memcpy(hash_input[0..32], seed[0..32]);
        hash_input[32] = switch (set) {
            .mlkem768 => 3,
            .mlkem1024 => 4,
        };
        var expanded_seed: [64]u8 = undefined;
        defer crypto.secureZero(u8, &expanded_seed);
        crypto.hash.sha3.Sha3_512.hash(&hash_input, &expanded_seed, .{});

        var public_buf: [Kem.PublicKey.encoded_length]u8 = undefined;
        const public = try kemPublic(&expected, &public_buf);
        var peer: KemPeerKey = undefined;
        try kemLoadPublic(set, public, &peer);
        var ciphertext: [Kem.ciphertext_length]u8 = undefined;
        var server_secret: [Kem.shared_length]u8 = undefined;
        defer crypto.secureZero(u8, &server_secret);
        _ = try kemEncapsulate(set, &peer, &ciphertext, &server_secret);
        var opened: [Kem.shared_length]u8 = undefined;
        defer crypto.secureZero(u8, &opened);

        const region_len = 256 * 1024;
        const snapshot = try testing.allocator.alloc(u8, region_len);
        defer testing.allocator.free(snapshot);
        const sp = nativeResidueStackPointer();
        const region: [*]volatile u8 = @ptrFromInt(sp - 128 - region_len);
        inline for (@typeInfo(Operation).@"enum".field_values) |value| {
            const operation: Operation = @fromBackingInt(@intCast(value));
            for (0..region_len) |i| region[i] = 0xa5;
            switch (operation) {
                .from_seed_into => try residueFacadeFromSeedInto(set, &seed, &key),
                .from_seed_by_value => try residueFacadeFromSeedByValue(set, &seed, &key),
                .public_key => try residueFacadePublic(&expected, &public_buf),
                .decapsulate => try residueFacadeDecapsulate(set, &expected, &ciphertext, &opened),
            }
            for (snapshot, 0..) |*byte, i| byte.* = region[i];

            try expectNativeStackAbsent(snapshot, "facade sigma", expanded_seed[32..]);
            if (operation == .from_seed_into) {
                try expectNativeStackAbsent(snapshot, "facade seed", &seed);
            }
            // The by-value return owns one copy of the 65-byte seed handle, so
            // its `d` and `z` bytes are the documented ABI copy.
            if (operation != .from_seed_by_value) {
                try expectNativeStackAbsent(snapshot, "facade d", seed[0..32]);
                try expectFacadeSecretAbsent(set, snapshot, &expected_pair);
            }
            if (operation == .decapsulate) {
                try testing.expectEqualSlices(u8, &server_secret, &opened);
                try expectNativeStackAbsent(snapshot, "facade shared secret", &server_secret);
            }
        }
    }
}
