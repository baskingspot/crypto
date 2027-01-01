//! Libcrypto error-queue hygiene tests across EC, AEAD, DER/PEM, and ML-DSA.
const std = @import("std");
const testing = std.testing;

const backend = @import("../backend.zig");
const types = @import("../types.zig");
const SignatureAlgorithm = types.SignatureAlgorithm;
const fixtures = @import("fixtures");

// ---------------------------------------------------------------------------
// Error-queue hygiene (#88 finding 2) — a public backend wrapper owns the
// libcrypto error-queue entries it pushes and preserves the caller's
// ---------------------------------------------------------------------------
//
// Failed libcrypto calls may push per-thread error-queue entries. Nothing
// reads the queue after a handled failure, so without a guard every
// attacker-reachable failure (malformed key share, bad signature, failed
// record decrypt) leaves residue that persists for the life of the thread.
// Every outermost public fallible wrapper — AEAD seal/open included — brackets
// its libcrypto calls with ERR_set_mark/ERR_pop_to_mark (see `openssl.zig` for
// the bounds, including the DER/PEM key-load caveat on BoringSSL-family
// lanes). These tests pin the contract through the facade so they run under
// every backend lane.

const c = @import("../c_openssl.zig").openssl;
const c_openssl = @import("../c_openssl.zig");

/// A malformed uncompressed P-256 point (0x04 || 0xff×64): the same shape an
/// attacker sends in a bad key_share. Rejected by `o2i_ECPublicKey`.
fn malformedP256Point() [65]u8 {
    var point: [65]u8 = @splat(0xff);
    point[0] = 0x04;
    return point;
}

/// Push real caller-owned entries with a failed libcrypto call of the
/// embedder's own (garbage DER through d2i_AutoPrivateKey), so preservation
/// is proven against genuine queue state, not synthetic plumbing.
fn pushCallerQueueEntries() void {
    const bad_der = [_]u8{ 0x30, 0x03, 0x02, 0x01, 0x00 }; // Truncated DER.
    var ptr: ?[*]const u8 = &bad_der;
    _ = c.d2i_AutoPrivateKey(null, &ptr, bad_der.len);
}

/// libcrypto ring capacity per thread (16 slots, 15 usable) — the loop bound
/// for draining. `ERR_get_error` pops the oldest entry first, so the drained
/// sequence is the queue's FIFO order.
const queue_capacity = 16;

fn drainQueueCodes(codes: *[queue_capacity]u64) usize {
    var count: usize = 0;
    while (count < queue_capacity) : (count += 1) {
        const code = c.ERR_get_error();
        if (code == 0) return count;
        codes[count] = @intCast(code);
    }
    return count;
}

/// The exact preservation contract: the queue as the wrapper left it (captured
/// FIRST, before anything clears or pushes) must equal the FIFO code sequence
/// of one fresh caller push on a quiet queue. Entries the wrapper pushed must
/// be gone; entries the caller pushed must all survive.
fn expectQueueMatchesCallerResidue() !void {
    // Capture what the wrapper left before touching the queue: draining is
    // destructive, so any later clear/push would destroy the evidence.
    var got: [queue_capacity]u64 = undefined;
    const got_count = drainQueueCodes(&got);

    // Canonical FIFO sequence of one fresh caller push on a quiet queue.
    c.ERR_clear_error();
    pushCallerQueueEntries();
    var want: [queue_capacity]u64 = undefined;
    const want_count = drainQueueCodes(&want);
    try testing.expect(want_count > 0);

    try testing.expectEqual(want_count, got_count);
    try testing.expectEqualSlices(u64, want[0..want_count], got[0..got_count]);
}

// #88 finding 2 — a handled backend failure must leave the error queue as it
// found it; residue would otherwise accumulate for the thread's lifetime.
test "backend error-queue hygiene: malformed EC public key leaves no residue (#88)" {
    c.ERR_clear_error();
    const point = malformedP256Point();

    try testing.expectError(error.IdentityElement, backend.p256.publicKeyFromRaw(&point));
    try testing.expect(c.ERR_get_error() == 0);
}

