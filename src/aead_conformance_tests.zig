//! Independent AEAD vectors.
//!
//! AES-GCM cases come from the NIST CAVP `gcmtestvectors.zip` files
//! `gcmEncryptExtIV128.rsp` and `gcmEncryptExtIV256.rsp`, filtered to
//! IVlen = 96 and Taglen = 128, with Count 0 and 1 kept from every section.
//! The ChaCha20-Poly1305 case is RFC 8439 §2.8.2. Provenance and the exact
//! selection rule are in the archive comment in `fixtures/aead.txtar`.

const std = @import("std");
const assert = std.debug.assert;
const mem = std.mem;
const testing = std.testing;

const fixtures = @import("fixtures");
const stdx = @import("stdx");
const buffer = stdx.buffer;

const acvp = @import("acvp.zig");
const crypto = @import("root.zig");

const max_plaintext = 408;
const max_aad = 720;
const max_key = crypto.aead.max_key_len;
const max_iv = crypto.aead.nonce_len;
const max_tag = crypto.aead.tag_len;

const KeyBuf = buffer.Array(u8, max_key);
const IvBuf = buffer.Array(u8, max_iv);
const PayloadBuf = buffer.Array(u8, max_plaintext);
const AadBuf = buffer.Array(u8, max_aad);
const TagBuf = buffer.Array(u8, max_tag);

const Header = struct {
    key_len: usize = 0,
    iv_len: usize = 0,
    pt_len: usize = 0,
    aad_len: usize = 0,
    tag_len: usize = 0,
};

const Block = struct {
    key: KeyBuf = .empty,
    iv: IvBuf = .empty,
    pt: PayloadBuf = .empty,
    aad: AadBuf = .empty,
    ct: PayloadBuf = .empty,
    tag: TagBuf = .empty,
    has_pt: bool = false,
    has_aad: bool = false,
    has_ct: bool = false,
};

fn parseHeader(line: []const u8, header: *Header, seen: *u5) !void {
    const inner = mem.trim(u8, line, "[] \r");
    const equals = mem.findScalar(u8, inner, '=') orelse return error.InvalidHeader;
    const name = mem.trim(u8, inner[0..equals], " ");
    const value = mem.trim(u8, inner[equals + 1 ..], " ");
    const number = try std.fmt.parseInt(usize, value, 10);

    // Every length in the CAVP headers is bits. Store bytes so the checks
    // read against the facade types.
    if (mem.eql(u8, name, "Keylen")) {
        if (number % 8 != 0) return error.InvalidHeader;
        header.key_len = number / 8;
        seen.* |= 1 << 0;
    } else if (mem.eql(u8, name, "IVlen")) {
        if (number % 8 != 0) return error.InvalidHeader;
        header.iv_len = number / 8;
        seen.* |= 1 << 1;
    } else if (mem.eql(u8, name, "PTlen")) {
        if (number % 8 != 0) return error.InvalidHeader;
        header.pt_len = number / 8;
        seen.* |= 1 << 2;
    } else if (mem.eql(u8, name, "AADlen")) {
        if (number % 8 != 0) return error.InvalidHeader;
        header.aad_len = number / 8;
        seen.* |= 1 << 3;
    } else if (mem.eql(u8, name, "Taglen")) {
        if (number % 8 != 0) return error.InvalidHeader;
        header.tag_len = number / 8;
        seen.* |= 1 << 4;
    } else {
        return error.InvalidHeader;
    }
}

