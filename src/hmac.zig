//! HMAC keyed once, reused for many messages (RFC 2104 §2).
//!
//! `init` absorbs the key-derived inner and outer pad blocks. Each `mac` then
//! copies those two states, so it costs two compressions instead of four.
//! Keying once per secret removes two compressions from every MAC after the
//! first, which matters for TLS key schedules, SCRAM derivation, and PBKDF2.
//!
//! The pad states are key-equivalent secrets. Keep a value of this type on
//! the stack of one derivation, never in a struct that outlives the call, and
//! wipe it with `secureZero` in a `defer`. `mac` wipes its own working copies.

const std = @import("std");
const crypto = std.crypto;
const assert = std.debug.assert;
const mem = std.mem;
const testing = std.testing;

const sha2 = @import("backend.zig").sha2;

/// Compact pad storage for `Hmac(Hash)`.
///
/// After absorbing one full key-pad block, SHA-2 streaming contexts hold an
/// empty block buffer (`buf_len == 0`) and fixed `total_len == block_length`.
/// Storing only the chaining midstate (`[8]u32` or `[8]u64`, align 4/8) cuts
/// `HmacSha256` from 224 B (align 16) to 64 B (align 4) and `HmacSha384` from
/// 448+ B (align 16) to 128 B (align 8), while opaque libcrypto contexts fall
/// back to storing `Hash` directly.
fn PadState(comptime Hash: type) type {
    if (@hasDecl(Hash, "Midstate") and
        @hasDecl(Hash, "midstateInto") and
        @hasDecl(Hash, "fromMidstate"))
    {
        return struct {
            pub const Value = Hash.Midstate;
            pub inline fn captureInto(out: *Value, h: *const Hash) void {
                h.midstateInto(out);
            }
            pub inline fn restore(v: Value) Hash {
                return Hash.fromMidstate(v);
            }
        };
    }
    if (@hasField(Hash, "s") and
        @hasField(Hash, "buf") and
        @hasField(Hash, "buf_len") and
        @hasField(Hash, "total_len"))
    {
        return struct {
            pub const Value = @FieldType(Hash, "s");
            pub inline fn captureInto(out: *Value, h: *const Hash) void {
                assert(h.buf_len == 0);
                assert(h.total_len == Hash.block_length);
                out.* = h.s;
            }
            pub inline fn restore(v: Value) Hash {
                return .{
                    .s = v,
                    .buf = undefined,
                    .buf_len = 0,
                    .total_len = Hash.block_length,
                };
            }
        };
    }
    return struct {
        pub const Value = Hash;
        pub inline fn captureInto(out: *Value, h: *const Hash) void {
            out.* = h.*;
        }
        pub inline fn restore(v: Value) Hash {
            return v;
        }
    };
}

