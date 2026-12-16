// The unroll8 composition is changed for Zig from OpenSSL 4.1.1; see THIRD_PARTY.md.
//! AES-GCM composition for the aarch64 4x and unroll8 stitched kernels.
//!
//! AAD, partial blocks, the length block, and authentication stay here, outside
//! the assembly kernels. The payload loops are the checked-in translations in
//! `src/asm/aes_gcm_armv8.S` and `aes_gcm_armv8_unroll8_openssl.S`.

const std = @import("std");
const crypto = std.crypto;
const assert = std.debug.assert;
const mem = std.mem;
const testing = std.testing;

const arch = @import("arch");
const stdx = @import("stdx");
const ct = stdx.ct;

const cpu = @import("cpu.zig");

pub const compiled = cpu.aarch64_asm;

const block_length = 16;
const unroll8_threshold = 512;
// OpenSSL's unroll8 kernel addresses H1-H8 through Xi, matching the Xi, H,
// Htable fields in gcm128_context. The 4x fallback uses only the first six
// entries, through H4 and its Karatsuba constants. The AWS-LC and OpenSSL
// generators use opposite 64-bit lane order, so each path has its own gmult.
const HTable = [12][block_length]u8;
const Vec = @Vector(2, u64);

// AES_KEY's round keys and rounds field have the layout both assembly kernels
// expect. Unused slots are zeroed because the AWS-LC AES-128 path loads later
// keys before its round-count branch, but never uses them as round keys.
pub const AesKey = extern struct {
    round_keys: [15][block_length]u8,
    rounds: u32,
};

comptime {
    assert(@sizeOf(AesKey) == 244);
    assert(@offsetOf(AesKey, "rounds") == 240);
    assert(@sizeOf(HTable) == 192);
}

extern fn baskingspot_aes128_set_encrypt_key_v8(
    secret: *const [16]u8,
    key: *AesKey,
) callconv(.c) void;
extern fn baskingspot_aes256_set_encrypt_key_v8(
    secret: *const [32]u8,
    key: *AesKey,
) callconv(.c) void;
extern fn baskingspot_gcm_init_v8(table: *HTable, h: *const [block_length]u8) callconv(.c) void;
extern fn baskingspot_gcm_unroll8_init_v8(
    table: *HTable,
    h: *const [block_length]u8,
) callconv(.c) void;
extern fn baskingspot_gcm_gmult_v8(xi: *[block_length]u8, table: *const HTable) callconv(.c) void;
extern fn baskingspot_gcm_unroll8_gmult_v8(
    xi: *[block_length]u8,
    table: *const HTable,
) callconv(.c) void;
extern fn baskingspot_aes_gcm_enc_kernel(
    input: [*]const u8,
    len_bits: u64,
    output: [*]u8,
    xi: *[block_length]u8,
    counter: *[block_length]u8,
    key: *const AesKey,
    table: *const HTable,
) callconv(.c) usize;
extern fn baskingspot_aes_gcm_dec_kernel(
    input: [*]const u8,
    len_bits: u64,
    output: [*]u8,
    xi: *[block_length]u8,
    counter: *[block_length]u8,
    key: *const AesKey,
    table: *const HTable,
) callconv(.c) usize;
extern fn baskingspot_unroll8_eor3_aes_gcm_enc_128_kernel(
    input: [*]const u8,
    len_bits: u64,
    output: [*]u8,
    xi: *[block_length]u8,
    counter: *[block_length]u8,
    key: *const AesKey,
) callconv(.c) usize;
extern fn baskingspot_unroll8_eor3_aes_gcm_dec_128_kernel(
    input: [*]const u8,
    len_bits: u64,
    output: [*]u8,
    xi: *[block_length]u8,
    counter: *[block_length]u8,
    key: *const AesKey,
) callconv(.c) usize;
extern fn baskingspot_unroll8_eor3_aes_gcm_enc_256_kernel(
    input: [*]const u8,
    len_bits: u64,
    output: [*]u8,
    xi: *[block_length]u8,
    counter: *[block_length]u8,
    key: *const AesKey,
) callconv(.c) usize;
extern fn baskingspot_unroll8_eor3_aes_gcm_dec_256_kernel(
    input: [*]const u8,
    len_bits: u64,
    output: [*]u8,
    xi: *[block_length]u8,
    counter: *[block_length]u8,
    key: *const AesKey,
) callconv(.c) usize;

