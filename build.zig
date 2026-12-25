const std = @import("std");
const Build = std.Build;

const crypto_libs = @import("src/build/crypto_libs.zig");
const translate_c = @import("src/build/translate_c.zig");

const CryptoBackend = enum { auto, native, openssl, @"aws-lc", boringssl };

const aarch64_asm = [_][]const u8{
    "src/asm/aes_gcm_armv8.S",
    "src/asm/aes_gcm_armv8_unroll8_openssl.S",
    "src/asm/sha512_armv8.S",
    "src/asm/keccak1600_armv8.S",
    "src/asm/p256_nistz_armv8.S",
    "src/asm/x25519_s2n_bignum_armv8.S",
    "src/asm/x25519_s2n_bignum_armv8_alt.S",
    "src/asm/x25519_s2n_bignum_armv8_base.S",
    "src/asm/x25519_s2n_bignum_armv8_base_alt.S",
};

const x86_64_asm = [_][]const u8{
    "src/asm/p256_nistz_x86_64.S",
    "src/asm/x25519_s2n_bignum_x86_64.S",
    "src/asm/x25519_s2n_bignum_x86_64_alt.S",
    "src/asm/x25519_s2n_bignum_x86_64_base.S",
    "src/asm/x25519_s2n_bignum_x86_64_base_alt.S",
    "src/asm/sha256_x86_64.S",
    "src/asm/keccak1600_x86_64.S",
    "src/asm/keccak1600_avx2_x86_64.S",
    "src/asm/sha512_x86_64.S",
    "src/asm/aes_gcm_x86_64.S",
    "src/asm/aes_gcm_x86_64_sse_openssl.S",
    "src/asm/aes_gcm_x86_64_avx512_openssl.S",
    "src/asm/chacha20_poly1305_x86_64.S",
    "src/asm/chacha20_avx512_x86_64.S",
    "src/asm/poly1305_avx512_x86_64.S",
    "src/asm/poly1305_ifma_avx512_x86_64.S",
};

const ModuleWiring = struct {
    target: Build.ResolvedTarget,
    build_options: *Build.Step.Options,
    stdx_mod: *Build.Module,
    arch_mod: *Build.Module,
    include_native_asm: bool,
    include_boringssl_abi: bool,
    crypto_lib: ?[]const u8,
    openssl_c: ?*Build.Module,
};

fn addFastpSources(b: *Build, mod: *Build.Module, target: Build.ResolvedTarget) void {
    const aarch64 = target.result.cpu.arch == .aarch64 and
        (target.result.os.tag == .linux or target.result.os.tag == .macos);
    const x86_64_linux = target.result.cpu.arch == .x86_64 and
        target.result.os.tag == .linux;
    if (!aarch64 and !x86_64_linux) return;
    if (aarch64) mod.addAssemblyFile(b.path("src/asm/fastp_aarch64.S"));
    if (x86_64_linux) mod.addAssemblyFile(b.path("src/asm/fastp_x86_64.S"));
    mod.addIncludePath(b.path("src/fastp"));
    mod.addCSourceFiles(.{
        .files = &.{
            "src/fastp/avx2.c",
            "src/fastp/comb.c",
            "src/fastp/curve.c",
            "src/fastp/formulas.c",
            "src/fastp/ifma.c",
            "src/fastp/layouts.c",
            "src/fastp/machine.c",
            "src/fastp/modulus.c",
            "src/fastp/neon.c",
            "src/fastp/p384.c",
            "src/fastp/p521.c",
            "src/fastp/windows.c",
        },
        .flags = &.{
            "-std=c99",
            "-O2",
            "-fno-lto",
            "-fno-jump-tables",
            "-fno-stack-protector",
            "-fstack-clash-protection",
            "-fvisibility=hidden",
            "-U_FORTIFY_SOURCE",
            "-D_FORTIFY_SOURCE=0",
            "-fno-sanitize-coverage=" ++
                "trace-cmp,trace-pc-guard,8bit-counters,pc-table,inline-8bit-counters",
        },
    });
}