fn runBlock(header: Header, block: Block, suite: crypto.AeadAlgorithm) !void {
    try testing.expectEqual(suite.keyLen(), header.key_len);
    try testing.expectEqual(max_iv, header.iv_len);
    try testing.expectEqual(max_tag, header.tag_len);
    try testing.expectEqual(header.key_len, block.key.len);
    try testing.expectEqual(header.iv_len, block.iv.len);
    try testing.expectEqual(header.pt_len, block.pt.len);
    try testing.expectEqual(header.pt_len, block.ct.len);
    try testing.expectEqual(header.aad_len, block.aad.len);
    try testing.expectEqual(header.tag_len, block.tag.len);
    try testing.expect(block.has_pt);
    try testing.expect(block.has_aad);
    try testing.expect(block.has_ct);

    var ctx = try crypto.aead.init(suite, block.key.constSlice());
    defer crypto.aead.deinit(&ctx);

    var sealed: [max_plaintext]u8 = undefined;
    var tag: crypto.aead.Tag = undefined;
    try crypto.aead.encrypt(
        &ctx,
        sealed[0..block.pt.len],
        &tag,
        block.pt.constSlice(),
        block.aad.constSlice(),
        &block.iv.buffer,
    );
    try testing.expectEqualSlices(u8, block.ct.constSlice(), sealed[0..block.pt.len]);
    try testing.expectEqualSlices(u8, &block.tag.buffer, &tag);

    var opened: [max_plaintext]u8 = undefined;
    try crypto.aead.decrypt(
        &ctx,
        opened[0..block.ct.len],
        block.ct.constSlice(),
        &block.tag.buffer,
        block.aad.constSlice(),
        &block.iv.buffer,
    );
    try testing.expectEqualSlices(u8, block.pt.constSlice(), opened[0..block.pt.len]);

    var bad_tag = block.tag.buffer;
    bad_tag[0] ^= 1;
    @memset(opened[0..block.ct.len], 0xaa);
    try testing.expectError(error.AuthenticationFailed, crypto.aead.decrypt(
        &ctx,
        opened[0..block.ct.len],
        block.ct.constSlice(),
        &bad_tag,
        block.aad.constSlice(),
        &block.iv.buffer,
    ));
    for (opened[0..block.ct.len]) |byte| try testing.expectEqual(@as(u8, 0), byte);
}

fn runFile(text: []const u8, suite: crypto.AeadAlgorithm, expected: usize) !void {
    var header: Header = .{};
    var seen: u5 = 0;
    var block: Block = .{};
    var in_block = false;
    var count: usize = 0;

    var lines = mem.splitScalar(u8, text, '\n');
    while (lines.next()) |raw| {
        const line = mem.trim(u8, raw, " \r");
        if (line.len == 0 or line[0] == '#') continue;

        if (line[0] == '[') {
            // A new section's headers arrive after the previous section's last
            // block. Flush that block before the header values move.
            if (in_block) {
                try runBlock(header, block, suite);
                count += 1;
                block = .{};
                in_block = false;
            }
            if (mem.startsWith(u8, line, "[Keylen")) {
                header = .{};
                seen = 0;
            }
            try parseHeader(line, &header, &seen);
            continue;
        }
        if (mem.startsWith(u8, line, "Count = ")) {
            if (in_block) {
                try testing.expectEqual(@as(u5, 0b11111), seen);
                try runBlock(header, block, suite);
                count += 1;
            }
            block = .{};
            in_block = true;
            continue;
        }
        if (!in_block) continue;

        if (acvp.field(line, "Key")) |value| {
            block.key.len = @intCast(try acvp.decodeInto(&block.key.buffer, value));
        } else if (acvp.field(line, "IV")) |value| {
            block.iv.len = @intCast(try acvp.decodeInto(&block.iv.buffer, value));
        } else if (acvp.field(line, "PT")) |value| {
            block.pt.len = @intCast(try acvp.decodeInto(&block.pt.buffer, value));
            block.has_pt = true;
        } else if (acvp.field(line, "AAD")) |value| {
            block.aad.len = @intCast(try acvp.decodeInto(&block.aad.buffer, value));
            block.has_aad = true;
        } else if (acvp.field(line, "CT")) |value| {
            block.ct.len = @intCast(try acvp.decodeInto(&block.ct.buffer, value));
            block.has_ct = true;
        } else if (acvp.field(line, "Tag")) |value| {
            block.tag.len = @intCast(try acvp.decodeInto(&block.tag.buffer, value));
        } else {
            return error.UnknownField;
        }
    }

    if (in_block) {
        try testing.expectEqual(@as(u5, 0b11111), seen);
        try runBlock(header, block, suite);
        count += 1;
    }
    try testing.expectEqual(expected, count);
}

