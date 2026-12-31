//! Optional native AES-128 single-block encryption.
//!
//! `Aes128EncryptContext.init` returns a precomputed hardware context on a
//! native target when the running CPU supports it. It returns null on other
//! native targets and on libcrypto backends. No provider or software fallback
//! is hidden in this API.

const std = @import("std");
const crypto = std.crypto;
const mem = std.mem;
const testing = std.testing;
const build_options = @import("build_options");

const backend_native = @import("backend/native.zig");

/// One AES-128 block, also the key length.
pub const Block = [16]u8;

const UnavailableContext = struct {
    pub fn init(key: *const Block) ?UnavailableContext {
        _ = key;
        return null;
    }

    pub fn initInto(self: *UnavailableContext, key: *const Block) bool {
        _ = key;
        crypto.secureZero(u8, mem.asBytes(self));
        return false;
    }

    pub fn deinit(self: *UnavailableContext) void {
        crypto.secureZero(u8, mem.asBytes(self));
        self.* = undefined;
    }

    pub fn encrypt(self: *const UnavailableContext, out: *Block, input: *const Block) void {
        _ = self;
        _ = out;
        _ = input;
        unreachable;
    }
};

/// A precomputed native AES-128 encryption context, or an unavailable provider
/// placeholder. Use `init` or `initInto` to test availability.
pub const Aes128EncryptContext = if (build_options.crypto == .native)
    backend_native.Aes128EncryptContext
else
    UnavailableContext;

test "AES-128 known answer and exact-alias encryption" {
    const key: Block = .{
        0x2b, 0x7e, 0x15, 0x16, 0x28, 0xae, 0xd2, 0xa6,
        0xab, 0xf7, 0x15, 0x88, 0x09, 0xcf, 0x4f, 0x3c,
    };
    const input: Block = .{
        0x32, 0x43, 0xf6, 0xa8, 0x88, 0x5a, 0x30, 0x8d,
        0x31, 0x31, 0x98, 0xa2, 0xe0, 0x37, 0x07, 0x34,
    };
    const expected: Block = .{
        0x39, 0x25, 0x84, 0x1d, 0x02, 0xdc, 0x09, 0xfb,
        0xdc, 0x11, 0x85, 0x97, 0x19, 0x6a, 0x0b, 0x32,
    };

    var ctx = Aes128EncryptContext.init(&key) orelse return error.SkipZigTest;
    defer ctx.deinit();
    var out: Block = undefined;
    ctx.encrypt(&out, &input);
    try testing.expectEqualSlices(u8, &expected, &out);

    var in_place = input;
    ctx.encrypt(&in_place, &in_place);
    try testing.expectEqualSlices(u8, &expected, &in_place);
}

test "AES-128 matches std and moves independently" {
    const initial_key: Block = @splat(0x42);
    if (build_options.crypto != .native) {
        try testing.expect(Aes128EncryptContext.init(&initial_key) == null);
        return;
    }

    var ctx = Aes128EncryptContext.init(&initial_key) orelse return error.SkipZigTest;
    defer ctx.deinit();
    var prng: std.Random.DefaultPrng = .init(0xae5128_5eed);
    const random = prng.random();
    var key: Block = undefined;
    var input: Block = undefined;
    for (0..32) |_| {
        random.bytes(&key);
        random.bytes(&input);
        try testing.expect(ctx.initInto(&key));
        var expected: Block = undefined;
        crypto.core.aes.Aes128.initEnc(key).encrypt(&expected, &input);
        var out: Block = undefined;
        ctx.encrypt(&out, &input);
        try testing.expectEqualSlices(u8, &expected, &out);
    }

    var original = ctx;
    var moved = original;
    original.deinit();
    var out: Block = undefined;
    var expected: Block = undefined;
    moved.encrypt(&out, &input);
    crypto.core.aes.Aes128.initEnc(key).encrypt(&expected, &input);
    try testing.expectEqualSlices(u8, &expected, &out);
    moved.deinit();
}

test "unavailable AES-128 context is explicit and wiped" {
    const key: Block = @splat(0x24);
    var ctx: Aes128EncryptContext = undefined;
    if (ctx.initInto(&key)) {
        ctx.deinit();
        return;
    }
    for (mem.asBytes(&ctx)) |byte| try testing.expectEqual(@as(u8, 0), byte);
    if (build_options.crypto != .native) {
        try testing.expect(Aes128EncryptContext.init(&key) == null);
    }
}

test "native AES-128 context stays compact" {
    if (build_options.crypto == .native) {
        try testing.expectEqual(@as(usize, 244), @sizeOf(Aes128EncryptContext));
        try testing.expectEqual(@as(usize, 4), @alignOf(Aes128EncryptContext));
    } else {
        try testing.expectEqual(@as(usize, 0), @sizeOf(Aes128EncryptContext));
    }
}
