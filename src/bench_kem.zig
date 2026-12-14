//! ML-KEM key generation, encapsulation, and decapsulation. The key handles
//! are created once; the loop measures the primitive operation.

const crypto = @import("crypto");
const testingx = @import("testingx");

fn keygen(b: *testingx.B, parameter_set: crypto.ParameterSet) !void {
    var public_buf: crypto.kem.PublicKeyBuffer = undefined;
    var sink: usize = 0;
    defer b.keepAlive(sink);
    while (try b.loop()) {
        var key = try crypto.kem.kemKeygen(parameter_set);
        const public = try crypto.kem.kemPublic(&key, &public_buf);
        sink +%= public[0];
        crypto.kem.freeKey(&key);
    }
}

fn encapsulate(b: *testingx.B, parameter_set: crypto.ParameterSet) !void {
    var key = try crypto.kem.kemKeygen(parameter_set);
    defer crypto.kem.freeKey(&key);

    var public_buf: crypto.kem.PublicKeyBuffer = undefined;
    const public = try crypto.kem.kemPublic(&key, &public_buf);

    var peer: crypto.kem.KemPeerKey = undefined;
    defer crypto.kem.freeKey(&peer);
    peer = try crypto.kem.kemLoadPublic(parameter_set, public);

    var ciphertext: crypto.kem.CiphertextBuffer = undefined;
    var secret: crypto.kem.SharedSecret = undefined;
    var sink: usize = 0;
    defer b.keepAlive(sink);
    while (try b.loop()) {
        const out = try crypto.kem.kemEncapsulate(parameter_set, &peer, &ciphertext, &secret);
        sink +%= out.ciphertext[0];
    }
}

fn decapsulate(b: *testingx.B, parameter_set: crypto.ParameterSet) !void {
    var key = try crypto.kem.kemKeygen(parameter_set);
    defer crypto.kem.freeKey(&key);

    var public_buf: crypto.kem.PublicKeyBuffer = undefined;
    const public = try crypto.kem.kemPublic(&key, &public_buf);

    var peer: crypto.kem.KemPeerKey = undefined;
    defer crypto.kem.freeKey(&peer);
    peer = try crypto.kem.kemLoadPublic(parameter_set, public);

    var ciphertext: crypto.kem.CiphertextBuffer = undefined;
    var encapsulated_secret: crypto.kem.SharedSecret = undefined;
    const encapsulated = try crypto.kem.kemEncapsulate(
        parameter_set,
        &peer,
        &ciphertext,
        &encapsulated_secret,
    );

    var opened: crypto.kem.SharedSecret = undefined;
    var sink: usize = 0;
    defer b.keepAlive(sink);
    while (try b.loop()) {
        const secret = try crypto.kem.kemDecapsulate(
            parameter_set,
            &key,
            encapsulated.ciphertext,
            &opened,
        );
        sink +%= secret[0];
    }
}

pub fn benchmarkMlKem768Keygen(b: *testingx.B) !void {
    try keygen(b, .mlkem768);
}

pub fn benchmarkMlKem768Encapsulate(b: *testingx.B) !void {
    try encapsulate(b, .mlkem768);
}

pub fn benchmarkMlKem768Decapsulate(b: *testingx.B) !void {
    try decapsulate(b, .mlkem768);
}

pub fn benchmarkMlKem1024Keygen(b: *testingx.B) !void {
    try keygen(b, .mlkem1024);
}

pub fn benchmarkMlKem1024Encapsulate(b: *testingx.B) !void {
    try encapsulate(b, .mlkem1024);
}

pub fn benchmarkMlKem1024Decapsulate(b: *testingx.B) !void {
    try decapsulate(b, .mlkem1024);
}