/// Linux `AT_HWCAP` and macOS `sysctlbyname` report the instructions used by
/// the kernels. Other aarch64 targets and targets without AES+PMULL retain the
/// generic native implementation; SHA3/EOR3 selects unroll8 over the 4x
/// fallback. Detection runs once; every later call reads an atomic.
fn detectAvailable() bool {
    const info = arch.aarch64.detect();
    return info.has(.aes) and info.has(.pmull);
}

fn detectUnroll8Available() bool {
    return detectAvailable() and arch.aarch64.detect().has(.sha3);
}

pub fn available() bool {
    if (comptime !compiled) return false;
    return detectAvailable();
}

fn unroll8Available() bool {
    if (comptime !compiled) return false;
    return detectUnroll8Available();
}

pub fn expandKeyInto(out: *AesKey, secret: anytype) void {
    comptime assert(secret.len == 16 or secret.len == 32);
    out.* = .{ .round_keys = @splat(@splat(0)), .rounds = 0 };
    if (comptime secret.len == 16) {
        baskingspot_aes128_set_encrypt_key_v8(&secret, out);
    } else {
        baskingspot_aes256_set_encrypt_key_v8(&secret, out);
    }
    assert(out.rounds == if (comptime secret.len == 16) 10 else 14);
}

pub fn encryptBlock(key: *const AesKey, input: *const [block_length]u8) [block_length]u8 {
    assert(key.rounds == 10 or key.rounds == 14);
    var state = mem.bytesToValue(Vec, input);
    for (0..14) |round| {
        if (round + 1 == key.rounds) break;
        const round_key = mem.bytesToValue(Vec, &key.round_keys[round]);
        state = asm (
            \\.arch_extension aes
            \\ mov %[out].16b, %[in].16b
            \\ aese %[out].16b, %[round_key].16b
            \\ aesmc %[out].16b, %[out].16b
            : [out] "=&x" (-> Vec),
            : [in] "x" (state),
              [round_key] "x" (round_key),
        );
    }
    const round_key = mem.bytesToValue(Vec, &key.round_keys[key.rounds - 1]);
    state = asm (
        \\.arch_extension aes
        \\ mov %[out].16b, %[in].16b
        \\ aese %[out].16b, %[round_key].16b
        : [out] "=&x" (-> Vec),
        : [in] "x" (state),
          [round_key] "x" (round_key),
    );
    state ^= mem.bytesToValue(Vec, &key.round_keys[key.rounds]);
    return mem.toBytes(state);
}

fn absorbBlock(
    state: *[block_length]u8,
    table: *const HTable,
    block: *const [block_length]u8,
    use_unroll8: bool,
) void {
    for (state, block) |*left, right| left.* ^= right;
    if (use_unroll8) {
        baskingspot_gcm_unroll8_gmult_v8(state, table);
    } else {
        baskingspot_gcm_gmult_v8(state, table);
    }
}

fn absorb(
    state: *[block_length]u8,
    table: *const HTable,
    bytes: []const u8,
    use_unroll8: bool,
) void {
    var offset: usize = 0;
    while (offset + block_length <= bytes.len) : (offset += block_length) {
        absorbBlock(state, table, bytes[offset..][0..block_length], use_unroll8);
    }
    if (offset == bytes.len) return;
    var final_block: [block_length]u8 = @splat(0);
    @memcpy(final_block[0 .. bytes.len - offset], bytes[offset..]);
    absorbBlock(state, table, &final_block, use_unroll8);
}

// The 4x (AWS-LC) and unroll8 (OpenSSL) init routines emit the same H powers
// with opposite 64-bit lane order for the data entries: 4x entries 0, 2, 3,
// and 5 equal the unroll8 entries with their two 64-bit halves swapped. The
// Karatsuba mid entries 1 and 4 already agree, and unroll8 also fills entries
// 6..11 with H^5..H^8. CachedKey stores one 192-byte table in that hybrid
// layout: the 4x path reads entries 0..5 directly, and the unroll8 path copies
// the table to per-call state while restoring entries 0, 2, 3, and 5.
const lane_swapped_entries = [_]usize{ 0, 2, 3, 5 };

inline fn swapLanes(value: Vec) Vec {
    return @shuffle(u64, value, undefined, [2]i32{ 1, 0 });
}

inline fn loadUnroll8Table(src: *const HTable, dst: *HTable) void {
    inline for (0..12) |i| {
        const value = mem.bytesToValue(Vec, &src[i]);
        const restored = if (i == 0 or i == 2 or i == 3 or i == 5)
            swapLanes(value)
        else
            value;
        dst[i] = mem.toBytes(restored);
    }
}

