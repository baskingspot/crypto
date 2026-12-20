//! Shared BoringSSL-family primitives for AWS-LC and BoringSSL.
//!
//! Both forks expose the flat `curve25519.h` X25519 API and the one-shot
//! `EVP_AEAD` API, while delegating EC key handling, ECDH, and RSA-PSS signing
//! to the OpenSSL-compatible legacy API in `openssl.zig`. ML-KEM and ML-DSA
//! loaders diverge between the two forks and live in `aws_lc.zig` and
//! `boringssl.zig`.

const std = @import("std");
const crypto = std.crypto;
const assert = std.debug.assert;
const activeTag = std.meta.activeTag;

const stdx = @import("stdx");
const ct = stdx.ct;

const c = @import("../c_openssl.zig").openssl;
const AeadAlgorithm = @import("../types.zig").AeadAlgorithm;
const compat = @import("openssl.zig");

pub const Error = compat.Error;

pub const KemKey = *c.EVP_PKEY;
pub const KemPeerKey = *c.EVP_PKEY;

pub fn kemPublic(key: *const KemKey, out: []u8) Error![]u8 {
    compat.errqEnter();
    defer compat.errqExit();
    var len: usize = out.len;
    if (c.EVP_PKEY_get_raw_public_key(key.*, out.ptr, &len) != 1)
        return error.LibcryptoFailed;
    return out[0..len];
}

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
    assert(activeTag(key.*) == .private);
    var public_key: [32]u8 = undefined;
    c.X25519_public_from_private(&public_key, &key.*.private);
    return public_key;
}

