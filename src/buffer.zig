//! Fixed-capacity stack byte buffers with explicit compile-time bounds.
//!
//! Zero allocation, copyable value types, with named constructors and checked
//! length tracking.
const std = @import("std");
const assert = std.debug.assert;
const crypto = std.crypto;
const testing = std.testing;

pub fn Fixed(comptime capacity: usize) type {
    return struct {
        const Self = @This();

        pub const max_len = capacity;

        bytes: [capacity]u8,
        len: usize,

        pub const empty: Self = .{
            .bytes = undefined,
            .len = 0,
        };

        pub fn slice(self: *const Self) []const u8 {
            return self.bytes[0..self.len];
        }

        pub fn mutableSlice(self: *Self) []u8 {
            return self.bytes[0..self.len];
        }

        pub fn appendSlice(self: *Self, data: []const u8) error{NoSpaceLeft}!void {
            if (data.len > capacity - self.len) return error.NoSpaceLeft;
            @memcpy(self.bytes[self.len..][0..data.len], data);
            self.len += data.len;
        }

        pub fn appendByte(self: *Self, byte: u8) error{NoSpaceLeft}!void {
            if (self.len == capacity) return error.NoSpaceLeft;
            self.bytes[self.len] = byte;
            self.len += 1;
        }

        pub fn clear(self: *Self) void {
            self.len = 0;
        }

        pub fn clearSecure(self: *Self) void {
            crypto.secureZero(u8, &self.bytes);
            self.len = 0;
        }
    };
}

/// Fixed-size block accumulator for Merkle-Damgård hash wrappers.
pub fn BlockAccumulator(comptime block_length: usize) type {
    comptime assert(block_length > 0 and block_length <= 255);
    return struct {
        const Self = @This();

        bytes: [block_length]u8,
        len: u8,

        pub const empty: Self = .{
            .bytes = undefined,
            .len = 0,
        };

        pub fn isEmpty(self: *const Self) bool {
            return self.len == 0;
        }

        pub fn remaining(self: *const Self) usize {
            assert(self.len < block_length);
            return block_length - @as(usize, self.len);
        }

        pub fn append(self: *Self, data: []const u8) void {
            assert(data.len <= self.remaining());
            @memcpy(self.bytes[self.len..][0..data.len], data);
            self.len += @intCast(data.len);
        }

        pub fn reset(self: *Self) void {
            self.len = 0;
        }
    };
}

test "Fixed buffer tracks length, rejects overflow, and clears securely" {
    var buf: Fixed(8) = .empty;
    try testing.expectEqual(@as(usize, 0), buf.slice().len);
    try buf.appendSlice("abcd");
    try buf.appendByte('e');
    try testing.expectEqualStrings("abcde", buf.slice());
    try testing.expectError(error.NoSpaceLeft, buf.appendSlice("fghi"));
    try buf.appendSlice("fgh");
    try testing.expectError(error.NoSpaceLeft, buf.appendByte('i'));
    try testing.expectEqualStrings("abcdefgh", buf.slice());

    buf.clearSecure();
    try testing.expectEqual(@as(usize, 0), buf.len);
    for (buf.bytes) |byte| try testing.expectEqual(@as(u8, 0), byte);
}