/// Key-dependent state shared by every seal/open under one AEAD context.
/// One 192-byte GHASH table serves both aarch64 kernels; see the lane-layout
/// comment above.
pub const CachedKey = struct {
    key: AesKey,
    table: HTable align(16),
    has_unroll8: bool,

    fn initKernelsInto(out: *CachedKey, secret: anytype, unroll8: bool) void {
        expandKeyInto(&out.key, secret);
        out.table = @splat(@splat(0));
        var h: [block_length]u8 = undefined;
        defer crypto.secureZero(u8, &h);
        ghashSubkeyInto(&out.key, &h);
        if (unroll8) {
            baskingspot_gcm_unroll8_init_v8(&out.table, &h);
            inline for (lane_swapped_entries) |i| {
                out.table[i] = mem.toBytes(swapLanes(mem.bytesToValue(Vec, &out.table[i])));
            }
        } else {
            baskingspot_gcm_init_v8(&out.table, &h);
        }
        out.has_unroll8 = unroll8;
    }

    pub fn initInto(out: *CachedKey, secret: anytype) void {
        initKernelsInto(out, secret, unroll8Available());
    }

    fn initForLengthInto(out: *CachedKey, secret: anytype, message_len: usize) void {
        initKernelsInto(
            out,
            secret,
            unroll8Available() and message_len >= unroll8_threshold,
        );
    }
};

fn ghashSubkeyInto(key: *const AesKey, out: *[block_length]u8) void {
    var h = encryptBlock(key, &@splat(0));
    defer crypto.secureZero(u8, &h);
    // CRYPTO_ghash_init passes two big-endian loads stored in native u64s.
    inline for (0..2) |half| {
        inline for (0..8) |i| out[half * 8 + i] = h[half * 8 + 7 - i];
    }
}

// Xi must be immediately followed by H and Htable for OpenSSL's Xi-relative
// H-power loads. The unroll8 kernels address Htable at offset 32 from Xi and
// never read the H slot, so it stays as a spacer. The unroll8 table is copied
// into that per-call prefix; the 4x path uses its cached table directly and
// does not pay for the copy.
const State = extern struct {
    xi: [block_length]u8,
    reserved: [block_length]u8,
    table: HTable align(16),
    key: *const AesKey,
    table_4x: *const HTable,
    counter: [block_length]u8,
    tag_mask: [block_length]u8,
};

comptime {
    assert(@offsetOf(State, "xi") == 0);
    assert(@offsetOf(State, "reserved") == 16);
    assert(@offsetOf(State, "table") == 32);
}

fn init(
    state: *State,
    ad: []const u8,
    npub: [12]u8,
    cached: *const CachedKey,
    use_unroll8: bool,
) void {
    assert(!use_unroll8 or cached.has_unroll8);
    state.key = &cached.key;
    state.table_4x = &cached.table;
    state.xi = @splat(0);
    state.counter[0..12].* = npub;
    mem.writeInt(u32, state.counter[12..16], 1, .big);
    state.tag_mask = encryptBlock(state.key, &state.counter);
    mem.writeInt(u32, state.counter[12..16], 2, .big);
    if (use_unroll8) {
        loadUnroll8Table(&cached.table, &state.table);
    }
    absorb(&state.xi, if (use_unroll8) &state.table else state.table_4x, ad, use_unroll8);
}

fn finalTag(state: *State, ad_len: usize, message_len: usize, use_unroll8: bool) [block_length]u8 {
    var length_block: [block_length]u8 = undefined;
    mem.writeInt(u64, length_block[0..8], @as(u64, ad_len) * 8, .big);
    mem.writeInt(u64, length_block[8..16], @as(u64, message_len) * 8, .big);
    absorbBlock(
        &state.xi,
        if (use_unroll8) &state.table else state.table_4x,
        &length_block,
        use_unroll8,
    );
    for (&state.xi, state.tag_mask) |*byte, mask| byte.* ^= mask;
    return state.xi;
}

fn kernelBitLength(full_len: usize) u64 {
    assert(full_len <= std.math.maxInt(u32));
    const len_bits = @as(u64, full_len) * 8;
    assert(len_bits <= std.math.maxInt(u64));
    return len_bits;
}

