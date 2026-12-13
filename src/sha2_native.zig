//! Runtime-dispatched native SHA-256, SHA-384, and SHA-512 for Linux.
//!
//! SHA-256 uses x86_64 SHA-NI when CPUID advertises it. SHA-384 and SHA-512
//! use ARMv8.2 SHA-512 instructions on aarch64 Linux and AVX2+BMI1+BMI2 on
//! x86_64 Linux when CPU and OS feature detection reports support. Every
//! hardware state is a copyable value with no pointers or allocation; targets
//! and CPUs without the required instructions retain `std.crypto.hash.sha2`.
const std = @import("std");
const mem = std.mem;
const assert = std.debug.assert;
const testing = std.testing;
const cpu = @import("cpu.zig");

const armv8_compiled = cpu.aarch64_linux;
const x86_64_compiled = cpu.x86_64_linux;

pub const sha256_compiled = x86_64_compiled;
pub const sha512_compiled = armv8_compiled or x86_64_compiled;

extern fn baskingspot_sha256_block_data_order_shaext(
    state: *[8]u32,
    input: [*]const u8,
    blocks: usize,
) callconv(.c) void;
extern fn baskingspot_sha512_block_data_order_hw(
    state: *[8]u64,
    input: [*]const u8,
    blocks: usize,
) callconv(.c) void;
extern fn baskingspot_sha512_block_data_order_avx2(
    state: *[8]u64,
    input: [*]const u8,
    blocks: usize,
) callconv(.c) void;

var sha256_available_cache: cpu.FeatureCache = .empty;
var sha512_available_cache: cpu.FeatureCache = .empty;

fn detectShaNi() bool {
    if (cpu.cpuid(0, 0).eax < 7) return false;
    // Intel SDM, CPUID leaf 7 subleaf 0: EBX bit 29 enumerates SHA-NI.
    // SHA-NI uses legacy XMM state, so it needs no OSXSAVE/XGETBV check.
    return cpu.cpuid(7, 0).ebx & (1 << 29) != 0;
}

fn detectArmv8Sha512() bool {
    return cpu.armHwcap() & std.os.linux.HWCAP.SHA512 != 0;
}

fn detectX86Avx2Sha512() bool {
    const max_leaf = cpu.cpuid(0, 0).eax;
    const basic = if (max_leaf >= 1) cpu.cpuid(1, 0) else mem.zeroes(cpu.CpuidLeaf);
    const osxsave = basic.ecx & (1 << 27) != 0;
    const avx = basic.ecx & (1 << 28) != 0;
    const ymm_saved = osxsave and avx and cpu.xgetbv0() & cpu.xcr0_ymm == cpu.xcr0_ymm;
    const extended = if (max_leaf >= 7) cpu.cpuid(7, 0) else mem.zeroes(cpu.CpuidLeaf);
    // The kernel uses ANDN (BMI1), RORX (BMI2), and AVX2. AVX2 alone does not
    // architecturally guarantee either BMI extension or OS YMM state support.
    const required = (1 << 3) | (1 << 5) | (1 << 8);
    return ymm_saved and extended.ebx & required == required;
}

pub fn sha256Available() bool {
    if (comptime !sha256_compiled) return false;
    return sha256_available_cache.get(detectShaNi);
}

pub fn sha512Available() bool {
    if (comptime !sha512_compiled) return false;
    return sha512_available_cache.get(
        if (comptime armv8_compiled) detectArmv8Sha512 else detectX86Avx2Sha512,
    );
}

fn compressSha256(state: *[8]u32, input: [*]const u8, blocks: usize) void {
    baskingspot_sha256_block_data_order_shaext(state, input, blocks);
}

fn compressSha512(state: *[8]u64, input: [*]const u8, blocks: usize) void {
    if (comptime armv8_compiled) {
        baskingspot_sha512_block_data_order_hw(state, input, blocks);
    } else {
        comptime assert(x86_64_compiled);
        baskingspot_sha512_block_data_order_avx2(state, input, blocks);
    }
}

const iv256 = [8]u32{
    0x6a09e667,
    0xbb67ae85,
    0x3c6ef372,
    0xa54ff53a,
    0x510e527f,
    0x9b05688c,
    0x1f83d9ab,
    0x5be0cd19,
};

const iv384 = [8]u64{
    0xcbbb9d5dc1059ed8,
    0x629a292a367cd507,
    0x9159015a3070dd17,
    0x152fecd8f70e5939,
    0x67332667ffc00b31,
    0x8eb44a8768581511,
    0xdb0c2e0d64f98fa7,
    0x47b5481dbefa4fa4,
};

const iv512 = [8]u64{
    0x6a09e667f3bcc908,
    0xbb67ae8584caa73b,
    0x3c6ef372fe94f82b,
    0xa54ff53a5f1d36f1,
    0x510e527fade682d1,
    0x9b05688c2b3e6c1f,
    0x1f83d9abfb41bd6b,
    0x5be0cd19137e2179,
};

