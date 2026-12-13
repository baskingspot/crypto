const backend = @import("backend.zig");

test {
    _ = backend;
    _ = @import("buffer.zig");
    _ = @import("entropy.zig");
    _ = @import("rsa.zig");
    _ = @import("rsa_wycheproof.zig");
    _ = @import("backend/native.zig");
    _ = @import("backend/native_key_loader_tests.zig");
    _ = @import("backend/native_mlkem_acvp_tests.zig");
    _ = @import("backend/kem_contract_tests.zig");
    _ = @import("backend/native_fuzz_tests.zig");
    _ = @import("backend/mldsa_acvp_tests.zig");
    _ = @import("backend/primitive_tests.zig");
    _ = @import("aead_conformance_tests.zig");
    _ = @import("sha2_conformance_tests.zig");
    if (comptime !backend.native_selected) {
        _ = @import("backend/libcrypto_primitive_tests.zig");
        _ = @import("backend/native_mlkem_tests.zig");
    }
}