// #88 finding 2 — pre-existing caller entries (an embedder's own unread
// errors) must survive a failing wrapper call, and the wrapper's own
// entries must not linger above them.
test "backend error-queue hygiene: caller queue entries survive a failing wrapper (#88)" {
    c.ERR_clear_error();
    pushCallerQueueEntries();
    const point = malformedP256Point();
    try testing.expectError(error.IdentityElement, backend.p256.publicKeyFromRaw(&point));

    try expectQueueMatchesCallerResidue();
}

// #88 finding 2 — the guard is only safe at outermost wrappers: BoringSSL
// family queues mark with a per-entry boolean flag, so a nested mark/pop
// pair would let the outer pop drain the caller's entries. This pins the
// non-nesting rule on the one wrapper that would nest
// (privateKeyFromP256Scalar → p256PrivateKeyFromSecret).
test "backend error-queue hygiene: scalar key load does not nest guards (#88)" {
    c.ERR_clear_error();
    pushCallerQueueEntries();
    const zero_scalar: [32]u8 = @splat(0);
    try testing.expectError(
        error.LibcryptoFailed,
        backend.sign.privateKeyFromP256Scalar(&zero_scalar),
    );

    try expectQueueMatchesCallerResidue();
}

// #88 finding 2 — every round must return the queue empty. 32 rounds (> the
// 16-slot ring) give a leaked or stale mark room to manifest: a mark that is
// set but never popped would make a later round's errqExit stop above the
// residue instead of draining it.
test "backend error-queue hygiene: repeated failures leave the queue empty each round (#88)" {
    c.ERR_clear_error();
    const point = malformedP256Point();

    var round: usize = 0;
    while (round < 32) : (round += 1) {
        try testing.expectError(error.IdentityElement, backend.p256.publicKeyFromRaw(&point));
        try testing.expect(c.ERR_get_error() == 0);
    }
}

// #88 finding 2 — pins over-drain on the success path: a successful guarded
// call must leave the caller's entries intact (red if errqExit ever clears
// the whole queue). No current wrapper pushes on success, so this test does
// not distinguish defer from errdefer — the defer choice is a documented
// forward-looking contract in `openssl.zig`, not a pinned behavior.
test "backend error-queue hygiene: successful key load preserves caller entries (#88)" {
    c.ERR_clear_error();
    pushCallerQueueEntries();
    // Any in-range scalar: 0x0101…01 < the P-256 group order.
    const scalar: [32]u8 = @splat(0x01);
    var key = try backend.p256.privateKeyFromSecret(&scalar);
    defer backend.p256.freeKey(&key);

    try expectQueueMatchesCallerResidue();
}

// #88 finding 2 — the per-record decrypt path is guarded like every other
// outermost wrapper: a failed record decrypt must leave nothing behind. On
// lanes whose EVP pushes on a bad tag (BoringSSL-family) this is red without
// the guard; OpenSSL's EVP pushes nothing on a bad tag, so there the
// assertion is vacuous and the fork lanes carry the red.
test "backend error-queue hygiene: failed record decrypt leaves no residue (#88)" {
    inline for (types.aead_algorithms) |suite| {
        if (comptime !backend.supportsAlg(suite)) continue;
        c.ERR_clear_error();
        const key_bytes: [suite.keyLen()]u8 = @splat(0xab);
        const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
        const ad = "tls-record-header";
        const plaintext = "backend-aead-contract";

        var ctx: backend.aead.Context = try backend.aead.init(suite, &key_bytes);
        defer backend.aead.deinit(&ctx);

        var ciphertext: [plaintext.len]u8 = undefined;
        var tag: [backend.aead.tag_len]u8 = undefined;
        try backend.aead.encrypt(&ctx, &ciphertext, &tag, plaintext, ad, &nonce);

        tag[0] ^= 0xff;
        var decrypted: [plaintext.len]u8 = undefined;
        try testing.expectError(
            error.AuthenticationFailed,
            backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, ad, &nonce),
        );
        try testing.expect(c.ERR_get_error() == 0);
    }
}

