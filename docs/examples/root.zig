//! Every example the guide embeds. Each file is a complete program that
//! `zig build test` compiles and runs, so a guide page cannot show code that
//! does not build.

const std = @import("std");

pub const ed25519_x25519 = @import("ed25519_x25519.zig");
pub const hash_hmac = @import("hash_hmac.zig");
pub const hpke = @import("hpke.zig");
pub const key_agreement = @import("key_agreement.zig");
pub const key_encode = @import("key_encode.zig");
pub const mldsa = @import("mldsa.zig");
pub const mlkem = @import("mlkem.zig");
pub const rng = @import("rng.zig");
pub const scrypt = @import("scrypt.zig");
pub const seal_open = @import("seal_open.zig");
pub const sign_verify = @import("sign_verify.zig");
pub const x509 = @import("x509.zig");

test {
    std.testing.refAllDecls(@This());
}
