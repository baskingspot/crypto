//! Input validation for `scute cert`: DNS SAN names and common names.

const std = @import("std");
const mem = std.mem;

pub const max_common_name_chars = 64;
pub const max_dns_name_len = 253;
pub const max_dns_label_len = 63;

/// Validate a CN: non-empty UTF-8, at most 64 characters, no C0/C1 control
/// characters.
pub fn isValidCommonName(cn: []const u8) bool {
    if (cn.len == 0) return false;
    const view = std.unicode.Utf8View.init(cn) catch return false;
    var it = view.iterator();
    var count: usize = 0;
    while (it.nextCodepoint()) |cp| {
        if (cp < 0x20 or (cp >= 0x7f and cp <= 0x9f)) return false;
        count += 1;
        if (count > max_common_name_chars) return false;
    }
    return count != 0;
}

/// Validate a DNS SAN name: LDH labels of 1-63 bytes, an optional leading
/// `*.` wildcard label, and at most 253 bytes total.
pub fn isValidDnsName(name: []const u8) bool {
    if (name.len == 0 or name.len > max_dns_name_len) return false;
    const rest = if (mem.startsWith(u8, name, "*.")) name[2..] else name;
    if (rest.len == 0) return false;
    var label_len: usize = 0;
    for (rest, 0..) |c, i| {
        if (c == '.') {
            if (label_len == 0 or rest[i - 1] == '-') return false;
            label_len = 0;
            continue;
        }
        const ldh = (c >= 'a' and c <= 'z') or
            (c >= 'A' and c <= 'Z') or
            (c >= '0' and c <= '9') or
            c == '-';
        if (!ldh) return false;
        if (label_len == 0 and c == '-') return false;
        label_len += 1;
        if (label_len > max_dns_label_len) return false;
    }
    if (label_len == 0 or rest[rest.len - 1] == '-') return false;
    return true;
}

test "cert DNS SAN validation enforces LDH labels and optional wildcard" {
    const testing = std.testing;
    for ([_][]const u8{
        "localhost",
        "example.com",
        "*.example.com",
        "a-b.c0",
        "EXAMPLE.COM",
        "a.b.c.d",
        "xn--bcher-kva.example",
    }) |name| {
        try testing.expect(isValidDnsName(name));
    }
    var label63: [63]u8 = @splat('a');
    try testing.expect(isValidDnsName(&label63));
    var label64: [64]u8 = @splat('a');
    try testing.expect(!isValidDnsName(&label64));
    label63[62] = '-';
    try testing.expect(!isValidDnsName(&label63));

    for ([_][]const u8{
        "",
        "http://a/b",
        "*:evil..x",
        "*",
        "*x.example.com",
        "*.*.example.com",
        "-a.example.com",
        "a-.example.com",
        "a..b",
        "a_b.example.com",
        "example.com.",
        ".example.com",
    }) |name| {
        try testing.expect(!isValidDnsName(name));
    }
}

test "cert common name validation caps length and rejects control characters" {
    const testing = std.testing;
    try testing.expect(isValidCommonName("localhost"));
    try testing.expect(isValidCommonName("h\xc3\xa9llo"));
    var cn64: [64]u8 = @splat('a');
    try testing.expect(isValidCommonName(&cn64));
    var cn65: [65]u8 = @splat('a');
    try testing.expect(!isValidCommonName(&cn65));

    for ([_][]const u8{
        "",
        "line\nbreak",
        "tab\there",
        "esc\x1b",
        "del\x7f",
        "nel\xc2\x85",
        "\xff",
    }) |cn| {
        try testing.expect(!isValidCommonName(cn));
    }
}
