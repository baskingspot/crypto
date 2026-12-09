const backend = @import("backend.zig");

test {
    _ = backend;
    _ = @import("entropy.zig");
    _ = @import("backend_native.zig");
    _ = @import("backend_primitive_tests.zig");
    if (comptime !backend.native_selected) {
        _ = @import("backend_libcrypto_primitive_tests.zig");
        _ = @import("backend_native_mlkem_tests.zig");
    }
}