fn addFastpqSources(b: *Build, mod: *Build.Module, target: Build.ResolvedTarget) void {
    const aarch64 = target.result.cpu.arch == .aarch64 and
        (target.result.os.tag == .linux or target.result.os.tag == .macos);
    const x86_64_linux = target.result.cpu.arch == .x86_64 and
        target.result.os.tag == .linux;
    if (!aarch64 and !x86_64_linux) return;

    mod.addIncludePath(b.path("src/fastpq"));
    const common_flags = [_][]const u8{
        "-std=c11",
        "-O2",
        "-fno-lto",
        "-fwrapv",
        "-fno-stack-protector",
        "-fvisibility=hidden",
        "-fstack-clash-protection",
        // Zig still allocates x18 despite -reserve-x18; keep the upstream flag
        // for toolchains that honor it and track the portable-target gap in
        // PRODUCTION_READINESS.
        "-U_FORTIFY_SOURCE",
        "-D_FORTIFY_SOURCE=0",
        "-fno-sanitize-coverage=" ++
            "trace-cmp,trace-pc-guard,8bit-counters,pc-table,inline-8bit-counters",
    };
    const arm_flags = [_][]const u8{"-ffixed-x18"};
    mod.addCSourceFiles(.{
        .files = &.{
            "src/fastpq/api.c",
            "src/fastpq/dsa_portable.c",
            "src/fastpq/dsa_sample_portable.c",
            "src/fastpq/fastpq_bridge.c",
            "src/fastpq/keccak_portable.c",
            "src/fastpq/kem_portable.c",
            "src/fastpq/sha3.c",
            "src/fastpq/target_apple.c",
            "src/fastpq/target_neon.c",
            "src/fastpq/target_portable.c",
            "src/fastpq/target_sha3.c",
            "src/fastpq/target_v2.c",
        },
        .flags = if (aarch64) &(common_flags ++ arm_flags) else &common_flags,
    });

    const x86_asm = [_][]const u8{
        "src/asm/fastpq_x86_64_dsa_avx2.S",
        "src/asm/fastpq_x86_64_dsa_avx512.S",
        "src/asm/fastpq_x86_64_dsa_avx512y.S",
        "src/asm/fastpq_x86_64_edge_avx512.S",
        "src/asm/fastpq_x86_64_edge_x86.S",
        "src/asm/fastpq_x86_64_keccak_avx2.S",
        "src/asm/fastpq_x86_64_keccak_avx512.S",
        "src/asm/fastpq_x86_64_keccak_avx512y.S",
        "src/asm/fastpq_x86_64_keccak_zen.S",
        "src/asm/fastpq_x86_64_kem_avx2.S",
        "src/asm/fastpq_x86_64_kem_avx512.S",
        "src/asm/fastpq_x86_64_kem_avx512y.S",
        "src/asm/fastpq_x86_64_target_avx2.S",
        "src/asm/fastpq_x86_64_target_avx512.S",
        "src/asm/fastpq_x86_64_target_avx512y.S",
        "src/asm/fastpq_x86_64_target_zen.S",
    };
    const arm_asm = [_][]const u8{
        "src/asm/fastpq_aarch64_dsa_neon.S",
        "src/asm/fastpq_aarch64_dsa_sample_neon.S",
        "src/asm/fastpq_aarch64_dsa_wide.S",
        "src/asm/fastpq_aarch64_dsa_windows.S",
        "src/asm/fastpq_aarch64_edge_a64.S",
        "src/asm/fastpq_aarch64_keccak_apple.S",
        "src/asm/fastpq_aarch64_keccak_neon.S",
        "src/asm/fastpq_aarch64_keccak_sha3.S",
        "src/asm/fastpq_aarch64_keccak_v2.S",
        "src/asm/fastpq_aarch64_kem_neon.S",
    };
    for (if (x86_64_linux) &x86_asm else &arm_asm) |path| {
        mod.addAssemblyFile(b.path(path));
    }
}

fn addNativeAssembly(b: *Build, mod: *Build.Module, target: Build.ResolvedTarget) void {
    const aarch64_asm_os = target.result.os.tag == .linux or target.result.os.tag == .macos;
    const aarch64_supported = target.result.cpu.arch == .aarch64 and aarch64_asm_os;
    const x86_64_linux = target.result.cpu.arch == .x86_64 and target.result.os.tag == .linux;
    if (aarch64_supported) {
        for (aarch64_asm) |path| mod.addAssemblyFile(b.path(path));
        if (std.Target.aarch64.featureSetHas(target.result.cpu.features, .neon)) {
            mod.addAssemblyFile(b.path("src/asm/chacha20_poly1305_armv8.S"));
            mod.addAssemblyFile(b.path("src/asm/chacha20_armv8_openssl.S"));
            mod.addAssemblyFile(b.path("src/asm/chacha20_sve2_armv8_openssl.S"));
            mod.addAssemblyFile(b.path("src/asm/poly1305_armv8_openssl.S"));
        }
    }
    if (x86_64_linux) {
        for (x86_64_asm) |path| mod.addAssemblyFile(b.path(path));
    }
    addFastpqSources(b, mod, target);
}

