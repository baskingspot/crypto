// Portions changed for Zig from OpenSSL 4.1.1 and AWS-LC v5.18.0; see THIRD_PARTY.md.
//! Runtime-dispatched native SHA-256, SHA-384, and SHA-512.
//!
//! SHA-256 uses ARMv8 SHA2 instructions on aarch64 Linux and macOS and x86_64
//! SHA-NI on Linux when feature detection advertises support. SHA-384 and
//! SHA-512 use ARMv8.2 SHA-512 instructions on aarch64 Linux and macOS and
//! AVX2+BMI1+BMI2 on x86_64 Linux when CPU and OS feature detection reports
//! support. Every hardware state is a copyable value with no pointers or
//! allocation; targets and CPUs without the required instructions retain
//! `std.crypto.hash.sha2`.

const std = @import("std");
const assert = std.debug.assert;
const mem = std.mem;
const testing = std.testing;

const arch = @import("arch");
const stdx = @import("stdx");
const buffer = stdx.buffer;

const cpu = @import("cpu.zig");
const armv8_compiled = cpu.aarch64_asm;
const x86_64_compiled = cpu.x86_64_linux;

pub const sha256_compiled = armv8_compiled or x86_64_compiled;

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

fn detectShaNi() bool {
    // Intel SDM, CPUID leaf 7 subleaf 0: EBX bit 29 enumerates SHA-NI.
    // SHA-NI uses legacy XMM state, so it needs no OSXSAVE/XGETBV check.
    return arch.x86_64.detect().has(.sha);
}

fn detectArmv8Sha256() bool {
    return arch.aarch64.detect().has(.sha2);
}

fn detectArmv8Sha512() bool {
    return arch.aarch64.detect().has(.sha512);
}

fn detectX86Avx2Sha512() bool {
    const info = arch.x86_64.detect();
    // The kernel uses ANDN (BMI1), RORX (BMI2), and AVX2. AVX2 alone does not
    // architecturally guarantee either BMI extension or OS YMM state support.
    return info.has(.avx2) and info.has(.bmi) and info.has(.bmi2);
}

pub fn sha256Available() bool {
    if (comptime !sha256_compiled) return false;
    return if (comptime armv8_compiled) detectArmv8Sha256() else detectShaNi();
}

pub fn sha512Available() bool {
    if (comptime !sha512_compiled) return false;
    return if (comptime armv8_compiled) detectArmv8Sha512() else detectX86Avx2Sha512();
}

const sha256_k = [64]u32{
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
};

fn compressSha256Armv8(state: *[8]u32, input: [*]const u8, blocks: usize) void {
    const V4u32 = @Vector(4, u32);
    var st0: V4u32 = state[0..4].*;
    var st1: V4u32 = state[4..8].*;
    var ptr = input;
    var remaining = blocks;
    while (remaining != 0) : (remaining -= 1) {
        var s: [16]V4u32 = undefined;
        inline for (0..4) |j| {
            const off = j * 16;
            s[j] = .{
                mem.readInt(u32, ptr[off..][0..4], .big),
                mem.readInt(u32, ptr[off + 4 ..][0..4], .big),
                mem.readInt(u32, ptr[off + 8 ..][0..4], .big),
                mem.readInt(u32, ptr[off + 12 ..][0..4], .big),
            };
        }
        var x = st0;
        var y = st1;
        inline for (0..16) |k| {
            if (k > 3) {
                s[k] = asm (
                    \\.arch_extension sha2
                    \\sha256su0.4s %[w0_3], %[w4_7]
                    \\sha256su1.4s %[w0_3], %[w8_11], %[w12_15]
                    : [w0_3] "=&w" (-> V4u32),
                    : [_] "0" (s[k - 4]),
                      [w4_7] "w" (s[k - 3]),
                      [w8_11] "w" (s[k - 2]),
                      [w12_15] "w" (s[k - 1]),
                );
            }
            const w: V4u32 = s[k] +% @as(V4u32, sha256_k[4 * k ..][0..4].*);
            asm volatile (
                \\.arch_extension sha2
                \\mov.4s v0, %[x]
                \\sha256h.4s %[x], %[y], %[w]
                \\sha256h2.4s %[y], v0, %[w]
                : [x] "=w" (x),
                  [y] "=w" (y),
                : [_] "0" (x),
                  [_] "1" (y),
                  [w] "w" (w),
                : .{ .v0 = true });
        }
        st0 +%= x;
        st1 +%= y;
        ptr += 64;
    }
    state[0..4].* = st0;
    state[4..8].* = st1;
}

