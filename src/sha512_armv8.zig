//! Runtime-dispatched SHA-384 and SHA-512 for aarch64 Linux.
//!
//! The hardware state is a copyable value with no pointers or allocation. Off
//! aarch64 Linux, the public types are std's implementations; on aarch64 Linux
//! without the HWCAP bit, init selects the same std implementation in the
//! union's software arm.
const std = @import("std");
const builtin = @import("builtin");
const mem = std.mem;
const assert = std.debug.assert;

pub const compiled = builtin.cpu.arch == .aarch64 and builtin.os.tag == .linux;

extern fn baskingspot_sha512_block_data_order_hw(
    state: *[8]u64,
    input: [*]const u8,
    blocks: usize,
) callconv(.c) void;

/// Linux reports the ARMv8.2 SHA-512 instructions used by the compression
/// kernel. The auxv walk runs once; every later init reads an atomic.
var available_state = std.atomic.Value(u8).init(0);

pub fn available() bool {
    if (comptime !compiled) return false;
    switch (available_state.load(.acquire)) {
        1 => return false,
        2 => return true,
        else => {},
    }
    const hwcap = if (builtin.link_libc)
        std.c.getauxval(std.elf.AT.HWCAP)
    else blk: {
        const auxv = std.os.linux.elf_aux_maybe orelse break :blk 0;
        var i: usize = 0;
        while (auxv[i].a_type != std.elf.AT.NULL) : (i += 1) {
            if (auxv[i].a_type == std.elf.AT.HWCAP) break :blk auxv[i].a_un.a_val;
        }
        break :blk 0;
    };
    const enabled = hwcap & std.os.linux.HWCAP.SHA512 != 0;
    available_state.store(if (enabled) 2 else 1, .release);
    return enabled;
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
                baskingspot_sha512_block_data_order_hw(&d.s, input, blocks);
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
