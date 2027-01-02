//! `scute`: the native OpenSSL-inspired CLI built on `baskingspot/crypto` and
//! `baskingspot/cli`.
//!
//!     scute info
//!     scute speed
//!     scute speed aes-256-gcm sha256 p256 ml-kem
//!     scute rand --bytes 32
//!     scute dgst --sha256 README.md
//!     scute seal --alg aes-256-gcm --key <64-hex> --in plain.txt --out box.bin
//!     scute open --alg aes-256-gcm --key <64-hex> --in box.bin --out plain.txt
//!     scute keygen --alg ed25519
//!     scute dh --alg x25519 --secret <hex> --peer <hex>
//!     scute sign --alg ml-dsa-65 --key <64-hex> --in msg.txt --out sig.bin
//!     scute verify --alg ml-dsa-65 --pub <hex> --sig sig.bin --in msg.txt
//!     scute key-encode --alg p256 --secret <hex> --out key
//!     scute cert self-signed --out /tmp/x
//!     scute key-inspect --key-pem key.key [--pass secret] [--cert leaf.der] [--raw]
//!     scute kem --alg ml-kem-768 roundtrip
//!
//! Always linked with the native backend. `zig build -Doptimize=fast` installs
//! the binary as `zig-out/bin/scute`; on Linux it is static and libc-free.

const std = @import("std");
const Io = std.Io;
const mem = std.mem;
const Allocator = std.mem.Allocator;
const builtin = @import("builtin");

const cli = @import("cli");
const crypto = @import("crypto");
const stdx = @import("stdx");
const err = stdx.stdio.err;
const out = stdx.stdio.out;

const cert = @import("scute_cert.zig");
const files = @import("scute_files.zig");
const speed = @import("scute_speed.zig");

const max_file_bytes: usize = 64 * 1024 * 1024;
const max_box_bytes: usize = max_file_bytes + crypto.aead.nonce_len + crypto.aead.tag_len;
const max_pem_bytes: usize = 1024 * 1024;

const Command = enum {
    info,
    speed,
    rand,
    dgst,
    kdf,
    seal,
    open,
    keygen,
    @"key-encode",
    cert,
    dh,
    sign,
    verify,
    @"key-inspect",
    kem,
};

pub fn main(init: std.process.Init) u8 {
    const code = run(init) catch |e| blk: {
        const quiet = switch (e) {
            error.PathAlreadyExists, error.SymLinkLoop, error.NotRegularFile => true,
            else => false,
        };
        if (!quiet) err.print("scute: {s}\n", .{@errorName(e)});
        break :blk 1;
    };
    stdx.stdio.flush();
    if (out.file_writer.err != null) {
        err.print("scute: stdout write failed\n", .{});
        err.flush();
        return 1;
    }
    return code;
}

fn run(init: std.process.Init) !u8 {
    const io = init.io;
    const gpa = init.gpa;
    const arena = init.arena.allocator();

    var args: cli.Args = .init(init.minimal.args);
    defer args.deinit();

    const first = args.next() orelse {
        printTopUsage();
        return 2;
    };

    const cmd_name = switch (first) {
        .positional => |name| name,
        .option => |opt| {
            if (opt.isSwitch("help", 'h')) {
                printTopUsage();
                return 0;
            }
            if (opt.isSwitch("version", 'V')) {
                out.print("scute ({s}, {s}-{s})\n", .{
                    @tagName(crypto.active),
                    @tagName(builtin.cpu.arch),
                    @tagName(builtin.os.tag),
                });
                return 0;
            }
            err.print("scute: unknown option before command\n", .{});
            printTopUsage();
            return 2;
        },
    };

    if (mem.eql(u8, cmd_name, "help")) {
        printTopUsage();
        return 0;
    }

    const cmd = std.meta.stringToEnum(Command, cmd_name) orelse {
        err.print("scute: unknown command '{s}'\n", .{cmd_name});
        printTopUsage();
        return 2;
    };

    return switch (cmd) {
        .info => cmdInfo(&args),
        .speed => cmdSpeed(arena, io, &args),
        .rand => cmdRand(gpa, &args),
        .dgst => cmdDgst(gpa, arena, io, &args),
        .kdf => cmdKdf(gpa, &args),
        .seal => cmdSeal(gpa, io, &args),
        .open => cmdOpen(gpa, io, &args),
        .keygen => cmdKeygen(gpa, io, &args),
        .@"key-encode" => cmdKeyEncode(gpa, io, &args),
        .cert => cmdCert(arena, io, &args),
        .dh => cmdDh(gpa, io, &args),
        .sign => cmdSign(gpa, io, &args),
        .verify => cmdVerify(gpa, io, &args),
        .@"key-inspect" => cmdKeyInspect(gpa, io, &args),
        .kem => cmdKem(gpa, io, &args),
    };
}

fn printTopUsage() void {
    err.writeAll(
        \\usage: scute <command> [options]
        \\
        \\commands:
        \\  info          show active backend, target, and supported algorithms
        \\  speed         benchmark primitives (openssl speed style)
        \\  rand          generate random bytes from OS entropy
        \\  dgst          compute SHA-256/384/512 digest or HMAC
        \\  kdf           derive key material with HKDF-SHA256/384/512
        \\  seal          encrypt and authenticate data with AEAD
        \\  open          decrypt and verify AEAD ciphertext
        \\  keygen        generate raw keypair (x25519, p256, p384, p521, ed25519, ml-dsa-*)
        \\  key-encode    convert raw P-256/P-384/P-521/Ed25519 keys to PKCS#8/SPKI PEM or DER
        \\  cert          generate a self-signed certificate, test CA, or signed TLS leaf
        \\  dh            compute raw ECDH shared secret (x25519, p256, p384, p521)
        \\  sign          sign data with a PEM/DER or raw private key
        \\  verify        verify a signature with a PEM/DER or raw public key
        \\  key-inspect   inspect a private or public key and optional leaf certificate
        \\  kem           exercise FIPS 203 ML-KEM-768 / ML-KEM-1024
        \\
        \\Run `scute <command> --help` for command options.
        \\
    );
}

fn cmdInfo(args: *cli.Args) u8 {
    while (args.next()) |tok| switch (tok) {
        .option => |opt| {
            if (opt.isSwitch("help", 'h')) {
                out.writeAll("usage: scute info\n");
                return 0;
            }
            err.print("scute info: unexpected option\n", .{});
            return 2;
        },
        .positional => |p| {
            err.print("scute info: unexpected argument '{s}'\n", .{p});
            return 2;
        },
    };

    out.print("backend:       {s}\n", .{@tagName(crypto.active)});
    out.print("approved_only: {}\n", .{crypto.approved_only});
    out.print("target:        {s}-{s} (cpu={s}, optimize={s})\n\n", .{
        @tagName(builtin.cpu.arch),
        @tagName(builtin.os.tag),
        builtin.cpu.model.name,
        @tagName(builtin.mode),
    });

    out.writeAll("AEAD:\n");
    inline for (.{
        .{ "aes-128-gcm", crypto.AeadAlgorithm.aes_128_gcm },
        .{ "aes-256-gcm", crypto.AeadAlgorithm.aes_256_gcm },
        .{ "chacha20-poly1305", crypto.AeadAlgorithm.chacha20_poly1305 },
    }) |item| {
        out.print("  {s:<24} {s}\n", .{ item[0], yesNo(crypto.supportsAlg(item[1])) });
    }

    out.writeAll("\nCurves (ECDH):\n");
    inline for (.{
        .{ "x25519", crypto.CurveId.x25519 },
        .{ "p256", crypto.CurveId.p256 },
        .{ "p384", crypto.CurveId.p384 },
        .{ "p521", crypto.CurveId.p521 },
    }) |item| {
        out.print("  {s:<24} {s}\n", .{ item[0], yesNo(crypto.supportsCurve(item[1])) });
    }

    out.writeAll("\nSignature schemes:\n");
    inline for (.{
        .{ "ecdsa-p256-sha256", crypto.SignatureAlgorithm.ecdsa_p256_sha256 },
        .{ "ecdsa-p384-sha384", crypto.SignatureAlgorithm.ecdsa_p384_sha384 },
        .{ "ecdsa-p521-sha512", crypto.SignatureAlgorithm.ecdsa_p521_sha512 },
        .{ "rsa-pss-sha256", crypto.SignatureAlgorithm.rsa_pss_sha256 },
        .{ "rsa-pss-sha384", crypto.SignatureAlgorithm.rsa_pss_sha384 },
        .{ "rsa-pss-sha512", crypto.SignatureAlgorithm.rsa_pss_sha512 },
        .{ "ed25519", crypto.SignatureAlgorithm.ed25519 },
    }) |item| {
        out.print("  {s:<24} {s}\n", .{ item[0], yesNo(crypto.supportsScheme(item[1])) });
    }

    out.writeAll("\nML-KEM:\n");
    inline for (.{
        .{ "ml-kem-768", crypto.ParameterSet.mlkem768 },
        .{ "ml-kem-1024", crypto.ParameterSet.mlkem1024 },
    }) |item| {
        out.print("  {s:<24} {s}\n", .{ item[0], yesNo(crypto.supportsParameterSet(item[1])) });
    }

    out.writeAll("\nML-DSA (verify / sign):\n");
    inline for (.{
        .{ "ml-dsa-44", crypto.mldsa.ParameterSet.mldsa44 },
        .{ "ml-dsa-65", crypto.mldsa.ParameterSet.mldsa65 },
        .{ "ml-dsa-87", crypto.mldsa.ParameterSet.mldsa87 },
    }) |item| {
        out.print("  {s:<24} {s} / {s}\n", .{
            item[0],
            yesNo(crypto.mldsa.supports(item[1])),
            yesNo(crypto.mldsa.supportsSign(item[1])),
        });
    }
    return 0;
}

fn yesNo(v: bool) []const u8 {
    return if (v) "yes" else "no";
}

fn cmdSpeed(arena: Allocator, io: Io, args: *cli.Args) !u8 {
    var duration_ms: u64 = 250;
    var json = false;
    var filters: std.ArrayList([]const u8) = .empty;

    while (args.next()) |tok| switch (tok) {
        .positional => |f| try filters.append(arena, f),
        .option => |opt| {
            if (opt.isSwitch("help", 'h')) {
                out.writeAll(
                    \\usage: scute speed [--ms N | --seconds N] [--json] [filter ...]
                    \\
                    \\Benchmark symmetric ciphers, hashes, curves, signatures, and PQC.
                    \\Positional arguments filter operations by substring, e.g.:
                    \\  scute speed aes-256-gcm sha256 p256 ml-kem
                    \\
                );
                return 0;
            } else if (opt.isSwitch("json", null)) {
                json = true;
            } else if (opt.is("ms", null)) {
                const raw = args.takeValue(opt) orelse return 2;
                duration_ms = cli.parse(u64, raw) catch return 2;
                if (duration_ms == 0) return 2;
            } else if (opt.is("seconds", 's')) {
                const raw = args.takeValue(opt) orelse return 2;
                const secs = cli.parse(u64, raw) catch return 2;
                if (secs == 0) return 2;
                duration_ms = std.math.mul(u64, secs, 1000) catch {
                    err.print("scute speed: --seconds is too large\n", .{});
                    return 2;
                };
            } else {
                err.print("scute speed: unknown option\n", .{});
                return 2;
            }
        },
    };

    try speed.run(io, .{ .duration_ms = duration_ms, .filters = filters.items, .json = json });
    return 0;
}

fn cmdRand(gpa: Allocator, args: *cli.Args) !u8 {
    const Format = enum { hex, base64, raw };
    var format: Format = .hex;
    var count: usize = 32;
    var saw_count = false;

    while (args.next()) |tok| switch (tok) {
        .positional => |raw| {
            if (saw_count) return 2;
            count = cli.parse(usize, raw) catch return 2;
            saw_count = true;
        },
        .option => |opt| {
            if (opt.isSwitch("help", 'h')) {
                out.writeAll("usage: scute rand [-n|--bytes N] [--hex|--base64|--raw] [N]\n");
                return 0;
            } else if (opt.is("bytes", 'n')) {
                const raw = args.takeValue(opt) orelse return 2;
                count = cli.parse(usize, raw) catch return 2;
                saw_count = true;
            } else if (opt.isSwitch("hex", null)) {
                format = .hex;
            } else if (opt.isSwitch("base64", null)) {
                format = .base64;
            } else if (opt.isSwitch("raw", null)) {
                format = .raw;
            } else {
                err.print("scute rand: unknown option\n", .{});
                return 2;
            }
        },
    };

    const buf = try gpa.alloc(u8, count);
    defer {
        std.crypto.secureZero(u8, buf);
        gpa.free(buf);
    }
    crypto.entropy.fill(buf);

    switch (format) {
        .hex => {
            writeHex(buf);
            out.writeByte('\n');
        },
        .base64 => {
            const enc_len = stdx.base64.standard.encodedLen(buf.len);
            const b64 = try gpa.alloc(u8, enc_len);
            defer {
                std.crypto.secureZero(u8, b64);
                gpa.free(b64);
            }
            const encoded = stdx.base64.standard.encode(b64, buf);
            out.writeAll(encoded);
            out.writeByte('\n');
        },
        .raw => out.writeAll(buf),
    }
    return 0;
}

const HashAlg = enum { sha256, sha384, sha512 };

