const backend = @import("backend.zig");

test {
    _ = backend;
    _ = @import("aes.zig");
    _ = @import("aes_ct.zig");
    _ = @import("der.zig");
    _ = @import("ed25519.zig");
    _ = @import("ed25519_convert.zig");
    _ = @import("entropy.zig");
    _ = @import("hmac.zig");
    _ = @import("hpke.zig");
    _ = @import("key_encode.zig");
    _ = @import("mldsa_native.zig");
    _ = @import("rsa.zig");
    _ = @import("rsa_oaep_wycheproof.zig");
    _ = @import("scrypt_params.zig");
    _ = @import("scrypt_tests.zig");
    _ = @import("rsa_wycheproof.zig");
    _ = @import("backend/native.zig");
    _ = @import("backend/native_key_loader_tests.zig");
    _ = @import("backend/native_mlkem_acvp_tests.zig");
    _ = @import("backend/kem_contract_tests.zig");
    _ = @import("backend/native_fuzz_tests.zig");
    _ = @import("backend/mldsa_acvp_tests.zig");
    _ = @import("backend/ec_tests.zig");
    _ = @import("backend/aead_tests.zig");
    _ = @import("backend/sha2_tests.zig");
    _ = @import("backend/mldsa_tests.zig");
    _ = @import("aead_conformance_tests.zig");
    _ = @import("sha2_conformance_tests.zig");
    _ = @import("x509.zig");
    if (comptime !backend.native_selected) {
        _ = @import("backend/libcrypto_ec_tests.zig");
        _ = @import("backend/libcrypto_sign_tests.zig");
        _ = @import("backend/libcrypto_errq_tests.zig");
        _ = @import("backend/libcrypto_x509_tests.zig");
        _ = @import("backend/native_mlkem_tests.zig");
    }
}