fn HardwareSha2(
    comptime Reference: type,
    comptime Word: type,
    comptime LengthInt: type,
    comptime iv: [8]Word,
    comptime compiled: bool,
    comptime availableFn: fn () bool,
    comptime compressFn: fn (*[8]Word, [*]const u8, usize) void,
) type {
    if (comptime !compiled) return Reference;

    const word_bytes = @sizeOf(Word);
    const length_bytes = @sizeOf(LengthInt);
    comptime assert(Reference.digest_length % word_bytes == 0);
    comptime assert(Reference.block_length > length_bytes);

    return struct {
        const Self = @This();
        pub const digest_length = Reference.digest_length;
        pub const block_length = Reference.block_length;
        pub const Options = Reference.Options;

        const Hardware = struct {
            s: [8]Word align(16),
            buf: [block_length]u8 = undefined,
            buf_len: u8 = 0,
            total_len: LengthInt = 0,

            fn init() Hardware {
                return .{ .s = iv };
            }

            fn compress(d: *Hardware, input: [*]const u8, blocks: usize) void {
                assert(blocks != 0);
                compressFn(&d.s, input, blocks);
            }

            fn update(d: *Hardware, b: []const u8) void {
                assert(d.buf_len < block_length);
                var off: usize = 0;

                if (d.buf_len != 0) {
                    const fill = block_length - @as(usize, d.buf_len);
                    if (b.len >= fill) {
                        @memcpy(d.buf[d.buf_len..][0..fill], b[0..fill]);
                        d.compress(&d.buf, 1);
                        d.buf_len = 0;
                        off = fill;
                    }
                }

                const blocks = (b.len - off) / block_length;
                if (blocks != 0) {
                    d.compress(b[off..].ptr, blocks);
                    off += blocks * block_length;
                }

                const remainder = b[off..];
                @memcpy(d.buf[d.buf_len..][0..remainder.len], remainder);
                d.buf_len += @intCast(remainder.len);
                d.total_len += b.len;
            }

            fn final(d: *Hardware, out: *[digest_length]u8) void {
                assert(d.buf_len < block_length);
                @memset(d.buf[d.buf_len..], 0);
                d.buf[d.buf_len] = 0x80;
                d.buf_len += 1;

                if (block_length - d.buf_len < length_bytes) {
                    d.compress(&d.buf, 1);
                    @memset(&d.buf, 0);
                }
                mem.writeInt(
                    LengthInt,
                    d.buf[block_length - length_bytes ..][0..length_bytes],
                    d.total_len << 3,
                    .big,
                );
                d.compress(&d.buf, 1);

                inline for (0..digest_length / word_bytes) |i| {
                    mem.writeInt(Word, out[word_bytes * i ..][0..word_bytes], d.s[i], .big);
                }
            }
        };

        const State = union(enum) {
            hardware: Hardware,
            software: Reference,
        };

        state: State,

        pub fn init(options: Options) Self {
            if (!@inComptime() and availableFn()) {
                return .{ .state = .{ .hardware = .init() } };
            }
            return .{ .state = .{ .software = .init(options) } };
        }

        pub fn hash(b: []const u8, out: *[digest_length]u8, options: Options) void {
            var d: Self = .init(options);
            d.update(b);
            d.final(out);
        }

        pub fn update(d: *Self, b: []const u8) void {
            switch (d.state) {
                .hardware => |*state| state.update(b),
                .software => |*state| state.update(b),
            }
        }

        pub fn final(d: *Self, out: *[digest_length]u8) void {
            switch (d.state) {
                .hardware => |*state| state.final(out),
                .software => |*state| state.final(out),
            }
        }

        pub fn finalResult(d: *Self) [digest_length]u8 {
            var out: [digest_length]u8 = undefined;
            d.final(&out);
            return out;
        }

        /// Digest of the input so far. `d` keeps running.
        pub fn peek(d: Self) [digest_length]u8 {
            var copy = d;
            return copy.finalResult();
        }
    };
}

pub const Sha256 = HardwareSha2(
    std.crypto.hash.sha2.Sha256,
    u32,
    u64,
    iv256,
    sha256_compiled,
    sha256Available,
    compressSha256,
);

pub const Sha384 = HardwareSha2(
    std.crypto.hash.sha2.Sha384,
    u64,
    u128,
    iv384,
    sha512_compiled,
    sha512Available,
    compressSha512,
);

pub const Sha512 = HardwareSha2(
    std.crypto.hash.sha2.Sha512,
    u64,
    u128,
    iv512,
    sha512_compiled,
    sha512Available,
    compressSha512,
);

test "x86_64 SHA-256 selects SHA-NI when CPUID advertises it" {
    if (comptime !sha256_compiled) return error.SkipZigTest;
    if (!sha256Available()) return error.SkipZigTest;
    const d: Sha256 = .init(.{});
    try testing.expect(std.meta.activeTag(d.state) == .hardware);
}

test "x86_64 SHA-256 retains std when SHA-NI is unavailable" {
    if (comptime !sha256_compiled) return error.SkipZigTest;
    if (sha256Available()) return error.SkipZigTest;
    const d: Sha256 = .init(.{});
    try testing.expect(std.meta.activeTag(d.state) == .software);
}
