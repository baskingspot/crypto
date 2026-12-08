const std = @import("std");
const Build = std.Build;

const crypto_libs = @import("src/build/crypto_libs.zig");
const translate_c = @import("src/build/translate_c.zig");

const CryptoBackend = enum { auto, native, openssl, @"aws-lc", boringssl };

pub fn build(b: *Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const crypto_backend = b.option(
        CryptoBackend,
        "crypto",
        "Crypto backend: native (default), auto, openssl, aws-lc, or boringssl; " ++
            "auto detects the libcrypto headers",
    ) orelse .native;
    const native_crypto = crypto_backend == .native;
    const approved_only = b.option(
        bool,
        "crypto-approved-only",
        "Negotiate only approved algorithms: AES-GCM cipher suites, P-256/P-384 " ++
            "groups, and the corresponding signature schemes. This is an " ++
            "algorithm policy, not a FIPS 140-3 validation claim.",
    ) orelse false;

    const build_options = b.addOptions();
    build_options.addOption(CryptoBackend, "crypto", crypto_backend);
    build_options.addOption(bool, "crypto_approved_only", approved_only);

    const libs_backend: crypto_libs.Backend = switch (crypto_backend) {
        .auto => .auto,
        .native => .auto, // unused: native links no libcrypto.
        .openssl => .openssl,
        .@"aws-lc" => .@"aws-lc",
        .boringssl => .boringssl,
    };
    const c_libs: ?crypto_libs.Libraries = if (native_crypto)
        null
    else
        crypto_libs.resolveFor(b, libs_backend);

    const mod = b.addModule("crypto", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
    });
    mod.addOptions("build_options", build_options);
    if (!native_crypto) {
        mod.link_libc = true;
        mod.linkSystemLibrary(c_libs.?.crypto, .{});
    }

    const c_modules: ?translate_c.Modules = if (native_crypto)
        null
    else
        translate_c.addModules(b, .{
            .target = target,
            .optimize = optimize,
            .libs = c_libs.?,
        });
    if (c_modules) |modules| mod.addImport("openssl_c", modules.openssl_c);

    if (b.pkg_hash.len != 0) return;

    const test_mod = b.createModule(.{
        .root_source_file = b.path("src/test.zig"),
        .target = target,
        .optimize = optimize,
    });
    test_mod.addOptions("build_options", build_options);
    if (!native_crypto) {
        test_mod.link_libc = true;
        test_mod.linkSystemLibrary(c_libs.?.crypto, .{});
    }
    if (c_modules) |modules| test_mod.addImport("openssl_c", modules.openssl_c);

    const fixtures_mod = b.createModule(.{
        .root_source_file = b.path("src/fixtures.zig"),
        .target = target,
        .optimize = optimize,
    });
    test_mod.addImport("fixtures", fixtures_mod);

    const unit_tests = b.addTest(.{ .root_module = test_mod });
    const run_unit_tests = b.addRunArtifact(unit_tests);
    b.step("test", "Run provider tests").dependOn(&run_unit_tests.step);
}