pub fn Hmac(comptime Hash: type) type {
    comptime {
        assert(Hash.digest_length <= Hash.block_length);
        assert(Hash.block_length % 32 == 0);
    }
    const Pad = PadState(Hash);
    return struct {
        const Self = @This();
        pub const mac_length = Hash.digest_length;
        pub const block_length = Hash.block_length;
        pub const Mac = [mac_length]u8;

        inner: Pad.Value,
        outer: Pad.Value,

        /// Initialise caller-owned keyed state in place, capturing the inner and
        /// outer pad midstates directly into `self` with no unwiped copies.
        pub fn initInto(self: *Self, key: []const u8) void {
            // RFC 2104 §2: a key longer than the block is hashed first. Hash
            // through a local state that is wiped, so the key tail and digest
            // state do not survive on the dead stack.
            var pad: [block_length]u8 = @splat(0);
            defer wipe(&pad);
            if (key.len > block_length) {
                var key_hash: Hash = .init(.{});
                defer wipe(mem.asBytes(&key_hash));
                key_hash.update(key);
                key_hash.final(pad[0..mac_length]);
            } else {
                @memcpy(pad[0..key.len], key);
            }

            xorPad(&pad, 0x36);
            var h: Hash = .init(.{});
            defer wipe(mem.asBytes(&h));
            h.update(&pad);
            Pad.captureInto(&self.inner, &h);

            xorPad(&pad, 0x36 ^ 0x5c);
            h = .init(.{});
            h.update(&pad);
            Pad.captureInto(&self.outer, &h);
        }

        pub fn init(key: []const u8) Self {
            var self: Self = undefined;
            self.initInto(key);
            return self;
        }

        inline fn xorPad(pad: *[block_length]u8, mask: u8) void {
            const Vec = @Vector(32, u8);
            const vmask: Vec = @splat(mask);
            inline for (0..block_length / 32) |i| {
                const chunk = pad[i * 32 ..][0..32];
                chunk.* = @as(Vec, chunk.*) ^ vmask;
            }
        }

        /// Reconstruct the inner `Hash` streaming state positioned after the
        /// key-pad block.
        pub inline fn innerHash(self: *const Self) Hash {
            return Pad.restore(self.inner);
        }

        /// Reconstruct the outer `Hash` streaming state positioned after the
        /// key-pad block.
        pub inline fn outerHash(self: *const Self) Hash {
            return Pad.restore(self.outer);
        }

        /// HMAC(key, parts[0] || parts[1] || ...). `parts` is a tuple of byte
        /// slices, so a message in pieces needs no copy.
        pub fn mac(self: *const Self, out: *[mac_length]u8, parts: anytype) void {
            var h = self.innerHash();
            defer wipe(mem.asBytes(&h));
            inline for (parts) |part| h.update(part);
            self.finish(&h, out);
        }

        /// HMAC over a runtime list of message slices.
        pub fn macSlices(self: *const Self, parts: []const []const u8, out: *[mac_length]u8) void {
            var h = self.innerHash();
            defer wipe(mem.asBytes(&h));
            for (parts) |part| h.update(part);
            self.finish(&h, out);
        }

        /// HMAC over two slices without copying them into a temporary.
        pub fn mac2(self: *const Self, a: []const u8, b: []const u8, out: *[mac_length]u8) void {
            self.mac(out, .{ a, b });
        }

        /// One-shot HMAC. The keyed state never leaves this call.
        pub fn create(out: *[mac_length]u8, msg: []const u8, key: []const u8) void {
            var self: Self = undefined;
            self.initInto(key);
            defer self.secureZero();
            self.mac(out, .{msg});
        }

        /// One-shot HMAC over a runtime list of message slices.
        pub fn createSlices(out: *[mac_length]u8, parts: []const []const u8, key: []const u8) void {
            var self: Self = undefined;
            self.initInto(key);
            defer self.secureZero();
            self.macSlices(parts, out);
        }

        pub fn secureZero(self: *Self) void {
            wipe(mem.asBytes(self));
        }

        /// Alias for `secureZero`.
        pub fn clear(self: *Self) void {
            self.secureZero();
        }

        fn finish(self: *const Self, h: *Hash, out: *[mac_length]u8) void {
            var inner_digest: [mac_length]u8 = undefined;
            defer wipe(&inner_digest);
            h.final(&inner_digest);
            var outer = self.outerHash();
            defer wipe(mem.asBytes(&outer));
            outer.update(&inner_digest);
            outer.final(out);
        }
    };
}

/// HMAC-SHA-256 over the selected crypto backend.
pub const HmacSha256 = Hmac(sha2.Sha256);

/// HMAC-SHA-384 over the selected crypto backend.
pub const HmacSha384 = Hmac(sha2.Sha384);

// The comptime key-schedule constants in hkdf.zig run this code at comptime,
// where a volatile store is not allowed and a wipe has no meaning.
inline fn wipe(bytes: []u8) void {
    if (!@inComptime()) crypto.secureZero(u8, bytes);
}

const hmac_pairs = .{
    .{ HmacSha256, crypto.auth.hmac.sha2.HmacSha256 },
    .{ HmacSha384, crypto.auth.hmac.sha2.HmacSha384 },
    .{ Hmac(crypto.hash.sha2.Sha256), crypto.auth.hmac.sha2.HmacSha256 },
    .{ Hmac(crypto.hash.sha2.Sha384), crypto.auth.hmac.sha2.HmacSha384 },
};

