//! Runtime-dispatched SHA-384 and SHA-512 for x86_64 and aarch64 Linux.
//!
//! The hardware state is a copyable value with no pointers or allocation. Off
//! supported Linux targets, the public types are std's implementations. Linux
//! targets without the required CPU and OS support select the same std
//! implementation in the union's software arm.
const std = @import("std");
const builtin = @import("builtin");
const mem = std.mem;
const assert = std.debug.assert;

const armv8_compiled = builtin.cpu.arch == .aarch64 and builtin.os.tag == .linux;
const x86_64_compiled = builtin.cpu.arch == .x86_64 and builtin.os.tag == .linux;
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
extern fn baskingspot_sha512_block_data_order_sha512ext(
    state: *[8]u64,
    input: [*]const u8,
    blocks: usize,
) callconv(.c) void;

const CpuidLeaf = struct { eax: u32, ebx: u32, ecx: u32, edx: u32 };
const Kernel = enum { armv8, avx2, sha512_ni };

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

fn xgetbv0() u32 {
    return asm volatile (
        \\xor %%ecx, %%ecx
        \\xgetbv
        : [_] "={eax}" (-> u32),
        :
        : .{ .edx = true, .ecx = true });
}

fn armv8Available() bool {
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
    return hwcap & std.os.linux.HWCAP.SHA512 != 0;
}

fn x86Kernel() ?Kernel {
    const max_leaf = cpuid(0, 0).eax;
    const basic = if (max_leaf >= 1) cpuid(1, 0) else mem.zeroes(CpuidLeaf);
    const osxsave = basic.ecx & (1 << 27) != 0;
    const avx = basic.ecx & (1 << 28) != 0;
    const ymm_saved = osxsave and avx and xgetbv0() & 0x6 == 0x6;
    const extended = if (max_leaf >= 7) cpuid(7, 0) else mem.zeroes(CpuidLeaf);
    const avx2 = extended.ebx & (1 << 5) != 0;
    if (!ymm_saved or !avx2) return null;

    // CPUID.(EAX=7,ECX=1):EAX bit 0 is SHA512. Both x86 kernels use YMM
    // registers, so AVX2 and OS YMM state support are prerequisites.
    if (extended.eax >= 1 and cpuid(7, 1).eax & 1 != 0) return .sha512_ni;

    // The AVX2 kernel also uses ANDN (BMI1) and RORX (BMI2). AVX2 alone does
    // not architecturally guarantee either BMI extension.
    const required = (1 << 3) | (1 << 8);
    return if (extended.ebx & required == required) .avx2 else null;
}

/// CPU feature detection runs once; every later init reads an atomic. Linux
/// reports ARMv8.2 SHA-512 through HWCAP. x86_64 prefers SHA512-NI, then AVX2
/// with BMI1/BMI2; both require OSXSAVE/XGETBV to confirm OS YMM state support.
/// States are 0=unknown, 1=software, 2=ARMv8/AVX2, and 3=SHA512-NI.
var available_state = std.atomic.Value(u8).init(0);

pub fn available() bool {
    if (comptime !compiled) return false;
    switch (available_state.load(.acquire)) {
        1 => return false,
        2, 3 => return true,
        else => {},
    }
    const state: u8 = if (comptime armv8_compiled)
        if (armv8Available()) 2 else 1
    else if (x86Kernel()) |kernel|
        switch (kernel) {
            .avx2 => 2,
            .sha512_ni => 3,
            .armv8 => unreachable,
        }
    else
        1;
    available_state.store(state, .release);
    return state != 1;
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
            kernel: Kernel,
            buf: [block_length]u8 = undefined,
            buf_len: u8 = 0,
            total_len: u128 = 0,

            fn init() Hardware {
                return .{
                    .s = iv,
                    .kernel = if (comptime armv8_compiled)
                        .armv8
                    else if (available_state.load(.acquire) == 3)
                        .sha512_ni
                    else
                        .avx2,
                };
            }

            fn compress(d: *Hardware, input: [*]const u8, blocks: usize) void {
                assert(blocks != 0);
                if (comptime armv8_compiled) {
                    baskingspot_sha512_block_data_order_hw(&d.s, input, blocks);
                } else {
                    comptime assert(x86_64_compiled);
                    switch (d.kernel) {
                        .sha512_ni => baskingspot_sha512_block_data_order_sha512ext(&d.s, input, blocks),
                        .avx2 => baskingspot_sha512_block_data_order_avx2(&d.s, input, blocks),
                        .armv8 => unreachable,
                    }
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
