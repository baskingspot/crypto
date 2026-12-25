//! X25519, P-256 and P-384 ECDH, and ECDSA P-256 and P-384. Keys are created
//! once; the loop measures the scalar operation.

const crypto = @import("crypto");
const testingx = @import("testingx");

const alice_secret: crypto.x25519.SecretKey = @splat(0x11);
const bob_secret: crypto.x25519.SecretKey = @splat(0x22);
const alice_p384_secret: crypto.p384.Scalar = @splat(0x11);
const bob_p384_secret: crypto.p384.Scalar = @splat(0x22);
const alice_p521_secret: crypto.p521.Scalar = blk: {
    var scalar: crypto.p521.Scalar = @splat(0);
    scalar[65] = 0x11;
    break :blk scalar;
};
const bob_p521_secret: crypto.p521.Scalar = blk: {
    var scalar: crypto.p521.Scalar = @splat(0);
    scalar[65] = 0x22;
    break :blk scalar;
};
const message = "crypto bench ECDSA";

pub fn benchmarkX25519SharedSecret(b: *testingx.B) !void {
    var alice = try crypto.x25519.privateKeyFromSecret(&alice_secret);
    defer crypto.x25519.freeKey(&alice);

    var bob = try crypto.x25519.privateKeyFromSecret(&bob_secret);
    defer crypto.x25519.freeKey(&bob);
    const bob_public_bytes = try crypto.x25519.rawPublicKeyFromPrivate(&bob);
    var bob_public = try crypto.x25519.publicKeyFromRaw(&bob_public_bytes);
    defer crypto.x25519.freeKey(&bob_public);

    var out: crypto.x25519.SharedSecret = undefined;
    var sink: usize = 0;
    defer b.keepAlive(sink);
    while (try b.loop()) {
        try crypto.x25519.sharedSecretDerive(&alice, &bob_public, &out);
        sink +%= out[0];
    }
}

pub fn benchmarkP256Ecdh(b: *testingx.B) !void {
    var alice = try crypto.p256.ecdhKeyFromSecret(&alice_secret);
    defer crypto.p256.freeKey(&alice);

    const bob_public_bytes = try crypto.p256.publicFromSecret(&bob_secret);
    var bob_public = try crypto.p256.publicKeyFromRaw(&bob_public_bytes);
    defer crypto.p256.freeKey(&bob_public);

    var out: crypto.p256.SharedSecret = undefined;
    var sink: usize = 0;
    defer b.keepAlive(sink);
    while (try b.loop()) {
        try crypto.p256.sharedSecretDerive(&alice, &bob_public, &out);
        sink +%= out[0];
    }
}

pub fn benchmarkEd25519Sign(b: *testingx.B) !void {
    const seed: crypto.sign.Ed25519Seed = @splat(0x42);
    var key = try crypto.sign.privateKeyFromEd25519Seed(&seed);
    defer crypto.sign.freeKey(&key);

    var out: crypto.sign.Ed25519SignatureBuffer = undefined;
    var sink: usize = 0;
    defer b.keepAlive(sink);
    while (try b.loop()) {
        const signature = try crypto.sign.sign(&key, .ed25519, message, &out, .deterministic);
        sink +%= signature[0];
    }
}

pub fn benchmarkEcdsaP256Sign(b: *testingx.B) !void {
    var scalar: crypto.p256.Scalar = @splat(0);
    scalar[31] = 1;
    var key = try crypto.sign.privateKeyFromP256Scalar(&scalar);
    defer crypto.sign.freeKey(&key);

    var out: crypto.sign.EcdsaP256SignatureBuffer = undefined;
    var sink: usize = 0;
    defer b.keepAlive(sink);
    while (try b.loop()) {
        const signature = try crypto.sign.sign(
            &key,
            .ecdsa_p256_sha256,
            message,
            &out,
            .deterministic,
        );
        sink +%= signature[0];
    }
}

pub fn benchmarkEcdsaP256Verify(b: *testingx.B) !void {
    var scalar: crypto.p256.Scalar = @splat(0);
    scalar[31] = 1;
    var private_key = try crypto.sign.privateKeyFromP256Scalar(&scalar);
    defer crypto.sign.freeKey(&private_key);
    const public_bytes = try crypto.p256.publicFromSecret(&scalar);
    var key = try crypto.p256.publicKeyFromRaw(&public_bytes);
    defer crypto.p256.freeKey(&key);

    var signature_buf: crypto.sign.EcdsaP256SignatureBuffer = undefined;
    const signature = try crypto.sign.sign(
        &private_key,
        .ecdsa_p256_sha256,
        message,
        &signature_buf,
        .deterministic,
    );
    var sink: usize = 0;
    defer b.keepAlive(sink);
    while (try b.loop()) {
        try crypto.sign.verify(&key, .ecdsa_p256_sha256, message, signature);
        sink +%= signature[0];
    }
}

