//! pkg-config module names for the libcrypto family.
//!
//! The libraries behind all three supported backends share one API surface and
//! two pkg-config spellings. OpenSSL, BoringSSL, and the aws-lc package that
//! installs OpenSSL's filenames answer to `libcrypto`. The aws-lc package that
//! installs suffixed libraries answers to `libcrypto-awslc` and ships no
//! unsuffixed module at all, so a literal `-lcrypto` resolves nowhere and the
//! translate-c header search gets no include directory.
//!
//! `linkSystemLibrary` reads the module's own Cflags and Libs when pkg-config
//! finds it, so naming the right module fixes the headers and the link
//! together. It emits no extra `-laws-lc` for the product module, which is why
//! the library module below is preferred over `aws-lc`.

const std = @import("std");
const Build = std.Build;

/// The libcrypto family this build was told to use. `auto` keeps the
/// discovery order; an explicit backend must name its own module even when a
/// second family's pkg-config files are on the path.
pub const Backend = enum { auto, openssl, @"aws-lc", boringssl };

/// Resolve the `linkSystemLibrary` name for libcrypto: `libcrypto`,
/// `libcrypto-awslc`, or bare `crypto` when neither pkg-config module exists.
pub fn resolveFor(b: *Build, backend: Backend) []const u8 {
    // An explicit aws-lc build picks the suffixed module first. A shell that
    // carries both OpenSSL and aws-lc puts `libcrypto.pc` on the path too, and
    // the unqualified lookup would translate OpenSSL's headers under an
    // aws-lc build.
    if (backend == .@"aws-lc") {
        if (hasModule(b, "libcrypto-awslc")) return "libcrypto-awslc";
    }
    if (hasModule(b, "libcrypto")) return "libcrypto";
    if (hasModule(b, "libcrypto-awslc")) return "libcrypto-awslc";
    // No pkg-config file in either spelling (or no pkg-config at all): fall
    // back to the library name so Zig's own `-l` search applies.
    return "crypto";
}

fn hasModule(b: *Build, module: []const u8) bool {
    const result = b.runFallible(
        &.{ "pkg-config", "--exists", module },
        .{ .stderr_behavior = .ignore },
    );
    return switch (result) {
        .success => true,
        else => false,
    };
}
