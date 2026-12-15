//! Platform entropy for keypair convenience constructors.
//!
//! This stays intentionally narrower than `std.Io`: callers stay Sans-I/O,
//! while key generation needs only the local OS CSPRNG syscall.

const std = @import("std");
const c = std.c;
const panic = std.debug.panic;
const linux = std.os.linux;
const posix = std.posix;
const testing = std.testing;
const builtin = @import("builtin");

const has_arc4random = builtin.link_libc and @TypeOf(c.arc4random_buf) != void;

comptime {
    if (!has_arc4random and builtin.os.tag != .linux)
        @compileError(
            "crypto entropy: unsupported target; requires libc arc4random_buf " ++
                "or Linux getrandom",
        );
}

/// Fill `buf` from the OS CSPRNG. Aborts the process if the OS CSPRNG is
/// unavailable — an unrecoverable condition (arc4random_buf cannot fail;
/// getrandom flags=0 only fails on EFAULT/EINVAL/ENOSYS, i.e. programming or
/// kernel bugs; EINTR is retried). Mirrors the syscall choice of std.Io's
/// randomSecure: arc4random_buf where the libc provides it, then getrandom.
///
/// Health rationale: trust the kernel-initialized and kernel-maintained CSPRNG
/// rather than adding userspace statistical checks. arc4random_buf cannot
/// report failure; getrandom with flags=0 waits for initialization, and any
/// error other than EINTR panics. No homegrown statistical test is presented
/// as an SP 800-90B startup or continuous health test.
pub fn fill(buf: []u8) void {
    if (comptime has_arc4random) {
        c.arc4random_buf(buf.ptr, buf.len);
        return;
    }

    if (comptime builtin.os.tag == .linux) {
        const getrandom = if (builtin.link_libc and @TypeOf(c.getrandom) != void)
            c.getrandom
        else
            linux.getrandom;
        var remaining = buf;
        while (remaining.len != 0) {
            const rc = getrandom(remaining.ptr, remaining.len, 0);
            switch (posix.errno(rc)) {
                .SUCCESS => remaining = remaining[@intCast(rc)..],
                .INTR => continue,
                else => |e| panic(
                    "crypto: OS CSPRNG getrandom failed with {t}; " ++
                        "cannot generate key material without entropy",
                    .{e},
                ),
            }
        }
        return;
    }

    unreachable;
}

test "fill writes caller buffer" {
    var buf: [32]u8 = @splat(0);
    fill(&buf);

    var zeroes: [32]u8 = @splat(0);
    try testing.expect(!std.mem.eql(u8, &buf, &zeroes));
}
