//! Runtime-dispatched SHA-384 and SHA-512 for x86_64 and aarch64 Linux.
//!
//! The hardware state is a copyable value with no pointers or allocation. Off
//! supported Linux targets, the public types are std's implementations. Linux
//! targets without the required CPU and OS support select the same std
//! implementation in the union's software arm.
const std = @import("std");
const mem = std.mem;
const assert = std.debug.assert;
const cpu = @import("cpu.zig");

const armv8_compiled = cpu.aarch64_linux;
const x86_64_compiled = cpu.x86_64_linux;
pub const compiled = armv8_compiled or x86_64_compiled;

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

fn armv8Available() bool {
    return cpu.armHwcap() & std.os.linux.HWCAP.SHA512 != 0;
}

fn x86Avx2Available() bool {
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

/// CPU feature detection runs once; every later init reads an atomic. Linux
/// reports ARMv8.2 SHA-512 through HWCAP. x86_64 requires AVX2, BMI1/BMI2, and
/// OSXSAVE/XGETBV confirmation that the OS saves YMM state.
var available_cache: cpu.FeatureCache = .empty;

pub fn available() bool {
    if (comptime !compiled) return false;
    return available_cache.get(if (comptime armv8_compiled) armv8Available else x86Avx2Available);
}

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

pub const Sha384 = Select(std.crypto.hash.sha2.Sha384, iv384);
pub const Sha512 = Select(std.crypto.hash.sha2.Sha512, iv512);

fn Select(comptime Reference: type, comptime iv: [8]u64) type {
    if (comptime !compiled) return Reference;
    return Sha2(Reference, iv);
}

fn Sha2(comptime Reference: type, comptime iv: [8]u64) type {
    return struct {
        const Self = @This();
        pub const digest_length = Reference.digest_length;
        pub const block_length = Reference.block_length;
        pub const Options = Reference.Options;

        const Hardware = struct {
            s: [8]u64 align(16),
            buf: [block_length]u8 = undefined,
            buf_len: u8 = 0,
            total_len: u128 = 0,

            fn init() Hardware {
                return .{ .s = iv };
            }

            fn compress(d: *Hardware, input: [*]const u8, blocks: usize) void {
                assert(blocks != 0);
                if (comptime armv8_compiled) {
                    baskingspot_sha512_block_data_order_hw(&d.s, input, blocks);
                } else {
                    comptime assert(x86_64_compiled);
                    baskingspot_sha512_block_data_order_avx2(&d.s, input, blocks);
                }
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

                if (block_length - d.buf_len < 16) {
                    d.compress(&d.buf, 1);
                    @memset(&d.buf, 0);
                }
                mem.writeInt(u128, d.buf[112..128], d.total_len << 3, .big);
                d.compress(&d.buf, 1);

                inline for (0..digest_length / 8) |i| {
                    mem.writeInt(u64, out[8 * i ..][0..8], d.s[i], .big);
                }
            }
        };

        const State = union(enum) {
            hardware: Hardware,
            software: Reference,
        };

        state: State,

        pub fn init(options: Options) Self {
            if (!@inComptime() and available()) {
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
