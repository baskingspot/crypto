//! Keccak-f[1600] with OpenSSL's AVX2 and ARMv8 kernels for ML-KEM.
//!
//! The sponge arithmetic and portable permutation are Zig's std implementation.
//! Supported Linux targets dispatch once per permutation; other targets use the
//! same portable permutation. The assembly has no allocation or hidden state.
const std = @import("std");
const builtin = @import("builtin");
const assert = std.debug.assert;
const mem = std.mem;
const testing = std.testing;
const atomic = std.atomic;

const armv8_compiled = builtin.cpu.arch == .aarch64 and builtin.os.tag == .linux;
const x86_64_compiled = builtin.cpu.arch == .x86_64 and builtin.os.tag == .linux;
pub const compiled = armv8_compiled or x86_64_compiled;

extern fn baskingspot_keccak1600_permute_armv8(state: *[25]u64) callconv(.c) void;
extern fn baskingspot_keccak1600_permute_armv8_ce(state: *[25]u64) callconv(.c) void;
extern fn baskingspot_keccak1600_permute_x86_64(state: *[25]u64) callconv(.c) void;
extern fn baskingspot_keccak1600_permute_avx2(state: *[25]u64) callconv(.c) void;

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

fn xgetbv0() u32 {
    return asm volatile (
        \\xor %%ecx, %%ecx
        \\xgetbv
        : [_] "={eax}" (-> u32),
        :
        : .{ .edx = true, .ecx = true });
}

fn armv8Sha3Available() bool {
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
    return hwcap & std.os.linux.HWCAP.SHA3 != 0;
}

fn x86Avx2Available() bool {
    const max_leaf = cpuid(0, 0).eax;
    const basic = if (max_leaf >= 1) cpuid(1, 0) else mem.zeroes(CpuidLeaf);
    const osxsave = basic.ecx & (1 << 27) != 0;
    const avx = basic.ecx & (1 << 28) != 0;
    const ymm_saved = osxsave and avx and xgetbv0() & 0x6 == 0x6;
    const extended = if (max_leaf >= 7) cpuid(7, 0) else mem.zeroes(CpuidLeaf);
    return ymm_saved and extended.ebx & (1 << 5) != 0;
}

var sha3_available_state: atomic.Value(u8) = .init(0);
var avx2_available_state: atomic.Value(u8) = .init(0);
var avx2_preferred_state: atomic.Value(u8) = .init(0);

fn cachedAvailable(state: *atomic.Value(u8), comptime detect: fn () bool) bool {
    switch (state.load(.acquire)) {
        1 => return false,
        2 => return true,
        else => {},
    }
    const enabled = detect();
    state.store(if (enabled) 2 else 1, .release);
    return enabled;
}

fn x86Avx2Preferred() bool {
    if (!cachedAvailable(&avx2_available_state, x86Avx2Available)) return false;
    // OpenSSL's kernel explicitly avoids Ryzen: two AVX2 instructions per
    // cycle make the scalar core faster there (keccak1600-avx2.pl).
    const vendor = cpuid(0, 0);
    const authentic_amd = vendor.ebx == 0x68747541 and
        vendor.edx == 0x69746e65 and vendor.ecx == 0x444d4163;
    return !authentic_amd;
}

pub fn available() bool {
    if (comptime armv8_compiled or x86_64_compiled) return true;
    return false;
}

const Portable = std.crypto.core.keccak.KeccakF(1600);

fn permuteAvx2(state: *Portable) void {
    // OpenSSL's AVX2 kernel keeps lanes 5..23 in its jagged internal order.
    // Convert at the permutation boundary; the sponge uses FIPS 202 order.
    const layout = [25]u5{
        0,  1,  2, 3,  4,  10, 20, 5, 15, 16, 7,  23, 14,
        11, 22, 8, 19, 21, 17, 13, 9, 6,  12, 18, 24,
    };
    var internal: [25]u64 = undefined;
    inline for (layout, 0..) |source, i| internal[i] = state.st[source];
    baskingspot_keccak1600_permute_avx2(&internal);
    inline for (layout, 0..) |source, i| state.st[source] = internal[i];
}