fn compressSha256(state: *[8]u32, input: [*]const u8, blocks: usize) void {
    if (comptime armv8_compiled) {
        compressSha256Armv8(state, input, blocks);
    } else {
        comptime assert(x86_64_compiled);
        baskingspot_sha256_block_data_order_shaext(state, input, blocks);
    }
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
        /// Chaining state after absorbing one full block (`[8]u32` or `[8]u64`).
        pub const Midstate = [8]Word;

        const Hardware = struct {
            s: [8]Word align(16),
            buf: buffer.Array(u8, block_length) = .empty,
            total_len: LengthInt = 0,

            fn init() Hardware {
                return .{ .s = iv };
            }

            fn compress(d: *Hardware, input: [*]const u8, blocks: usize) void {
                assert(blocks != 0);
                compressFn(&d.s, input, blocks);
            }

            fn update(d: *Hardware, b: []const u8) void {
                var off: usize = 0;

                if (d.buf.len != 0) {
                    const fill = d.buf.remainingCapacity();
                    if (b.len >= fill) {
                        d.buf.appendSliceAssumeCapacity(b[0..fill]);
                        d.compress(&d.buf.buffer, 1);
                        d.buf.clear();
                        off = fill;
                    }
                }

                const blocks = (b.len - off) / block_length;
                if (blocks != 0) {
                    d.compress(b[off..].ptr, blocks);
                    off += blocks * block_length;
                }

                d.buf.appendSliceAssumeCapacity(b[off..]);
                d.total_len += b.len;
            }

            fn final(d: *Hardware, out: *[digest_length]u8) void {
                assert(d.buf.len < block_length);
                @memset(d.buf.unusedCapacitySlice(), 0);
                d.buf.appendAssumeCapacity(0x80);

                if (d.buf.remainingCapacity() < length_bytes) {
                    d.compress(&d.buf.buffer, 1);
                    @memset(&d.buf.buffer, 0);
                }
                mem.writeInt(
                    LengthInt,
                    d.buf.buffer[block_length - length_bytes ..][0..length_bytes],
                    d.total_len << 3,
                    .big,
                );
                d.compress(&d.buf.buffer, 1);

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
            defer std.crypto.secureZero(u8, mem.asBytes(&d));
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

        /// Capture the chaining state immediately after absorbing one full
        /// block (such as an HMAC key pad), dropping the empty streaming buffer.
        /// Writing through `out` avoids an unwiped by-value return slot.
        pub fn midstateInto(d: *const Self, out: *Midstate) void {
            switch (d.state) {
                .hardware => |h| {
                    assert(h.buf.len == 0);
                    assert(h.total_len == block_length);
                    out.* = h.s;
                },
                .software => |s| {
                    assert(s.buf_len == 0);
                    assert(s.total_len == block_length);
                    out.* = s.s;
                },
            }
        }

        /// Capture the chaining state immediately after absorbing one full
        /// block (such as an HMAC key pad), dropping the empty streaming buffer.
        pub fn midstate(d: *const Self) Midstate {
            var out: Midstate = undefined;
            d.midstateInto(&out);
            return out;
        }

        /// Reconstruct a streaming hash context positioned right after one
        /// full block from a captured `Midstate`.
        pub fn fromMidstate(state: Midstate) Self {
            if (!@inComptime() and availableFn()) {
                return .{ .state = .{ .hardware = .{
                    .s = state,
                    .buf = .empty,
                    .total_len = block_length,
                } } };
            }
            return .{ .state = .{ .software = .{
                .s = state,
                .buf = undefined,
                .buf_len = 0,
                .total_len = block_length,
            } } };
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