pub fn benchmarkP384Ecdh(b: *testingx.B) !void {
    var alice = try crypto.p384.privateKeyFromSecret(&alice_p384_secret);
    defer crypto.p384.freeKey(&alice);

    var bob = try crypto.p384.privateKeyFromSecret(&bob_p384_secret);
    defer crypto.p384.freeKey(&bob);
    const bob_public_bytes = try crypto.p384.rawPublicKeyFromPrivate(&bob);
    var bob_public = try crypto.p384.publicKeyFromRaw(&bob_public_bytes);
    defer crypto.p384.freeKey(&bob_public);

    var out: crypto.p384.SharedSecret = undefined;
    var sink: usize = 0;
    defer b.keepAlive(sink);
    while (try b.loop()) {
        try crypto.p384.sharedSecretDerive(&alice, &bob_public, &out);
        sink +%= out[0];
    }
}

pub fn benchmarkEcdsaP384Sign(b: *testingx.B) !void {
    var scalar: crypto.p384.Scalar = @splat(0);
    scalar[47] = 1;
    var key = try crypto.sign.privateKeyFromP384Scalar(&scalar);
    defer crypto.sign.freeKey(&key);

    var out: crypto.sign.EcdsaP384SignatureBuffer = undefined;
    var sink: usize = 0;
    defer b.keepAlive(sink);
    while (try b.loop()) {
        const signature = try crypto.sign.sign(
            &key,
            .ecdsa_p384_sha384,
            message,
            &out,
            .deterministic,
        );
        sink +%= signature[0];
    }
}

pub fn benchmarkEcdsaP384Verify(b: *testingx.B) !void {
    var scalar: crypto.p384.Scalar = @splat(0);
    scalar[47] = 1;
    var private_key = try crypto.sign.privateKeyFromP384Scalar(&scalar);
    defer crypto.sign.freeKey(&private_key);
    const public_bytes = try crypto.p384.rawPublicKeyFromPrivate(&private_key);
    var key = try crypto.p384.publicKeyFromRaw(&public_bytes);
    defer crypto.p384.freeKey(&key);

    var signature_buf: crypto.sign.EcdsaP384SignatureBuffer = undefined;
    const signature = try crypto.sign.sign(
        &private_key,
        .ecdsa_p384_sha384,
        message,
        &signature_buf,
        .deterministic,
    );
    var sink: usize = 0;
    defer b.keepAlive(sink);
    while (try b.loop()) {
        try crypto.sign.verify(&key, .ecdsa_p384_sha384, message, signature);
        sink +%= signature[0];
    }
}

pub fn benchmarkP521Ecdh(b: *testingx.B) !void {
    var alice = try crypto.p521.privateKeyFromSecret(&alice_p521_secret);
    defer crypto.p521.freeKey(&alice);

    var bob = try crypto.p521.privateKeyFromSecret(&bob_p521_secret);
    defer crypto.p521.freeKey(&bob);
    const bob_public_bytes = try crypto.p521.rawPublicKeyFromPrivate(&bob);
    var bob_public = try crypto.p521.publicKeyFromRaw(&bob_public_bytes);
    defer crypto.p521.freeKey(&bob_public);

    var out: crypto.p521.SharedSecret = undefined;
    var sink: usize = 0;
    defer b.keepAlive(sink);
    while (try b.loop()) {
        try crypto.p521.sharedSecretDerive(&alice, &bob_public, &out);
        sink +%= out[0];
    }
}

pub fn benchmarkEcdsaP521Sign(b: *testingx.B) !void {
    var scalar: crypto.p521.Scalar = @splat(0);
    scalar[65] = 1;
    var key = try crypto.sign.privateKeyFromP521Scalar(&scalar);
    defer crypto.sign.freeKey(&key);

    var out: crypto.sign.EcdsaP521SignatureBuffer = undefined;
    var sink: usize = 0;
    defer b.keepAlive(sink);
    while (try b.loop()) {
        const signature = try crypto.sign.sign(
            &key,
            .ecdsa_p521_sha512,
            message,
            &out,
            .deterministic,
        );
        sink +%= signature[0];
    }
}

pub fn benchmarkEcdsaP521Verify(b: *testingx.B) !void {
    var scalar: crypto.p521.Scalar = @splat(0);
    scalar[65] = 1;
    var private_key = try crypto.sign.privateKeyFromP521Scalar(&scalar);
    defer crypto.sign.freeKey(&private_key);
    const public_bytes = try crypto.p521.rawPublicKeyFromPrivate(&private_key);
    var key = try crypto.p521.publicKeyFromRaw(&public_bytes);
    defer crypto.p521.freeKey(&key);

    var signature_buf: crypto.sign.EcdsaP521SignatureBuffer = undefined;
    const signature = try crypto.sign.sign(
        &private_key,
        .ecdsa_p521_sha512,
        message,
        &signature_buf,
        .deterministic,
    );
    var sink: usize = 0;
    defer b.keepAlive(sink);
    while (try b.loop()) {
        try crypto.sign.verify(&key, .ecdsa_p521_sha512, message, signature);
        sink +%= signature[0];
    }
}
