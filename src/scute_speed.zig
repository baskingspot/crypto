//! OpenSSL `speed`-inspired benchmark runner for `scute`.
//!
//! Measures every primitive exposed by the native `baskingspot/crypto` backend
//! across the six classic OpenSSL block sizes (16..16384 bytes) for symmetric
//! ciphers and hashes, plus ops/sec and latency for asymmetric and PQC curves,
//! signatures, and KEMs.

const std = @import("std");
const Io = std.Io;
const mem = std.mem;
const builtin = @import("builtin");

const crypto = @import("crypto");
const stdx = @import("stdx");
const out = stdx.stdio.out;

const block_sizes = [_]usize{ 16, 64, 256, 1024, 4096, 16384 };

// ast-grep-ignore: public-struct-field-default -- options bag: callers override the output mode
pub const Options = struct {
    duration_ms: u64,
    filters: []const []const u8,
    json: bool = false,
};

var json_mode = false;
var json_first = true;

fn emitSizeRow(name: []const u8, rates: []const f64) void {
    if (json_mode) {
        if (!json_first) out.writeAll(",\n");
        json_first = false;
        out.print("{{\"operation\":\"{s}\",\"unit\":\"MB/s\",\"block_size_bytes\":{{", .{name});
        for (block_sizes, 0..) |sz, i| {
            if (i != 0) out.writeAll(",");
            out.print("\"{d}\":{d:.2}", .{ sz, rates[i] });
        }
        out.writeAll("}}");
        out.flush();
        return;
    }
    out.print("{s:<24}", .{name});
    for (rates) |r| out.print(" {d:>10.1}", .{r});
    out.print("\n", .{});
    out.flush();
}

fn matchesFilter(name: []const u8, filters: []const []const u8) bool {
    if (filters.len == 0) return true;
    for (filters) |f| {
        if (mem.find(u8, name, f) != null) return true;
    }
    return false;
}

const Timing = struct {
    ops: u64,
    elapsed_ns: u64,

    fn mbPerSec(self: Timing, bytes_per_op: usize) f64 {
        if (self.elapsed_ns == 0) return 0;
        const total_bytes: f64 = @floatFromInt(self.ops * @as(u64, bytes_per_op));
        const secs: f64 = @as(f64, @floatFromInt(self.elapsed_ns)) / 1_000_000_000.0;
        return (total_bytes / (1000.0 * 1000.0)) / secs;
    }

    fn opsPerSec(self: Timing) f64 {
        if (self.elapsed_ns == 0) return 0;
        const secs: f64 = @as(f64, @floatFromInt(self.elapsed_ns)) / 1_000_000_000.0;
        return @as(f64, @floatFromInt(self.ops)) / secs;
    }

    fn usPerOp(self: Timing) f64 {
        if (self.ops == 0) return 0;
        return (@as(f64, @floatFromInt(self.elapsed_ns)) /
            @as(f64, @floatFromInt(self.ops))) / 1000.0;
    }
};

fn measure(comptime step: anytype, io: Io, duration_ns: i96, ctx: anytype) Timing {
    // One warmup call keeps lazy CPU feature caches out of the timed window.
    var sink: u8 = step(ctx);
    const start = Io.Timestamp.now(io, .awake);
    var ops: u64 = 0;
    var batch: u64 = 1;
    while (true) {
        var i: u64 = 0;
        while (i < batch) : (i += 1) {
            sink +%= step(ctx);
        }
        ops += batch;
        const elapsed = start.durationTo(Io.Timestamp.now(io, .awake)).nanoseconds;
        if (elapsed >= duration_ns) {
            mem.doNotOptimizeAway(sink);
            return .{
                .ops = ops,
                .elapsed_ns = @intCast(@max(elapsed, 1)),
            };
        }
        // Ramp batch size so fast operations amortize clock reads while slow
        // ones still stop near the requested budget.
        if (elapsed < @divTrunc(duration_ns, 8) and batch < 4096) {
            batch *= 2;
        }
    }
}

