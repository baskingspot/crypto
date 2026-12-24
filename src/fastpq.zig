//! Fast constant-time ML-KEM, ML-DSA, and SHA-3 from crypto-notes note 000003.
//!
//! The C and shared assembly live under `src/fastpq` and `src/asm`. Symbols
//! use the `baskingspot_fastpq_` prefix, CPU feature detection comes from
//! `baskingspot/arch`, and the upstream `cpu.c` is omitted.

const arch = @import("arch");

const cpu = @import("cpu.zig");
const DsaSet = @import("mldsa_parameters.zig").ParameterSet;
const KemSet = @import("mlkem_parameters.zig").ParameterSet;

pub const compiled = cpu.aarch64_asm or cpu.x86_64_linux;

const fp_portable: u32 = 0;
const fp_avx2: u32 = 1;
const fp_avx512y: u32 = 2;
const fp_avx512: u32 = 3;
const fp_neon: u32 = 4;
const fp_sha3: u32 = 5;
const fp_apple: u32 = 6;
const fp_zen: u32 = 7;
const fp_v2: u32 = 8;
const fp_dit: u32 = 256;
const fp_sb: u32 = 512;

extern fn baskingspot_fastpq_mlkem768_keygen(
    cpu_word: c_uint,
    ek: [*]u8,
    dk: [*]u8,
    seed: [*]const u8,
) callconv(.c) void;
extern fn baskingspot_fastpq_mlkem768_encaps(
    cpu_word: c_uint,
    ct: [*]u8,
    key: [*]u8,
    ek: [*]const u8,
    m: [*]const u8,
) callconv(.c) c_int;
extern fn baskingspot_fastpq_mlkem768_decaps(
    cpu_word: c_uint,
    key: [*]u8,
    ct: [*]const u8,
    dk: [*]const u8,
) callconv(.c) c_int;
extern fn baskingspot_fastpq_mlkem1024_keygen(
    cpu_word: c_uint,
    ek: [*]u8,
    dk: [*]u8,
    seed: [*]const u8,
) callconv(.c) void;
extern fn baskingspot_fastpq_mlkem1024_encaps(
    cpu_word: c_uint,
    ct: [*]u8,
    key: [*]u8,
    ek: [*]const u8,
    m: [*]const u8,
) callconv(.c) c_int;
extern fn baskingspot_fastpq_mlkem1024_decaps(
    cpu_word: c_uint,
    key: [*]u8,
    ct: [*]const u8,
    dk: [*]const u8,
) callconv(.c) c_int;

extern fn baskingspot_fastpq_mldsa44_keygen(
    cpu_word: c_uint,
    pk: [*]u8,
    sk: [*]u8,
    seed: [*]const u8,
) callconv(.c) c_int;
extern fn baskingspot_fastpq_mldsa44_sign(
    cpu_word: c_uint,
    sig: [*]u8,
    sk: [*]const u8,
    message: [*]const u8,
    len: usize,
    context: [*]const u8,
    context_len: usize,
    rnd: [*]const u8,
) callconv(.c) c_int;
extern fn baskingspot_fastpq_mldsa44_verify(
    cpu_word: c_uint,
    pk: [*]const u8,
    sig: [*]const u8,
    message: [*]const u8,
    len: usize,
    context: [*]const u8,
    context_len: usize,
) callconv(.c) c_int;
extern fn baskingspot_fastpq_mldsa65_keygen(
    cpu_word: c_uint,
    pk: [*]u8,
    sk: [*]u8,
    seed: [*]const u8,
) callconv(.c) c_int;
extern fn baskingspot_fastpq_mldsa65_sign(
    cpu_word: c_uint,
    sig: [*]u8,
    sk: [*]const u8,
    message: [*]const u8,
    len: usize,
    context: [*]const u8,
    context_len: usize,
    rnd: [*]const u8,
) callconv(.c) c_int;
extern fn baskingspot_fastpq_mldsa65_verify(
    cpu_word: c_uint,
    pk: [*]const u8,
    sig: [*]const u8,
    message: [*]const u8,
    len: usize,
    context: [*]const u8,
    context_len: usize,
) callconv(.c) c_int;
extern fn baskingspot_fastpq_mldsa87_keygen(
    cpu_word: c_uint,
    pk: [*]u8,
    sk: [*]u8,
    seed: [*]const u8,
) callconv(.c) c_int;
extern fn baskingspot_fastpq_mldsa87_sign(
    cpu_word: c_uint,
    sig: [*]u8,
    sk: [*]const u8,
    message: [*]const u8,
    len: usize,
    context: [*]const u8,
    context_len: usize,
    rnd: [*]const u8,
) callconv(.c) c_int;
extern fn baskingspot_fastpq_mldsa87_verify(
    cpu_word: c_uint,
    pk: [*]const u8,
    sig: [*]const u8,
    message: [*]const u8,
    len: usize,
    context: [*]const u8,
    context_len: usize,
) callconv(.c) c_int;

fn x86Word() u32 {
    const info = arch.x86_64.detect();
    if (!info.has(.avx) or !info.has(.popcnt)) return fp_portable;
    if (!info.hasAll(&.{ .avx2, .bmi, .bmi2 })) return fp_portable;
    if (!info.hasAll(&.{ .avx512f, .avx512dq, .avx512bw, .avx512vl }))
        return fp_avx2;
    if (!info.hasAll(&.{ .avx512vbmi, .avx512vbmi2, .avx512vnni }))
        return fp_avx512y;
    if (info.vendor == .amd) return fp_zen;
    if (info.has(.avx512fp16)) return fp_avx512;
    return fp_avx512y;
}

