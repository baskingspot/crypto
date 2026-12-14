//! Translate-C module wiring for the libcrypto-family provider backends.

const std = @import("std");
const Build = std.Build;
const mem = std.mem;

pub fn addOpenSslModule(b: *Build, opts: struct {
    target: Build.ResolvedTarget,
    optimize: std.builtin.OptimizeMode,
    crypto_lib: []const u8,
}) *Build.Module {
    const openssl_c = b.addTranslateC(.{
        .root_source_file = b.path("src/openssl_c.h"),
        .target = opts.target,
        .optimize = opts.optimize,
    });
    openssl_c.defineCMacro("_FORTIFY_SOURCE", "0");
    linkCrypto(b, openssl_c, opts.crypto_lib);
    return bareModule(b, openssl_c);
}

/// Resolve headers through pkg-config on native targets. Non-native targets
/// spell out the include directory because translation does not link a library.
fn linkCrypto(b: *Build, tc: *Build.Step.TranslateC, module: []const u8) void {
    if (tc.target.query.isNative()) {
        tc.linkSystemLibrary(module, .{});
        return;
    }
    const includedir = mem.trim(
        u8,
        b.run(&.{ "pkg-config", "--variable=includedir", module }),
        "\n\r ",
    );
    tc.addIncludePath(.{ .cwd_relative = includedir });
}

/// Keep link selection in each consumer rather than in the translated module.
fn bareModule(b: *Build, tc: *Build.Step.TranslateC) *Build.Module {
    return b.createModule(.{
        .root_source_file = tc.getOutput(),
        .target = tc.target,
        .optimize = tc.optimize,
        .link_libc = tc.link_libc,
    });
}