// #88 finding 2 — the exact preservation contract on the per-record path:
// after a failed decrypt the queue holds exactly the caller's entries and
// nothing above them. Red under over-drain (an unconditional clear wipes the
// caller's entries) and, on lanes whose EVP pushes on a bad tag, under guard
// removal.
test "backend error-queue hygiene: failed decrypt preserves caller entries exactly (#88)" {
    c.ERR_clear_error();
    pushCallerQueueEntries();

    const key_bytes: [types.AeadAlgorithm.aes_128_gcm.keyLen()]u8 = @splat(0xab);
    const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
    const plaintext = "backend-aead-contract";
    var ctx: backend.aead.Context = try backend.aead.init(.aes_128_gcm, &key_bytes);
    defer backend.aead.deinit(&ctx);

    var ciphertext: [plaintext.len]u8 = undefined;
    var tag: [backend.aead.tag_len]u8 = undefined;
    try backend.aead.encrypt(&ctx, &ciphertext, &tag, plaintext, "", &nonce);

    tag[0] ^= 0xff;
    var decrypted: [plaintext.len]u8 = undefined;
    try testing.expectError(
        error.AuthenticationFailed,
        backend.aead.decrypt(&ctx, &decrypted, &ciphertext, &tag, "", &nonce),
    );

    try expectQueueMatchesCallerResidue();
}

// #88 finding 2 / #60 — directional handles are outermost guarded wrappers
// too: a failed directional decrypt leaves nothing behind. On lanes whose EVP
// pushes on a bad tag (BoringSSL-family) this is red without the guard.
test "backend error-queue hygiene: failed directional decrypt leaves no residue (#60)" {
    inline for (types.aead_algorithms) |suite| {
        if (comptime !backend.supportsAlg(suite)) continue;
        c.ERR_clear_error();
        const key_bytes: [suite.keyLen()]u8 = @splat(0xab);
        const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
        const ad = "tls-record-header";
        const plaintext = "backend-aead-directional-contract";

        var enc = try backend.aead.EncryptContext.init(suite, &key_bytes);
        defer enc.deinit();
        var dec = try backend.aead.DecryptContext.init(suite, &key_bytes);
        defer dec.deinit();

        var ciphertext: [plaintext.len]u8 = undefined;
        var tag: [backend.aead.tag_len]u8 = undefined;
        try enc.encrypt(&ciphertext, &tag, plaintext, ad, &nonce);

        tag[0] ^= 0xff;
        var decrypted: [plaintext.len]u8 = undefined;
        try testing.expectError(
            error.AuthenticationFailed,
            dec.decrypt(&decrypted, &ciphertext, &tag, ad, &nonce),
        );
        try testing.expect(c.ERR_get_error() == 0);
    }
}

// #88 finding 2 / #60 — the exact preservation contract on the directional
// path: after init, encrypt, and a failed decrypt the queue holds exactly the
// caller's entries and nothing above them.
test "backend error-queue hygiene: directional decrypt preserves caller entries (#60)" {
    c.ERR_clear_error();
    pushCallerQueueEntries();

    const key_bytes: [types.AeadAlgorithm.aes_128_gcm.keyLen()]u8 = @splat(0xab);
    const nonce: [backend.aead.nonce_len]u8 = @splat(0xcd);
    const plaintext = "backend-aead-directional-contract";
    var enc = try backend.aead.EncryptContext.init(.aes_128_gcm, &key_bytes);
    defer enc.deinit();
    var dec = try backend.aead.DecryptContext.init(.aes_128_gcm, &key_bytes);
    defer dec.deinit();

    var ciphertext: [plaintext.len]u8 = undefined;
    var tag: [backend.aead.tag_len]u8 = undefined;
    try enc.encrypt(&ciphertext, &tag, plaintext, "", &nonce);

    tag[0] ^= 0xff;
    var decrypted: [plaintext.len]u8 = undefined;
    try testing.expectError(
        error.AuthenticationFailed,
        dec.decrypt(&decrypted, &ciphertext, &tag, "", &nonce),
    );

    try expectQueueMatchesCallerResidue();
}

