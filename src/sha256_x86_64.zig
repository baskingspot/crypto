//! Runtime-dispatched SHA-256 for x86_64 Linux.
//!
//! The hardware state is a copyable value with no pointers or allocation. Off
//! x86_64 Linux, and on CPUs without SHA-NI, the public type uses std's
//! implementation. SHA-NI uses legacy XMM state, so unlike AVX2 it needs no
//! OSXSAVE/XGETBV check.
const std = @import("std");
const builtin = @import("builtin");
const mem = std.mem;
const assert = std.debug.assert;
const testing = std.testing;

pub const compiled = builtin.cpu.arch == .x86_64 and builtin.os.tag == .linux;

extern fn baskingspot_sha256_block_data_order_shaext(
    state: *[8]u32,
    input: [*]const u8,
    blocks: usize,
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

fn shaNiAvailable() bool {
    if (cpuid(0, 0).eax < 7) return false;
    // Intel SDM, CPUID leaf 7 subleaf 0: EBX bit 29 enumerates SHA-NI.
    return cpuid(7, 0).ebx & (1 << 29) != 0;
}

/// CPU feature detection runs once; every later init reads an atomic.
var available_state: std.atomic.Value(u8) = .init(0);

pub fn available() bool {
    if (comptime !compiled) return false;
    switch (available_state.load(.acquire)) {
        1 => return false,
        2 => return true,
        else => {},
    }
    const enabled = shaNiAvailable();
    available_state.store(if (enabled) 2 else 1, .release);
    return enabled;
}

const Reference = std.crypto.hash.sha2.Sha256;
pub const Sha256 = if (compiled) Sha2 else Reference;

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

const Sha2 = struct {
    const Self = Sha2;
    pub const digest_length = Reference.digest_length;
    pub const block_length = Reference.block_length;
    pub const Options = Reference.Options;

    const Hardware = struct {
        s: [8]u32 align(16),
        buf: [block_length]u8 = undefined,
        buf_len: u8 = 0,
        total_len: u64 = 0,

        fn init() Hardware {
            return .{ .s = iv256 };
        }

        fn compress(d: *Hardware, input: [*]const u8, blocks: usize) void {
            assert(blocks != 0);
            baskingspot_sha256_block_data_order_shaext(&d.s, input, blocks);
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

            if (block_length - d.buf_len < 8) {
                d.compress(&d.buf, 1);
                @memset(&d.buf, 0);
            }
            mem.writeInt(u64, d.buf[56..64], d.total_len << 3, .big);
            d.compress(&d.buf, 1);

            inline for (0..digest_length / 4) |i| {
                mem.writeInt(u32, out[4 * i ..][0..4], d.s[i], .big);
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

test "x86_64 SHA-256 selects SHA-NI when CPUID advertises it" {
    if (comptime !compiled) return error.SkipZigTest;
    if (!available()) return error.SkipZigTest;
    const d: Sha256 = .init(.{});
    try testing.expect(std.meta.activeTag(d.state) == .hardware);
}

test "x86_64 SHA-256 retains std when SHA-NI is unavailable" {
    if (comptime !compiled) return error.SkipZigTest;
    if (available()) return error.SkipZigTest;
    const d: Sha256 = .init(.{});
    try testing.expect(std.meta.activeTag(d.state) == .software);
}