fn armLinuxWord() u32 {
    const info = arch.aarch64.detect();
    var word: u32 = if (!info.has(.sha3))
        fp_neon
    else if (info.implementer == 0x61)
        fp_apple
    else if (info.implementer == 0x41 and info.part == 0xd4f)
        fp_v2
    else
        fp_sha3;
    if (info.has(.dit)) word |= fp_dit;
    if (info.has(.sb)) word |= fp_sb;
    return word;
}

fn armMacWord() u32 {
    const info = arch.aarch64.detect();
    var word: u32 = if (info.has(.sha3)) fp_apple else fp_neon;
    if (info.has(.dit)) word |= fp_dit;
    if (info.has(.sb)) word |= fp_sb;
    return word;
}

pub fn cpuWord() u32 {
    if (comptime !compiled) return fp_portable;
    if (comptime cpu.x86_64_linux) return x86Word();
    if (comptime cpu.aarch64_linux) return armLinuxWord();
    if (comptime cpu.aarch64_macos) return armMacWord();
    return fp_portable;
}

pub fn mldsaSecretKeyLength(set: DsaSet) usize {
    return switch (set) {
        .mldsa44 => 2560,
        .mldsa65 => 4032,
        .mldsa87 => 4896,
    };
}

pub fn mlkemKeygen(set: KemSet, seed: *const [64]u8, ek: []u8, dk: []u8) void {
    const cpu_word: c_uint = @intCast(cpuWord());
    switch (set) {
        .mlkem768 => baskingspot_fastpq_mlkem768_keygen(cpu_word, ek.ptr, dk.ptr, seed),
        .mlkem1024 => baskingspot_fastpq_mlkem1024_keygen(cpu_word, ek.ptr, dk.ptr, seed),
    }
}

pub fn mlkemEncaps(
    set: KemSet,
    ct: []u8,
    key: *[32]u8,
    ek: []const u8,
    m: *const [32]u8,
) bool {
    const cpu_word: c_uint = @intCast(cpuWord());
    return switch (set) {
        .mlkem768 => baskingspot_fastpq_mlkem768_encaps(
            cpu_word,
            ct.ptr,
            key,
            ek.ptr,
            m,
        ) != 0,
        .mlkem1024 => baskingspot_fastpq_mlkem1024_encaps(
            cpu_word,
            ct.ptr,
            key,
            ek.ptr,
            m,
        ) != 0,
    };
}

pub fn mlkemDecaps(set: KemSet, key: *[32]u8, ct: []const u8, dk: []const u8) bool {
    const cpu_word: c_uint = @intCast(cpuWord());
    return switch (set) {
        .mlkem768 => baskingspot_fastpq_mlkem768_decaps(
            cpu_word,
            key,
            ct.ptr,
            dk.ptr,
        ) != 0,
        .mlkem1024 => baskingspot_fastpq_mlkem1024_decaps(
            cpu_word,
            key,
            ct.ptr,
            dk.ptr,
        ) != 0,
    };
}

pub fn mldsaKeygen(set: DsaSet, seed: *const [32]u8, pk: []u8, sk: []u8) bool {
    const cpu_word: c_uint = @intCast(cpuWord());
    return switch (set) {
        .mldsa44 => baskingspot_fastpq_mldsa44_keygen(cpu_word, pk.ptr, sk.ptr, seed) != 0,
        .mldsa65 => baskingspot_fastpq_mldsa65_keygen(cpu_word, pk.ptr, sk.ptr, seed) != 0,
        .mldsa87 => baskingspot_fastpq_mldsa87_keygen(cpu_word, pk.ptr, sk.ptr, seed) != 0,
    };
}

pub fn mldsaSign(
    set: DsaSet,
    sk: []const u8,
    message: []const u8,
    context: []const u8,
    rnd: *const [32]u8,
    sig: []u8,
) bool {
    const cpu_word: c_uint = @intCast(cpuWord());
    return switch (set) {
        .mldsa44 => baskingspot_fastpq_mldsa44_sign(
            cpu_word,
            sig.ptr,
            sk.ptr,
            message.ptr,
            message.len,
            context.ptr,
            context.len,
            rnd,
        ) != 0,
        .mldsa65 => baskingspot_fastpq_mldsa65_sign(
            cpu_word,
            sig.ptr,
            sk.ptr,
            message.ptr,
            message.len,
            context.ptr,
            context.len,
            rnd,
        ) != 0,
        .mldsa87 => baskingspot_fastpq_mldsa87_sign(
            cpu_word,
            sig.ptr,
            sk.ptr,
            message.ptr,
            message.len,
            context.ptr,
            context.len,
            rnd,
        ) != 0,
    };
}

pub fn mldsaVerify(
    set: DsaSet,
    pk: []const u8,
    sig: []const u8,
    message: []const u8,
    context: []const u8,
) bool {
    const cpu_word: c_uint = @intCast(cpuWord());
    return switch (set) {
        .mldsa44 => baskingspot_fastpq_mldsa44_verify(
            cpu_word,
            pk.ptr,
            sig.ptr,
            message.ptr,
            message.len,
            context.ptr,
            context.len,
        ) != 0,
        .mldsa65 => baskingspot_fastpq_mldsa65_verify(
            cpu_word,
            pk.ptr,
            sig.ptr,
            message.ptr,
            message.len,
            context.ptr,
            context.len,
        ) != 0,
        .mldsa87 => baskingspot_fastpq_mldsa87_verify(
            cpu_word,
            pk.ptr,
            sig.ptr,
            message.ptr,
            message.len,
            context.ptr,
            context.len,
        ) != 0,
    };
}
