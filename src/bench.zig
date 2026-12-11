//! The bench suite: one module per primitive family. `addMod` discovers the
//! top-level `pub fn benchmark*` declarations in each file, and the printed
//! rows carry the module name.

const testingx = @import("testingx");

const aead = @import("bench_aead.zig");
const sha2 = @import("bench_sha2.zig");

pub fn benchmarkMain(b: *testingx.B) !void {
    try b.addMod(aead);
    try b.addMod(sha2);
}
