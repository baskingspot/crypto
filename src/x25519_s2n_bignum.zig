// SPDX-License-Identifier: Apache-2.0 OR ISC
// Changed for Zig from AWS-LC v5.18.0; see THIRD_PARTY.md.
//! AWS-LC's s2n-bignum X25519 kernels for aarch64 (Linux, macOS) and x86_64 Linux.
//!
//! Scalars and coordinates are RFC 7748 little-endian byte strings. The shim
//! clamps a private copy, rejects an all-zero shared secret, and wipes the
//! copy. x86_64 uses the BMI2/ADX kernels only when both features are present;
//! aarch64 uses the high-multiplier-throughput kernels on Apple Silicon and
//! Neoverse V1/V2/V3. Every other target retains std.crypto.dh.X25519 in the
//! native backend.
//!
//! Derived from AWS-LC v5.18.0 (aab3ef02096e74352532e22ed1664588d65aad90),
//! crypto/fipsmodule/curve25519/curve25519_s2n_bignum_asm.c and
//! third_party/s2n-bignum/s2n-bignum_aws-lc.h.

const std = @import("std");
const crypto = std.crypto;
const testing = std.testing;

const arch = @import("arch");
const stdx = @import("stdx");
const ct = stdx.ct;

const cpu = @import("cpu.zig");
const aarch64_asm = cpu.aarch64_asm;
const x86_64_linux = cpu.x86_64_linux;

pub const compiled = aarch64_asm or x86_64_linux;

const Variant = enum { generic, alt };

extern fn baskingspot_s2n_curve25519_x25519_byte(
    out: *[32]u8,
    scalar: *const [32]u8,
    point: *const [32]u8,
) callconv(.c) void;
extern fn baskingspot_s2n_curve25519_x25519_byte_alt(
    out: *[32]u8,
    scalar: *const [32]u8,
    point: *const [32]u8,
) callconv(.c) void;
extern fn baskingspot_s2n_curve25519_x25519base_byte(
    out: *[32]u8,
    scalar: *const [32]u8,
) callconv(.c) void;
extern fn baskingspot_s2n_curve25519_x25519base_byte_alt(
    out: *[32]u8,
    scalar: *const [32]u8,
) callconv(.c) void;

fn x86UseAlt() bool {
    // AWS-LC's selector is inverted: _alt is the generic x86_64 kernel. The
    // non-alt kernel uses MULX/ADCX/ADOX and therefore requires BMI2 and ADX.
    const info = arch.x86_64.detect();
    return !(info.has(.bmi2) and info.has(.adx));
}

fn aarch64HasWideMultiplier() bool {
    if (comptime cpu.aarch64_macos) return true;
    if (comptime cpu.aarch64_linux) {
        // Match CRYPTO_is_ARMv8_wide_multiplier_capable(). MIDR_EL1 is readable
        // by userspace only when Linux advertises CPUID in AT_HWCAP.
        const info = arch.aarch64.detect();
        const implementer = info.implementer orelse return false;
        const part = info.part orelse return false;
        return implementer == 0x41 and (part == 0xd40 or part == 0xd4f or part == 0xd84);
    }
    return false;
}

fn armUseAlt() bool {
    return aarch64HasWideMultiplier();
}

fn variantAvailable(comptime variant: Variant) bool {
    if (comptime x86_64_linux and variant == .generic) return !x86UseAlt();
    return true;
}

fn useAlt() bool {
    return if (comptime x86_64_linux) x86UseAlt() else armUseAlt();
}

/// Both supported architectures have a baseline kernel. Other targets use std.
pub fn available() bool {
    return compiled;
}

fn clampedScalar(private: *const [32]u8) [32]u8 {
    var scalar = private.*;
    scalar[0] &= 248;
    scalar[31] &= 127;
    scalar[31] |= 64;
    return scalar;
}