pub fn sharedSecretDerive(
    ours: *const x25519_pkey,
    peer: *const x25519_pkey,
    out: *[32]u8,
) Error!void {
    assert(activeTag(ours.*) == .private);
    assert(activeTag(peer.*) == .public);
    // Outermost public entry point: see the error-queue hygiene notes in
    // `openssl.zig`.
    compat.errqEnter();
    defer compat.errqExit();
    if (c.X25519(out, &ours.*.private, &peer.*.public) != 1) return error.IdentityElement;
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

pub const AeadError = compat.AeadError;

/// Inline storage is valid only if translate-c preserves the provider's C ABI.
/// `openssl_c.h` has Clang measure the real `EVP_AEAD_CTX` into enum literals,
/// independently of the translated field layout. A size or alignment mismatch
/// therefore fails the build here, before init/seal/open can access mis-sized
/// storage. Explicit AWS-LC and BoringSSL lanes also link `boringssl_abi.c` and
/// test the function probes together with an init/seal/open/cleanup round trip.
pub const AeadContext = struct {
    ctx: c.EVP_AEAD_CTX,

    comptime {
        if (@sizeOf(c.EVP_AEAD_CTX) != c.BASKINGSPOT_EVP_AEAD_CTX_SIZE)
            @compileError(
                "EVP_AEAD_CTX size differs between translate-c and the " ++
                    "provider C compiler",
            );
        if (@alignOf(c.EVP_AEAD_CTX) != c.BASKINGSPOT_EVP_AEAD_CTX_ALIGN)
            @compileError(
                "EVP_AEAD_CTX alignment differs between translate-c and " ++
                    "the provider C compiler",
            );
    }
};

/// Directional wrappers over the one-shot `EVP_AEAD_CTX` handle. The handle
/// already carries one key and supports both seal and open, so the wrapper
/// adds no storage and only makes mixing the two directions a compile error.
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

pub const aead_tag_len = compat.aead_tag_len;
pub const aead_nonce_len = compat.aead_nonce_len;

fn aeadCipher(suite: AeadAlgorithm) *const c.EVP_AEAD {
    return switch (suite) {
        .aes_128_gcm => c.EVP_aead_aes_128_gcm(),
        .aes_256_gcm => c.EVP_aead_aes_256_gcm(),
        .chacha20_poly1305 => c.EVP_aead_chacha20_poly1305(),
    } orelse unreachable;
}

pub fn aeadInitInto(ctx: *AeadContext, suite: AeadAlgorithm, key_bytes: []const u8) AeadError!void {
    compat.errqEnter();
    defer compat.errqExit();
    c.EVP_AEAD_CTX_zero(&ctx.ctx);
    if (c.EVP_AEAD_CTX_init(
        &ctx.ctx,
        aeadCipher(suite),
        key_bytes.ptr,
        key_bytes.len,
        aead_tag_len,
        null,
    ) != 1) {
        c.EVP_AEAD_CTX_cleanup(&ctx.ctx);
        c.EVP_AEAD_CTX_zero(&ctx.ctx);
        return error.AeadSetupFailed;
    }
}

pub fn aeadInit(suite: AeadAlgorithm, key_bytes: []const u8) AeadError!AeadContext {
    var ctx: AeadContext = undefined;
    try aeadInitInto(&ctx, suite, key_bytes);
    return ctx;
}

pub fn aeadDeinit(ctx: *AeadContext) void {
    c.EVP_AEAD_CTX_cleanup(&ctx.ctx);
    c.EVP_AEAD_CTX_zero(&ctx.ctx);
}

pub fn aeadEncrypt(
    ctx: *AeadContext,
    ciphertext: []u8,
    tag: *[aead_tag_len]u8,
    plaintext: []const u8,
    ad: []const u8,
    npub: *const [aead_nonce_len]u8,
) AeadError!void {
    compat.errqEnter();
    defer compat.errqExit();
    assert(ciphertext.len == plaintext.len);
    var tag_len: usize = 0;
    if (c.EVP_AEAD_CTX_seal_scatter(
        &ctx.ctx,
        ciphertext.ptr,
        tag,
        &tag_len,
        tag.len,
        npub,
        npub.len,
        plaintext.ptr,
        plaintext.len,
        null,
        0,
        ad.ptr,
        ad.len,
    ) != 1) return error.AeadEncryptFailed;
    if (tag_len != tag.len) return error.AeadEncryptFailed;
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
    if (head.len == 0) {
        return aeadEncrypt(ctx, ciphertext, tag, body, ad, npub);
    }
    if (body.len == 0) {
        return aeadEncrypt(ctx, ciphertext, tag, head, ad, npub);
    }
    // AWS-LC and BoringSSL route `extra_in` through the stitched AES-GCM CTR32
    // kernel (AVX-512 / ARMv8 8x / AES-NI), avoiding the `body` copy when
    // `tag` immediately follows `ciphertext` in the caller's packet buffer.
    // ChaCha20-Poly1305 encrypts `extra_in` byte-by-byte, so keep the
    // contiguous copy fallback for it.
    if (c.EVP_AEAD_CTX_aead(&ctx.ctx) != c.EVP_aead_chacha20_poly1305() and
        @intFromPtr(tag) == @intFromPtr(ciphertext.ptr) + ciphertext.len)
    {
        compat.errqEnter();
        defer compat.errqExit();
        const out_tag_expected = body.len + aead_tag_len;
        var out_tag_len: usize = 0;
        if (c.EVP_AEAD_CTX_seal_scatter(
            &ctx.ctx,
            ciphertext.ptr,
            ciphertext.ptr + head.len,
            &out_tag_len,
            out_tag_expected,
            npub,
            npub.len,
            head.ptr,
            head.len,
            body.ptr,
            body.len,
            ad.ptr,
            ad.len,
        ) != 1) return error.AeadEncryptFailed;
        if (out_tag_len != out_tag_expected) return error.AeadEncryptFailed;
        return;
    }
    @memcpy(ciphertext[0..head.len], head);
    @memcpy(ciphertext[head.len..], body);
    return aeadEncrypt(ctx, ciphertext, tag, ciphertext, ad, npub);
}

pub fn aeadDecrypt(
    ctx: *AeadContext,
    plaintext: []u8,
    ciphertext: []const u8,
    tag: *const [aead_tag_len]u8,
    ad: []const u8,
    npub: *const [aead_nonce_len]u8,
) AeadError!void {
    compat.errqEnter();
    defer compat.errqExit();
    assert(plaintext.len == ciphertext.len);
    errdefer crypto.secureZero(u8, plaintext);
    if (c.EVP_AEAD_CTX_open_gather(
        &ctx.ctx,
        plaintext.ptr,
        npub,
        npub.len,
        ciphertext.ptr,
        ciphertext.len,
        tag,
        tag.len,
        ad.ptr,
        ad.len,
    ) != 1) return error.AuthenticationFailed;
}

// The directional wrappers delegate to the bidirectional entry points, which
// own the single `errqEnter`/`errqExit` pair; no guard is added here.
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
