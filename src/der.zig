//! Bounded DER TLV reader and writer. The key loaders and RSA parser read
//! through `Reader`; `x509` builds certificates through `Writer`.
//!
//! `std.crypto.Certificate.der.Element` uses 32-bit offsets. `Reader.init`
//! rejects inputs larger than `std.math.maxInt(u32)` before any offset can
//! narrow, and `next` validates definite minimal-length encoding and buffer
//! bounds before delegating to `Element.parse`.

const std = @import("std");
const Certificate = std.crypto.Certificate;
const mem = std.mem;
const testing = std.testing;

pub const Error = error{InvalidDer};
pub const Element = Certificate.der.Element;
pub const Tag = Certificate.der.Tag;

pub fn isContext(element: Element, tag: u5) bool {
    return element.identifier.class == .context_specific and
        element.identifier.pc == .constructed and
        @backingInt(element.identifier.tag) == tag;
}

pub const Reader = struct {
    bytes: []const u8,
    index: u32,

    pub fn init(bytes: []const u8) Error!Reader {
        if (bytes.len > std.math.maxInt(u32)) return error.InvalidDer;
        return .{ .bytes = bytes, .index = 0 };
    }

    /// Parse a single outer SEQUENCE with no trailing bytes and return a
    /// reader positioned over its body.
    pub fn sequenceBody(bytes: []const u8) Error!Reader {
        var outer = try init(bytes);
        const sequence = try outer.read(.sequence);
        if (!outer.done()) return error.InvalidDer;
        return outer.nested(sequence);
    }

    pub fn nested(self: *const Reader, element: Element) Reader {
        return .{ .bytes = self.content(element), .index = 0 };
    }

    pub fn next(self: *Reader) Error!Element {
        const start: usize = self.index;
        if (start + 2 > self.bytes.len) return error.InvalidDer;
        const length_byte = self.bytes[start + 1];
        const long_length: usize = if (length_byte & 0x80 != 0) length_byte & 0x7f else 0;
        if (length_byte & 0x80 != 0 and long_length == 0) return error.InvalidDer;
        if (long_length > 4 or start + 2 + long_length > self.bytes.len)
            return error.InvalidDer;

        var declared: u64 = length_byte;
        if (long_length != 0) {
            declared = 0;
            for (self.bytes[start + 2 .. start + 2 + long_length]) |byte|
                declared = (declared << 8) | byte;
            if (declared < 128 or self.bytes[start + 2] == 0) return error.InvalidDer;
        }

        const content_start = start + 2 + long_length;
        if (declared > self.bytes.len - content_start) return error.InvalidDer;

        const element = Element.parse(self.bytes, self.index) catch
            return error.InvalidDer;
        if (element.slice.start != content_start or
            element.slice.end != content_start + declared)
            return error.InvalidDer;

        self.index = element.slice.end;
        return element;
    }

    pub fn read(self: *Reader, tag: Tag) Error!Element {
        const element = try self.next();
        const expected_pc: Certificate.der.PC = if (tag == .sequence or tag == .set)
            .constructed
        else
            .primitive;
        if (element.identifier.class != .universal or
            element.identifier.pc != expected_pc or
            element.identifier.tag != tag) return error.InvalidDer;
        return element;
    }

    pub fn readContext(self: *Reader, tag: u5) Error!Element {
        const element = try self.next();
        if (!isContext(element, tag)) return error.InvalidDer;
        return element;
    }

    pub fn content(self: *const Reader, element: Element) []const u8 {
        return self.bytes[element.slice.start..element.slice.end];
    }

    pub fn done(self: *const Reader) bool {
        return self.index == self.bytes.len;
    }

    pub fn readVersion(self: *Reader, expected: u8) Error!void {
        const element = try self.read(.integer);
        const version = self.content(element);
        if (version.len != 1 or version[0] != expected) return error.InvalidDer;
    }

    /// Read a minimal DER non-negative INTEGER, stripping the single leading
    /// 0x00 sign-padding octet when present.
    pub fn readPositiveInteger(self: *Reader) Error![]const u8 {
        const raw = self.content(try self.read(.integer));
        if (raw.len == 0 or raw[0] & 0x80 != 0) return error.InvalidDer;
        if (raw.len > 1 and raw[0] == 0) {
            if (raw[1] & 0x80 == 0) return error.InvalidDer;
            return raw[1..];
        }
        return raw;
    }

    pub fn parseU32(self: *const Reader, element: Element) Error!u32 {
        const raw = self.content(element);
        if (raw.len == 0 or raw[0] & 0x80 != 0) return error.InvalidDer;
        const bytes = if (raw.len > 1 and raw[0] == 0) blk: {
            // A leading 0x00 is the DER sign pad and must be followed by a
            // value whose top bit is set; otherwise the encoding is not minimal.
            if (raw[1] & 0x80 == 0) return error.InvalidDer;
            break :blk raw[1..];
        } else raw;
        if (bytes.len > 4) return error.InvalidDer;
        var value: u32 = 0;
        for (bytes) |byte| value = (value << 8) | byte;
        return value;
    }

    pub fn readU32(self: *Reader) Error!u32 {
        return self.parseU32(try self.read(.integer));
    }
};