fn cmdDgst(gpa: Allocator, arena: Allocator, io: Io, args: *cli.Args) !u8 {
    var alg: HashAlg = .sha256;
    var hmac_key_hex: ?[]const u8 = null;
    var hmac_key_file: ?[]const u8 = null;
    var paths: std.ArrayList([]const u8) = .empty;

    while (args.next()) |tok| switch (tok) {
        .positional => |path| try paths.append(arena, path),
        .option => |opt| {
            if (opt.isSwitch("help", 'h')) {
                out.writeAll(
                    \\usage: scute dgst [--sha256|--sha384|--sha512]
                    \\                  [--hmac <hex-key> | --hmac-file <file>] [file ...]
                    \\
                    \\Reads stdin when no files are given. --hmac-file reads raw key bytes.
                    \\
                );
                return 0;
            } else if (opt.isSwitch("sha256", null)) {
                alg = .sha256;
            } else if (opt.isSwitch("sha384", null)) {
                alg = .sha384;
            } else if (opt.isSwitch("sha512", null)) {
                alg = .sha512;
            } else if (opt.is("hmac", null)) {
                hmac_key_hex = args.takeValue(opt) orelse return 2;
            } else if (opt.is("hmac-file", null)) {
                hmac_key_file = args.takeValue(opt) orelse return 2;
            } else {
                err.print("scute dgst: unknown option\n", .{});
                return 2;
            }
        },
    };

    var key_buf: ?[]u8 = null;
    defer if (key_buf) |k| {
        std.crypto.secureZero(u8, k);
        gpa.free(k);
    };
    if (hmac_key_hex != null and hmac_key_file != null) {
        err.print("scute dgst: choose --hmac or --hmac-file, not both\n", .{});
        return 2;
    }
    if (hmac_key_hex) |hex| {
        key_buf = try decodeHexAlloc(gpa, hex);
    } else if (hmac_key_file) |path| {
        key_buf = try Io.Dir.cwd().readFileAlloc(io, path, gpa, .limited(max_pem_bytes));
    }

    if (paths.items.len == 0) {
        try digestFileOrStdin(io, alg, key_buf, null);
    } else {
        for (paths.items) |path| {
            try digestFileOrStdin(io, alg, key_buf, path);
        }
    }
    return 0;
}

fn digestFileOrStdin(io: Io, alg: HashAlg, hmac_key: ?[]const u8, path: ?[]const u8) !void {
    var io_buf: [64 * 1024]u8 = undefined;
    var chunk: [64 * 1024]u8 = undefined;

    if (path) |p| {
        var file = try Io.Dir.cwd().openFile(io, p, .{});
        defer file.close(io);
        var reader = file.reader(io, &io_buf);
        try digestStream(&reader.interface, &chunk, alg, hmac_key, p);
    } else {
        var reader = Io.File.stdin().reader(io, &io_buf);
        try digestStream(&reader.interface, &chunk, alg, hmac_key, null);
    }
}

fn digestStream(
    reader: *Io.Reader,
    chunk: []u8,
    alg: HashAlg,
    hmac_key: ?[]const u8,
    label: ?[]const u8,
) !void {
    switch (alg) {
        .sha256 => try digestWith(crypto.sha2.Sha256, reader, chunk, hmac_key, label),
        .sha384 => try digestWith(crypto.sha2.Sha384, reader, chunk, hmac_key, label),
        .sha512 => try digestWith(crypto.sha2.Sha512, reader, chunk, hmac_key, label),
    }
}

fn digestWith(
    comptime Hash: type,
    reader: *Io.Reader,
    chunk: []u8,
    hmac_key: ?[]const u8,
    label: ?[]const u8,
) !void {
    if (hmac_key) |key| {
        const Hmac = std.crypto.auth.hmac.Hmac(Hash);
        var mac: Hmac = .init(key);
        defer std.crypto.secureZero(u8, mem.asBytes(&mac));
        while (true) {
            const n = try reader.readSliceShort(chunk);
            if (n == 0) break;
            mac.update(chunk[0..n]);
        }
        var digest: [Hmac.mac_length]u8 = undefined;
        mac.final(&digest);
        writeHex(&digest);
    } else {
        var h = Hash.init(.{});
        while (true) {
            const n = try reader.readSliceShort(chunk);
            if (n == 0) break;
            h.update(chunk[0..n]);
        }
        var digest: [Hash.digest_length]u8 = undefined;
        h.final(&digest);
        writeHex(&digest);
    }
    if (label) |l| {
        out.print("  {s}\n", .{l});
    } else {
        out.writeByte('\n');
    }
}

fn cmdKdf(gpa: Allocator, args: *cli.Args) !u8 {
    var hash: enum { sha256, sha384, sha512 } = .sha256;
    var ikm_hex: ?[]const u8 = null;
    var salt_hex: ?[]const u8 = null;
    var info: []const u8 = "";
    var out_len: usize = 32;

    while (args.next()) |tok| switch (tok) {
        .positional => return 2,
        .option => |opt| {
            if (opt.isSwitch("help", 'h')) {
                out.writeAll(
                    \\usage: scute kdf [--sha256|--sha384|--sha512] --ikm <hex>
                    \\                  [--salt <hex>] [--info <str>] [--len N]
                    \\
                );
                return 0;
            } else if (opt.isSwitch("sha256", null)) {
                hash = .sha256;
            } else if (opt.isSwitch("sha384", null)) {
                hash = .sha384;
            } else if (opt.isSwitch("sha512", null)) {
                hash = .sha512;
            } else if (opt.is("ikm", null)) {
                ikm_hex = args.takeValue(opt) orelse return 2;
            } else if (opt.is("salt", null)) {
                salt_hex = args.takeValue(opt) orelse return 2;
            } else if (opt.is("info", null)) {
                info = args.takeValue(opt) orelse return 2;
            } else if (opt.is("len", 'l')) {
                const raw = args.takeValue(opt) orelse return 2;
                out_len = cli.parse(usize, raw) catch return 2;
            } else {
                err.print("scute kdf: unknown option\n", .{});
                return 2;
            }
        },
    };

    const ikm_str = ikm_hex orelse {
        err.print("scute kdf: --ikm <hex> is required\n", .{});
        return 2;
    };
    const ikm = try decodeHexAlloc(gpa, ikm_str);
    defer {
        std.crypto.secureZero(u8, ikm);
        gpa.free(ikm);
    }
    const salt = if (salt_hex) |s| try decodeHexAlloc(gpa, s) else try gpa.alloc(u8, 0);
    defer gpa.free(salt);

    const derived = try gpa.alloc(u8, out_len);
    defer {
        std.crypto.secureZero(u8, derived);
        gpa.free(derived);
    }

    switch (hash) {
        .sha256 => {
            const Hkdf = std.crypto.kdf.hkdf.Hkdf(std.crypto.auth.hmac.Hmac(crypto.sha2.Sha256));
            if (out_len > 255 * Hkdf.prk_length) return error.OutputTooLong;
            var prk = Hkdf.extract(salt, ikm);
            defer std.crypto.secureZero(u8, &prk);
            Hkdf.expand(derived, info, prk);
        },
        .sha384 => {
            const Hkdf = std.crypto.kdf.hkdf.Hkdf(std.crypto.auth.hmac.Hmac(crypto.sha2.Sha384));
            if (out_len > 255 * Hkdf.prk_length) return error.OutputTooLong;
            var prk = Hkdf.extract(salt, ikm);
            defer std.crypto.secureZero(u8, &prk);
            Hkdf.expand(derived, info, prk);
        },
        .sha512 => {
            const Hkdf = std.crypto.kdf.hkdf.Hkdf(std.crypto.auth.hmac.Hmac(crypto.sha2.Sha512));
            if (out_len > 255 * Hkdf.prk_length) return error.OutputTooLong;
            var prk = Hkdf.extract(salt, ikm);
            defer std.crypto.secureZero(u8, &prk);
            Hkdf.expand(derived, info, prk);
        },
    }
    writeHex(derived);
    out.writeByte('\n');
    return 0;
}

fn parseAeadAlg(name: []const u8) ?crypto.AeadAlgorithm {
    if (mem.eql(u8, name, "aes-128-gcm")) return .aes_128_gcm;
    if (mem.eql(u8, name, "aes-256-gcm")) return .aes_256_gcm;
    if (mem.eql(u8, name, "chacha20-poly1305")) return .chacha20_poly1305;
    return null;
}

fn aeadKeyLen(alg: crypto.AeadAlgorithm) usize {
    return switch (alg) {
        .aes_128_gcm => 16,
        .aes_256_gcm, .chacha20_poly1305 => 32,
    };
}

fn cmdSeal(gpa: Allocator, io: Io, args: *cli.Args) !u8 {
    var alg: crypto.AeadAlgorithm = .aes_256_gcm;
    var key_hex: ?[]const u8 = null;
    var key_file: ?[]const u8 = null;
    var nonce_hex: ?[]const u8 = null;
    var nonce_file: ?[]const u8 = null;
    var aad: []const u8 = "";
    var aad_file: ?[]const u8 = null;
    var in_path: ?[]const u8 = null;
    var out_path: ?[]const u8 = null;

    while (args.next()) |tok| switch (tok) {
        .positional => return 2,
        .option => |opt| {
            if (opt.isSwitch("help", 'h')) {
                out.writeAll(
                    \\usage: scute seal [--alg aes-256-gcm|aes-128-gcm|chacha20-poly1305]
                    \\                  (--key <hex> | --key-file <file>)
                    \\                  [--nonce <24-hex> | --nonce-file <file>]
                    \\                  [--aad <str> | --aad-file <file>]
                    \\                  [--in <file>] [--out <file>]
                    \\
                    \\Output format: 12-byte nonce || ciphertext || 16-byte tag.
                    \\Key files accept hex text or raw bytes.
                    \\
                );
                return 0;
            } else if (opt.is("alg", 'a')) {
                const raw = args.takeValue(opt) orelse return 2;
                alg = parseAeadAlg(raw) orelse {
                    err.print("scute seal: unknown AEAD '{s}'\n", .{raw});
                    return 2;
                };
            } else if (opt.is("key", 'k')) {
                key_hex = args.takeValue(opt) orelse return 2;
            } else if (opt.is("key-file", null)) {
                key_file = args.takeValue(opt) orelse return 2;
            } else if (opt.is("nonce", null)) {
                nonce_hex = args.takeValue(opt) orelse return 2;
            } else if (opt.is("nonce-file", null)) {
                nonce_file = args.takeValue(opt) orelse return 2;
            } else if (opt.is("aad", null)) {
                aad = args.takeValue(opt) orelse return 2;
            } else if (opt.is("aad-file", null)) {
                aad_file = args.takeValue(opt) orelse return 2;
            } else if (opt.is("in", 'i')) {
                in_path = args.takeValue(opt) orelse return 2;
            } else if (opt.is("out", 'o')) {
                out_path = args.takeValue(opt) orelse return 2;
            } else {
                err.print("scute seal: unknown option\n", .{});
                return 2;
            }
        },
    };

    if (!crypto.supportsAlg(alg)) {
        err.print("scute seal: {s} is not supported by active backend {s}\n", .{
            @tagName(alg), @tagName(crypto.active),
        });
        return 1;
    }
    var key_buf: [32]u8 = undefined;
    defer std.crypto.secureZero(u8, &key_buf);
    const key = key_buf[0..aeadKeyLen(alg)];
    if (!try resolveFixedBytes(
        gpa,
        io,
        .{ .hex = key_hex, .file = key_file },
        key,
        "key",
    )) {
        err.print("scute seal: --key <hex> or --key-file <file> is required\n", .{});
        return 2;
    }

    var nonce: crypto.aead.Nonce = undefined;
    if (nonce_hex) |nh| {
        try decodeHexFixed(nh, &nonce);
    } else if (!try resolveFixedBytes(gpa, io, .{ .file = nonce_file }, &nonce, "nonce")) {
        crypto.entropy.fill(&nonce);
    }

    var aad_alloc: ?[]u8 = null;
    defer if (aad_alloc) |a| gpa.free(a);
    if (aad_file) |path| {
        aad_alloc = try Io.Dir.cwd().readFileAlloc(io, path, gpa, .limited(max_file_bytes));
        aad = aad_alloc.?;
    }

    const plaintext = try readInput(gpa, io, in_path, max_file_bytes);
    defer {
        std.crypto.secureZero(u8, plaintext);
        gpa.free(plaintext);
    }

    const total_len = crypto.aead.nonce_len + plaintext.len + crypto.aead.tag_len;
    const boxed = try gpa.alloc(u8, total_len);
    defer gpa.free(boxed);

    @memcpy(boxed[0..crypto.aead.nonce_len], &nonce);
    const ct_slice = boxed[crypto.aead.nonce_len .. crypto.aead.nonce_len + plaintext.len];
    const tag_ptr: *crypto.aead.Tag =
        boxed[crypto.aead.nonce_len + plaintext.len ..][0..crypto.aead.tag_len];

    var ctx: crypto.aead.Context = undefined;
    try crypto.aead.initInto(&ctx, alg, key);
    defer crypto.aead.deinit(&ctx);
    try crypto.aead.encrypt(&ctx, ct_slice, tag_ptr, plaintext, aad, &nonce);

    try writeOutput(io, out_path, boxed);
    return 0;
}