pub fn run(io: Io, opts: Options) !void {
    const duration_ns: i96 = @as(i96, opts.duration_ms) * 1_000_000;
    json_mode = opts.json;
    json_first = true;

    if (json_mode) {
        out.writeAll("[\n");
        out.flush();
    } else {
        out.print("backend: {s} ({s}-{s}, cpu={s}, optimize={s}, approved_only={})\n", .{
            @tagName(crypto.active),
            @tagName(builtin.cpu.arch),
            @tagName(builtin.os.tag),
            builtin.cpu.model.name,
            @tagName(builtin.mode),
            crypto.approved_only,
        });
        if (builtin.mode == .debug) {
            out.print(
                "warning: debug build; run with -Doptimize=fast " ++
                    "(or `just scute speed`) for real numbers\n",
                .{},
            );
        }
        out.print("window:  {d} ms per operation\n\n", .{opts.duration_ms});
        out.flush();
    }

    try runSymmetricAndHash(io, duration_ns, opts.filters);
    try runAsymmetricAndPqc(io, duration_ns, opts.filters);
    if (json_mode) out.writeAll("\n]\n");
}

fn printSizeHeader() void {
    if (json_mode) return;
    out.print("Symmetric & Hash (MB/s):\n", .{});
    out.print("{s:<24}", .{"operation"});
    for (block_sizes) |sz| out.print(" {d:>8} B", .{sz});
    out.print("\n", .{});
    out.flush();
}

fn runSymmetricAndHash(io: Io, duration_ns: i96, filters: []const []const u8) !void {
    var printed_header = false;

    const aead_cases = [_]struct {
        alg: crypto.AeadAlgorithm,
        key_len: usize,
        seal_name: []const u8,
        open_name: []const u8,
    }{
        .{
            .alg = .aes_128_gcm,
            .key_len = 16,
            .seal_name = "aes-128-gcm seal",
            .open_name = "aes-128-gcm open",
        },
        .{
            .alg = .aes_256_gcm,
            .key_len = 32,
            .seal_name = "aes-256-gcm seal",
            .open_name = "aes-256-gcm open",
        },
        .{
            .alg = .chacha20_poly1305,
            .key_len = 32,
            .seal_name = "chacha20-poly1305 seal",
            .open_name = "chacha20-poly1305 open",
        },
    };

    var key: crypto.aead.KeyBuffer = @splat(0x42);
    var nonce: crypto.aead.Nonce = @splat(0x24);
    var aad: [13]u8 = @splat(0x13);
    var plain: [16384]u8 = undefined;
    for (&plain, 0..) |*b, i| b.* = @truncate(i *% 31 +% 7);
    var cipher: [16384]u8 = undefined;
    var dec: [16384]u8 = undefined;

    for (aead_cases) |case| {
        if (!crypto.supportsAlg(case.alg)) continue;

        if (matchesFilter(case.seal_name, filters)) {
            if (!printed_header) {
                printSizeHeader();
                printed_header = true;
            }
            var ctx = try crypto.aead.init(case.alg, key[0..case.key_len]);
            defer crypto.aead.deinit(&ctx);

            var rates: [block_sizes.len]f64 = undefined;
            for (block_sizes, 0..) |sz, si| {
                const SealState = struct {
                    ctx: *crypto.aead.Context,
                    cipher: []u8,
                    plain: []const u8,
                    aad: []const u8,
                    nonce: *const crypto.aead.Nonce,
                    tag: crypto.aead.Tag = undefined,
                };
                var state: SealState = .{
                    .ctx = &ctx,
                    .cipher = cipher[0..sz],
                    .plain = plain[0..sz],
                    .aad = &aad,
                    .nonce = &nonce,
                };
                const t = measure(struct {
                    fn f(s: *SealState) u8 {
                        crypto.aead.encrypt(
                            s.ctx,
                            s.cipher,
                            &s.tag,
                            s.plain,
                            s.aad,
                            s.nonce,
                        ) catch unreachable;
                        return s.tag[0];
                    }
                }.f, io, duration_ns, &state);
                rates[si] = t.mbPerSec(sz);
            }
            emitSizeRow(case.seal_name, &rates);
        }

        if (matchesFilter(case.open_name, filters)) {
            if (!printed_header) {
                printSizeHeader();
                printed_header = true;
            }
            var ctx = try crypto.aead.init(case.alg, key[0..case.key_len]);
            defer crypto.aead.deinit(&ctx);

            var rates: [block_sizes.len]f64 = undefined;
            for (block_sizes, 0..) |sz, si| {
                var tag: crypto.aead.Tag = undefined;
                try crypto.aead.encrypt(&ctx, cipher[0..sz], &tag, plain[0..sz], &aad, &nonce);

                const OpenState = struct {
                    ctx: *crypto.aead.Context,
                    dec: []u8,
                    cipher: []const u8,
                    tag: *const crypto.aead.Tag,
                    aad: []const u8,
                    nonce: *const crypto.aead.Nonce,
                };
                var state: OpenState = .{
                    .ctx = &ctx,
                    .dec = dec[0..sz],
                    .cipher = cipher[0..sz],
                    .tag = &tag,
                    .aad = &aad,
                    .nonce = &nonce,
                };
                const t = measure(struct {
                    fn f(s: *OpenState) u8 {
                        crypto.aead.decrypt(
                            s.ctx,
                            s.dec,
                            s.cipher,
                            s.tag,
                            s.aad,
                            s.nonce,
                        ) catch unreachable;
                        return s.dec[0];
                    }
                }.f, io, duration_ns, &state);
                rates[si] = t.mbPerSec(sz);
            }
            emitSizeRow(case.open_name, &rates);
        }
    }

    inline for (.{
        .{ "sha256", crypto.sha2.Sha256 },
        .{ "sha384", crypto.sha2.Sha384 },
        .{ "sha512", crypto.sha2.Sha512 },
    }) |pair| {
        const name = pair[0];
        const hash_type = pair[1];
        if (matchesFilter(name, filters)) {
            if (!printed_header) {
                printSizeHeader();
                printed_header = true;
            }
            var rates: [block_sizes.len]f64 = undefined;
            for (block_sizes, 0..) |sz, si| {
                const HashState = struct { data: []const u8 };
                var state: HashState = .{ .data = plain[0..sz] };
                const t = measure(struct {
                    fn f(s: *HashState) u8 {
                        var h = hash_type.init(.{});
                        h.update(s.data);
                        var digest: [hash_type.digest_length]u8 = undefined;
                        h.final(&digest);
                        return digest[0];
                    }
                }.f, io, duration_ns, &state);
                rates[si] = t.mbPerSec(sz);
            }
            emitSizeRow(name, &rates);
        }
    }

    if (printed_header and !json_mode) out.print("\n", .{});
}

