//! Compile-time target predicates for the native assembly kernels. Runtime
//! CPU feature detection lives in `arch`.

const builtin = @import("builtin");

pub const aarch64_linux = builtin.cpu.arch == .aarch64 and builtin.os.tag == .linux;
pub const aarch64_macos = builtin.cpu.arch == .aarch64 and builtin.os.tag == .macos;
pub const aarch64_asm = aarch64_linux or aarch64_macos;
pub const x86_64_linux = builtin.cpu.arch == .x86_64 and builtin.os.tag == .linux;