fn cmdOpen(gpa: Allocator, io: Io, args: *cli.Args) !u8 {
    var alg: crypto.AeadAlgorithm = .aes_256_gcm;
    var key_hex: ?[]const u8 = null;
    var key_file: ?[]const u8 = null;
    var aad: []const u8 = "";
    var aad_file: ?[]const u8 = null;
    var in_path: ?[]const u8 = null;
    var out_path: ?[]const u8 = null;
    var force = false;

    while (args.next()) |tok| switch (tok) {
        .positional => return 2,
        .option => |opt| {
            if (opt.isSwitch("help", 'h')) {
                out.writeAll(
                    \\usage: scute open [--alg aes-256-gcm|aes-128-gcm|chacha20-poly1305]
                    \\                  (--key <hex> | --key-file <file>)
                    \\                  [--aad <str> | --aad-file <file>]
                    \\                  [--in <file>] [--out <file>] [--force]
                    \\
                );
                return 0;
            } else if (opt.is("alg", 'a')) {
                const raw = args.takeValue(opt) orelse return 2;
                alg = parseAeadAlg(raw) orelse {
                    err.print("scute open: unknown AEAD '{s}'\n", .{raw});
                    return 2;
                };
            } else if (opt.is("key", 'k')) {
                key_hex = args.takeValue(opt) orelse return 2;
            } else if (opt.is("key-file", null)) {
                key_file = args.takeValue(opt) orelse return 2;
            } else if (opt.is("aad", null)) {
                aad = args.takeValue(opt) orelse return 2;
            } else if (opt.is("aad-file", null)) {
                aad_file = args.takeValue(opt) orelse return 2;
            } else if (opt.is("in", 'i')) {
                in_path = args.takeValue(opt) orelse return 2;
            } else if (opt.is("out", 'o')) {
                out_path = args.takeValue(opt) orelse return 2;
            } else if (opt.isSwitch("force", null)) {
                force = true;
            } else {
                err.print("scute open: unknown option\n", .{});
                return 2;
            }
        },
    };

    if (!crypto.supportsAlg(alg)) {
        err.print("scute open: {s} is not supported by active backend {s}\n", .{
            @tagName(alg), @tagName(crypto.active),
        });
        return 1;
    }
    var key_buf: [32]u8 = undefined;
    defer std.crypto.secureZero(u8, &key_buf);
    const key = key_buf[0..aeadKeyLen(alg)];
    if (!try resolveFixedBytes(
        gpa,
        io,
        .{ .hex = key_hex, .file = key_file },
        key,
        "key",
    )) {
        err.print("scute open: --key <hex> or --key-file <file> is required\n", .{});
        return 2;
    }

    var aad_alloc: ?[]u8 = null;
    defer if (aad_alloc) |a| gpa.free(a);
    if (aad_file) |path| {
        aad_alloc = try Io.Dir.cwd().readFileAlloc(io, path, gpa, .limited(max_file_bytes));
        aad = aad_alloc.?;
    }

    const boxed = try readInput(gpa, io, in_path, max_box_bytes);
    defer gpa.free(boxed);
    const overhead = crypto.aead.nonce_len + crypto.aead.tag_len;
    if (boxed.len < overhead) {
        err.print("scute open: ciphertext truncated\n", .{});
        return 1;
    }

    const nonce: *const crypto.aead.Nonce = boxed[0..crypto.aead.nonce_len];
    const ct_len = boxed.len - overhead;
    const ct_slice = boxed[crypto.aead.nonce_len .. crypto.aead.nonce_len + ct_len];
    const tag_ptr: *const crypto.aead.Tag =
        boxed[crypto.aead.nonce_len + ct_len ..][0..crypto.aead.tag_len];

    const plaintext = try gpa.alloc(u8, ct_len);
    defer {
        std.crypto.secureZero(u8, plaintext);
        gpa.free(plaintext);
    }

    var ctx: crypto.aead.Context = undefined;
    try crypto.aead.initInto(&ctx, alg, key);
    defer crypto.aead.deinit(&ctx);
    crypto.aead.decrypt(&ctx, plaintext, ct_slice, tag_ptr, aad, nonce) catch {
        err.print("scute open: authentication failed\n", .{});
        return 1;
    };

    try writeSecretOutput(io, out_path, plaintext, force);
    return 0;
}

const KeyAlg = enum {
    x25519,
    p256,
    p384,
    p521,
    ed25519,
    @"ml-dsa-44",
    @"ml-dsa-65",
    @"ml-dsa-87",
};

const KeygenInput = struct {
    alg: KeyAlg = .ed25519,
    prefix: ?[]const u8 = null,
    pem_out: bool = false,
    force: bool = false,
    seed_hex: ?[]const u8 = null,
    seed_file: ?[]const u8 = null,
};

fn cmdKeygen(gpa: Allocator, io: Io, args: *cli.Args) !u8 {
    var opts: KeygenInput = .{};
    while (args.next()) |tok| switch (tok) {
        .positional => |raw| {
            opts.alg = std.meta.stringToEnum(KeyAlg, raw) orelse return 2;
        },
        .option => |opt| {
            if (opt.isSwitch("help", 'h')) {
                out.writeAll(
                    \\usage: scute keygen [--alg x25519|p256|p384|p521|ed25519|ml-dsa-44]
                    \\                    [--ml-dsa-65|ml-dsa-87] [--pem] [--out <prefix>]
                    \\                    [--force] [--seed <hex> | --seed-file <file>]
                    \\
                    \\Prints hex secret and public keys (or PKCS#8/SPKI PEM with --pem for
                    \\p256, p384, p521, and ed25519), or writes <prefix>.key and <prefix>.pub.
                    \\A seed makes generation deterministic. <prefix>.key is created 0600;
                    \\--force overwrites an existing regular file.
                    \\
                );
                return 0;
            } else if (opt.is("alg", 'a')) {
                const raw = args.takeValue(opt) orelse return 2;
                opts.alg = std.meta.stringToEnum(KeyAlg, raw) orelse {
                    err.print("scute keygen: unknown algorithm '{s}'\n", .{raw});
                    return 2;
                };
            } else if (opt.isSwitch("pem", null)) {
                opts.pem_out = true;
            } else if (opt.is("out", 'o')) {
                opts.prefix = args.takeValue(opt) orelse return 2;
            } else if (opt.isSwitch("force", null)) {
                opts.force = true;
            } else if (opt.is("seed", null)) {
                opts.seed_hex = args.takeValue(opt) orelse return 2;
            } else if (opt.is("seed-file", null)) {
                opts.seed_file = args.takeValue(opt) orelse return 2;
            } else {
                err.print("scute keygen: unknown option\n", .{});
                return 2;
            }
        },
    };
    const alg = opts.alg;
    const prefix = opts.prefix;
    const pem_out = opts.pem_out;
    const force = opts.force;
    const seed_source: FixedSource = .{ .hex = opts.seed_hex, .file = opts.seed_file };

    switch (alg) {
        .x25519 => {
            if (pem_out) {
                err.print(
                    "scute keygen: --pem is supported for p256, p384, p521, and ed25519\n",
                    .{},
                );
                return 2;
            }
            var secret: crypto.x25519.SecretKey = undefined;
            defer std.crypto.secureZero(u8, &secret);
            if (!try resolveFixedBytes(gpa, io, seed_source, &secret, "seed")) {
                crypto.entropy.fill(&secret);
            }
            var key = try crypto.x25519.privateKeyFromSecret(&secret);
            defer crypto.x25519.freeKey(&key);
            const pub_bytes = try crypto.x25519.rawPublicKeyFromPrivate(&key);
            try emitKeypair(io, "x25519", &secret, &pub_bytes, prefix, force);
        },
        .p256 => {
            var secret: crypto.p256.Scalar = undefined;
            defer std.crypto.secureZero(u8, &secret);
            const pub_bytes = if (try resolveFixedBytes(gpa, io, seed_source, &secret, "seed"))
                crypto.p256.publicFromSecret(&secret) catch {
                    err.print("scute keygen: invalid p256 secret scalar\n", .{});
                    return 2;
                }
            else while (true) {
                crypto.entropy.fill(&secret);
                break crypto.p256.publicFromSecret(&secret) catch continue;
            };
            if (pem_out) {
                var priv_buf: crypto.key_encode.Pkcs8PemBuffer = undefined;
                defer std.crypto.secureZero(u8, &priv_buf);
                var pub_buf: crypto.key_encode.SpkiPemBuffer = undefined;
                const priv_pem = try crypto.key_encode.p256Pkcs8Pem(&secret, &priv_buf);
                const pub_pem = try crypto.key_encode.p256SpkiPem(&pub_bytes, &pub_buf);
                try emitPemKeypair(io, priv_pem, pub_pem, prefix, force);
            } else {
                try emitKeypair(io, "p256", &secret, &pub_bytes, prefix, force);
            }
        },
        .p384 => {
            var secret: crypto.p384.Scalar = undefined;
            defer std.crypto.secureZero(u8, &secret);
            var key = if (try resolveFixedBytes(gpa, io, seed_source, &secret, "seed"))
                crypto.p384.privateKeyFromSecret(&secret) catch {
                    err.print("scute keygen: invalid p384 secret scalar\n", .{});
                    return 2;
                }
            else while (true) {
                crypto.entropy.fill(&secret);
                break crypto.p384.privateKeyFromSecret(&secret) catch continue;
            };
            defer crypto.p384.freeKey(&key);
            const pub_bytes = try crypto.p384.rawPublicKeyFromPrivate(&key);
            if (pem_out) {
                var priv_buf: crypto.key_encode.Pkcs8PemBuffer = undefined;
                defer std.crypto.secureZero(u8, &priv_buf);
                var pub_buf: crypto.key_encode.SpkiPemBuffer = undefined;
                const priv_pem = try crypto.key_encode.p384Pkcs8Pem(&secret, &priv_buf);
                const pub_pem = try crypto.key_encode.p384SpkiPem(&pub_bytes, &pub_buf);
                try emitPemKeypair(io, priv_pem, pub_pem, prefix, force);
            } else {
                try emitKeypair(io, "p384", &secret, &pub_bytes, prefix, force);
            }
        },
        .p521 => {
            var secret: crypto.p521.Scalar = undefined;
            defer std.crypto.secureZero(u8, &secret);
            var key = if (try resolveFixedBytes(gpa, io, seed_source, &secret, "seed"))
                crypto.p521.privateKeyFromSecret(&secret) catch {
                    err.print("scute keygen: invalid p521 secret scalar\n", .{});
                    return 2;
                }
            else while (true) {
                crypto.entropy.fill(&secret);
                secret[0] &= 0x01;
                break crypto.p521.privateKeyFromSecret(&secret) catch continue;
            };
            defer crypto.p521.freeKey(&key);
            const pub_bytes = try crypto.p521.rawPublicKeyFromPrivate(&key);
            if (pem_out) {
                var priv_buf: crypto.key_encode.Pkcs8PemBuffer = undefined;
                defer std.crypto.secureZero(u8, &priv_buf);
                var pub_buf: crypto.key_encode.SpkiPemBuffer = undefined;
                const priv_pem = try crypto.key_encode.p521Pkcs8Pem(&secret, &priv_buf);
                const pub_pem = try crypto.key_encode.p521SpkiPem(&pub_bytes, &pub_buf);
                try emitPemKeypair(io, priv_pem, pub_pem, prefix, force);
            } else {
                try emitKeypair(io, "p521", &secret, &pub_bytes, prefix, force);
            }
        },
        .ed25519 => {
            var seed: crypto.sign.Ed25519Seed = undefined;
            defer std.crypto.secureZero(u8, &seed);
            if (!try resolveFixedBytes(gpa, io, seed_source, &seed, "seed")) {
                crypto.entropy.fill(&seed);
            }
            var key = try crypto.sign.privateKeyFromEd25519Seed(&seed);
            defer crypto.sign.freeKey(&key);
            const pub_bytes = try crypto.sign.ed25519RawPublicKeyFromPrivate(&key);
            if (pem_out) {
                var priv_buf: crypto.key_encode.Pkcs8PemBuffer = undefined;
                defer std.crypto.secureZero(u8, &priv_buf);
                var pub_buf: crypto.key_encode.SpkiPemBuffer = undefined;
                const priv_pem = try crypto.key_encode.ed25519Pkcs8Pem(&seed, &priv_buf);
                const pub_pem = try crypto.key_encode.ed25519SpkiPem(&pub_bytes, &pub_buf);
                try emitPemKeypair(io, priv_pem, pub_pem, prefix, force);
            } else {
                try emitKeypair(io, "ed25519", &seed, &pub_bytes, prefix, force);
            }
        },
        .@"ml-dsa-44", .@"ml-dsa-65", .@"ml-dsa-87" => {
            if (pem_out) {
                err.print(
                    "scute keygen: --pem is supported for p256, p384, p521, and ed25519\n",
                    .{},
                );
                return 2;
            }
            const set: crypto.mldsa.ParameterSet = switch (alg) {
                .@"ml-dsa-44" => .mldsa44,
                .@"ml-dsa-65" => .mldsa65,
                .@"ml-dsa-87" => .mldsa87,
                else => unreachable,
            };
            var seed: crypto.mldsa.Seed = undefined;
            defer std.crypto.secureZero(u8, &seed);
            if (!try resolveFixedBytes(gpa, io, seed_source, &seed, "seed")) {
                crypto.entropy.fill(&seed);
            }
            var pk_buf: crypto.mldsa.PublicKeyBuffer = undefined;
            const pk = try crypto.mldsa.publicFromSeed(set, &seed, &pk_buf);
            try emitKeypair(io, @tagName(alg), &seed, pk, prefix, force);
        },
    }
    return 0;
}