// RFC 4231 §4.2 and §4.3 — HMAC-SHA-256 and HMAC-SHA-384 test cases 1 and 2.
test "Hmac matches RFC 4231 test vectors" {
    const key1: [20]u8 = @splat(0x0b);
    var out256: [HmacSha256.mac_length]u8 = undefined;
    HmacSha256.create(&out256, "Hi There", &key1);
    var want256: [HmacSha256.mac_length]u8 = undefined;
    _ = try std.fmt.hexToBytes(
        &want256,
        "b0344c61d8db38535ca8afceaf0bf12b" ++
            "881dc200c9833da726e9376c2e32cff7",
    );
    try testing.expectEqualSlices(u8, &want256, &out256);

    var out384: [HmacSha384.mac_length]u8 = undefined;
    HmacSha384.create(&out384, "Hi There", &key1);
    var want384: [HmacSha384.mac_length]u8 = undefined;
    _ = try std.fmt.hexToBytes(
        &want384,
        "afd03944d84895626b0825f4ab46907f15f9dadbe4101ec6" ++
            "82aa034c7cebc59cfaea9ea9076ede7f4af152e8b2fa9cb6",
    );
    try testing.expectEqualSlices(u8, &want384, &out384);

    HmacSha256.create(&out256, "what do ya want for nothing?", "Jefe");
    _ = try std.fmt.hexToBytes(
        &want256,
        "5bdcc146bf60754e6a042426089575c7" ++
            "5a003f089d2739839dec58b964ec3843",
    );
    try testing.expectEqualSlices(u8, &want256, &out256);

    HmacSha384.create(&out384, "what do ya want for nothing?", "Jefe");
    _ = try std.fmt.hexToBytes(
        &want384,
        "af45d2e376484031617f78d2b58a6b1b" ++
            "9c7ef464f5a01b47e42ec3736322445e" ++
            "8e2240ca5e69e2c78b3239ecfab21649",
    );
    try testing.expectEqualSlices(u8, &want384, &out384);
}

// RFC 2104 §2 — HMAC over keys shorter than, equal to, and longer than the
// block (a long key is hashed first), and over empty and multi-block
// messages. Both the backend hash and std hash instantiations match
// std.crypto.auth.hmac.
test "Hmac matches std HMAC for every key and message length class" {
    var buf: [300]u8 = undefined;
    var prng: std.Random.DefaultPrng = .init(0x1382);
    prng.random().bytes(&buf);
    inline for (hmac_pairs) |pair| {
        const K, const Ref = pair;
        const key_lengths = [_]usize{ 0, 1, 32, 48, 64, 65, 128, 129, 300 };
        const msg_lengths = [_]usize{ 0, 1, 55, 56, 64, 111, 112, 128, 300 };
        for (key_lengths) |key_len| for (msg_lengths) |msg_len| {
            var got: [K.mac_length]u8 = undefined;
            var want: [Ref.mac_length]u8 = undefined;
            K.create(&got, buf[0..msg_len], buf[0..key_len]);
            Ref.create(&want, buf[0..msg_len], buf[0..key_len]);
            try testing.expectEqualSlices(u8, &want, &got);
        };
    }
}

// RFC 2104 §2 — one keyed state serves many messages. Each mac matches a
// fresh one-shot HMAC, a message split into parts matches the joined
// message, and the keyed state does not change between macs.
test "Hmac keyed once gives the same MAC for every reuse and every split" {
    var buf: [200]u8 = undefined;
    var prng: std.Random.DefaultPrng = .init(0x13820);
    prng.random().bytes(&buf);
    inline for (hmac_pairs) |pair| {
        const K, const Ref = pair;
        const key = buf[0..K.mac_length];
        var keyed: K = .init(key);
        defer keyed.secureZero();
        const before = keyed;
        for ([_]usize{ 0, 13, 55, 64, 150 }) |split| {
            const msg = buf[40..];
            var want: [Ref.mac_length]u8 = undefined;
            Ref.create(&want, msg, key);
            var joined: [K.mac_length]u8 = undefined;
            keyed.mac(&joined, .{msg});
            var parts: [K.mac_length]u8 = undefined;
            keyed.mac(&parts, .{ msg[0..split], msg[split..] });
            try testing.expectEqualSlices(u8, &want, &joined);
            try testing.expectEqualSlices(u8, &want, &parts);
        }
        // The state is compared by what it computes, not by its bytes: a
        // backend context holds a block buffer that Init leaves undefined,
        // and memcheck rejects reading it.
        var from_before: [K.mac_length]u8 = undefined;
        var from_keyed: [K.mac_length]u8 = undefined;
        before.mac(&from_before, .{"after five macs"});
        keyed.mac(&from_keyed, .{"after five macs"});
        try testing.expectEqualSlices(u8, &from_before, &from_keyed);
    }
}