fn unroll8Crypt(
    comptime is_decrypt: bool,
    input: [*]const u8,
    len_bits: u64,
    output: [*]u8,
    state: *State,
) usize {
    return switch (state.key.rounds) {
        10 => if (is_decrypt)
            baskingspot_unroll8_eor3_aes_gcm_dec_128_kernel(
                input,
                len_bits,
                output,
                &state.xi,
                &state.counter,
                state.key,
            )
        else
            baskingspot_unroll8_eor3_aes_gcm_enc_128_kernel(
                input,
                len_bits,
                output,
                &state.xi,
                &state.counter,
                state.key,
            ),
        14 => if (is_decrypt)
            baskingspot_unroll8_eor3_aes_gcm_dec_256_kernel(
                input,
                len_bits,
                output,
                &state.xi,
                &state.counter,
                state.key,
            )
        else
            baskingspot_unroll8_eor3_aes_gcm_enc_256_kernel(
                input,
                len_bits,
                output,
                &state.xi,
                &state.counter,
                state.key,
            ),
        else => unreachable,
    };
}

fn crypt(
    comptime is_decrypt: bool,
    output: []u8,
    input: []const u8,
    ad: []const u8,
    npub: [12]u8,
    cached: *const CachedKey,
    use_unroll8: bool,
) [block_length]u8 {
    assert(output.len == input.len);
    assert(input.len <= block_length * ((1 << 32) - 2));
    var state: State = undefined;
    init(&state, ad, npub, cached, use_unroll8);
    defer crypto.secureZero(u8, mem.asBytes(&state));

    const full_len = input.len & ~@as(usize, block_length - 1);
    if (full_len != 0) {
        const full_len_bits = kernelBitLength(full_len);
        const processed = if (use_unroll8)
            unroll8Crypt(is_decrypt, input.ptr, full_len_bits, output.ptr, &state)
        else if (is_decrypt)
            baskingspot_aes_gcm_dec_kernel(
                input.ptr,
                full_len_bits,
                output.ptr,
                &state.xi,
                &state.counter,
                state.key,
                state.table_4x,
            )
        else
            baskingspot_aes_gcm_enc_kernel(
                input.ptr,
                full_len_bits,
                output.ptr,
                &state.xi,
                &state.counter,
                state.key,
                state.table_4x,
            );
        assert(processed == full_len);
    }

    if (full_len != input.len) {
        // The kernel leaves the next counter in the same form as AWS-LC's
        // fallback loop; an untouched counter already starts at two.
        const stream = encryptBlock(state.key, &state.counter);
        var final_block: [block_length]u8 = @splat(0);
        for (input[full_len..], 0..) |byte, i| {
            const transformed = byte ^ stream[i];
            output[full_len + i] = transformed;
            final_block[i] = if (is_decrypt) byte else transformed;
        }
        absorbBlock(
            &state.xi,
            if (use_unroll8) &state.table else state.table_4x,
            &final_block,
            use_unroll8,
        );
    }
    return finalTag(&state, ad.len, input.len, use_unroll8);
}

fn useUnroll8(cached: *const CachedKey, message_len: usize) bool {
    return cached.has_unroll8 and message_len >= unroll8_threshold;
}

pub fn encryptCached(
    ciphertext: []u8,
    tag: *[block_length]u8,
    plaintext: []const u8,
    ad: []const u8,
    npub: [12]u8,
    cached: *const CachedKey,
) void {
    tag.* = crypt(
        false,
        ciphertext,
        plaintext,
        ad,
        npub,
        cached,
        useUnroll8(cached, plaintext.len),
    );
}

pub fn decryptCached(
    plaintext: []u8,
    ciphertext: []const u8,
    tag: [block_length]u8,
    ad: []const u8,
    npub: [12]u8,
    cached: *const CachedKey,
) crypto.errors.AuthenticationError!void {
    var computed_tag = crypt(
        true,
        plaintext,
        ciphertext,
        ad,
        npub,
        cached,
        useUnroll8(cached, ciphertext.len),
    );
    defer crypto.secureZero(u8, &computed_tag);
    var valid = ct.eq(&computed_tag, &tag);
    ct.declassify(&valid);
    if (valid == 0) {
        crypto.secureZero(u8, plaintext);
        return error.AuthenticationFailed;
    }
}

pub fn encrypt(
    ciphertext: []u8,
    tag: *[block_length]u8,
    plaintext: []const u8,
    ad: []const u8,
    npub: [12]u8,
    key: anytype,
) void {
    var cached: CachedKey = undefined;
    CachedKey.initForLengthInto(&cached, key, plaintext.len);
    defer crypto.secureZero(u8, mem.asBytes(&cached));
    encryptCached(ciphertext, tag, plaintext, ad, npub, &cached);
}