/// DER TLV writer over a caller buffer. `open` starts a constructed element of
/// unknown length, and `close` inserts the minimal definite length in front of
/// what was written since. Nothing is allocated, and no call writes past `out`.
pub const Writer = struct {
    out: []u8,
    end: usize,

    pub const WriteError = error{BufferTooShort};

    /// The position of an open element's content.
    pub const Mark = enum(usize) { _ };

    pub fn init(out: []u8) Writer {
        return .{ .out = out, .end = 0 };
    }

    pub fn written(self: *const Writer) []u8 {
        return self.out[0..self.end];
    }

    /// Copy bytes that are already encoded.
    pub fn raw(self: *Writer, bytes: []const u8) WriteError!void {
        if (bytes.len > self.out.len - self.end) return error.BufferTooShort;
        @memcpy(self.out[self.end..][0..bytes.len], bytes);
        self.end += bytes.len;
    }

    /// Write one complete element whose content the caller already holds.
    pub fn element(self: *Writer, identifier: u8, bytes: []const u8) WriteError!void {
        const mark = try self.open(identifier);
        try self.raw(bytes);
        try self.close(mark);
    }

    pub fn open(self: *Writer, identifier: u8) WriteError!Mark {
        try self.raw(&.{identifier});
        return @fromBackingInt(self.end);
    }

    pub fn close(self: *Writer, mark: Mark) WriteError!void {
        const start = @backingInt(mark);
        const len = self.end - start;
        var header: [1 + @sizeOf(usize)]u8 = undefined;
        const header_len = encodeLength(&header, len);
        if (header_len > self.out.len - self.end) return error.BufferTooShort;
        @memmove(self.out[start + header_len ..][0..len], self.out[start..self.end]);
        @memcpy(self.out[start..][0..header_len], header[0..header_len]);
        self.end += header_len;
    }

    /// X.690 §10.1: the definite form in the fewest octets.
    fn encodeLength(header: *[1 + @sizeOf(usize)]u8, len: usize) usize {
        if (len < 0x80) {
            header[0] = @intCast(len);
            return 1;
        }
        var full: [@sizeOf(usize)]u8 = undefined;
        mem.writeInt(usize, &full, len, .big);
        const octets = mem.trimStart(u8, &full, &.{0});
        header[0] = 0x80 | @as(u8, @intCast(octets.len));
        @memcpy(header[1..][0..octets.len], octets);
        return 1 + octets.len;
    }
};

test "der: Writer lengths round-trip through Reader at every encoding boundary" {
    var content: [0x10001]u8 = @splat(0xa5);
    var out: [0x10001 + 8]u8 = undefined;
    for ([_]usize{ 0, 1, 127, 128, 255, 256, 65535, 65536, content.len }) |len| {
        var writer: Writer = .init(&out);
        try writer.element(0x04, content[0..len]);
        var reader: Reader = try .init(writer.written());
        const element = try reader.read(.octetstring);
        try testing.expect(reader.done());
        try testing.expectEqualSlices(u8, content[0..len], reader.content(element));

        var short: Writer = .init(out[0 .. writer.end - 1]);
        try testing.expectError(error.BufferTooShort, short.element(0x04, content[0..len]));
    }
}