fn cmdCert(arena: Allocator, io: Io, args: *cli.Args) !u8 {
    const first = args.next() orelse return certUsageError("expected self-signed, ca, or sign");
    const command = switch (first) {
        .positional => |sub| std.meta.stringToEnum(std.meta.Tag(cert.Mode), sub) orelse
            return certUsageError("unknown subcommand"),
        .option => |opt| {
            if (opt.isSwitch("help", 'h')) return printCertUsage();
            return certUsageError("expected a subcommand before options");
        },
    };
    var cn: ?[]const u8 = null;
    var sans: std.ArrayList(crypto.x509.San) = .empty;
    var prefix: ?[]const u8 = null;
    var force = false;
    var ca: ?[]const u8 = null;
    var ca_key: ?[]const u8 = null;
    var purpose: ?crypto.x509.Purpose = null;
    while (args.next()) |tok| switch (tok) {
        .positional => return certUsageError("unexpected argument"),
        .option => |opt| {
            if (opt.isSwitch("help", 'h')) return printCertUsage();
            if (command == .@"self-signed" and opt.isSwitch("force", null)) {
                force = true;
                continue;
            }
            const value = args.takeValue(opt) orelse return certUsageError("missing option value");
            if (opt.is("cn", null)) {
                if (!crypto.x509.isValidCommonName(value)) return certUsageError("invalid --cn");
                cn = value;
            } else if (opt.is("out", 'o')) {
                prefix = value;
            } else if (command != .ca and opt.is("san", null)) {
                const san = cert.parseSan(value) catch return certUsageError("invalid --san");
                try sans.append(arena, san);
            } else if (command == .@"self-signed" and opt.is("alg", 'a')) {
                if (!mem.eql(u8, value, "p256")) return certUsageError("expected --alg p256");
            } else if (command != .@"self-signed" and opt.is("key", null)) {
                if (!mem.eql(u8, value, "p384")) return certUsageError("expected --key p384");
            } else if (command == .sign and opt.is("ca", null) and ca == null) {
                ca = value;
            } else if (command == .sign and opt.is("ca-key", null) and ca_key == null) {
                ca_key = value;
            } else if (command == .sign and opt.is("eku", null) and purpose == null) {
                purpose = certPurpose(value) orelse return certUsageError("invalid --eku");
            } else return certUsageError("unexpected option");
        },
    };
    if (command == .sign and sans.items.len == 0) return certUsageError("sign requires --san");
    const mode: cert.Mode = switch (command) {
        .@"self-signed" => .{ .@"self-signed" = force },
        .ca => .ca,
        .sign => .{ .sign = .{
            .ca = ca orelse return certUsageError("sign requires --ca"),
            .ca_key = ca_key orelse return certUsageError("sign requires --ca-key"),
            .purpose = purpose orelse return certUsageError("sign requires --eku"),
        } },
    };
    try cert.generate(arena, io, &.{
        .mode = mode,
        .cn = cn orelse mode.defaultName(),
        .sans = sans.items,
        .prefix = prefix orelse return certUsageError("--out <prefix> is required"),
    });
    return 0;
}

fn certPurpose(value: []const u8) ?crypto.x509.Purpose {
    if (mem.eql(u8, value, "serverAuth")) return .server_auth;
    if (mem.eql(u8, value, "clientAuth")) return .client_auth;
    return null;
}

fn certUsageError(message: []const u8) u8 {
    err.print("scute cert: {s}\n", .{message});
    return 2;
}