// #88 finding 2 — pins the actual lane behavior for DER key loads. The
// BoringSSL-family d2i key parsers call ERR_clear_error between parse
// fallbacks (aws-lc 5.5.0 evp_asn1.c, boringssl evp_asn1.cc), destroying
// pre-existing caller entries — and the guard's mark — before errqExit
// runs: caller preservation is impossible on that path there, and the
// pinned result is an empty queue (the wrapper leaves no residue of its
// own). OpenSSL's d2i path does not clear between fallbacks, so the
// caller's entries survive exactly there.
test "backend error-queue hygiene: DER key load preservation is lane-dependent (#88)" {
    c.ERR_clear_error();
    pushCallerQueueEntries();
    const bad_der = [_]u8{ 0x30, 0x03, 0x02, 0x01, 0x00 }; // Truncated DER.
    try testing.expectError(
        error.LibcryptoFailed,
        backend.sign.privateKeyFromDer(&bad_der),
    );

    if (comptime c_openssl.is_boringssl_family) {
        try testing.expect(c.ERR_get_error() == 0);
    } else {
        try expectQueueMatchesCallerResidue();
    }
}

// #88 finding 2 / #112 — scheme inference is an outermost guarded wrapper;
// a successful inference must leave the caller's queue entries intact.
test "backend error-queue hygiene: scheme inference preserves caller entries (#112)" {
    c.ERR_clear_error();
    pushCallerQueueEntries();
    const scalar: [32]u8 = @splat(0x01);
    var key = try backend.sign.privateKeyFromP256Scalar(&scalar);
    defer backend.sign.freeKey(&key);

    const scheme = try backend.sign.keyScheme(&key);
    try testing.expectEqual(SignatureAlgorithm.ecdsa_p256_sha256, scheme);

    try expectQueueMatchesCallerResidue();
}

// #88 finding 2 / #114 — the declined encrypted-PEM load is an outermost
// guarded wrapper: two failures on a quiet queue must leave it empty, so an
// unattended startup that keeps retrying encrypted keys cannot accumulate
// residue for the life of the thread. The guard pops every entry the provider
// queued on this path (removing it turns this test red). Caller preservation
// here is the same lane-dependent caveat as the DER loads above, so this pins
// only the residue axis.
test "backend error-queue hygiene: declined encrypted PEM loads leave no residue (#114)" {
    const encrypted_pems = [_][]const u8{
        fixtures.rsa_pss_key_encrypted_pkcs8_pem,
        fixtures.rsa_pss_key_encrypted_legacy_pem,
    };
    for (encrypted_pems) |pem| {
        c.ERR_clear_error();
        try testing.expectError(
            error.LibcryptoFailed,
            backend.sign.privateKeyFromPem(pem),
        );
        try testing.expect(c.ERR_get_error() == 0);
    }
}

// #88 finding 2 / #113 — a clean cert/key mismatch pushes an error-queue
// entry on every lane (X509_R_KEY_VALUES_MISMATCH) and the guard pops it,
// so the wrapper leaves no residue of its own. Caller preservation is
// lane-dependent, like the DER key loads: aws-lc's d2i_X509 clears the
// queue during SPKI conversion on every parse (x_pubkey.c reaches its
// ERR_clear_error unconditionally, even on success), so pre-existing
// caller entries cannot survive there and the pinned result is an empty
// queue. BoringSSL clears only on the SPKI-decode-failure path, and
// OpenSSL uses counted marks, so on both of those lanes the caller's
// entries survive exactly.
test "backend error-queue hygiene: cert/key mismatch preservation is lane-dependent (#113)" {
    c.ERR_clear_error();
    pushCallerQueueEntries();
    const scalar: [32]u8 = @splat(0x01);
    var key = try backend.sign.privateKeyFromP256Scalar(&scalar);
    defer backend.sign.freeKey(&key);

    try testing.expect(
        try backend.sign.privateKeyPairsWithCertificate(&key, &fixtures.rsa_pss_cert_der) == false,
    );

    if (comptime c_openssl.family == .@"aws-lc") {
        try testing.expect(c.ERR_get_error() == 0);
    } else {
        try expectQueueMatchesCallerResidue();
    }
}