pub fn decrypt(
    plaintext: []u8,
    ciphertext: []const u8,
    tag: [block_length]u8,
    ad: []const u8,
    npub: [12]u8,
    key: anytype,
) crypto.errors.AuthenticationError!void {
    var cached: CachedKey = undefined;
    CachedKey.initForLengthInto(&cached, key, ciphertext.len);
    defer crypto.secureZero(u8, mem.asBytes(&cached));
    return decryptCached(plaintext, ciphertext, tag, ad, npub, &cached);
}

fn expectKernelDifferential(comptime Gcm: type, key: [Gcm.key_length]u8) !void {
    if (comptime !compiled) return error.SkipZigTest;
    if (!available()) return error.SkipZigTest;

    const max_message = 16 * 1024 + 1;
    const boundaries = [_]usize{
        127, 128, 129, 255, 256, 257, 1023, 1024, 1025, 16383, 16384, 16385,
    };
    var lengths: [65 + boundaries.len]usize = undefined;
    for (lengths[0..65], 0..) |*len, i| len.* = i;
    @memcpy(lengths[65..], &boundaries);

    const nonce: [12]u8 = .{
        0xa0, 0xa1, 0xa2, 0xa3, 0xa4, 0xa5,
        0xa6, 0xa7, 0xa8, 0xa9, 0xaa, 0xab,
    };
    var cached: CachedKey = undefined;
    CachedKey.initInto(&cached, key);
    defer crypto.secureZero(u8, mem.asBytes(&cached));
    var plaintext: [max_message]u8 = undefined;
    var aad: [1000]u8 = undefined;
    for (&plaintext, 0..) |*byte, i| byte.* = @truncate(i *% 37 +% 11);
    for (&aad, 0..) |*byte, i| byte.* = @truncate(i *% 19 +% 7);

    for (lengths) |len| {
        // The largest cases also authenticate a multi-block AAD partial tail.
        const ad = aad[0..if (len >= 16384) aad.len else len % 37];
        var expected_ciphertext: [max_message]u8 = undefined;
        var expected_tag: [16]u8 = undefined;
        Gcm.encrypt(expected_ciphertext[0..len], &expected_tag, plaintext[0..len], ad, nonce, key);
        var expected_open: [max_message]u8 = undefined;
        try Gcm.decrypt(
            expected_open[0..len],
            expected_ciphertext[0..len],
            expected_tag,
            ad,
            nonce,
            key,
        );

        for ([_]bool{ false, true }) |use_unroll8| {
            const enabled = if (use_unroll8) cached.has_unroll8 else true;
            if (!enabled) continue;
            var ciphertext: [max_message]u8 = undefined;
            const tag = crypt(
                false,
                ciphertext[0..len],
                plaintext[0..len],
                ad,
                nonce,
                &cached,
                use_unroll8,
            );
            try testing.expectEqualSlices(u8, expected_ciphertext[0..len], ciphertext[0..len]);
            try testing.expectEqualSlices(u8, &expected_tag, &tag);

            var opened: [max_message]u8 = undefined;
            const opened_tag = crypt(
                true,
                opened[0..len],
                ciphertext[0..len],
                ad,
                nonce,
                &cached,
                use_unroll8,
            );
            try testing.expectEqualSlices(u8, expected_open[0..len], opened[0..len]);
            try testing.expectEqualSlices(u8, plaintext[0..len], opened[0..len]);
            try testing.expectEqualSlices(u8, &expected_tag, &opened_tag);
        }
    }
}

test "AES-128-GCM aarch64 4x and unroll8 kernels match std" {
    const key: [16]u8 = .{
        0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07,
        0x08, 0x09, 0x0a, 0x0b, 0x0c, 0x0d, 0x0e, 0x0f,
    };
    try expectKernelDifferential(crypto.aead.aes_gcm.Aes128Gcm, key);
}

test "AES-256-GCM aarch64 4x and unroll8 kernels match std" {
    const key: [32]u8 = .{
        0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07,
        0x08, 0x09, 0x0a, 0x0b, 0x0c, 0x0d, 0x0e, 0x0f,
        0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17,
        0x18, 0x19, 0x1a, 0x1b, 0x1c, 0x1d, 0x1e, 0x1f,
    };
    try expectKernelDifferential(crypto.aead.aes_gcm.Aes256Gcm, key);
}