fn printCertUsage() u8 {
    out.writeAll(
        \\usage: scute cert self-signed [--alg p256] [--cn <name>] [--san <name>]
        \\                             --out <prefix> [--force]
        \\       scute cert ca [--key p384] [--cn <name>] --out <prefix>
        \\       scute cert sign [--key p384] [--cn <name>] --ca <ca.crt> --ca-key <ca.key>
        \\                       --eku serverAuth|clientAuth --san <name> --out <prefix>
        \\
        \\Use only test keys. For sign, use a CA from scute cert ca (PEM or DER).
        \\Repeat --san for dns:<name>, ip:<address>, or uri:<scheme>://<host>/<path>.
        \\The self-signed defaults are P-256, CN localhost, dns:localhost, and ip:127.0.0.1.
        \\Each command writes a new .key (PKCS#8 PEM, 0600), .pub (SPKI PEM),
        \\.crt (PEM), and .crt.der (DER). Use separate prefixes for the CA and leaves.
        \\
    );
    return 0;
}

fn emitPemKeypair(
    io: Io,
    priv_pem: []const u8,
    pub_pem: []const u8,
    prefix: ?[]const u8,
    force: bool,
) !void {
    if (prefix) |p| {
        var path_buf: [512]u8 = undefined;
        const sec_path = try mem.print(&path_buf, "{s}.key", .{p});
        try files.writeSecret(io, sec_path, priv_pem, force);
        const pub_path = try mem.print(&path_buf, "{s}.pub", .{p});
        try Io.Dir.cwd().writeFile(io, .{ .sub_path = pub_path, .data = pub_pem });
        out.print("wrote {s}.key and {s}.pub (PEM)\n", .{ p, p });
        return;
    }
    out.writeAll(priv_pem);
    out.writeAll(pub_pem);
}

fn emitKeypair(
    io: Io,
    name: []const u8,
    secret: []const u8,
    public: []const u8,
    prefix: ?[]const u8,
    force: bool,
) !void {
    if (prefix) |p| {
        var path_buf: [512]u8 = undefined;
        const sec_path = try mem.print(&path_buf, "{s}.key", .{p});
        var sec_hex: [@sizeOf(crypto.p521.Scalar) * 2]u8 = undefined;
        defer std.crypto.secureZero(u8, &sec_hex);
        const sec_str = encodeHexBuf(secret, &sec_hex);
        try files.writeSecret(io, sec_path, sec_str, force);

        const pub_path = try mem.print(&path_buf, "{s}.pub", .{p});
        var pub_hex: [crypto.mldsa.ParameterSet.max_public_key_len * 2]u8 = undefined;
        const pub_str = encodeHexBuf(public, &pub_hex);
        try Io.Dir.cwd().writeFile(io, .{ .sub_path = pub_path, .data = pub_str });
        out.print("wrote {s}.key ({d} B) and {s}.pub ({d} B)\n", .{ p, secret.len, p, public.len });
        return;
    }
    out.print("alg:    {s}\nsecret: ", .{name});
    writeHex(secret);
    out.writeAll("\npublic: ");
    writeHex(public);
    out.writeByte('\n');
}

fn cmdDh(gpa: Allocator, io: Io, args: *cli.Args) !u8 {
    var curve: crypto.CurveId = .x25519;
    var secret_hex: ?[]const u8 = null;
    var secret_file: ?[]const u8 = null;
    var peer_hex: ?[]const u8 = null;
    var peer_file: ?[]const u8 = null;
    var out_path: ?[]const u8 = null;
    var force = false;

    while (args.next()) |tok| switch (tok) {
        .positional => return 2,
        .option => |opt| {
            if (opt.isSwitch("help", 'h')) {
                out.writeAll(
                    \\usage: scute dh --alg <x25519|p256|p384|p521>
                    \\                (--secret <hex> | --secret-file <file>)
                    \\                (--peer <hex> | --peer-file <file>)
                    \\                [--out <file>] [--force]
                    \\
                );
                return 0;
            } else if (opt.is("alg", 'a')) {
                const raw = args.takeValue(opt) orelse return 2;
                curve = std.meta.stringToEnum(crypto.CurveId, raw) orelse {
                    err.print("scute dh: unknown curve '{s}'\n", .{raw});
                    return 2;
                };
            } else if (opt.is("secret", 'k')) {
                secret_hex = args.takeValue(opt) orelse return 2;
            } else if (opt.is("secret-file", null)) {
                secret_file = args.takeValue(opt) orelse return 2;
            } else if (opt.is("peer", 'p')) {
                peer_hex = args.takeValue(opt) orelse return 2;
            } else if (opt.is("peer-file", null)) {
                peer_file = args.takeValue(opt) orelse return 2;
            } else if (opt.is("out", 'o')) {
                out_path = args.takeValue(opt) orelse return 2;
            } else if (opt.isSwitch("force", null)) {
                force = true;
            } else {
                err.print("scute dh: unknown option\n", .{});
                return 2;
            }
        },
    };

    const secret_source: FixedSource = .{ .hex = secret_hex, .file = secret_file };
    const peer_source: FixedSource = .{ .hex = peer_hex, .file = peer_file };
    if (secret_source.empty() or peer_source.empty()) {
        err.print("scute dh: --secret/--secret-file and --peer/--peer-file are required\n", .{});
        return 2;
    }

    switch (curve) {
        .x25519 => {
            var secret: crypto.x25519.SecretKey = undefined;
            defer std.crypto.secureZero(u8, &secret);
            var peer_raw: crypto.x25519.PublicKey = undefined;
            _ = try resolveFixedBytes(gpa, io, secret_source, &secret, "secret key");
            _ = try resolveFixedBytes(gpa, io, peer_source, &peer_raw, "peer public key");
            var ours = try crypto.x25519.privateKeyFromSecret(&secret);
            defer crypto.x25519.freeKey(&ours);
            var peer = try crypto.x25519.publicKeyFromRaw(&peer_raw);
            defer crypto.x25519.freeKey(&peer);
            var shared: crypto.x25519.SharedSecret = undefined;
            defer std.crypto.secureZero(u8, &shared);
            try crypto.x25519.sharedSecretDerive(&ours, &peer, &shared);
            if (out_path) |p| {
                try writeSecretOutput(io, p, &shared, force);
            } else {
                writeHex(&shared);
                out.writeByte('\n');
            }
        },
        .p256 => {
            var secret: crypto.p256.Scalar = undefined;
            defer std.crypto.secureZero(u8, &secret);
            var peer_raw: crypto.p256.PublicKey = undefined;
            _ = try resolveFixedBytes(gpa, io, secret_source, &secret, "secret key");
            _ = try resolveFixedBytes(gpa, io, peer_source, &peer_raw, "peer public key");
            var ours = try crypto.p256.ecdhKeyFromSecret(&secret);
            defer crypto.p256.freeKey(&ours);
            var peer = try crypto.p256.publicKeyFromRaw(&peer_raw);
            defer crypto.p256.freeKey(&peer);
            var shared: crypto.p256.SharedSecret = undefined;
            defer std.crypto.secureZero(u8, &shared);
            try crypto.p256.sharedSecretDerive(&ours, &peer, &shared);
            if (out_path) |p| {
                try writeSecretOutput(io, p, &shared, force);
            } else {
                writeHex(&shared);
                out.writeByte('\n');
            }
        },
        .p384 => {
            var secret: crypto.p384.Scalar = undefined;
            defer std.crypto.secureZero(u8, &secret);
            var peer_raw: crypto.p384.PublicKey = undefined;
            _ = try resolveFixedBytes(gpa, io, secret_source, &secret, "secret key");
            _ = try resolveFixedBytes(gpa, io, peer_source, &peer_raw, "peer public key");
            var ours = try crypto.p384.privateKeyFromSecret(&secret);
            defer crypto.p384.freeKey(&ours);
            var peer = try crypto.p384.publicKeyFromRaw(&peer_raw);
            defer crypto.p384.freeKey(&peer);
            var shared: crypto.p384.SharedSecret = undefined;
            defer std.crypto.secureZero(u8, &shared);
            try crypto.p384.sharedSecretDerive(&ours, &peer, &shared);
            if (out_path) |p| {
                try writeSecretOutput(io, p, &shared, force);
            } else {
                writeHex(&shared);
                out.writeByte('\n');
            }
        },
        .p521 => {
            var secret: crypto.p521.Scalar = undefined;
            defer std.crypto.secureZero(u8, &secret);
            var peer_raw: crypto.p521.PublicKey = undefined;
            _ = try resolveFixedBytes(gpa, io, secret_source, &secret, "secret key");
            _ = try resolveFixedBytes(gpa, io, peer_source, &peer_raw, "peer public key");
            var ours = try crypto.p521.privateKeyFromSecret(&secret);
            defer crypto.p521.freeKey(&ours);
            var peer = try crypto.p521.publicKeyFromRaw(&peer_raw);
            defer crypto.p521.freeKey(&peer);
            var shared: crypto.p521.SharedSecret = undefined;
            defer std.crypto.secureZero(u8, &shared);
            try crypto.p521.sharedSecretDerive(&ours, &peer, &shared);
            if (out_path) |p| {
                try writeSecretOutput(io, p, &shared, force);
            } else {
                writeHex(&shared);
                out.writeByte('\n');
            }
        },
    }
    return 0;
}

const SignAlg = enum {
    ed25519,
    p256,
    p384,
    p521,
    @"rsa-pss-sha256",
    @"rsa-pss-sha384",
    @"rsa-pss-sha512",
    @"rsa-pkcs1-sha256",
    @"rsa-pkcs1-sha384",
    @"rsa-pkcs1-sha512",
    @"ml-dsa-44",
    @"ml-dsa-65",
    @"ml-dsa-87",

    fn isPkcs1(self: SignAlg) bool {
        return switch (self) {
            .@"rsa-pkcs1-sha256", .@"rsa-pkcs1-sha384", .@"rsa-pkcs1-sha512" => true,
            else => false,
        };
    }

    fn supportsContext(self: SignAlg) bool {
        return switch (self) {
            .@"ml-dsa-44", .@"ml-dsa-65", .@"ml-dsa-87" => true,
            else => false,
        };
    }

    fn supportsDeterministic(self: SignAlg) bool {
        return switch (self) {
            .ed25519, .p256, .p384, .p521 => true,
            else => false,
        };
    }
};

fn schemeSupportsDeterministic(scheme: crypto.SignatureAlgorithm) bool {
    return switch (scheme) {
        .ecdsa_p256_sha256,
        .ecdsa_p384_sha384,
        .ecdsa_p521_sha512,
        .ed25519,
        => true,
        .rsa_pss_sha256, .rsa_pss_sha384, .rsa_pss_sha512 => false,
    };
}

fn cmdSign(gpa: Allocator, io: Io, args: *cli.Args) !u8 {
    var alg: ?SignAlg = null;
    var key_hex: ?[]const u8 = null;
    var key_file: ?[]const u8 = null;
    var key_pem_path: ?[]const u8 = null;
    var key_der_path: ?[]const u8 = null;
    var pass: ?[]const u8 = null;
    var pass_file: ?[]const u8 = null;
    var context: []const u8 = "";
    var context_given = false;
    var deterministic = false;
    var in_path: ?[]const u8 = null;
    var out_path: ?[]const u8 = null;

    while (args.next()) |tok| switch (tok) {
        .positional => |p| {
            if (in_path != null) return 2;
            in_path = p;
        },
        .option => |opt| {
            if (opt.isSwitch("help", 'h')) {
                out.writeAll(
                    \\usage: scute sign [--alg ed25519|p256|p384|p521|rsa-pss-sha256|rsa-pss-sha384|
                    \\                         rsa-pss-sha512|ml-dsa-44|ml-dsa-65|ml-dsa-87]
                    \\                  (--key <hex> | --key-file <file>
                    \\                   | --key-pem <file> [--pass <pw> | --pass-file <file>]
                    \\                   | --key-der <file>)
                    \\                  [--context <str>] [--deterministic]
                    \\                  [--in <file>] [--out <file>]
                    \\
                    \\Without --out, prints signature bytes as hex. With --out, writes raw bytes.
                    \\--context is supported for ml-dsa-* schemes; --deterministic is supported
                    \\for ECDSA (Ed25519 is always deterministic). --pass-file strips one
                    \\trailing newline from the file.
                    \\
                );
                return 0;
            } else if (opt.is("alg", 'a')) {
                const raw = args.takeValue(opt) orelse return 2;
                alg = std.meta.stringToEnum(SignAlg, raw) orelse {
                    err.print("scute sign: unknown algorithm '{s}'\n", .{raw});
                    return 2;
                };
            } else if (opt.is("key", 'k')) {
                key_hex = args.takeValue(opt) orelse return 2;
            } else if (opt.is("key-file", null)) {
                key_file = args.takeValue(opt) orelse return 2;
            } else if (opt.is("key-pem", null)) {
                key_pem_path = args.takeValue(opt) orelse return 2;
            } else if (opt.is("key-der", null)) {
                key_der_path = args.takeValue(opt) orelse return 2;
            } else if (opt.is("pass", null)) {
                pass = args.takeValue(opt) orelse return 2;
            } else if (opt.is("pass-file", null)) {
                pass_file = args.takeValue(opt) orelse return 2;
            } else if (opt.is("context", 'c')) {
                context = args.takeValue(opt) orelse return 2;
                context_given = true;
            } else if (opt.isSwitch("deterministic", null)) {
                deterministic = true;
            } else if (opt.is("in", 'i')) {
                in_path = args.takeValue(opt) orelse return 2;
            } else if (opt.is("out", 'o')) {
                out_path = args.takeValue(opt) orelse return 2;
            } else {
                err.print("scute sign: unknown option\n", .{});
                return 2;
            }
        },
    };

    if (pass != null and pass_file != null) {
        err.print("scute sign: choose --pass or --pass-file, not both\n", .{});
        return 2;
    }
    var password: Password = .{};
    defer password.deinit(gpa);
    if (key_pem_path != null) password = try resolvePassword(gpa, io, pass, pass_file);

    const msg = try readInput(gpa, io, in_path, max_file_bytes);
    defer {
        std.crypto.secureZero(u8, msg);
        gpa.free(msg);
    }

    const nonce_mode: crypto.sign.NonceMode = if (deterministic) .deterministic else .random;

    if (key_pem_path != null or key_der_path != null) {
        var pem_buf: ?[]u8 = null;
        defer if (pem_buf) |p| {
            std.crypto.secureZero(u8, p);
            gpa.free(p);
        };
        var der_buf: ?[]u8 = null;
        defer if (der_buf) |d| {
            std.crypto.secureZero(u8, d);
            gpa.free(d);
        };

        var key = if (key_pem_path) |pem_path| blk: {
            const pem = try Io.Dir.cwd().readFileAlloc(io, pem_path, gpa, .limited(max_pem_bytes));
            pem_buf = pem;
            break :blk if (password.value) |pw|
                try crypto.sign.privateKeyFromPemWithPassword(pem, pw)
            else
                try crypto.sign.privateKeyFromPem(pem);
        } else blk: {
            const der = try Io.Dir.cwd().readFileAlloc(
                io,
                key_der_path.?,
                gpa,
                .limited(max_pem_bytes),
            );
            der_buf = der;
            break :blk try crypto.sign.privateKeyFromDer(der);
        };
        defer crypto.sign.freeKey(&key);

        const scheme: crypto.SignatureAlgorithm = if (alg) |a| switch (a) {
            .ed25519 => .ed25519,
            .p256 => .ecdsa_p256_sha256,
            .p384 => .ecdsa_p384_sha384,
            .p521 => .ecdsa_p521_sha512,
            .@"rsa-pss-sha256" => .rsa_pss_sha256,
            .@"rsa-pss-sha384" => .rsa_pss_sha384,
            .@"rsa-pss-sha512" => .rsa_pss_sha512,
            else => {
                if (a.isPkcs1()) return pkcs1SignError();
                err.print("scute sign: PEM keys do not support {s}\n", .{@tagName(a)});
                return 2;
            },
        } else try crypto.sign.keyScheme(&key);

        if (context_given) {
            err.print("scute sign: --context is only supported for ml-dsa-* schemes\n", .{});
            return 2;
        }
        if (deterministic and !schemeSupportsDeterministic(scheme)) {
            err.print(
                "scute sign: --deterministic is not supported for {s}\n",
                .{@tagName(scheme)},
            );
            return 2;
        }

        var sig_buf: crypto.sign.SignatureBuffer = undefined;
        const sig = try crypto.sign.sign(&key, scheme, msg, &sig_buf, nonce_mode);
        try emitSig(io, out_path, sig);
        return 0;
    }

    const key_source: FixedSource = .{ .hex = key_hex, .file = key_file };
    if (key_source.empty()) {
        err.print(
            "scute sign: --key <hex>, --key-file <file>, --key-pem <file>, " ++
                "or --key-der <file> is required\n",
            .{},
        );
        return 2;
    }
    const chosen = alg orelse {
        err.print("scute sign: --alg is required with raw --key\n", .{});
        return 2;
    };
    if (context_given and !chosen.supportsContext()) {
        err.print("scute sign: --context is only supported for ml-dsa-* schemes\n", .{});
        return 2;
    }
    if (deterministic and !chosen.supportsDeterministic()) {
        err.print("scute sign: --deterministic is not supported for {s}\n", .{@tagName(chosen)});
        return 2;
    }

    switch (chosen) {
        .ed25519 => {
            var seed: crypto.sign.Ed25519Seed = undefined;
            defer std.crypto.secureZero(u8, &seed);
            _ = try resolveFixedBytes(gpa, io, key_source, &seed, "private key");
            var key = try crypto.sign.privateKeyFromEd25519Seed(&seed);
            defer crypto.sign.freeKey(&key);
            var sig_buf: crypto.sign.Ed25519SignatureBuffer = undefined;
            const sig = try crypto.sign.sign(&key, .ed25519, msg, &sig_buf, .deterministic);
            try emitSig(io, out_path, sig);
        },
        .p256 => {
            var scalar: crypto.p256.Scalar = undefined;
            defer std.crypto.secureZero(u8, &scalar);
            _ = try resolveFixedBytes(gpa, io, key_source, &scalar, "private key");
            var key = try crypto.sign.privateKeyFromP256Scalar(&scalar);
            defer crypto.sign.freeKey(&key);
            var sig_buf: crypto.sign.EcdsaP256SignatureBuffer = undefined;
            const sig = try crypto.sign.sign(&key, .ecdsa_p256_sha256, msg, &sig_buf, nonce_mode);
            try emitSig(io, out_path, sig);
        },
        .p384 => {
            var scalar: crypto.p384.Scalar = undefined;
            defer std.crypto.secureZero(u8, &scalar);
            _ = try resolveFixedBytes(gpa, io, key_source, &scalar, "private key");
            var key = try crypto.sign.privateKeyFromP384Scalar(&scalar);
            defer crypto.sign.freeKey(&key);
            var sig_buf: crypto.sign.EcdsaP384SignatureBuffer = undefined;
            const sig = try crypto.sign.sign(&key, .ecdsa_p384_sha384, msg, &sig_buf, nonce_mode);
            try emitSig(io, out_path, sig);
        },
        .p521 => {
            var scalar: crypto.p521.Scalar = undefined;
            defer std.crypto.secureZero(u8, &scalar);
            _ = try resolveFixedBytes(gpa, io, key_source, &scalar, "private key");
            var key = try crypto.sign.privateKeyFromP521Scalar(&scalar);
            defer crypto.sign.freeKey(&key);
            var sig_buf: crypto.sign.EcdsaP521SignatureBuffer = undefined;
            const sig = try crypto.sign.sign(&key, .ecdsa_p521_sha512, msg, &sig_buf, nonce_mode);
            try emitSig(io, out_path, sig);
        },
        .@"ml-dsa-44", .@"ml-dsa-65", .@"ml-dsa-87" => {
            const set: crypto.mldsa.ParameterSet = switch (chosen) {
                .@"ml-dsa-44" => .mldsa44,
                .@"ml-dsa-65" => .mldsa65,
                .@"ml-dsa-87" => .mldsa87,
                else => unreachable,
            };
            var seed: crypto.mldsa.Seed = undefined;
            defer std.crypto.secureZero(u8, &seed);
            _ = try resolveFixedBytes(gpa, io, key_source, &seed, "private key");
            var sig_buf: crypto.mldsa.SignatureBuffer = undefined;
            const sig = try crypto.mldsa.signWithContext(set, &seed, msg, context, &sig_buf);
            try emitSig(io, out_path, sig);
        },
        else => {
            if (chosen.isPkcs1()) return pkcs1SignError();
            err.print("scute sign: {s} requires --key-pem or --key-der\n", .{@tagName(chosen)});
            return 2;
        },
    }
    return 0;
}

fn pkcs1SignError() u8 {
    err.print("scute sign: RSA-PKCS#1 is verify-only; use an rsa-pss-* scheme to sign\n", .{});
    return 2;
}

fn emitSig(io: Io, out_path: ?[]const u8, sig: []const u8) !void {
    if (out_path) |path| {
        try Io.Dir.cwd().writeFile(io, .{ .sub_path = path, .data = sig });
    } else {
        writeHex(sig);
        out.writeByte('\n');
    }
}

fn cmdVerify(gpa: Allocator, io: Io, args: *cli.Args) !u8 {
    var alg: ?SignAlg = null;
    var pub_hex: ?[]const u8 = null;
    var pub_file: ?[]const u8 = null;
    var pub_pem_path: ?[]const u8 = null;
    var pub_der_path: ?[]const u8 = null;
    var sig_hex: ?[]const u8 = null;
    var sig_path: ?[]const u8 = null;
    var context: []const u8 = "";
    var context_given = false;
    var in_path: ?[]const u8 = null;

    while (args.next()) |tok| switch (tok) {
        .positional => |p| {
            if (in_path != null) return 2;
            in_path = p;
        },
        .option => |opt| {
            if (opt.isSwitch("help", 'h')) {
                out.writeAll(
                    \\usage: scute verify [--alg ed25519|p256|p384|p521|rsa-pss-sha256|
                    \\                           rsa-pss-sha384|
                    \\                           rsa-pss-sha512|rsa-pkcs1-sha256|rsa-pkcs1-sha384|
                    \\                           rsa-pkcs1-sha512|ml-dsa-44|ml-dsa-65|ml-dsa-87]
                    \\                    (--pub <hex> | --pub-file <file>
                    \\                     | --pub-pem <file> | --pub-der <file>)
                    \\                    (--sig <file> | --sig-hex <hex>)
                    \\                    [--context <str>] [--in <file>]
                    \\
                    \\--context is supported for ml-dsa-* schemes only.
                    \\
                );
                return 0;
            } else if (opt.is("alg", 'a')) {
                const raw = args.takeValue(opt) orelse return 2;
                alg = std.meta.stringToEnum(SignAlg, raw) orelse {
                    err.print("scute verify: unknown algorithm '{s}'\n", .{raw});
                    return 2;
                };
            } else if (opt.is("pub", 'p')) {
                pub_hex = args.takeValue(opt) orelse return 2;
            } else if (opt.is("pub-file", null)) {
                pub_file = args.takeValue(opt) orelse return 2;
            } else if (opt.is("pub-pem", null)) {
                pub_pem_path = args.takeValue(opt) orelse return 2;
            } else if (opt.is("pub-der", null)) {
                pub_der_path = args.takeValue(opt) orelse return 2;
            } else if (opt.is("sig", 's')) {
                sig_path = args.takeValue(opt) orelse return 2;
            } else if (opt.is("sig-hex", null)) {
                sig_hex = args.takeValue(opt) orelse return 2;
            } else if (opt.is("context", 'c')) {
                context = args.takeValue(opt) orelse return 2;
                context_given = true;
            } else if (opt.is("in", 'i')) {
                in_path = args.takeValue(opt) orelse return 2;
            } else {
                err.print("scute verify: unknown option\n", .{});
                return 2;
            }
        },
    };

    if (context_given) {
        if (alg) |a| {
            if (!a.supportsContext()) {
                err.print("scute verify: --context is only supported for ml-dsa-* schemes\n", .{});
                return 2;
            }
        }
    }

    const sig = if (sig_path) |sp|
        try Io.Dir.cwd().readFileAlloc(io, sp, gpa, .limited(64 * 1024))
    else if (sig_hex) |sh|
        try decodeHexAlloc(gpa, sh)
    else
        return 2;
    defer gpa.free(sig);

    const msg = try readInput(gpa, io, in_path, max_file_bytes);
    defer gpa.free(msg);

    if (alg) |a| {
        if (a.isPkcs1()) {
            return verifyPkcs1(
                gpa,
                io,
                a,
                msg,
                sig,
                .{ .hex = pub_hex, .file = pub_file },
                pub_pem_path,
                pub_der_path,
            );
        }
    }

    if (pub_pem_path != null or pub_der_path != null) {
        if (context_given) {
            err.print(
                "scute verify: --context is only supported for raw ml-dsa-* public keys\n",
                .{},
            );
            return 2;
        }
        var der_buf: ?[]u8 = null;
        defer if (der_buf) |d| gpa.free(d);
        var key = if (pub_pem_path) |pem_path| blk: {
            const pem = try Io.Dir.cwd().readFileAlloc(io, pem_path, gpa, .limited(max_pem_bytes));
            defer gpa.free(pem);
            break :blk try crypto.sign.publicKeyFromPem(pem);
        } else blk: {
            const der = try Io.Dir.cwd().readFileAlloc(
                io,
                pub_der_path.?,
                gpa,
                .limited(max_pem_bytes),
            );
            der_buf = der;
            break :blk try crypto.sign.publicKeyFromSpkiDer(der);
        };
        defer crypto.sign.freeKey(&key);

        const scheme: crypto.SignatureAlgorithm = if (alg) |a| switch (a) {
            .ed25519 => .ed25519,
            .p256 => .ecdsa_p256_sha256,
            .p384 => .ecdsa_p384_sha384,
            .p521 => .ecdsa_p521_sha512,
            .@"rsa-pss-sha256" => .rsa_pss_sha256,
            .@"rsa-pss-sha384" => .rsa_pss_sha384,
            .@"rsa-pss-sha512" => .rsa_pss_sha512,
            else => {
                err.print("scute verify: PEM public keys do not support {s}\n", .{@tagName(a)});
                return 2;
            },
        } else try crypto.sign.keyScheme(&key);

        crypto.sign.verify(&key, scheme, msg, sig) catch {
            err.writeAll("verification failed\n");
            return 1;
        };
        out.writeAll("verified ok\n");
        return 0;
    }

    const chosen = alg orelse return 2;
    if (context_given and !chosen.supportsContext()) {
        err.print("scute verify: --context is only supported for ml-dsa-* schemes\n", .{});
        return 2;
    }
    const pub_source: FixedSource = .{ .hex = pub_hex, .file = pub_file };
    if (pub_source.empty()) return 2;

    const ok: bool = switch (chosen) {
        .ed25519 => blk: {
            var pub_raw: crypto.sign.Ed25519PublicKey = undefined;
            _ = try resolveFixedBytes(gpa, io, pub_source, &pub_raw, "public key");
            var key = try crypto.sign.publicKeyFromEd25519Raw(&pub_raw);
            defer crypto.sign.freeKey(&key);
            crypto.sign.verify(&key, .ed25519, msg, sig) catch break :blk false;
            break :blk true;
        },
        .p256 => blk: {
            var pub_raw: crypto.p256.PublicKey = undefined;
            _ = try resolveFixedBytes(gpa, io, pub_source, &pub_raw, "public key");
            var key = try crypto.p256.publicKeyFromRaw(&pub_raw);
            defer crypto.p256.freeKey(&key);
            crypto.sign.verify(&key, .ecdsa_p256_sha256, msg, sig) catch break :blk false;
            break :blk true;
        },
        .p384 => blk: {
            var pub_raw: crypto.p384.PublicKey = undefined;
            _ = try resolveFixedBytes(gpa, io, pub_source, &pub_raw, "public key");
            var key = try crypto.p384.publicKeyFromRaw(&pub_raw);
            defer crypto.p384.freeKey(&key);
            crypto.sign.verify(&key, .ecdsa_p384_sha384, msg, sig) catch break :blk false;
            break :blk true;
        },
        .p521 => blk: {
            var pub_raw: crypto.p521.PublicKey = undefined;
            _ = try resolveFixedBytes(gpa, io, pub_source, &pub_raw, "public key");
            var key = try crypto.p521.publicKeyFromRaw(&pub_raw);
            defer crypto.p521.freeKey(&key);
            crypto.sign.verify(&key, .ecdsa_p521_sha512, msg, sig) catch break :blk false;
            break :blk true;
        },
        .@"ml-dsa-44", .@"ml-dsa-65", .@"ml-dsa-87" => blk: {
            const set: crypto.mldsa.ParameterSet = switch (chosen) {
                .@"ml-dsa-44" => .mldsa44,
                .@"ml-dsa-65" => .mldsa65,
                .@"ml-dsa-87" => .mldsa87,
                else => unreachable,
            };
            var pub_buf: crypto.mldsa.PublicKeyBuffer = undefined;
            const pub_len = set.publicKeyLen();
            _ = try resolveFixedBytes(gpa, io, pub_source, pub_buf[0..pub_len], "public key");
            crypto.mldsa.verifyWithContext(
                set,
                pub_buf[0..pub_len],
                msg,
                sig,
                context,
            ) catch break :blk false;
            break :blk true;
        },
        else => {
            err.print(
                "scute verify: raw public keys are not supported for {s}\n",
                .{@tagName(chosen)},
            );
            return 2;
        },
    };

    if (ok) {
        out.writeAll("verified ok\n");
        return 0;
    }
    err.writeAll("verification failed\n");
    return 1;
}

fn verifyPkcs1(
    gpa: Allocator,
    io: Io,
    alg: SignAlg,
    msg: []const u8,
    sig: []const u8,
    pub_source: FixedSource,
    pub_pem_path: ?[]const u8,
    pub_der_path: ?[]const u8,
) !u8 {
    var owned: ?[]u8 = null;
    defer if (owned) |data| {
        std.crypto.secureZero(u8, data);
        gpa.free(data);
    };
    var pub_key: crypto.rsa.PublicKey = undefined;
    if (pub_pem_path) |pem_path| {
        const pem = try Io.Dir.cwd().readFileAlloc(io, pem_path, gpa, .limited(max_pem_bytes));
        defer {
            std.crypto.secureZero(u8, pem);
            gpa.free(pem);
        }
        pub_key = loadRsaPublicKeyPem(gpa, pem) catch |e| switch (e) {
            error.OutOfMemory => return e,
            else => {
                err.print("scute verify: invalid RSA public key encoding\n", .{});
                return 2;
            },
        };
    } else if (pub_der_path) |path| {
        const data = try Io.Dir.cwd().readFileAlloc(io, path, gpa, .limited(max_pem_bytes));
        owned = data;
        pub_key = loadRsaPublicKeyDer(data) catch {
            err.print("scute verify: invalid RSA public key encoding\n", .{});
            return 2;
        };
    } else {
        const bytes = (try resolveBytesAlloc(gpa, io, pub_source, "public key")) orelse {
            err.print(
                "scute verify: --pub, --pub-file, --pub-pem, or --pub-der is required\n",
                .{},
            );
            return 2;
        };
        owned = bytes;
        pub_key = loadRsaPublicKeyDer(bytes) catch {
            err.print("scute verify: invalid RSA public key encoding\n", .{});
            return 2;
        };
    }
    const ok = switch (alg) {
        .@"rsa-pkcs1-sha256" => blk: {
            crypto.rsa.PublicKey.verifyPkcs1(
                &pub_key,
                std.crypto.hash.sha2.Sha256,
                msg,
                sig,
            ) catch break :blk false;
            break :blk true;
        },
        .@"rsa-pkcs1-sha384" => blk: {
            crypto.rsa.PublicKey.verifyPkcs1(
                &pub_key,
                std.crypto.hash.sha2.Sha384,
                msg,
                sig,
            ) catch break :blk false;
            break :blk true;
        },
        .@"rsa-pkcs1-sha512" => blk: {
            crypto.rsa.PublicKey.verifyPkcs1(
                &pub_key,
                std.crypto.hash.sha2.Sha512,
                msg,
                sig,
            ) catch break :blk false;
            break :blk true;
        },
        else => unreachable,
    };
    if (ok) {
        out.writeAll("verified ok\n");
        return 0;
    }
    err.writeAll("verification failed\n");
    return 1;
}

fn loadRsaPublicKeyPem(gpa: Allocator, pem: []const u8) !crypto.rsa.PublicKey {
    if (crypto.sign.publicKeyFromPem(pem)) |loaded| {
        var key = loaded;
        defer crypto.sign.freeKey(&key);
        return switch (key) {
            .rsa_public => |public| public,
            else => error.InvalidRsaPublicKey,
        };
    } else |e| switch (e) {
        error.UnsupportedPemLabel, error.PemLabelMismatch, error.InvalidPemEncoding => {},
        else => return error.InvalidRsaPublicKey,
    }

    const der = try decodePkcs1PublicKeyPem(gpa, pem);
    defer gpa.free(der);
    return crypto.rsa.PublicKey.fromDer(der) catch error.InvalidRsaPublicKey;
}

fn loadRsaPublicKeyDer(der: []const u8) !crypto.rsa.PublicKey {
    if (crypto.rsa.PublicKey.fromDer(der)) |public| return public else |_| {}
    var loaded = crypto.sign.publicKeyFromSpkiDer(der) catch return error.InvalidRsaPublicKey;
    defer crypto.sign.freeKey(&loaded);
    return switch (loaded) {
        .rsa_public => |public| public,
        else => error.InvalidRsaPublicKey,
    };
}

/// Strict PEM armor for a bare PKCS#1 `RSA PUBLIC KEY` block. The DER is
/// parsed by `rsa.PublicKey.fromDer`.
fn decodePkcs1PublicKeyPem(gpa: Allocator, pem: []const u8) ![]u8 {
    const begin = "-----BEGIN RSA PUBLIC KEY-----";
    const end = "-----END RSA PUBLIC KEY-----";
    const begin_start = mem.find(u8, pem, begin) orelse return error.InvalidRsaPublicKey;
    const body_start = begin_start + begin.len;
    const end_offset = mem.find(u8, pem[body_start..], end) orelse
        return error.InvalidRsaPublicKey;
    const body = pem[body_start .. body_start + end_offset];
    if (mem.find(u8, body, "-----") != null) return error.InvalidRsaPublicKey;
    var tmp = try gpa.alloc(u8, body.len);
    defer gpa.free(tmp);
    const decoder = std.base64.standard.decoderWithIgnore("\t\n\x0b\x0c\r ");
    const n = decoder.decode(tmp, body) catch return error.InvalidRsaPublicKey;
    return gpa.dupe(u8, tmp[0..n]);
}

const EncodeAlg = enum { p256, p384, p521, ed25519 };

fn cmdKeyEncode(gpa: Allocator, io: Io, args: *cli.Args) !u8 {
    var alg: ?EncodeAlg = null;
    var secret_hex: ?[]const u8 = null;
    var secret_file: ?[]const u8 = null;
    var pub_hex: ?[]const u8 = null;
    var pub_file: ?[]const u8 = null;
    var prefix: ?[]const u8 = null;
    var der = false;
    var force = false;

    while (args.next()) |tok| switch (tok) {
        .positional => return 2,
        .option => |opt| {
            if (opt.isSwitch("help", 'h')) {
                out.writeAll(
                    \\usage: scute key-encode --alg p256|p384|p521|ed25519
                    \\                       (--secret <hex> | --secret-file <file>
                    \\                        | --pub <hex> | --pub-file <file>)
                    \\                       [--der|--pem] [--out <prefix>] [--force]
                    \\
                    \\Encodes raw key material as PKCS#8/SPKI PEM (default) or DER.
                    \\A secret derives the public key when no public key is given.
                    \\With --out, writes <prefix>.key (0600) and <prefix>.pub. --force
                    \\overwrites an existing <prefix>.key.
                    \\
                );
                return 0;
            } else if (opt.is("alg", 'a')) {
                const raw = args.takeValue(opt) orelse return 2;
                alg = std.meta.stringToEnum(EncodeAlg, raw) orelse {
                    err.print("scute key-encode: unknown algorithm '{s}'\n", .{raw});
                    return 2;
                };
            } else if (opt.is("secret", 'k')) {
                secret_hex = args.takeValue(opt) orelse return 2;
            } else if (opt.is("secret-file", null)) {
                secret_file = args.takeValue(opt) orelse return 2;
            } else if (opt.is("pub", 'p')) {
                pub_hex = args.takeValue(opt) orelse return 2;
            } else if (opt.is("pub-file", null)) {
                pub_file = args.takeValue(opt) orelse return 2;
            } else if (opt.isSwitch("der", null)) {
                der = true;
            } else if (opt.isSwitch("pem", null)) {
                der = false;
            } else if (opt.is("out", 'o')) {
                prefix = args.takeValue(opt) orelse return 2;
            } else if (opt.isSwitch("force", null)) {
                force = true;
            } else {
                err.print("scute key-encode: unknown option\n", .{});
                return 2;
            }
        },
    };

    const chosen = alg orelse {
        err.print("scute key-encode: --alg p256|p384|p521|ed25519 is required\n", .{});
        return 2;
    };
    var secret_buf: [66]u8 = undefined;
    defer std.crypto.secureZero(u8, &secret_buf);
    const secret_len: usize = switch (chosen) {
        .p256, .ed25519 => 32,
        .p384 => 48,
        .p521 => 66,
    };
    const have_secret = try resolveFixedBytes(
        gpa,
        io,
        .{ .hex = secret_hex, .file = secret_file },
        secret_buf[0..secret_len],
        "secret key",
    );
    var pub_buf: [133]u8 = undefined;
    var pub_len: usize = switch (chosen) {
        .p256 => 65,
        .p384 => 97,
        .p521 => 133,
        .ed25519 => 32,
    };
    var have_pub = try resolveFixedBytes(
        gpa,
        io,
        .{ .hex = pub_hex, .file = pub_file },
        pub_buf[0..pub_len],
        "public key",
    );
    if (!have_secret and !have_pub) {
        err.print(
            "scute key-encode: --secret/--secret-file or --pub/--pub-file is required\n",
            .{},
        );
        return 2;
    }
    if (have_secret and !have_pub) {
        switch (chosen) {
            .p256 => {
                const scalar: *const [32]u8 = @ptrCast(&secret_buf);
                const derived = crypto.p256.publicFromSecret(scalar) catch {
                    err.print("scute key-encode: invalid p256 secret scalar\n", .{});
                    return 2;
                };
                pub_buf[0..65].* = derived;
                pub_len = 65;
                have_pub = true;
            },
            .p384 => {
                const scalar: *const [48]u8 = @ptrCast(&secret_buf);
                var key = crypto.p384.privateKeyFromSecret(scalar) catch {
                    err.print("scute key-encode: invalid p384 secret scalar\n", .{});
                    return 2;
                };
                defer crypto.p384.freeKey(&key);
                const derived = crypto.p384.rawPublicKeyFromPrivate(&key) catch {
                    err.print("scute key-encode: invalid p384 secret scalar\n", .{});
                    return 2;
                };
                pub_buf[0..97].* = derived;
                pub_len = 97;
                have_pub = true;
            },
            .p521 => {
                const scalar: *const [66]u8 = @ptrCast(&secret_buf);
                var key = crypto.p521.privateKeyFromSecret(scalar) catch {
                    err.print("scute key-encode: invalid p521 secret scalar\n", .{});
                    return 2;
                };
                defer crypto.p521.freeKey(&key);
                const derived = crypto.p521.rawPublicKeyFromPrivate(&key) catch {
                    err.print("scute key-encode: invalid p521 secret scalar\n", .{});
                    return 2;
                };
                pub_buf[0..133].* = derived;
                pub_len = 133;
                have_pub = true;
            },
            .ed25519 => {
                const seed: *const [32]u8 = @ptrCast(&secret_buf);
                var key = try crypto.sign.privateKeyFromEd25519Seed(seed);
                defer crypto.sign.freeKey(&key);
                const derived = try crypto.sign.ed25519RawPublicKeyFromPrivate(&key);
                pub_buf[0..32].* = derived;
                pub_len = 32;
                have_pub = true;
            },
        }
    }

    var priv_out: [crypto.key_encode.max_pkcs8_pem_len]u8 = undefined;
    defer std.crypto.secureZero(u8, &priv_out);
    var priv_bytes: []const u8 = &.{};
    if (have_secret) {
        priv_bytes = switch (chosen) {
            .p256 => blk: {
                const scalar: *const [32]u8 = @ptrCast(&secret_buf);
                break :blk if (der)
                    try crypto.key_encode.p256Pkcs8Der(scalar, &priv_out)
                else
                    try crypto.key_encode.p256Pkcs8Pem(scalar, &priv_out);
            },
            .p384 => blk: {
                const scalar: *const [48]u8 = @ptrCast(&secret_buf);
                break :blk if (der)
                    try crypto.key_encode.p384Pkcs8Der(scalar, &priv_out)
                else
                    try crypto.key_encode.p384Pkcs8Pem(scalar, &priv_out);
            },
            .p521 => blk: {
                const scalar: *const [66]u8 = @ptrCast(&secret_buf);
                break :blk if (der)
                    try crypto.key_encode.p521Pkcs8Der(scalar, &priv_out)
                else
                    try crypto.key_encode.p521Pkcs8Pem(scalar, &priv_out);
            },
            .ed25519 => blk: {
                const seed: *const [32]u8 = @ptrCast(&secret_buf);
                break :blk if (der)
                    try crypto.key_encode.ed25519Pkcs8Der(seed, &priv_out)
                else
                    try crypto.key_encode.ed25519Pkcs8Pem(seed, &priv_out);
            },
        };
    }

    var pub_out: [crypto.key_encode.max_spki_pem_len]u8 = undefined;
    var pub_bytes: []const u8 = &.{};
    if (have_pub) {
        pub_bytes = switch (chosen) {
            .p256 => blk: {
                const pub_key: *const [65]u8 = @ptrCast(&pub_buf);
                break :blk if (der)
                    try crypto.key_encode.p256SpkiDer(pub_key, &pub_out)
                else
                    try crypto.key_encode.p256SpkiPem(pub_key, &pub_out);
            },
            .p384 => blk: {
                const pub_key: *const [97]u8 = @ptrCast(&pub_buf);
                break :blk if (der)
                    try crypto.key_encode.p384SpkiDer(pub_key, &pub_out)
                else
                    try crypto.key_encode.p384SpkiPem(pub_key, &pub_out);
            },
            .p521 => blk: {
                const pub_key: *const [133]u8 = @ptrCast(&pub_buf);
                break :blk if (der)
                    try crypto.key_encode.p521SpkiDer(pub_key, &pub_out)
                else
                    try crypto.key_encode.p521SpkiPem(pub_key, &pub_out);
            },
            .ed25519 => blk: {
                const pub_key: *const [32]u8 = @ptrCast(&pub_buf);
                break :blk if (der)
                    try crypto.key_encode.ed25519SpkiDer(pub_key, &pub_out)
                else
                    try crypto.key_encode.ed25519SpkiPem(pub_key, &pub_out);
            },
        };
    }

    if (prefix) |p| {
        var path_buf: [512]u8 = undefined;
        if (have_secret) {
            const sec_path = try mem.print(&path_buf, "{s}.key", .{p});
            try files.writeSecret(io, sec_path, priv_bytes, force);
        }
        if (have_pub) {
            const pub_path = try mem.print(&path_buf, "{s}.pub", .{p});
            try Io.Dir.cwd().writeFile(io, .{ .sub_path = pub_path, .data = pub_bytes });
        }
        out.print("wrote {s} files ({s})\n", .{ p, if (der) "DER" else "PEM" });
        return 0;
    }

    if (have_secret) try writeOutput(io, null, priv_bytes);
    if (have_pub) try writeOutput(io, null, pub_bytes);
    return 0;
}

fn cmdKeyInspect(gpa: Allocator, io: Io, args: *cli.Args) !u8 {
    var key_pem_path: ?[]const u8 = null;
    var key_der_path: ?[]const u8 = null;
    var pub_pem_path: ?[]const u8 = null;
    var pub_der_path: ?[]const u8 = null;
    var pass: ?[]const u8 = null;
    var pass_file: ?[]const u8 = null;
    var cert_der_path: ?[]const u8 = null;
    var show_raw = false;

    while (args.next()) |tok| switch (tok) {
        .positional => |p| {
            if (key_pem_path != null) return 2;
            key_pem_path = p;
        },
        .option => |opt| {
            if (opt.isSwitch("help", 'h')) {
                out.writeAll(
                    \\usage: scute key-inspect (--key-pem <file> | --key-der <file> |
                    \\                          --pub-pem <file> | --pub-der <file>)
                    \\                          [--pass <pw> | --pass-file <file>]
                    \\                          [--cert <der-file>] [--raw]
                    \\
                    \\--pass-file strips one trailing newline from the file.
                    \\
                );
                return 0;
            } else if (opt.is("key-pem", 'k')) {
                key_pem_path = args.takeValue(opt) orelse return 2;
            } else if (opt.is("key-der", null)) {
                key_der_path = args.takeValue(opt) orelse return 2;
            } else if (opt.is("pub-pem", null)) {
                pub_pem_path = args.takeValue(opt) orelse return 2;
            } else if (opt.is("pub-der", null)) {
                pub_der_path = args.takeValue(opt) orelse return 2;
            } else if (opt.is("pass", null)) {
                pass = args.takeValue(opt) orelse return 2;
            } else if (opt.is("pass-file", null)) {
                pass_file = args.takeValue(opt) orelse return 2;
            } else if (opt.is("cert", 'c')) {
                cert_der_path = args.takeValue(opt) orelse return 2;
            } else if (opt.isSwitch("raw", null)) {
                show_raw = true;
            } else {
                err.print("scute key-inspect: unknown option\n", .{});
                return 2;
            }
        },
    };

    var sources: usize = 0;
    if (key_pem_path != null) sources += 1;
    if (key_der_path != null) sources += 1;
    if (pub_pem_path != null) sources += 1;
    if (pub_der_path != null) sources += 1;
    if (sources != 1) {
        err.print(
            "scute key-inspect: exactly one of --key-pem, --key-der, --pub-pem, " ++
                "--pub-der is required\n",
            .{},
        );
        return 2;
    }
    if (pass != null and pass_file != null) {
        err.print("scute key-inspect: choose --pass or --pass-file, not both\n", .{});
        return 2;
    }
    var password: Password = .{};
    defer password.deinit(gpa);
    if (key_pem_path != null) password = try resolvePassword(gpa, io, pass, pass_file);

    if (key_pem_path != null or key_der_path != null) {
        var pem_buf: ?[]u8 = null;
        defer if (pem_buf) |p| {
            std.crypto.secureZero(u8, p);
            gpa.free(p);
        };
        var der_buf: ?[]u8 = null;
        defer if (der_buf) |d| {
            std.crypto.secureZero(u8, d);
            gpa.free(d);
        };

        var key = if (key_pem_path) |pem_path| blk: {
            const pem = try Io.Dir.cwd().readFileAlloc(io, pem_path, gpa, .limited(max_pem_bytes));
            pem_buf = pem;
            break :blk if (password.value) |pw|
                try crypto.sign.privateKeyFromPemWithPassword(pem, pw)
            else
                try crypto.sign.privateKeyFromPem(pem);
        } else blk: {
            const path = key_der_path.?;
            const der = try Io.Dir.cwd().readFileAlloc(io, path, gpa, .limited(max_pem_bytes));
            der_buf = der;
            break :blk try crypto.sign.privateKeyFromDer(der);
        };
        defer crypto.sign.freeKey(&key);

        const scheme = try crypto.sign.keyScheme(&key);
        out.writeAll("type: private\n");
        out.print("scheme: {s}\n", .{@tagName(scheme)});

        if (show_raw) {
            switch (scheme) {
                .ecdsa_p256_sha256 => {
                    const pub_raw = try crypto.p256.rawPublicKeyFromPrivate(&key);
                    out.writeAll("public: ");
                    writeHex(&pub_raw);
                    out.writeByte('\n');
                },
                .ecdsa_p384_sha384 => {
                    const pub_raw = try crypto.p384.rawPublicKeyFromPrivate(&key);
                    out.writeAll("public: ");
                    writeHex(&pub_raw);
                    out.writeByte('\n');
                },
                .ecdsa_p521_sha512 => {
                    const pub_raw = try crypto.p521.rawPublicKeyFromPrivate(&key);
                    out.writeAll("public: ");
                    writeHex(&pub_raw);
                    out.writeByte('\n');
                },
                .ed25519 => {
                    const pub_raw = try crypto.sign.ed25519RawPublicKeyFromPrivate(&key);
                    out.writeAll("public: ");
                    writeHex(&pub_raw);
                    out.writeByte('\n');
                },
                else => {
                    err.print("scute key-inspect: --raw is not available for RSA keys\n", .{});
                    return 1;
                },
            }
        }

        if (cert_der_path) |cpath| {
            const cert_der = try Io.Dir.cwd().readFileAlloc(
                io,
                cpath,
                gpa,
                .limited(max_pem_bytes),
            );
            defer gpa.free(cert_der);
            const matches = try crypto.sign.privateKeyPairsWithCertificate(&key, cert_der);
            out.print("cert_match: {}\n", .{matches});
            if (!matches) return 1;
        }
        return 0;
    }

    if (cert_der_path != null) {
        err.print("scute key-inspect: --cert match requires a private key\n", .{});
        return 2;
    }

    var pem_buf: ?[]u8 = null;
    defer if (pem_buf) |p| {
        std.crypto.secureZero(u8, p);
        gpa.free(p);
    };
    var der_buf: ?[]u8 = null;
    defer if (der_buf) |d| gpa.free(d);

    var key = if (pub_pem_path) |pem_path| blk: {
        const pem = try Io.Dir.cwd().readFileAlloc(io, pem_path, gpa, .limited(max_pem_bytes));
        pem_buf = pem;
        break :blk try crypto.sign.publicKeyFromPem(pem);
    } else blk: {
        const p = try Io.Dir.cwd().readFileAlloc(io, pub_der_path.?, gpa, .limited(max_pem_bytes));
        der_buf = p;
        break :blk try crypto.sign.publicKeyFromSpkiDer(p);
    };
    defer crypto.sign.freeKey(&key);
    const scheme = try crypto.sign.keyScheme(&key);
    out.writeAll("type: public\n");
    out.print("scheme: {s}\n", .{@tagName(scheme)});

    if (show_raw) {
        switch (key) {
            .rsa_public => {
                err.print("scute key-inspect: --raw is not available for RSA keys\n", .{});
                return 1;
            },
            .p256_public => |public| {
                out.writeAll("public: ");
                writeHex(&public);
                out.writeByte('\n');
            },
            .p384_public => |public| {
                out.writeAll("public: ");
                writeHex(&public);
                out.writeByte('\n');
            },
            .p521_public => |public| {
                out.writeAll("public: ");
                writeHex(&public);
                out.writeByte('\n');
            },
            .ed25519_public => |public| {
                out.writeAll("public: ");
                writeHex(&public);
                out.writeByte('\n');
            },
            else => {
                err.print("scute key-inspect: --raw is not available for this key\n", .{});
                return 1;
            },
        }
    }
    return 0;
}

fn cmdKem(gpa: Allocator, io: Io, args: *cli.Args) !u8 {
    var set: crypto.ParameterSet = .mlkem768;
    var mode: enum { roundtrip, keygen, encap, decap } = .roundtrip;
    var pub_hex: ?[]const u8 = null;
    var pub_file: ?[]const u8 = null;
    var secret_hex: ?[]const u8 = null;
    var secret_file: ?[]const u8 = null;
    var ct_hex: ?[]const u8 = null;
    var ct_file: ?[]const u8 = null;
    var seed_hex: ?[]const u8 = null;
    var seed_file: ?[]const u8 = null;
    var prefix: ?[]const u8 = null;
    var force = false;

    while (args.next()) |tok| switch (tok) {
        .positional => |p| {
            if (mem.eql(u8, p, "roundtrip")) {
                mode = .roundtrip;
            } else if (mem.eql(u8, p, "keygen")) {
                mode = .keygen;
            } else if (mem.eql(u8, p, "encap")) {
                mode = .encap;
            } else if (mem.eql(u8, p, "decap")) {
                mode = .decap;
            } else return 2;
        },
        .option => |opt| {
            if (opt.isSwitch("help", 'h')) {
                out.writeAll(
                    \\usage: scute kem [--alg ml-kem-768|ml-kem-1024]
                    \\                 (roundtrip |
                    \\                  keygen [--seed <hex> | --seed-file <file>]
                    \\                         [--out <prefix>] [--force] |
                    \\                  encap (--pub <hex> | --pub-file <file>) |
                    \\                  decap (--secret <128-hex> | --secret-file <file>)
                    \\                        (--ct <hex> | --ct-file <file>))
                    \\
                );
                return 0;
            } else if (opt.is("alg", 'a')) {
                const raw = args.takeValue(opt) orelse return 2;
                if (mem.eql(u8, raw, "ml-kem-768")) {
                    set = .mlkem768;
                } else if (mem.eql(u8, raw, "ml-kem-1024")) {
                    set = .mlkem1024;
                } else return 2;
            } else if (opt.is("pub", 'p')) {
                pub_hex = args.takeValue(opt) orelse return 2;
            } else if (opt.is("pub-file", null)) {
                pub_file = args.takeValue(opt) orelse return 2;
            } else if (opt.is("secret", 'k')) {
                secret_hex = args.takeValue(opt) orelse return 2;
            } else if (opt.is("secret-file", null)) {
                secret_file = args.takeValue(opt) orelse return 2;
            } else if (opt.is("ct", 'c')) {
                ct_hex = args.takeValue(opt) orelse return 2;
            } else if (opt.is("ct-file", null)) {
                ct_file = args.takeValue(opt) orelse return 2;
            } else if (opt.is("seed", null)) {
                seed_hex = args.takeValue(opt) orelse return 2;
            } else if (opt.is("seed-file", null)) {
                seed_file = args.takeValue(opt) orelse return 2;
            } else if (opt.is("out", 'o')) {
                prefix = args.takeValue(opt) orelse return 2;
            } else if (opt.isSwitch("force", null)) {
                force = true;
            } else {
                err.print("scute kem: unknown option\n", .{});
                return 2;
            }
        },
    };

    if (!crypto.supportsParameterSet(set)) {
        err.print(
            "scute kem: {s} not supported on {s}\n",
            .{ @tagName(set), @tagName(crypto.active) },
        );
        return 1;
    }

    switch (mode) {
        .roundtrip => {
            var key = try crypto.kem.kemKeygen(set);
            defer crypto.kem.freeKey(&key);
            var pub_buf: crypto.kem.PublicKeyBuffer = undefined;
            const pub_bytes = try crypto.kem.kemPublic(&key, &pub_buf);
            var peer = try crypto.kem.kemLoadPublic(set, pub_bytes);
            defer crypto.kem.freeKey(&peer);

            var ct_buf: crypto.kem.CiphertextBuffer = undefined;
            var ss_enc: crypto.kem.SharedSecret = undefined;
            defer std.crypto.secureZero(u8, &ss_enc);
            const enc = try crypto.kem.kemEncapsulate(set, &peer, &ct_buf, &ss_enc);

            var ss_dec: crypto.kem.SharedSecret = undefined;
            defer std.crypto.secureZero(u8, &ss_dec);
            _ = try crypto.kem.kemDecapsulate(set, &key, enc.ciphertext, &ss_dec);

            if (stdx.ct.eq(&ss_enc, &ss_dec) == 0) return error.SharedSecretMismatch;

            out.print("alg:           {s}\n", .{@tagName(set)});
            out.print("public_bytes:  {d}\n", .{pub_bytes.len});
            out.print("cipher_bytes:  {d}\n", .{enc.ciphertext.len});
            out.writeAll("shared_secret: ");
            writeHex(&ss_dec);
            out.writeByte('\n');
        },
        .keygen => {
            var seed: crypto.kem.Seed = undefined;
            defer std.crypto.secureZero(u8, &seed);
            if (!try resolveFixedBytes(
                gpa,
                io,
                .{ .hex = seed_hex, .file = seed_file },
                &seed,
                "seed",
            )) {
                crypto.entropy.fill(&seed);
            }
            var key = try crypto.kem.kemKeyFromSeed(set, &seed);
            defer crypto.kem.freeKey(&key);
            var pub_buf: crypto.kem.PublicKeyBuffer = undefined;
            const pub_bytes = try crypto.kem.kemPublic(&key, &pub_buf);
            try emitKeypair(io, @tagName(set), &seed, pub_bytes, prefix, force);
        },
        .encap => {
            var pub_buf: crypto.kem.PublicKeyBuffer = undefined;
            const pub_len = set.publicKeyLen();
            if (!try resolveFixedBytes(
                gpa,
                io,
                .{ .hex = pub_hex, .file = pub_file },
                pub_buf[0..pub_len],
                "public key",
            )) {
                err.print("scute kem encap: --pub <hex> or --pub-file <file> is required\n", .{});
                return 2;
            }
            var peer = try crypto.kem.kemLoadPublic(set, pub_buf[0..pub_len]);
            defer crypto.kem.freeKey(&peer);

            var ct_buf: crypto.kem.CiphertextBuffer = undefined;
            var ss: crypto.kem.SharedSecret = undefined;
            defer std.crypto.secureZero(u8, &ss);
            const enc = try crypto.kem.kemEncapsulate(set, &peer, &ct_buf, &ss);
            out.writeAll("ciphertext:    ");
            writeHex(enc.ciphertext);
            out.writeAll("\nshared_secret: ");
            writeHex(enc.secret);
            out.writeByte('\n');
        },
        .decap => {
            var seed: crypto.kem.Seed = undefined;
            defer std.crypto.secureZero(u8, &seed);
            if (!try resolveFixedBytes(
                gpa,
                io,
                .{ .hex = secret_hex, .file = secret_file },
                &seed,
                "secret key",
            )) {
                err.print(
                    "scute kem decap: --secret <128-hex> or --secret-file <file> is required\n",
                    .{},
                );
                return 2;
            }
            var ct_buf: crypto.kem.CiphertextBuffer = undefined;
            const ct_len = set.ciphertextLen();
            if (!try resolveFixedBytes(
                gpa,
                io,
                .{ .hex = ct_hex, .file = ct_file },
                ct_buf[0..ct_len],
                "ciphertext",
            )) {
                err.print("scute kem decap: --ct <hex> or --ct-file <file> is required\n", .{});
                return 2;
            }
            var key = try crypto.kem.kemKeyFromSeed(set, &seed);
            defer crypto.kem.freeKey(&key);
            var ss: crypto.kem.SharedSecret = undefined;
            defer std.crypto.secureZero(u8, &ss);
            const secret = try crypto.kem.kemDecapsulate(set, &key, ct_buf[0..ct_len], &ss);
            writeHex(secret);
            out.writeByte('\n');
        },
    }
    return 0;
}

fn readInput(gpa: Allocator, io: Io, path: ?[]const u8, limit: usize) ![]u8 {
    if (path) |p| {
        return Io.Dir.cwd().readFileAlloc(io, p, gpa, .limited(limit));
    }
    var io_buf: [64 * 1024]u8 = undefined;
    defer std.crypto.secureZero(u8, &io_buf);
    var reader = Io.File.stdin().reader(io, &io_buf);
    var list: std.ArrayList(u8) = .empty;
    errdefer {
        std.crypto.secureZero(u8, list.items);
        list.deinit(gpa);
    }
    var chunk: [16 * 1024]u8 = undefined;
    defer std.crypto.secureZero(u8, &chunk);
    while (true) {
        const n = try reader.interface.readSliceShort(&chunk);
        if (n == 0) break;
        if (list.items.len + n > limit) return error.InputTooLarge;
        try list.appendSlice(gpa, chunk[0..n]);
    }
    return list.toOwnedSlice(gpa);
}

fn writeOutput(io: Io, path: ?[]const u8, data: []const u8) !void {
    if (path) |p| {
        try Io.Dir.cwd().writeFile(io, .{ .sub_path = p, .data = data });
    } else {
        out.writeAll(data);
    }
}

fn writeSecretOutput(io: Io, path: ?[]const u8, data: []const u8, force: bool) !void {
    if (path) |p| {
        try files.writeSecret(io, p, data, force);
    } else {
        out.writeAll(data);
    }
}

const hex_chars = "0123456789abcdef";

fn writeHex(bytes: []const u8) void {
    var chunk: [256]u8 = undefined;
    defer std.crypto.secureZero(u8, &chunk);
    var pos: usize = 0;
    while (pos < bytes.len) {
        const take: usize = @min(bytes.len - pos, chunk.len / 2);
        for (bytes[pos .. pos + take], 0..) |b, i| {
            chunk[i * 2] = hex_chars[b >> 4];
            chunk[i * 2 + 1] = hex_chars[b & 0x0f];
        }
        out.writeAll(chunk[0 .. take * 2]);
        pos += take;
    }
}

fn encodeHexBuf(bytes: []const u8, dst: []u8) []const u8 {
    for (bytes, 0..) |b, i| {
        dst[i * 2] = hex_chars[b >> 4];
        dst[i * 2 + 1] = hex_chars[b & 0x0f];
    }
    return dst[0 .. bytes.len * 2];
}

fn hexNibble(c: u8) !u8 {
    return switch (c) {
        '0'...'9' => c - '0',
        'a'...'f' => c - 'a' + 10,
        'A'...'F' => c - 'A' + 10,
        else => error.InvalidHex,
    };
}

fn decodeHexFixed(hex: []const u8, dst: []u8) !void {
    const trimmed = mem.trim(u8, hex, " \t\r\n");
    if (trimmed.len != dst.len * 2) return error.InvalidHexLength;
    for (dst, 0..) |*byte, i| {
        const hi = try hexNibble(trimmed[i * 2]);
        const lo = try hexNibble(trimmed[i * 2 + 1]);
        byte.* = (hi << 4) | lo;
    }
}

fn decodeHexAlloc(gpa: Allocator, hex: []const u8) ![]u8 {
    const trimmed = mem.trim(u8, hex, " \t\r\n");
    if (trimmed.len % 2 != 0) return error.InvalidHexLength;
    const dst = try gpa.alloc(u8, trimmed.len / 2);
    errdefer {
        std.crypto.secureZero(u8, dst);
        gpa.free(dst);
    }
    try decodeHexFixed(trimmed, dst);
    return dst;
}

const FixedSource = struct {
    hex: ?[]const u8 = null,
    file: ?[]const u8 = null,
    fn empty(self: FixedSource) bool {
        return self.hex == null and self.file == null;
    }
};

const Password = struct {
    value: ?[]const u8 = null,
    owned: ?[]u8 = null,

    fn deinit(self: *Password, gpa: Allocator) void {
        if (self.owned) |buf| {
            std.crypto.secureZero(u8, buf);
            gpa.free(buf);
        }
        self.* = undefined;
    }
};

fn resolvePassword(
    gpa: Allocator,
    io: Io,
    pass: ?[]const u8,
    pass_file: ?[]const u8,
) !Password {
    if (pass) |pw| return .{ .value = pw };
    const path = pass_file orelse return .{};
    const data = try Io.Dir.cwd().readFileAlloc(io, path, gpa, .limited(max_pem_bytes));
    var end = data.len;
    if (end > 0 and data[end - 1] == '\n') end -= 1;
    if (end > 0 and data[end - 1] == '\r') end -= 1;
    return .{ .value = data[0..end], .owned = data };
}

fn isHexText(s: []const u8) bool {
    if (s.len == 0 or s.len % 2 != 0) return false;
    for (s) |c| _ = hexNibble(c) catch return false;
    return true;
}

/// Load a fixed-size value from hex or from a file that contains either the
/// raw bytes or a hex text line. Returns false when neither source is set.
fn resolveFixedBytes(
    gpa: Allocator,
    io: Io,
    source: FixedSource,
    dst: []u8,
    what: []const u8,
) !bool {
    if (source.hex) |hex| {
        try decodeHexFixed(hex, dst);
        return true;
    }
    const path = source.file orelse return false;
    const data = try Io.Dir.cwd().readFileAlloc(io, path, gpa, .limited(max_pem_bytes));
    defer {
        std.crypto.secureZero(u8, data);
        gpa.free(data);
    }
    const trimmed = mem.trim(u8, data, " \t\r\n");
    if (trimmed.len == dst.len * 2 and isHexText(trimmed)) {
        try decodeHexFixed(trimmed, dst);
        return true;
    }
    if (data.len == dst.len) {
        @memcpy(dst, data);
        return true;
    }
    err.print(
        "scute: {s} file '{s}' must be {d} raw bytes or {d} hex characters\n",
        .{ what, path, dst.len, dst.len * 2 },
    );
    return error.InvalidInput;
}

fn resolveBytesAlloc(
    gpa: Allocator,
    io: Io,
    source: FixedSource,
    what: []const u8,
) !?[]u8 {
    if (source.hex) |hex| {
        const bytes = try decodeHexAlloc(gpa, hex);
        return bytes;
    }
    const path = source.file orelse return null;
    const data = try Io.Dir.cwd().readFileAlloc(io, path, gpa, .limited(max_pem_bytes));
    const trimmed = mem.trim(u8, data, " \t\r\n");
    if (trimmed.len > 0 and isHexText(trimmed)) {
        defer {
            std.crypto.secureZero(u8, data);
            gpa.free(data);
        }
        const decoded = try gpa.alloc(u8, trimmed.len / 2);
        errdefer {
            std.crypto.secureZero(u8, decoded);
            gpa.free(decoded);
        }
        try decodeHexFixed(trimmed, decoded);
        return decoded;
    }
    if (data.len == 0) {
        gpa.free(data);
        err.print("scute: {s} file '{s}' is empty\n", .{ what, path });
        return error.InvalidInput;
    }
    return data;
}
