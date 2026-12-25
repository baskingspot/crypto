//! File-output helpers for `scute`.
//!
//! Secret outputs are created with mode 0600 and O_EXCL semantics so a
//! pre-existing file or symlink cannot redirect or expose key material.
//! Overwriting an existing regular file requires an explicit `force`.

const std = @import("std");
const Io = std.Io;

const stdx = @import("stdx");

const secret_permissions: Io.File.Permissions = if (@hasDecl(
    Io.File.Permissions,
    "fromMode",
))
    Io.File.Permissions.fromMode(0o600)
else
    .default_file;

/// Write secret bytes to `path` with mode 0600. New paths are created
/// exclusively. With `force`, an existing ordinary file may be truncated and
/// rewritten; symlinks and non-regular files are always refused.
pub fn writeSecret(io: Io, path: []const u8, data: []const u8, force: bool) !void {
    if (!force) return createExclusive(io, path, data);

    const dir = Io.Dir.cwd();
    const st = dir.statFile(io, path, .{ .follow_symlinks = false }) catch |err| switch (err) {
        error.FileNotFound => return createExclusive(io, path, data),
        else => return err,
    };
    if (st.kind != .file) return refuseNonRegular(path);

    const file = dir.openFile(io, path, .{
        .mode = .write_only,
        .follow_symlinks = false,
    }) catch |err| return mapOpenError(path, err);
    defer file.close(io);
    const opened = try file.stat(io);
    if (opened.kind != .file) return refuseNonRegular(path);
    try file.setPermissions(io, secret_permissions);
    try file.setLength(io, 0);
    try file.writeStreamingAll(io, data);
}

fn createExclusive(io: Io, path: []const u8, data: []const u8) !void {
    const dir = Io.Dir.cwd();
    var file = dir.createFile(io, path, .{
        .exclusive = true,
        .permissions = secret_permissions,
    }) catch |err| switch (err) {
        error.PathAlreadyExists => {
            const existing: ?Io.File.Stat = dir.statFile(
                io,
                path,
                .{ .follow_symlinks = false },
            ) catch null;
            if (existing) |st| {
                if (st.kind != .file) return refuseNonRegular(path);
            }
            stdx.stdio.err.print(
                "scute: {s} already exists; use --force to overwrite\n",
                .{path},
            );
            return err;
        },
        else => return err,
    };
    var keep = false;
    defer {
        file.close(io);
        if (!keep) dir.deleteFile(io, path) catch {};
    }
    try file.setPermissions(io, secret_permissions);
    try file.writeStreamingAll(io, data);
    keep = true;
}

fn refuseNonRegular(path: []const u8) error{NotRegularFile} {
    stdx.stdio.err.print(
        "scute: refusing to overwrite non-regular file or symlink '{s}'\n",
        .{path},
    );
    return error.NotRegularFile;
}

fn mapOpenError(path: []const u8, err: Io.File.OpenError) Io.File.OpenError {
    if (err == error.SymLinkLoop) {
        stdx.stdio.err.print(
            "scute: refusing to follow symlink '{s}'\n",
            .{path},
        );
    }
    return err;
}