test "aarch64 AES-GCM kernel bit length preserves 2 GiB messages" {
    const full_len: usize = 2 * 1024 * 1024 * 1024;
    const len_bits = kernelBitLength(full_len);
    try testing.expect(len_bits >= @as(u64, 1) << 32);
    try testing.expectEqual(@as(u64, 17_179_869_184), len_bits);
}

// The hybrid cached table relies on the two generators agreeing up to a 64-bit
// lane swap on entries 0, 2, 3, and 5. Fail here if an upstream kernel update
// changes either table layout.
test "aarch64 AES-GCM 4x and unroll8 tables share one cached layout" {
    if (comptime !compiled) return error.SkipZigTest;
    if (!available()) return error.SkipZigTest;

    var seed: u64 = 0x9e37_79b9_7f4a_7c15;
    for (0..64) |_| {
        var secret: [16]u8 = undefined;
        for (&secret) |*byte| {
            seed = seed *% 6364136223846793005 +% 1442695040888963407;
            byte.* = @truncate(seed >> 56);
        }
        var key: AesKey = undefined;
        defer crypto.secureZero(u8, mem.asBytes(&key));
        expandKeyInto(&key, secret);
        var h: [block_length]u8 = undefined;
        defer crypto.secureZero(u8, &h);
        ghashSubkeyInto(&key, &h);

        var table_4x: HTable = undefined;
        defer crypto.secureZero(u8, mem.asBytes(&table_4x));
        var table_unroll8: HTable = undefined;
        defer crypto.secureZero(u8, mem.asBytes(&table_unroll8));
        baskingspot_gcm_init_v8(&table_4x, &h);
        baskingspot_gcm_unroll8_init_v8(&table_unroll8, &h);

        for (0..6) |i| {
            var expected = table_unroll8[i];
            if (i == 0 or i == 2 or i == 3 or i == 5) {
                expected = mem.toBytes(swapLanes(mem.bytesToValue(Vec, &expected)));
            }
            try testing.expectEqualSlices(u8, &expected, &table_4x[i]);
        }

        var cached: CachedKey = undefined;
        defer crypto.secureZero(u8, mem.asBytes(&cached));
        CachedKey.initInto(&cached, secret);
        for (0..6) |i| {
            try testing.expectEqualSlices(u8, &table_4x[i], &cached.table[i]);
        }
        if (unroll8Available()) {
            try testing.expect(cached.has_unroll8);
            for (6..12) |i| {
                try testing.expectEqualSlices(u8, &table_unroll8[i], &cached.table[i]);
            }
        }
    }
}

test "aarch64 AES-GCM cached key switches kernels at the unroll8 threshold" {
    if (comptime !compiled) return error.SkipZigTest;
    if (!available()) return error.SkipZigTest;

    const key: [16]u8 = .{
        0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17,
        0x18, 0x19, 0x1a, 0x1b, 0x1c, 0x1d, 0x1e, 0x1f,
    };
    const nonce: [12]u8 = .{
        0xb0, 0xb1, 0xb2, 0xb3, 0xb4, 0xb5,
        0xb6, 0xb7, 0xb8, 0xb9, 0xba, 0xbb,
    };
    const ad = "threshold cross";
    const lengths = [_]usize{ 0, 15, 16, 64, 511, 512, 513, 1024, 4096 };
    var cached: CachedKey = undefined;
    CachedKey.initInto(&cached, key);
    defer crypto.secureZero(u8, mem.asBytes(&cached));
    var plaintext: [4096]u8 = undefined;
    for (&plaintext, 0..) |*byte, i| byte.* = @truncate(i *% 29 +% 5);
    const Gcm = crypto.aead.aes_gcm.Aes128Gcm;
    for (lengths) |len| {
        var expected_ciphertext: [4096]u8 = undefined;
        var expected_tag: [16]u8 = undefined;
        Gcm.encrypt(
            expected_ciphertext[0..len],
            &expected_tag,
            plaintext[0..len],
            ad,
            nonce,
            key,
        );
        var ciphertext: [4096]u8 = undefined;
        var tag: [16]u8 = undefined;
        encryptCached(
            ciphertext[0..len],
            &tag,
            plaintext[0..len],
            ad,
            nonce,
            &cached,
        );
        try testing.expectEqualSlices(u8, expected_ciphertext[0..len], ciphertext[0..len]);
        try testing.expectEqualSlices(u8, &expected_tag, &tag);

        var opened: [4096]u8 = undefined;
        try decryptCached(opened[0..len], ciphertext[0..len], tag, ad, nonce, &cached);
        try testing.expectEqualSlices(u8, plaintext[0..len], opened[0..len]);
    }
}