// ---------------------------------------------------------------------------
// ML-DSA — error-queue hygiene for the libcrypto verify seam
// ---------------------------------------------------------------------------

const MldsaFixture = struct {
    public_key: []const u8,
    signature: []const u8,
};

fn mldsaFixture(comptime set: backend.mldsa.ParameterSet) MldsaFixture {
    return switch (set) {
        .mldsa44 => .{
            .public_key = &fixtures.mldsa44_public_key,
            .signature = &fixtures.mldsa44_signature,
        },
        .mldsa65 => .{
            .public_key = &fixtures.mldsa65_public_key,
            .signature = &fixtures.mldsa65_signature,
        },
        .mldsa87 => .{
            .public_key = &fixtures.mldsa87_public_key,
            .signature = &fixtures.mldsa87_signature,
        },
    };
}

// #88 finding 2 — a failed ML-DSA verification must leave no queue residue.
// The signature has the correct length and fails verification inside
// EVP_DigestVerify, which is the path that pushes on some lanes.
test "backend error-queue hygiene: failed ML-DSA verify leaves no residue (#88)" {
    inline for (std.enums.values(backend.mldsa.ParameterSet)) |set| {
        if (comptime !backend.mldsa.supports(set)) continue;
        c.ERR_clear_error();
        const fixture = mldsaFixture(set);
        var tampered: [backend.mldsa.ParameterSet.max_signature_len]u8 = undefined;
        @memcpy(tampered[0..fixture.signature.len], fixture.signature);
        tampered[0] ^= 1;
        try testing.expectError(
            error.SignatureVerificationFailed,
            backend.mldsa.verify(
                set,
                fixture.public_key,
                fixtures.mldsa_message,
                tampered[0..fixture.signature.len],
            ),
        );
        try testing.expect(c.ERR_get_error() == 0);
    }
}

// #88 finding 2 — the exact preservation contract: after a failed ML-DSA
// verify the queue holds exactly the caller's entries and nothing above them.
test "backend error-queue hygiene: failed ML-DSA verify preserves caller entries (#88)" {
    c.ERR_clear_error();
    pushCallerQueueEntries();

    const fixture = mldsaFixture(.mldsa65);
    var tampered: [backend.mldsa.ParameterSet.max_signature_len]u8 = undefined;
    @memcpy(tampered[0..fixture.signature.len], fixture.signature);
    tampered[0] ^= 1;
    try testing.expectError(
        error.SignatureVerificationFailed,
        backend.mldsa.verify(
            .mldsa65,
            fixture.public_key,
            fixtures.mldsa_message,
            tampered[0..fixture.signature.len],
        ),
    );

    try expectQueueMatchesCallerResidue();
}

test "rng warm-up leaves a clean queue and preserves caller errors" {
    c.ERR_clear_error();
    try backend.rng.warm();
    try testing.expect(c.ERR_get_error() == 0);
    pushCallerQueueEntries();
    try backend.rng.warm();
    try expectQueueMatchesCallerResidue();
}

test "rng warm-up reports an OpenSSL failure without leaking provider errors" {
    if (comptime !@hasDecl(c, "RAND_set0_public")) return error.SkipZigTest;

    // TEST-RAND has no seed. Install it only on this thread and reset the
    // public generator before any other test uses it.
    const rand = c.EVP_RAND_fetch(null, "TEST-RAND", null) orelse return error.TestUnexpectedResult;
    defer c.EVP_RAND_free(rand);
    {
        const ctx = c.EVP_RAND_CTX_new(rand, null) orelse return error.TestUnexpectedResult;
        if (c.RAND_set0_public(null, ctx) != 1) {
            c.EVP_RAND_CTX_free(ctx);
            return error.TestUnexpectedResult;
        }
        defer if (c.RAND_set0_public(null, null) != 1) @panic("Cannot reset the OpenSSL test RNG");
        c.ERR_clear_error();
        pushCallerQueueEntries();
        try testing.expectError(error.LibcryptoFailed, backend.rng.warm());
        try expectQueueMatchesCallerResidue();
    }
    try backend.rng.warm();
}