fn wireModule(b: *Build, mod: *Build.Module, wiring: ModuleWiring) void {
    mod.addOptions("build_options", wiring.build_options);
    mod.addImport("stdx", wiring.stdx_mod);
    mod.addImport("arch", wiring.arch_mod);
    if (wiring.include_native_asm) addNativeAssembly(b, mod, wiring.target);
    addFastpSources(b, mod, wiring.target);
    if (wiring.crypto_lib) |lib| {
        mod.link_libc = true;
        mod.linkSystemLibrary(lib, .{});
    }
    if (wiring.include_boringssl_abi) {
        mod.addCSourceFile(.{
            .file = b.path("src/boringssl_abi.c"),
            .flags = &.{"-std=c11"},
        });
    }
    if (wiring.openssl_c) |c_mod| mod.addImport("openssl_c", c_mod);
}

pub fn build(b: *Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const crypto_backend = b.option(
        CryptoBackend,
        "crypto",
        "Crypto backend: native (default), auto, openssl, aws-lc, or boringssl; " ++
            "auto detects the libcrypto headers",
    ) orelse .native;
    const native_crypto = crypto_backend == .native;
    const boringssl_abi = crypto_backend == .@"aws-lc" or crypto_backend == .boringssl;
    const approved_only = b.option(
        bool,
        "crypto-approved-only",
        "Negotiate only approved algorithms: AES-GCM cipher suites, P-256, " ++
            "P-384, and P-521 groups, and the corresponding signature schemes. This is an " ++
            "algorithm policy, not a FIPS 140-3 validation claim.",
    ) orelse false;

    const build_options = b.addOptions();
    build_options.addOption(CryptoBackend, "crypto", crypto_backend);
    build_options.addOption(bool, "crypto_approved_only", approved_only);

    const libs_backend: crypto_libs.Backend = switch (crypto_backend) {
        .auto => .auto,
        .native => .auto, // unused: native links no libcrypto.
        .openssl => .openssl,
        .@"aws-lc" => .@"aws-lc",
        .boringssl => .boringssl,
    };
    const crypto_lib: ?[]const u8 = if (native_crypto)
        null
    else
        crypto_libs.resolveFor(b, libs_backend);

    const openssl_c: ?*Build.Module = if (crypto_lib) |lib|
        translate_c.addOpenSslModule(b, .{
            .target = target,
            .optimize = optimize,
            .crypto_lib = lib,
        })
    else
        null;

    const stdx_dep = b.dependency("stdx", .{ .target = target, .optimize = optimize });
    const stdx_mod = stdx_dep.module("stdx");
    const arch_mod = b.dependency(
        "arch",
        .{ .target = target, .optimize = optimize },
    ).module("arch");

    const mod = b.addModule("crypto", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
    });
    wireModule(b, mod, .{
        .target = target,
        .build_options = build_options,
        .stdx_mod = stdx_mod,
        .arch_mod = arch_mod,
        .include_native_asm = native_crypto,
        .include_boringssl_abi = boringssl_abi,
        .crypto_lib = crypto_lib,
        .openssl_c = openssl_c,
    });

    if (b.pkg_hash.len != 0) return;

    // testingx supplies the plain-text test runner and the bench engine. It
    // stays lazy so a consumer never fetches it; the first configure pass
    // returns null and the build runner fetches the package and reruns.
    const testingx_dep = b.dependencyLazy("testingx", .{ .target = target }) catch null;
    const test_runner: ?Build.Step.Compile.TestRunner = if (testingx_dep) |dep|
        .{ .path = dep.path("src/runner.zig"), .mode = .simple }
    else
        null;

    const test_mod = b.createModule(.{
        .root_source_file = b.path("src/test.zig"),
        .target = target,
        .optimize = optimize,
    });
    // Native differential tests run in every backend lane.
    wireModule(b, test_mod, .{
        .target = target,
        .build_options = build_options,
        .stdx_mod = stdx_mod,
        .arch_mod = arch_mod,
        .include_native_asm = true,
        .include_boringssl_abi = boringssl_abi,
        .crypto_lib = crypto_lib,
        .openssl_c = openssl_c,
    });

    const fixtures_mod = b.createModule(.{
        .root_source_file = b.path("src/fixtures.zig"),
        .target = target,
        .optimize = optimize,
    });
    if (testingx_dep) |dep| fixtures_mod.addImport("testingx", dep.module("testingx"));
    test_mod.addImport("fixtures", fixtures_mod);

    // The scrub regression tests need stack-switching shims around the
    // AVX-512 GCM and stitched ChaCha20-Poly1305 kernels. They are test-only,
    // so production builds never link them.
    if (target.result.cpu.arch == .x86_64 and target.result.os.tag == .linux) {
        test_mod.addAssemblyFile(b.path("src/asm/aes_gcm_scrub_probe_x86_64.S"));
        test_mod.addAssemblyFile(b.path("src/asm/chacha20_poly1305_scrub_probe_x86_64.S"));
    }

    const test_step = b.step("test", "Run provider tests");
    const unit_tests = b.addTest(.{
        .root_module = test_mod,
        .test_runner = test_runner,
    });
    const run_unit_tests = b.addRunArtifact(unit_tests);
    run_unit_tests.addPassthruArgs();
    test_step.dependOn(&run_unit_tests.step);

    // The guide's examples are real programs against the public module,
    // tested with everything else so a guide page cannot show code that does
    // not build.
    const examples_mod = b.createModule(.{
        .root_source_file = b.path("docs/examples/root.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{.{ .name = "crypto", .module = mod }},
    });
    const example_tests = b.addTest(.{
        .root_module = examples_mod,
        .test_runner = test_runner,
    });
    const run_example_tests = b.addRunArtifact(example_tests);
    test_step.dependOn(&run_example_tests.step);

    // Fuzzing uses the built-in runner: testingx's main rejects fuzz mode.
    const fuzz_tests = b.addTest(.{ .root_module = test_mod });
    const run_fuzz_tests = b.addRunArtifact(fuzz_tests);
    run_fuzz_tests.has_side_effects = true;
    b.step("fuzz", "Fuzz the native key loaders (built-in runner)").dependOn(&run_fuzz_tests.step);

    // Constant-time checks under Valgrind memcheck. `classify` marks secret
    // bytes undefined, so a branch on one, or a memory access indexed by one,
    // fails the run. Linux only: Valgrind is not available on macOS.
    const memcheck_step = b.step(
        "memcheck",
        "Run constant-time tests under Valgrind memcheck (Linux only)",
    );
    if (b.graph.host.result.os.tag == .linux) {
        var host_query = b.graph.host.query;
        host_query.cpu_model = .baseline;
        const memcheck_target = b.resolveTargetQuery(host_query);
        const memcheck_options = b.addOptions();
        memcheck_options.addOption(CryptoBackend, "crypto", .native);
        memcheck_options.addOption(bool, "crypto_approved_only", false);
        const memcheck_stdx = b.createModule(.{
            .root_source_file = stdx_dep.path("src/root.zig"),
            .target = memcheck_target,
            .optimize = .fast,
            .valgrind = true,
        });
        const memcheck_arch = b.dependency("arch", .{
            .target = memcheck_target,
            .optimize = .fast,
        }).module("arch");
        const memcheck_mod = b.createModule(.{
            .root_source_file = b.path("src/ct_memcheck_tests.zig"),
            .target = memcheck_target,
            .optimize = .fast,
            .valgrind = true,
        });
        wireModule(b, memcheck_mod, .{
            .target = memcheck_target,
            .build_options = memcheck_options,
            .stdx_mod = memcheck_stdx,
            .arch_mod = memcheck_arch,
            .include_native_asm = true,
            .include_boringssl_abi = false,
            .crypto_lib = null,
            .openssl_c = null,
        });
        const memcheck_fixtures = b.createModule(.{
            .root_source_file = b.path("src/fixtures.zig"),
            .target = memcheck_target,
            .optimize = .fast,
        });
        if (testingx_dep) |dep| memcheck_fixtures.addImport("testingx", dep.module("testingx"));
        memcheck_mod.addImport("fixtures", memcheck_fixtures);
        const ct_tests = b.addTest(.{
            .root_module = memcheck_mod,
            .filters = &.{"ct memcheck:"},
            .use_llvm = true,
        });
        const run_memcheck = b.addSystemCommand(&.{
            "valgrind",
            "--error-exitcode=1",
            "--leak-check=full",
            "--errors-for-leak-kinds=definite",
        });
        run_memcheck.addPrefixedFileArg("--suppressions=", b.path("src/valgrind.supp"));
        run_memcheck.addFileArg(ct_tests.getEmittedBin());
        run_memcheck.has_side_effects = true;
        memcheck_step.dependOn(&run_memcheck.step);
    } else {
        const skip = b.addSystemCommand(&.{
            "sh",
            "-c",
            "echo 'memcheck: Linux only' >&2; exit 1",
        });
        memcheck_step.dependOn(&skip.step);
    }

    if (b.lazyImport(@This(), "testingx")) |testingx| {
        const testingx_dependency = testingx_dep orelse unreachable;
        // The bench suite gets its own fast-mode module. The exported module
        // follows -Doptimize, so reusing it would measure a debug build.
        const bench_openssl_c: ?*Build.Module = if (crypto_lib) |lib|
            translate_c.addOpenSslModule(b, .{
                .target = target,
                .optimize = .fast,
                .crypto_lib = lib,
            })
        else
            null;
        const bench_stdx = b.dependency("stdx", .{
            .target = target,
            .optimize = .fast,
        }).module("stdx");
        const bench_arch = b.dependency("arch", .{
            .target = target,
            .optimize = .fast,
        }).module("arch");
        const bench_mod = b.createModule(.{
            .root_source_file = b.path("src/root.zig"),
            .target = target,
            .optimize = .fast,
        });
        wireModule(b, bench_mod, .{
            .target = target,
            .build_options = build_options,
            .stdx_mod = bench_stdx,
            .arch_mod = bench_arch,
            .include_native_asm = native_crypto,
            .include_boringssl_abi = boringssl_abi,
            .crypto_lib = crypto_lib,
            .openssl_c = bench_openssl_c,
        });

        const run_bench = testingx.addBench(b, .{
            .module = testingx_dependency.module("testingx"),
            .root_source_file = b.path("src/bench.zig"),
            .imports = &.{.{ .name = "crypto", .module = bench_mod }},
            .target = target,
        });
        run_bench.addPassthruArgs();
        b.step("bench", "Run crypto benchmarks").dependOn(&run_bench.step);
    }

    // `scute` is the native command-line tool. It always links the native
    // backend, independent of -Dcrypto, and requires no libc or libcrypto on
    // Linux. Lazy `cli` keeps it out of every library consumer's fetch graph.
    if (b.dependencyLazy("cli", .{ .target = target, .optimize = optimize }) catch null) |cli_dep| {
        const scute_options = b.addOptions();
        scute_options.addOption(CryptoBackend, "crypto", .native);
        scute_options.addOption(bool, "crypto_approved_only", false);
        const scute_crypto_mod = b.createModule(.{
            .root_source_file = b.path("src/root.zig"),
            .target = target,
            .optimize = optimize,
        });
        wireModule(b, scute_crypto_mod, .{
            .target = target,
            .build_options = scute_options,
            .stdx_mod = stdx_mod,
            .arch_mod = arch_mod,
            .include_native_asm = true,
            .include_boringssl_abi = false,
            .crypto_lib = null,
            .openssl_c = null,
        });
        const scute_mod = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .strip = optimize != .debug,
            .link_libc = false,
            .imports = &.{
                .{ .name = "crypto", .module = scute_crypto_mod },
                .{ .name = "stdx", .module = stdx_mod },
                .{ .name = "cli", .module = cli_dep.module("cli") },
            },
        });
        const scute = b.addExecutable(.{
            .name = "scute",
            .root_module = scute_mod,
        });
        b.installArtifact(scute);

        const run_scute = b.addRunArtifact(scute);
        run_scute.addPassthruArgs();
        run_scute.step.dependOn(b.getInstallStep());
        b.step("run", "Run the scute command-line tool").dependOn(&run_scute.step);
    }
}
