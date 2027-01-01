//! Crypto primitives for Zig with a native or libcrypto backend behind one interface.

const backend = @import("backend.zig");

pub const aes = @import("aes.zig");
pub const active = backend.active;
pub const aead = backend.aead;
pub const AeadAlgorithm = backend.AeadAlgorithm;
pub const approved_only = backend.approved_only;
pub const Backend = backend.Backend;
pub const CurveId = backend.CurveId;
pub const kem = backend.kem;
pub const mldsa = backend.mldsa;
pub const p256 = backend.p256;
pub const p384 = backend.p384;
pub const p521 = backend.p521;
pub const ParameterSet = backend.ParameterSet;
pub const rng = backend.rng;
pub const scrypt = backend.scrypt;
pub const sha2 = backend.sha2;
pub const sign = backend.sign;
pub const SignatureAlgorithm = backend.SignatureAlgorithm;
pub const supportsAlg = backend.supportsAlg;
pub const supportsCurve = backend.supportsCurve;
pub const supportsParameterSet = backend.supportsParameterSet;
pub const supportsScheme = backend.supportsScheme;
pub const x25519 = backend.x25519;
pub const ecdsa = @import("ecdsa.zig");
pub const ed25519 = @import("ed25519_convert.zig");
pub const entropy = @import("entropy.zig");
pub const hmac = @import("hmac.zig");
pub const hpke = @import("hpke.zig");
pub const key_encode = @import("key_encode.zig");
pub const rsa = @import("rsa.zig");
pub const x509 = @import("x509.zig");
