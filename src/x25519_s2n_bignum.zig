//! AWS-LC's s2n-bignum X25519 kernels for aarch64 and x86_64 Linux.
//!
//! Scalars and coordinates are RFC 7748 little-endian byte strings. The shim
//! clamps a private copy, rejects an all-zero shared secret, and wipes the
//! copy. x86_64 uses the BMI2/ADX kernels only when both features are present;
//! aarch64 uses the high-multiplier-throughput kernels on Neoverse V1/V2/V3.
//! Every other target retains std.crypto.dh.X25519 in the native backend.
//!
//! Derived from AWS-LC v5.14.0 (7821a7544c6dce1bb5fc927aa273d4ee7a536988),
//! crypto/fipsmodule/curve25519/curve25519_s2n_bignum_asm.c and
//! third_party/s2n-bignum/s2n-bignum_aws-lc.h.
const std = @import("std");
const builtin = @import("builtin");
const crypto = std.crypto;

const aarch64_linux = builtin.cpu.arch == .aarch64 and builtin.os.tag == .linux;
const x86_64_linux = builtin.cpu.arch == .x86_64 and builtin.os.tag == .linux;
pub const compiled = aarch64_linux or x86_64_linux;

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

const CpuidLeaf = struct { eax: u32, ebx: u32, ecx: u32, edx: u32 };

fn cpuid(leaf: u32, subleaf: u32) CpuidLeaf {
    var eax: u32 = undefined;
    var ebx: u32 = undefined;
    var ecx: u32 = undefined;
    var edx: u32 = undefined;
    asm volatile ("cpuid"
        : [_] "={eax}" (eax),
          [_] "={ebx}" (ebx),
          [_] "={ecx}" (ecx),
          [_] "={edx}" (edx),
        : [_] "{eax}" (leaf),
          [_] "{ecx}" (subleaf),
    );
    return .{ .eax = eax, .ebx = ebx, .ecx = ecx, .edx = edx };
}

fn x86UseAlt() bool {
    // AWS-LC's selector is inverted: _alt is the generic x86_64 kernel. The
    // non-alt kernel uses MULX/ADCX/ADOX and therefore requires BMI2 and ADX.
    if (cpuid(0, 0).eax < 7) return true;
    const required = (@as(u32, 1) << 8) | (@as(u32, 1) << 19);
    return cpuid(7, 0).ebx & required != required;
}

fn armHardwareCapability() usize {
    if (builtin.link_libc) return std.c.getauxval(std.elf.AT.HWCAP);
    const auxv = std.os.linux.elf_aux_maybe orelse return 0;
    var i: usize = 0;
    while (auxv[i].a_type != std.elf.AT.NULL) : (i += 1) {
        if (auxv[i].a_type == std.elf.AT.HWCAP) return auxv[i].a_un.a_val;
    }
    return 0;
}

fn armUseAlt() bool {
    // Match CRYPTO_is_ARMv8_wide_multiplier_capable(). MIDR_EL1 is readable
    // by userspace only when Linux advertises CPUID in AT_HWCAP.
    if (armHardwareCapability() & (@as(usize, 1) << 11) == 0) return false;
    const midr = asm volatile ("mrs %[ret], MIDR_EL1"
        : [ret] "=r" (-> u64),
    );
    const implementer = @as(u8, @truncate(midr >> 24));
    const part = @as(u12, @truncate(midr >> 4));
    return implementer == 0x41 and (part == 0xd40 or part == 0xd4f or part == 0xd84);
}

// 0 is uninitialized, 1 selects generic, and 2 selects alt. Detection is
// idempotent, so racing first calls need no compare-and-swap or spin loop.
var variant_state = std.atomic.Value(u8).init(0);

fn variantAvailable(comptime variant: Variant) bool {
    if (comptime x86_64_linux and variant == .generic) return !x86UseAlt();
    return true;
}

fn useAlt() bool {
    switch (variant_state.load(.acquire)) {
        1 => return false,
        2 => return true,
        else => {},
    }
    const alt = if (comptime x86_64_linux) x86UseAlt() else armUseAlt();
    variant_state.store(if (alt) 2 else 1, .release);
    return alt;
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
    if (crypto.timing_safe.eql([32]u8, out.*, @splat(0))) return error.IdentityElement;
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
            try std.testing.expectEqualSlices(u8, &expected, &actual);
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
                try std.testing.expectEqualSlices(u8, &expected_shared, &actual_shared);
                const actual_public = publicFromPrivateVariant(variant, &private);
                try std.testing.expectEqualSlices(u8, &expected_public, &actual_public);
            }
        }
        try std.testing.expectEqualSlices(u8, &private_before, &private);
        try std.testing.expectEqualSlices(u8, &point_before, &point);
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
                try std.testing.expectError(
                    error.IdentityElement,
                    sharedSecretVariant(variant, &out, &private, &point),
                );
                try std.testing.expectEqualSlices(u8, &zero, &out);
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
            try std.testing.expectEqualSlices(u8, &expected_shared, &scalar_alias);

            var peer_alias = peer;
            try sharedSecretVariant(variant, &peer_alias, &private, &peer_alias);
            try std.testing.expectEqualSlices(u8, &expected_shared, &peer_alias);

            var public_alias = private;
            const actual_public = publicFromPrivateVariant(variant, &public_alias);
            try std.testing.expectEqualSlices(u8, &expected_public, &actual_public);
            publicFromPrivateVariantInto(variant, &public_alias, &public_alias);
            try std.testing.expectEqualSlices(u8, &expected_public, &public_alias);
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
    try std.testing.expectEqualSlices(u8, &expected_shared, &actual_shared);
    const actual_public = publicFromPrivate(&private);
    try std.testing.expectEqualSlices(u8, &expected_public, &actual_public);
}