fn permute(state: *Portable) void {
    if (!@inComptime()) {
        if (comptime armv8_compiled) {
            // OpenSSL selects the SHA3-instruction kernel only on Apple
            // silicon; on Neoverse the scalar ARMv8 kernel is the faster
            // match, and it is what OpenSSL itself runs there.
            return baskingspot_keccak1600_permute_armv8(&state.st);
        }
        if (comptime x86_64_compiled) {
            if (cachedAvailable(&avx2_preferred_state, x86Avx2Preferred)) {
                return permuteAvx2(state);
            }
            return baskingspot_keccak1600_permute_x86_64(&state.st);
        }
    }
    state.permute();
}

fn Sponge(comptime rate: usize, comptime delim: u8) type {
    return struct {
        const Self = @This();

        st: Portable = .{},
        buf: [rate]u8 = undefined,
        offset: usize = 0,
        padded: bool = false,

        fn init() Self {
            return .{};
        }

        fn absorb(self: *Self, bytes: []const u8) void {
            assert(!self.padded);
            var i: usize = 0;
            if (self.offset > 0) {
                const left = @min(rate - self.offset, bytes.len);
                @memcpy(self.buf[self.offset..][0..left], bytes[0..left]);
                self.offset += left;
                if (left == bytes.len) return;
                if (self.offset == rate) {
                    self.st.addBytes(&self.buf);
                    permute(&self.st);
                    self.offset = 0;
                }
                i = left;
            }
            while (i + rate < bytes.len) : (i += rate) {
                self.st.addBytes(bytes[i..][0..rate]);
                permute(&self.st);
            }
            const left = bytes.len - i;
            if (left > 0) @memcpy(self.buf[0..left], bytes[i..][0..left]);
            self.offset = left;
        }

        fn pad(self: *Self) void {
            if (self.padded) return;
            self.st.addBytes(self.buf[0..self.offset]);
            if (self.offset == rate) {
                permute(&self.st);
                self.offset = 0;
            }
            self.st.addByte(delim, self.offset);
            self.st.addByte(0x80, rate - 1);
            permute(&self.st);
            self.offset = 0;
            self.padded = true;
        }

        fn squeeze(self: *Self, out: []u8) void {
            self.pad();
            var i: usize = 0;
            if (self.offset == rate) {
                permute(&self.st);
            } else if (self.offset > 0) {
                var block: [rate]u8 = undefined;
                self.st.extractBytes(&block);
                const left = @min(rate - self.offset, out.len);
                @memcpy(out[0..left], block[self.offset..][0..left]);
                self.offset += left;
                if (left == out.len) return;
                if (self.offset == rate) {
                    self.offset = 0;
                    permute(&self.st);
                }
                i = left;
            }
            while (i + rate < out.len) : (i += rate) {
                self.st.extractBytes(out[i..][0..rate]);
                permute(&self.st);
            }
            const left = out.len - i;
            if (left > 0) self.st.extractBytes(out[i..][0..left]);
            self.offset = left;
        }
    };
}

fn Hash(comptime digest_length: usize, comptime delim: u8) type {
    return struct {
        const Self = @This();
        const rate = 200 - 2 * digest_length;
        const State = Sponge(rate, delim);

        // ast-grep-ignore: public-struct-field-default -- std.crypto.hash Options bag keeps default delimiter.
        pub const Options = struct { delim: u8 = delim };
        pub const block_length = rate;

        state: State,

        pub fn init(options: Options) Self {
            assert(options.delim == delim);
            return .{ .state = .init() };
        }

        pub fn update(self: *Self, bytes: []const u8) void {
            self.state.absorb(bytes);
        }

        pub fn final(self: *Self, out: *[digest_length]u8) void {
            self.state.squeeze(out);
        }

        pub fn hash(bytes: []const u8, out: *[digest_length]u8, options: Options) void {
            var state = Self.init(options);
            state.update(bytes);
            state.final(out);
        }
    };
}

fn Xof(comptime security_level: usize) type {
    return struct {
        const Self = @This();
        const rate = 200 - security_level / 4;
        const State = Sponge(rate, 0x1f);

        // ast-grep-ignore: public-struct-field-default -- std.crypto.hash Options bag keeps default delimiter.
        pub const Options = struct { delim: u8 = 0x1f };
        pub const block_length = rate;

        state: State,

        pub fn init(options: Options) Self {
            assert(options.delim == 0x1f);
            return .{ .state = .init() };
        }

        pub fn update(self: *Self, bytes: []const u8) void {
            self.state.absorb(bytes);
        }

        pub fn squeeze(self: *Self, out: []u8) void {
            self.state.squeeze(out);
        }

        pub fn hash(bytes: []const u8, out: []u8, options: Options) void {
            var state = Self.init(options);
            state.update(bytes);
            state.squeeze(out);
        }
    };
}