fn printAsymRow(printed_header: *bool, name: []const u8, t: Timing) void {
    if (json_mode) {
        if (!json_first) out.writeAll(",\n");
        json_first = false;
        out.print(
            "{{\"operation\":\"{s}\",\"unit\":\"ops/s\"," ++
                "\"ops_per_sec\":{d:.1},\"us_per_op\":{d:.2}}}",
            .{ name, t.opsPerSec(), t.usPerOp() },
        );
        out.flush();
        return;
    }
    if (!printed_header.*) {
        out.print("Asymmetric & Post-Quantum:\n", .{});
        out.print("{s:<24} {s:>12} {s:>12}\n", .{ "operation", "ops/s", "us/op" });
        printed_header.* = true;
    }
    out.print("{s:<24} {d:>12.1} {d:>12.2}\n", .{ name, t.opsPerSec(), t.usPerOp() });
    out.flush();
}

fn runAsymmetricAndPqc(io: Io, duration_ns: i96, filters: []const []const u8) !void {
    var printed_header = false;
    const msg = "scute speed benchmark message";

    // X25519
    if (crypto.supportsCurve(.x25519)) {
        const our_secret: crypto.x25519.SecretKey = @splat(0x11);
        const peer_secret: crypto.x25519.SecretKey = @splat(0x22);
        var ours = try crypto.x25519.privateKeyFromSecret(&our_secret);
        defer crypto.x25519.freeKey(&ours);
        var peer_priv = try crypto.x25519.privateKeyFromSecret(&peer_secret);
        defer crypto.x25519.freeKey(&peer_priv);
        const peer_pub_raw = try crypto.x25519.rawPublicKeyFromPrivate(&peer_priv);
        var peer = try crypto.x25519.publicKeyFromRaw(&peer_pub_raw);
        defer crypto.x25519.freeKey(&peer);

        if (matchesFilter("x25519 keygen", filters)) {
            const State = struct { secret: *const crypto.x25519.SecretKey };
            var state: State = .{ .secret = &our_secret };
            const t = measure(struct {
                fn f(s: *State) u8 {
                    var k = crypto.x25519.privateKeyFromSecret(s.secret) catch unreachable;
                    defer crypto.x25519.freeKey(&k);
                    const pub_raw = crypto.x25519.rawPublicKeyFromPrivate(&k) catch unreachable;
                    return pub_raw[0];
                }
            }.f, io, duration_ns, &state);
            printAsymRow(&printed_header, "x25519 keygen", t);
        }
        if (matchesFilter("x25519 derive", filters)) {
            const State = struct {
                ours: *const crypto.x25519.pkey,
                peer: *const crypto.x25519.pkey,
            };
            var state: State = .{ .ours = &ours, .peer = &peer };
            const t = measure(struct {
                fn f(s: *State) u8 {
                    var shared: crypto.x25519.SharedSecret = undefined;
                    crypto.x25519.sharedSecretDerive(s.ours, s.peer, &shared) catch unreachable;
                    return shared[0];
                }
            }.f, io, duration_ns, &state);
            printAsymRow(&printed_header, "x25519 derive", t);
        }
    }

    // P-256 ECDH & ECDSA
    if (crypto.supportsCurve(.p256)) {
        const our_scalar: crypto.p256.Scalar = @splat(0x11);
        const peer_scalar: crypto.p256.Scalar = @splat(0x22);
        var ours = try crypto.p256.privateKeyFromSecret(&our_scalar);
        defer crypto.p256.freeKey(&ours);
        var peer_priv = try crypto.p256.privateKeyFromSecret(&peer_scalar);
        defer crypto.p256.freeKey(&peer_priv);
        const peer_pub_raw = try crypto.p256.rawPublicKeyFromPrivate(&peer_priv);
        var peer = try crypto.p256.publicKeyFromRaw(&peer_pub_raw);
        defer crypto.p256.freeKey(&peer);

        if (matchesFilter("p256 keygen", filters)) {
            const State = struct { scalar: *const crypto.p256.Scalar };
            var state: State = .{ .scalar = &our_scalar };
            const t = measure(struct {
                fn f(s: *State) u8 {
                    const pub_raw = crypto.p256.publicFromSecret(s.scalar) catch unreachable;
                    return pub_raw[1];
                }
            }.f, io, duration_ns, &state);
            printAsymRow(&printed_header, "p256 keygen", t);
        }
        if (matchesFilter("p256 ecdh", filters)) {
            const State = struct {
                ours: *const crypto.p256.pkey,
                peer: *const crypto.p256.pkey,
            };
            var state: State = .{ .ours = &ours, .peer = &peer };
            const t = measure(struct {
                fn f(s: *State) u8 {
                    var shared: crypto.p256.SharedSecret = undefined;
                    crypto.p256.sharedSecretDerive(s.ours, s.peer, &shared) catch unreachable;
                    return shared[0];
                }
            }.f, io, duration_ns, &state);
            printAsymRow(&printed_header, "p256 ecdh", t);
        }

        if (crypto.supportsScheme(.ecdsa_p256_sha256)) {
            var sign_key = try crypto.sign.privateKeyFromP256Scalar(&our_scalar);
            defer crypto.sign.freeKey(&sign_key);
            var sig_buf: crypto.sign.EcdsaP256SignatureBuffer = undefined;
            const sample_sig = try crypto.sign.sign(
                &sign_key,
                .ecdsa_p256_sha256,
                msg,
                &sig_buf,
                .random,
            );
            const our_pub_raw = try crypto.p256.publicFromSecret(&our_scalar);
            var verify_key = try crypto.p256.publicKeyFromRaw(&our_pub_raw);
            defer crypto.p256.freeKey(&verify_key);

            if (matchesFilter("ecdsa-p256 sign", filters)) {
                const State = struct {
                    key: *const crypto.sign.pkey,
                    msg: []const u8,
                };
                var state: State = .{ .key = &sign_key, .msg = msg };
                const t = measure(struct {
                    fn f(s: *State) u8 {
                        var buf: crypto.sign.EcdsaP256SignatureBuffer = undefined;
                        const sig = crypto.sign.sign(
                            s.key,
                            .ecdsa_p256_sha256,
                            s.msg,
                            &buf,
                            .random,
                        ) catch unreachable;
                        return sig[0];
                    }
                }.f, io, duration_ns, &state);
                printAsymRow(&printed_header, "ecdsa-p256 sign", t);
            }
            if (matchesFilter("ecdsa-p256 verify", filters)) {
                const State = struct {
                    key: *const crypto.sign.pkey,
                    msg: []const u8,
                    sig: []const u8,
                };
                var state: State = .{ .key = &verify_key, .msg = msg, .sig = sample_sig };
                const t = measure(struct {
                    fn f(s: *State) u8 {
                        crypto.sign.verify(
                            s.key,
                            .ecdsa_p256_sha256,
                            s.msg,
                            s.sig,
                        ) catch unreachable;
                        return s.sig[0];
                    }
                }.f, io, duration_ns, &state);
                printAsymRow(&printed_header, "ecdsa-p256 verify", t);
            }
        }
    }

    // P-384 ECDH & ECDSA
    if (crypto.supportsCurve(.p384)) {
        const our_scalar: crypto.p384.Scalar = @splat(0x11);
        const peer_scalar: crypto.p384.Scalar = @splat(0x22);
        var ours = try crypto.p384.privateKeyFromSecret(&our_scalar);
        defer crypto.p384.freeKey(&ours);
        var peer_priv = try crypto.p384.privateKeyFromSecret(&peer_scalar);
        defer crypto.p384.freeKey(&peer_priv);
        const peer_pub_raw = try crypto.p384.rawPublicKeyFromPrivate(&peer_priv);
        var peer = try crypto.p384.publicKeyFromRaw(&peer_pub_raw);
        defer crypto.p384.freeKey(&peer);

        if (matchesFilter("p384 ecdh", filters)) {
            const State = struct {
                ours: *const crypto.p384.pkey,
                peer: *const crypto.p384.pkey,
            };
            var state: State = .{ .ours = &ours, .peer = &peer };
            const t = measure(struct {
                fn f(s: *State) u8 {
                    var shared: crypto.p384.SharedSecret = undefined;
                    crypto.p384.sharedSecretDerive(s.ours, s.peer, &shared) catch unreachable;
                    return shared[0];
                }
            }.f, io, duration_ns, &state);
            printAsymRow(&printed_header, "p384 ecdh", t);
        }

        if (crypto.supportsScheme(.ecdsa_p384_sha384)) {
            var sig_buf: crypto.sign.EcdsaP384SignatureBuffer = undefined;
            const sample_sig = try crypto.sign.sign(
                &ours,
                .ecdsa_p384_sha384,
                msg,
                &sig_buf,
                .random,
            );
            const our_pub_raw = try crypto.p384.rawPublicKeyFromPrivate(&ours);
            var verify_key = try crypto.p384.publicKeyFromRaw(&our_pub_raw);
            defer crypto.p384.freeKey(&verify_key);

            if (matchesFilter("ecdsa-p384 sign", filters)) {
                const State = struct {
                    key: *const crypto.sign.pkey,
                    msg: []const u8,
                };
                var state: State = .{ .key = &ours, .msg = msg };
                const t = measure(struct {
                    fn f(s: *State) u8 {
                        var buf: crypto.sign.EcdsaP384SignatureBuffer = undefined;
                        const sig = crypto.sign.sign(
                            s.key,
                            .ecdsa_p384_sha384,
                            s.msg,
                            &buf,
                            .random,
                        ) catch unreachable;
                        return sig[0];
                    }
                }.f, io, duration_ns, &state);
                printAsymRow(&printed_header, "ecdsa-p384 sign", t);
            }
            if (matchesFilter("ecdsa-p384 verify", filters)) {
                const State = struct {
                    key: *const crypto.sign.pkey,
                    msg: []const u8,
                    sig: []const u8,
                };
                var state: State = .{ .key = &verify_key, .msg = msg, .sig = sample_sig };
                const t = measure(struct {
                    fn f(s: *State) u8 {
                        crypto.sign.verify(
                            s.key,
                            .ecdsa_p384_sha384,
                            s.msg,
                            s.sig,
                        ) catch unreachable;
                        return s.sig[0];
                    }
                }.f, io, duration_ns, &state);
                printAsymRow(&printed_header, "ecdsa-p384 verify", t);
            }
        }
    }

    // P-521 ECDH & ECDSA
    if (crypto.supportsCurve(.p521)) {
        var our_scalar: crypto.p521.Scalar = @splat(0);
        our_scalar[65] = 0x11;
        var peer_scalar: crypto.p521.Scalar = @splat(0);
        peer_scalar[65] = 0x22;
        var ours = try crypto.p521.privateKeyFromSecret(&our_scalar);
        defer crypto.p521.freeKey(&ours);
        var peer_priv = try crypto.p521.privateKeyFromSecret(&peer_scalar);
        defer crypto.p521.freeKey(&peer_priv);
        const peer_pub_raw = try crypto.p521.rawPublicKeyFromPrivate(&peer_priv);
        var peer = try crypto.p521.publicKeyFromRaw(&peer_pub_raw);
        defer crypto.p521.freeKey(&peer);

        if (matchesFilter("p521 ecdh", filters)) {
            const State = struct {
                ours: *const crypto.p521.pkey,
                peer: *const crypto.p521.pkey,
            };
            var state: State = .{ .ours = &ours, .peer = &peer };
            const t = measure(struct {
                fn f(s: *State) u8 {
                    var shared: crypto.p521.SharedSecret = undefined;
                    crypto.p521.sharedSecretDerive(s.ours, s.peer, &shared) catch unreachable;
                    return shared[0];
                }
            }.f, io, duration_ns, &state);
            printAsymRow(&printed_header, "p521 ecdh", t);
        }

        if (crypto.supportsScheme(.ecdsa_p521_sha512)) {
            var sig_buf: crypto.sign.EcdsaP521SignatureBuffer = undefined;
            const sample_sig = try crypto.sign.sign(
                &ours,
                .ecdsa_p521_sha512,
                msg,
                &sig_buf,
                .random,
            );
            const our_pub_raw = try crypto.p521.rawPublicKeyFromPrivate(&ours);
            var verify_key = try crypto.p521.publicKeyFromRaw(&our_pub_raw);
            defer crypto.p521.freeKey(&verify_key);

            if (matchesFilter("ecdsa-p521 sign", filters)) {
                const State = struct {
                    key: *const crypto.sign.pkey,
                    msg: []const u8,
                };
                var state: State = .{ .key = &ours, .msg = msg };
                const t = measure(struct {
                    fn f(s: *State) u8 {
                        var buf: crypto.sign.EcdsaP521SignatureBuffer = undefined;
                        const sig = crypto.sign.sign(
                            s.key,
                            .ecdsa_p521_sha512,
                            s.msg,
                            &buf,
                            .random,
                        ) catch unreachable;
                        return sig[0];
                    }
                }.f, io, duration_ns, &state);
                printAsymRow(&printed_header, "ecdsa-p521 sign", t);
            }
            if (matchesFilter("ecdsa-p521 verify", filters)) {
                const State = struct {
                    key: *const crypto.sign.pkey,
                    msg: []const u8,
                    sig: []const u8,
                };
                var state: State = .{ .key = &verify_key, .msg = msg, .sig = sample_sig };
                const t = measure(struct {
                    fn f(s: *State) u8 {
                        crypto.sign.verify(
                            s.key,
                            .ecdsa_p521_sha512,
                            s.msg,
                            s.sig,
                        ) catch unreachable;
                        return s.sig[0];
                    }
                }.f, io, duration_ns, &state);
                printAsymRow(&printed_header, "ecdsa-p521 verify", t);
            }
        }
    }

    // Ed25519
    if (crypto.supportsScheme(.ed25519)) {
        const seed: crypto.sign.Ed25519Seed = @splat(0x42);
        var key = try crypto.sign.privateKeyFromEd25519Seed(&seed);
        defer crypto.sign.freeKey(&key);
        const pub_raw = try crypto.sign.ed25519RawPublicKeyFromPrivate(&key);
        var verify_key = try crypto.sign.publicKeyFromEd25519Raw(&pub_raw);
        defer crypto.sign.freeKey(&verify_key);
        var sig_buf: crypto.sign.Ed25519SignatureBuffer = undefined;
        const sample_sig = try crypto.sign.sign(&key, .ed25519, msg, &sig_buf, .deterministic);

        if (matchesFilter("ed25519 sign", filters)) {
            const State = struct {
                key: *const crypto.sign.pkey,
                msg: []const u8,
            };
            var state: State = .{ .key = &key, .msg = msg };
            const t = measure(struct {
                fn f(s: *State) u8 {
                    var buf: crypto.sign.Ed25519SignatureBuffer = undefined;
                    const sig = crypto.sign.sign(
                        s.key,
                        .ed25519,
                        s.msg,
                        &buf,
                        .deterministic,
                    ) catch unreachable;
                    return sig[0];
                }
            }.f, io, duration_ns, &state);
            printAsymRow(&printed_header, "ed25519 sign", t);
        }
        if (matchesFilter("ed25519 verify", filters)) {
            const State = struct {
                key: *const crypto.sign.pkey,
                msg: []const u8,
                sig: []const u8,
            };
            var state: State = .{ .key = &verify_key, .msg = msg, .sig = sample_sig };
            const t = measure(struct {
                fn f(s: *State) u8 {
                    crypto.sign.verify(s.key, .ed25519, s.msg, s.sig) catch unreachable;
                    return s.sig[0];
                }
            }.f, io, duration_ns, &state);
            printAsymRow(&printed_header, "ed25519 verify", t);
        }
    }

    // ML-KEM-768 and ML-KEM-1024
    const kem_sets = [_]struct {
        set: crypto.ParameterSet,
        keygen_name: []const u8,
        encap_name: []const u8,
        decap_name: []const u8,
    }{
        .{
            .set = .mlkem768,
            .keygen_name = "ml-kem-768 keygen",
            .encap_name = "ml-kem-768 encap",
            .decap_name = "ml-kem-768 decap",
        },
        .{
            .set = .mlkem1024,
            .keygen_name = "ml-kem-1024 keygen",
            .encap_name = "ml-kem-1024 encap",
            .decap_name = "ml-kem-1024 decap",
        },
    };

    for (kem_sets) |case| {
        if (!crypto.supportsParameterSet(case.set)) continue;
        var key = try crypto.kem.kemKeygen(case.set);
        defer crypto.kem.freeKey(&key);
        var pub_buf: crypto.kem.PublicKeyBuffer = undefined;
        const pub_bytes = try crypto.kem.kemPublic(&key, &pub_buf);
        var peer = try crypto.kem.kemLoadPublic(case.set, pub_bytes);
        defer crypto.kem.freeKey(&peer);
        var ct_buf: crypto.kem.CiphertextBuffer = undefined;
        var ss_enc: crypto.kem.SharedSecret = undefined;
        const enc = try crypto.kem.kemEncapsulate(case.set, &peer, &ct_buf, &ss_enc);

        if (matchesFilter(case.keygen_name, filters)) {
            const State = struct { set: crypto.ParameterSet };
            var state: State = .{ .set = case.set };
            const t = measure(struct {
                fn f(s: *State) u8 {
                    var k = crypto.kem.kemKeygen(s.set) catch unreachable;
                    defer crypto.kem.freeKey(&k);
                    var pb: crypto.kem.PublicKeyBuffer = undefined;
                    const p = crypto.kem.kemPublic(&k, &pb) catch unreachable;
                    return p[0];
                }
            }.f, io, duration_ns, &state);
            printAsymRow(&printed_header, case.keygen_name, t);
        }
        if (matchesFilter(case.encap_name, filters)) {
            const State = struct { set: crypto.ParameterSet, peer: *const crypto.kem.KemPeerKey };
            var state: State = .{ .set = case.set, .peer = &peer };
            const t = measure(struct {
                fn f(s: *State) u8 {
                    var cb: crypto.kem.CiphertextBuffer = undefined;
                    var ss: crypto.kem.SharedSecret = undefined;
                    _ = crypto.kem.kemEncapsulate(s.set, s.peer, &cb, &ss) catch unreachable;
                    return ss[0];
                }
            }.f, io, duration_ns, &state);
            printAsymRow(&printed_header, case.encap_name, t);
        }
        if (matchesFilter(case.decap_name, filters)) {
            const State = struct {
                set: crypto.ParameterSet,
                key: *const crypto.kem.KemKey,
                ct_bytes: []const u8,
            };
            var state: State = .{ .set = case.set, .key = &key, .ct_bytes = enc.ciphertext };
            const t = measure(struct {
                fn f(s: *State) u8 {
                    var ss: crypto.kem.SharedSecret = undefined;
                    _ = crypto.kem.kemDecapsulate(s.set, s.key, s.ct_bytes, &ss) catch unreachable;
                    return ss[0];
                }
            }.f, io, duration_ns, &state);
            printAsymRow(&printed_header, case.decap_name, t);
        }
    }

    // ML-DSA-44, ML-DSA-65, ML-DSA-87
    inline for (.{
        .{ crypto.mldsa.ParameterSet.mldsa44, "ml-dsa-44 sign", "ml-dsa-44 verify" },
        .{ crypto.mldsa.ParameterSet.mldsa65, "ml-dsa-65 sign", "ml-dsa-65 verify" },
        .{ crypto.mldsa.ParameterSet.mldsa87, "ml-dsa-87 sign", "ml-dsa-87 verify" },
    }) |case| {
        const set = case[0];
        const sign_name = case[1];
        const verify_name = case[2];
        const seed: crypto.mldsa.Seed = @splat(0x42);

        if (crypto.mldsa.supportsSign(set) and matchesFilter(sign_name, filters)) {
            const State = struct {
                set: crypto.mldsa.ParameterSet,
                seed: *const crypto.mldsa.Seed,
                msg: []const u8,
            };
            var state: State = .{ .set = set, .seed = &seed, .msg = msg };
            const t = measure(struct {
                fn f(s: *State) u8 {
                    var buf: crypto.mldsa.SignatureBuffer = undefined;
                    const sig = crypto.mldsa.sign(s.set, s.seed, s.msg, &buf) catch unreachable;
                    return sig[0];
                }
            }.f, io, duration_ns, &state);
            printAsymRow(&printed_header, sign_name, t);
        }

        if (crypto.mldsa.supports(set) and crypto.mldsa.supportsSign(set) and matchesFilter(
            verify_name,
            filters,
        )) {
            var pk_buf: crypto.mldsa.PublicKeyBuffer = undefined;
            const pk = try crypto.mldsa.publicFromSeed(set, &seed, &pk_buf);
            var sig_buf: crypto.mldsa.SignatureBuffer = undefined;
            const sample_sig = try crypto.mldsa.sign(set, &seed, msg, &sig_buf);

            const State = struct {
                set: crypto.mldsa.ParameterSet,
                pk: []const u8,
                msg: []const u8,
                sig: []const u8,
            };
            var state: State = .{ .set = set, .pk = pk, .msg = msg, .sig = sample_sig };
            const t = measure(struct {
                fn f(s: *State) u8 {
                    crypto.mldsa.verify(s.set, s.pk, s.msg, s.sig) catch unreachable;
                    return s.pk[0];
                }
            }.f, io, duration_ns, &state);
            printAsymRow(&printed_header, verify_name, t);
        }
    }
}
