//! scrypt parameter validation shared by every backend.
//!
//! The bounds match RFC 7914 and the libcrypto families so a parameter set
//! either passes preflight on every lane or fails with the same error. The
//! memory requirement is the exact `Blen + Vlen` layout OpenSSL uses and the
//! same total std's native implementation allocates.

const std = @import("std");
const testing = std.testing;

pub const Params = struct {
    /// log2(N), where N is the CPU/memory cost parameter.
    log2_n: u8,
    /// Block size parameter r.
    r: u32,
    /// Parallelization parameter p.
    p: u32,
};

pub const Error = error{
    WeakParameters,
    WorkFactorTooHigh,
    OutputTooLong,
    OutOfMemory,
    LibcryptoFailed,
};

/// Largest log2(N) accepted on every lane. BoringSSL and AWS-LC cap N at 2^32.
pub const max_log2_n: u8 = 32;

/// Maximum `r * p` that keeps `128 * r * p` inside the `u30` arithmetic
/// std'crypto/scrypt uses and OpenSSL's 32-bit PBKDF2 output length check.
const max_pr = std.math.maxInt(u30) / 128;

pub fn validate(derived_key_len: usize, params: Params, max_log2_n_allowed: u8) Error!void {
    if (derived_key_len == 0) return error.WeakParameters;
    if (derived_key_len / 32 >= std.math.maxInt(u32)) return error.OutputTooLong;
    if (params.log2_n > max_log2_n_allowed) return error.WorkFactorTooHigh;
    if (params.log2_n == 0 or params.log2_n > max_log2_n) return error.WeakParameters;
    if (params.r == 0 or params.p == 0) return error.WeakParameters;

    const rp = @as(u64, params.r) * @as(u64, params.p);
    if (rp >= (@as(u64, 1) << 30) or rp > max_pr) return error.WeakParameters;

    // RFC 7914 §6: N < 2^(128*r/8) = 2^(16*r).
    if (16 * @as(u64, params.r) <= 63 and
        @as(u64, params.log2_n) >= 16 * @as(u64, params.r))
    {
        return error.WeakParameters;
    }

    const n: u128 = @as(u128, 1) << @intCast(params.log2_n);
    const required = 128 * @as(u128, params.r) * (n + @as(u128, params.p) + 2);
    if (required > std.math.maxInt(usize)) return error.WeakParameters;
}

/// Bytes needed for the scrypt scratch buffers. Call after `validate`.
pub fn requiredMemory(params: Params) usize {
    const n: u128 = @as(u128, 1) << @intCast(params.log2_n);
    const required = 128 * @as(u128, params.r) * (n + @as(u128, params.p) + 2);
    return @intCast(required);
}

test "scrypt requiredMemory matches the age default" {
    const params: Params = .{ .log2_n = 18, .r = 8, .p = 1 };
    try testing.expectEqual(@as(usize, 268_438_528), requiredMemory(params));
    try validate(32, params, 18);
    try testing.expectError(
        error.WorkFactorTooHigh,
        validate(32, params, 17),
    );
    try testing.expectError(
        error.WeakParameters,
        validate(32, .{ .log2_n = 0, .r = 8, .p = 1 }, 18),
    );
    try testing.expectError(
        error.WeakParameters,
        validate(32, .{ .log2_n = 18, .r = 0, .p = 1 }, 18),
    );
    try testing.expectError(
        error.WeakParameters,
        validate(32, .{ .log2_n = 18, .r = 8, .p = 0 }, 18),
    );
    try testing.expectError(
        error.WeakParameters,
        validate(32, .{ .log2_n = 16, .r = 1, .p = 1 }, 18),
    );

    // r * p at the largest u30-safe value is accepted; one more overflows
    // 128 * r * p in u30 arithmetic.
    const at_limit: Params = .{ .log2_n = 1, .r = 8, .p = 1_048_575 };
    try validate(32, at_limit, 18);
    try testing.expectEqual(@as(usize, 1_073_744_896), requiredMemory(at_limit));
    try testing.expectError(
        error.WeakParameters,
        validate(32, .{ .log2_n = 1, .r = 8, .p = 1_048_576 }, 18),
    );
    try validate(32, .{ .log2_n = 1, .r = 8_388_607, .p = 1 }, 18);
    try testing.expectError(
        error.WeakParameters,
        validate(32, .{ .log2_n = 1, .r = 8_388_608, .p = 1 }, 18),
    );
}