fn sharedSecretVariant(
    comptime variant: Variant,
    out: *[32]u8,
    private: *const [32]u8,
    peer: *const [32]u8,
) error{IdentityElement}!void {
    var scalar = clampedScalar(private);
    defer crypto.secureZero(u8, &scalar);

    switch (variant) {
        .generic => baskingspot_s2n_curve25519_x25519_byte(out, &scalar, peer),
        .alt => baskingspot_s2n_curve25519_x25519_byte_alt(out, &scalar, peer),
    }

    // RFC 7748 §6.1: the assembly deliberately leaves this check to its caller.
    var is_zero = ct.isZero(out);
    ct.declassify(&is_zero);
    if (is_zero != 0) return error.IdentityElement;
}

pub fn sharedSecret(
    out: *[32]u8,
    private: *const [32]u8,
    peer: *const [32]u8,
) error{IdentityElement}!void {
    if (useAlt()) return sharedSecretVariant(.alt, out, private, peer);
    return sharedSecretVariant(.generic, out, private, peer);
}

fn publicFromPrivateVariantInto(
    comptime variant: Variant,
    out: *[32]u8,
    private: *const [32]u8,
) void {
    var scalar = clampedScalar(private);
    defer crypto.secureZero(u8, &scalar);
    switch (variant) {
        .generic => baskingspot_s2n_curve25519_x25519base_byte(out, &scalar),
        .alt => baskingspot_s2n_curve25519_x25519base_byte_alt(out, &scalar),
    }
}

fn publicFromPrivateVariant(comptime variant: Variant, private: *const [32]u8) [32]u8 {
    var out: [32]u8 = undefined;
    publicFromPrivateVariantInto(variant, &out, private);
    return out;
}

pub fn publicFromPrivate(private: *const [32]u8) [32]u8 {
    if (useAlt()) return publicFromPrivateVariant(.alt, private);
    return publicFromPrivateVariant(.generic, private);
}

fn testHex(comptime encoded: []const u8) [encoded.len / 2]u8 {
    var out: [encoded.len / 2]u8 = undefined;
    for (0..out.len) |i| {
        out[i] = (std.fmt.charToDigit(encoded[i * 2], 16) catch unreachable) << 4 |
            (std.fmt.charToDigit(encoded[i * 2 + 1], 16) catch unreachable);
    }
    return out;
}

test "s2n-bignum X25519 variants match RFC 7748 and std over random scalars" {
    if (comptime !compiled) return error.SkipZigTest;

    const scalar: [32]u8 = testHex(
        "a546e36bf0527c9d3b16154b82465edd62144c0ac1fc5a18506a2244ba449ac4",
    );
    const peer: [32]u8 = testHex(
        "e6db6867583030db3594c1a424b15f7c726624ec26b3353b10a903a6d0ab1c4c",
    );
    const expected: [32]u8 = testHex(
        "c3da55379de9c6908e94ea4df28d084f32eccf03491c71f754b4075577a28552",
    );
    inline for (.{ Variant.generic, Variant.alt }) |variant| {
        if (variantAvailable(variant)) {
            var actual: [32]u8 = undefined;
            try sharedSecretVariant(variant, &actual, &scalar, &peer);
            try testing.expectEqualSlices(u8, &expected, &actual);
        }
    }

    var prng: std.Random.DefaultPrng = .init(0x19_25519);
    const random = prng.random();
    for (0..64) |_| {
        var private: [32]u8 = undefined;
        var point: [32]u8 = undefined;
        random.bytes(&private);
        random.bytes(&point);
        const private_before = private;
        const point_before = point;
        const expected_shared = try crypto.dh.X25519.scalarmult(private, point);
        const expected_public = crypto.dh.X25519.recoverPublicKey(private);

        inline for (.{ Variant.generic, Variant.alt }) |variant| {
            if (variantAvailable(variant)) {
                var actual_shared: [32]u8 = undefined;
                try sharedSecretVariant(variant, &actual_shared, &private, &point);
                try testing.expectEqualSlices(u8, &expected_shared, &actual_shared);
                const actual_public = publicFromPrivateVariant(variant, &private);
                try testing.expectEqualSlices(u8, &expected_public, &actual_public);
            }
        }
        try testing.expectEqualSlices(u8, &private_before, &private);
        try testing.expectEqualSlices(u8, &point_before, &point);
    }
}