pub const Sha3_256 = Hash(32, 0x06);
pub const Sha3_512 = Hash(64, 0x06);
pub const Shake128 = Xof(128);
pub const Shake256 = Xof(256);

test "ML-KEM Keccak matches std across sponge boundaries" {
    var input: [513]u8 = undefined;
    for (&input, 0..) |*byte, i| byte.* = @truncate(i *% 197 +% 31);

    inline for (.{
        .{ Sha3_256, std.crypto.hash.sha3.Sha3_256, 32 },
        .{ Sha3_512, std.crypto.hash.sha3.Sha3_512, 64 },
    }) |case| {
        const actual_type = case[0];
        const expected_type = case[1];
        const out_len = case[2];
        for (0..input.len + 1) |len| {
            var actual: [out_len]u8 = undefined;
            var expected: [out_len]u8 = undefined;
            actual_type.hash(input[0..len], &actual, .{});
            expected_type.hash(input[0..len], &expected, .{});
            try testing.expectEqualSlices(u8, &expected, &actual);

            var split = actual_type.init(.{});
            split.update(input[0 .. len / 3]);
            split.update(input[len / 3 .. len]);
            split.final(&actual);
            try testing.expectEqualSlices(u8, &expected, &actual);
        }
    }

    inline for (.{ Shake128, Shake256 }) |actual_type| {
        const expected_type = if (actual_type == Shake128)
            std.crypto.hash.sha3.Shake128
        else
            std.crypto.hash.sha3.Shake256;
        for (0..input.len + 1) |len| {
            var actual: [400]u8 = undefined;
            var expected: [400]u8 = undefined;
            actual_type.hash(input[0..len], &actual, .{});
            expected_type.hash(input[0..len], &expected, .{});
            try testing.expectEqualSlices(u8, &expected, &actual);

            var split = actual_type.init(.{});
            split.update(input[0 .. len / 3]);
            split.update(input[len / 3 .. len]);
            split.squeeze(actual[0..17]);
            split.squeeze(actual[17..301]);
            split.squeeze(actual[301..]);
            try testing.expectEqualSlices(u8, &expected, &actual);
        }
    }
}

test "ML-KEM assembly Keccak permutation matches portable" {
    if (comptime !compiled) return error.SkipZigTest;
    if (!available()) return error.SkipZigTest;

    var actual: Portable = .{};
    for (&actual.st, 0..) |*word, i| word.* = @as(u64, i) *% 0x9e3779b97f4a7c15;
    var expected = actual;
    expected.permute();
    permute(&actual);
    try testing.expectEqualSlices(u64, &expected.st, &actual.st);
}

test "ML-KEM scalar x86_64 Keccak permutation matches portable" {
    if (comptime !x86_64_compiled) return error.SkipZigTest;
    var actual: Portable = .{};
    for (&actual.st, 0..) |*word, i| word.* = @as(u64, i) *% 0x9e3779b97f4a7c15;
    var expected = actual;
    expected.permute();
    baskingspot_keccak1600_permute_x86_64(&actual.st);
    try testing.expectEqualSlices(u64, &expected.st, &actual.st);
}

test "ML-KEM AVX2 Keccak permutation matches portable" {
    if (comptime !x86_64_compiled) return error.SkipZigTest;
    if (!cachedAvailable(&avx2_available_state, x86Avx2Available)) return error.SkipZigTest;
    var actual: Portable = .{};
    for (&actual.st, 0..) |*word, i| word.* = @as(u64, i) *% 0x9e3779b97f4a7c15;
    var expected = actual;
    expected.permute();
    permuteAvx2(&actual);
    try testing.expectEqualSlices(u64, &expected.st, &actual.st);
}

test "ML-KEM scalar ARMv8 Keccak permutation matches portable" {
    if (comptime !armv8_compiled) return error.SkipZigTest;
    var actual: Portable = .{};
    for (&actual.st, 0..) |*word, i| word.* = @as(u64, i) *% 0x9e3779b97f4a7c15;
    var expected = actual;
    expected.permute();
    baskingspot_keccak1600_permute_armv8(&actual.st);
    try testing.expectEqualSlices(u64, &expected.st, &actual.st);
}