fn runChaCha(text: []const u8) !void {
    var key: [max_key]u8 = undefined;
    var nonce: [max_iv]u8 = undefined;
    var aad: [max_aad]u8 = undefined;
    var plaintext: [max_plaintext]u8 = undefined;
    var ciphertext: [max_plaintext]u8 = undefined;
    var tag: [max_tag]u8 = undefined;

    try acvp.decodeField(&key, text, "key");
    try acvp.decodeField(&nonce, text, "nonce");
    try acvp.decodeField(&tag, text, "tag");
    const aad_len = try acvp.decodeVariable(&aad, text, "aad");
    const plaintext_len = try acvp.decodeVariable(&plaintext, text, "plaintext");
    const ciphertext_len = try acvp.decodeVariable(&ciphertext, text, "ciphertext");
    if (plaintext_len != ciphertext_len) return error.InvalidLength;
    if (plaintext_len != 114) return error.InvalidLength;

    var ctx = try crypto.aead.init(.chacha20_poly1305, &key);
    defer crypto.aead.deinit(&ctx);

    var sealed: [max_plaintext]u8 = undefined;
    var sealed_tag: [max_tag]u8 = undefined;
    try crypto.aead.encrypt(
        &ctx,
        sealed[0..plaintext_len],
        &sealed_tag,
        plaintext[0..plaintext_len],
        aad[0..aad_len],
        &nonce,
    );
    try testing.expectEqualSlices(u8, ciphertext[0..ciphertext_len], sealed[0..plaintext_len]);
    try testing.expectEqualSlices(u8, &tag, &sealed_tag);

    var opened: [max_plaintext]u8 = undefined;
    try crypto.aead.decrypt(
        &ctx,
        opened[0..plaintext_len],
        ciphertext[0..ciphertext_len],
        &tag,
        aad[0..aad_len],
        &nonce,
    );
    try testing.expectEqualSlices(u8, plaintext[0..plaintext_len], opened[0..plaintext_len]);

    var bad_tag = tag;
    bad_tag[0] ^= 1;
    @memset(opened[0..plaintext_len], 0xaa);
    try testing.expectError(error.AuthenticationFailed, crypto.aead.decrypt(
        &ctx,
        opened[0..plaintext_len],
        ciphertext[0..ciphertext_len],
        &bad_tag,
        aad[0..aad_len],
        &nonce,
    ));
    for (opened[0..plaintext_len]) |byte| try testing.expectEqual(@as(u8, 0), byte);
}

test "aead: NIST CAVP AES-GCM vectors" {
    try runFile(fixtures.aead.get("aes128.rsp"), .aes_128_gcm, 50);
    try runFile(fixtures.aead.get("aes256.rsp"), .aes_256_gcm, 50);
}

test "aead: RFC 8439 ChaCha20-Poly1305 vector" {
    try runChaCha(fixtures.aead.get("rfc8439.txt"));
}

test "AEAD rejects an AAD length past the c_int bound" {
    const key: [16]u8 = @splat(0);
    var ctx = try crypto.aead.init(.aes_128_gcm, &key);
    defer crypto.aead.deinit(&ctx);
    const huge = std.math.maxInt(c_int) + 1;
    const ad = @as([*]const u8, @ptrFromInt(@alignOf(u8)))[0..huge];
    var tag: crypto.aead.Tag = undefined;
    var empty: [0]u8 = undefined;
    const npub: crypto.aead.Nonce = @splat(0);
    try testing.expectError(
        error.MessageTooLong,
        crypto.aead.encrypt(&ctx, &empty, &tag, &empty, ad, &npub),
    );
}