test "s2n-bignum X25519 variants reject every low-order public encoding" {
    if (comptime !compiled) return error.SkipZigTest;

    // Wycheproof tcId 63-70, 74-77, 81, and 82: all seven low-order u
    // coordinates, their non-canonical encodings, and ignored-high-bit forms.
    const encoded = [_][]const u8{
        "e0eb7a7c3b41b8ae1656e3faf19fc46ada098deb9c32b1fd866205165f49b800",
        "5f9c95bca3508c24b1d0b1559c83ef5b04445cc4581c8e86d8224eddd09f1157",
        "ecffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f",
        "e0eb7a7c3b41b8ae1656e3faf19fc46ada098deb9c32b1fd866205165f49b880",
        "5f9c95bca3508c24b1d0b1559c83ef5b04445cc4581c8e86d8224eddd09f11d7",
        "ecffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff",
        "0000000000000000000000000000000000000000000000000000000000000000",
        "0100000000000000000000000000000000000000000000000000000000000000",
        "edffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f",
        "eeffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f",
        "0000000000000000000000000000000000000000000000000000000000000080",
        "0100000000000000000000000000000000000000000000000000000000000080",
        "edffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff",
        "eeffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff",
    };
    const private: [32]u8 = testHex(
        "a546e36bf0527c9d3b16154b82465edd62144c0ac1fc5a18506a2244ba449ac4",
    );
    inline for (.{ Variant.generic, Variant.alt }) |variant| {
        if (variantAvailable(variant)) {
            inline for (encoded) |point_hex| {
                const point = testHex(point_hex);
                const zero: [32]u8 = @splat(0);
                var out: [32]u8 = undefined;
                try testing.expectError(
                    error.IdentityElement,
                    sharedSecretVariant(variant, &out, &private, &point),
                );
                try testing.expectEqualSlices(u8, &zero, &out);
            }
        }
    }
}

test "s2n-bignum X25519 variants support exact in-place operation" {
    if (comptime !compiled) return error.SkipZigTest;

    const private: [32]u8 = testHex(
        "77076d0a7318a57d3c16c17251b26645df4c2f87ebc0992ab177fba51db92c2a",
    );
    const peer: [32]u8 = testHex(
        "de9edb7d7b7dc1b4d35b61c2ece435373f8343c85b78674dadfc7e146f882b4f",
    );
    const expected_shared = try crypto.dh.X25519.scalarmult(private, peer);
    const expected_public = crypto.dh.X25519.recoverPublicKey(private);

    inline for (.{ Variant.generic, Variant.alt }) |variant| {
        if (variantAvailable(variant)) {
            var scalar_alias = private;
            try sharedSecretVariant(variant, &scalar_alias, &scalar_alias, &peer);
            try testing.expectEqualSlices(u8, &expected_shared, &scalar_alias);

            var peer_alias = peer;
            try sharedSecretVariant(variant, &peer_alias, &private, &peer_alias);
            try testing.expectEqualSlices(u8, &expected_shared, &peer_alias);

            var public_alias = private;
            const actual_public = publicFromPrivateVariant(variant, &public_alias);
            try testing.expectEqualSlices(u8, &expected_public, &actual_public);
            publicFromPrivateVariantInto(variant, &public_alias, &public_alias);
            try testing.expectEqualSlices(u8, &expected_public, &public_alias);
        }
    }
}

test "s2n-bignum X25519 selected path matches std" {
    if (comptime !compiled) return error.SkipZigTest;
    if (!available()) return error.SkipZigTest;

    const private: [32]u8 = testHex(
        "5dab087e624a8a4b79e17f8b83800ee66f3bb1292618b6fd1c2f8b27ff88e0eb",
    );
    const peer: [32]u8 = testHex(
        "8520f0098930a754748b7ddcb43ef75a0dbf3a0d26381af4eba4a98eaa9b4e6a",
    );
    const expected_shared = try crypto.dh.X25519.scalarmult(private, peer);
    const expected_public = crypto.dh.X25519.recoverPublicKey(private);
    var actual_shared: [32]u8 = undefined;
    try sharedSecret(&actual_shared, &private, &peer);
    try testing.expectEqualSlices(u8, &expected_shared, &actual_shared);
    const actual_public = publicFromPrivate(&private);
    try testing.expectEqualSlices(u8, &expected_public, &actual_public);
}