test "Hmac slice helpers match the tuple API" {
    const key = "pencil";
    const parts = [_][]const u8{ "n=user,r=c", ",", "r=cs,s=c2FsdA==,i=4096", ",", "c=biws,r=cs" };
    const joined = "n=user,r=c,r=cs,s=c2FsdA==,i=4096,c=biws,r=cs";
    var keyed: HmacSha256 = .init(key);
    defer keyed.secureZero();
    var want: [HmacSha256.mac_length]u8 = undefined;
    HmacSha256.create(&want, joined, key);

    var from_slices: [HmacSha256.mac_length]u8 = undefined;
    keyed.macSlices(&parts, &from_slices);
    try testing.expectEqualSlices(u8, &want, &from_slices);

    var from_create_slices: [HmacSha256.mac_length]u8 = undefined;
    HmacSha256.createSlices(&from_create_slices, &parts, key);
    try testing.expectEqualSlices(u8, &want, &from_create_slices);

    var from_pair: [HmacSha256.mac_length]u8 = undefined;
    keyed.mac2(parts[0], parts[1], &from_pair);
    var pair_want: [HmacSha256.mac_length]u8 = undefined;
    HmacSha256.create(&pair_want, "n=user,r=c,", key);
    try testing.expectEqualSlices(u8, &pair_want, &from_pair);
}

// The pad states are key-equivalent secrets: secureZero clears every byte.
test "Hmac secureZero and clear wipe both pad states" {
    var keyed: HmacSha384 = .init("key");
    keyed.secureZero();
    for (mem.asBytes(&keyed)) |b| try testing.expectEqual(@as(u8, 0), b);
    keyed = .init("key");
    keyed.clear();
    for (mem.asBytes(&keyed)) |b| try testing.expectEqual(@as(u8, 0), b);
}

test "Hmac works at comptime over a std hash" {
    const H = Hmac(crypto.hash.sha2.Sha256);
    const out = comptime blk: {
        @setEvalBranchQuota(100_000);
        var result: [H.mac_length]u8 = undefined;
        const key: [20]u8 = @splat(0x0b);
        H.create(&result, "Hi There", &key);
        break :blk result;
    };
    var want: [H.mac_length]u8 = undefined;
    _ = try std.fmt.hexToBytes(
        &want,
        "b0344c61d8db38535ca8afceaf0bf12b" ++
            "881dc200c9833da726e9376c2e32cff7",
    );
    try testing.expectEqualSlices(u8, &want, &out);
}

test "Hmac stores compact midstates for std and native SHA-2" {
    const backend = @import("backend.zig");
    try testing.expectEqual(@as(usize, 64), @sizeOf(Hmac(crypto.hash.sha2.Sha256)));
    try testing.expectEqual(@as(usize, 4), @alignOf(Hmac(crypto.hash.sha2.Sha256)));
    try testing.expectEqual(@as(usize, 128), @sizeOf(Hmac(crypto.hash.sha2.Sha384)));
    try testing.expectEqual(@as(usize, 8), @alignOf(Hmac(crypto.hash.sha2.Sha384)));
    if (backend.active == .native) {
        try testing.expectEqual(@as(usize, 64), @sizeOf(HmacSha256));
        try testing.expectEqual(@as(usize, 4), @alignOf(HmacSha256));
        try testing.expectEqual(@as(usize, 128), @sizeOf(HmacSha384));
        try testing.expectEqual(@as(usize, 8), @alignOf(HmacSha384));
    }
}
