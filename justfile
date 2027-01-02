# crypto: Crypto primitives for Zig with a native or libcrypto backend behind one interface. `just --list` shows the recipes.
# AGENTS.md holds the working conventions.

[private]
default:
    @just --list

[doc("Unit tests on the default native backend")]
[group("test")]
test: test-native

[doc("Native backend, no headers or library")]
[group("test")]
test-native:
    zig build test -Dcrypto=native --summary all

[doc("Print the CPU model and flags, for CI diagnostics")]
[group("test")]
cpu:
    @if command -v lscpu >/dev/null 2>&1; then lscpu | grep -E "Model name|Flags"; fi

[doc("Run the native x86_64 suite under qemu with an SSE-only CPU")]
[group("test")]
test-qemu-sse:
    #!/usr/bin/env bash
    set -euo pipefail
    # Build the x86_64 test binaries, then run them explicitly with qemu so an
    # x86_64 host cannot execute them natively. `-avx2` keeps Haswell minus the
    # AVX2 kernel selection, forcing the SSE ChaCha20-Poly1305 and AES-GCM paths.
    qemu="$(nix build --no-link --print-out-paths nixpkgs#qemu)/bin/qemu-x86_64"
    log="$(mktemp)"
    trap 'rm -f "$log"' EXIT
    status=0
    zig build test -Dcrypto=native -Dtarget=x86_64-linux-musl --verbose >"$log" 2>&1 || status=$?
    if [ "$status" -ne 0 ] && ! grep -q "unable to spawn foreign binary" "$log"; then
        cat "$log" >&2
        exit "$status"
    fi
    mapfile -t binaries < <(sed -n 's/^info(verbose): \(.*\/test\)$/\1/p' "$log" | sort -u)
    if [ "${#binaries[@]}" -eq 0 ]; then
        cat "$log" >&2
        echo 'test-qemu-sse: no test binaries built' >&2
        exit 1
    fi
    output=""
    for binary in "${binaries[@]}"; do
        # Only the AEAD kernel and contract tests need the SSE-only lane; the
        # full suite under TCG takes longer than the CI job timeout.
        run_output="$(TESTINGX_FILTER='x86_64,AES-GCM,ChaCha20-Poly1305,encrypt2,aliasing' \
            TESTINGX_ALLOW_EMPTY_FILTER=1 \
            "$qemu" -cpu Haswell,-avx2 "$binary" 2>&1)" || {
            printf '%s\n' "$run_output" >&2
            exit 1
        }
        printf '%s\n' "$run_output"
        output+="$run_output"$'\n'
    done
    grep -Fxq 'AES-GCM x86_64 kernel: sse' <<<"$output"
    grep -Fxq 'ChaCha20-Poly1305 x86_64 kernel: sse' <<<"$output"

[doc("Native suite with the baseline CPU: proves the stitched path is optional")]
[group("test")]
test-baseline:
    zig build test -Dcrypto=native -Dcpu=baseline --summary all

[doc("Prove entropy rejects Windows instead of emitting a Linux syscall")]
[group("test")]
test-entropy-unsupported:
    #!/usr/bin/env bash
    set -euo pipefail
    expected='crypto entropy: unsupported target; requires libc arc4random_buf or Linux getrandom'
    tmpdir="$(mktemp -d)"
    trap 'rm -rf "$tmpdir"' EXIT
    if output="$(zig build-obj src/entropy.zig -target x86_64-windows -femit-bin="$tmpdir/entropy.obj" 2>&1)"; then
        printf 'error: x86_64-windows entropy build unexpectedly succeeded\n' >&2
        exit 1
    fi
    printf '%s\n' "$output"
    if ! grep -Fq "$expected" <<<"$output"; then
        printf 'error: expected compile error not found: %s\n' "$expected" >&2
        exit 1
    fi

[doc("Native suite in safe mode: exercises optimized codegen and ABI layouts")]
[group("test")]
test-safe:
    zig build test -Dcrypto=native -Doptimize=safe --summary all

[doc("Native suite in fast mode")]
[group("test")]
test-fast:
    zig build test -Dcrypto=native -Doptimize=fast --summary all

[doc("OpenSSL 3.5 LTS backend through pkg-config")]
[group("test")]
test-openssl:
    PKG_CONFIG_PATH="$CRYPTO_OPENSSL_PKG_CONFIG_PATH" zig build test -Dcrypto=openssl --summary all

[doc("OpenSSL 3.5 LTS backend with -Dcrypto-approved-only=true")]
[group("test")]
test-openssl-approved:
    PKG_CONFIG_PATH="$CRYPTO_OPENSSL_PKG_CONFIG_PATH" zig build test -Dcrypto=openssl -Dcrypto-approved-only=true --summary all

[doc("OpenSSL 4.1 backend through pkg-config")]
[group("test")]
test-openssl-4:
    PKG_CONFIG_PATH="$CRYPTO_OPENSSL4_PKG_CONFIG_PATH" zig build test -Dcrypto=openssl --summary all

[doc("AWS-LC backend through pkg-config")]
[group("test")]
test-aws-lc:
    PKG_CONFIG_PATH="$CRYPTO_AWS_LC_PKG_CONFIG_PATH" zig build test -Dcrypto=aws-lc --summary all

[doc("AWS-LC backend with -Dcrypto-approved-only=true")]
[group("test")]
test-aws-lc-approved:
    PKG_CONFIG_PATH="$CRYPTO_AWS_LC_PKG_CONFIG_PATH" zig build test -Dcrypto=aws-lc -Dcrypto-approved-only=true --summary all

[doc("BoringSSL backend through pkg-config")]
[group("test")]
test-boringssl:
    PKG_CONFIG_PATH="$CRYPTO_BORINGSSL_PKG_CONFIG_PATH" zig build test -Dcrypto=boringssl --summary all

[doc("Lint Zig, Nix, Markdown, the workflows, and this justfile: ziglint, baskingspot-lint, ziglint fmt, nix fmt, oxfmt, actionlint, zizmor, and just --fmt")]
[group("lint")]
lint:
    ziglint
    baskingspot-lint src build.zig
    ziglint fmt --check src docs/examples build.zig build.zig.zon
    ruff check tools
    ruff format --check tools
    ty check tools
    nix fmt -- --ci
    oxfmt --check README.md AGENTS.md CHANGELOG.md PRODUCTION_READINESS.md docs/content docs/config.toml tools/asm_sources.toml .github .oxfmtrc.jsonc
    actionlint
    zizmor .
    just --fmt --check

[doc("Format everything lint checks")]
[group("lint")]
fmt:
    ziglint fmt src docs/examples build.zig build.zig.zon
    ruff format tools
    nix fmt
    oxfmt README.md AGENTS.md CHANGELOG.md PRODUCTION_READINESS.md docs/content docs/config.toml tools/asm_sources.toml .github .oxfmtrc.jsonc
    just --fmt

[doc("Run constant-time checks under Valgrind memcheck (Linux only): a branch or table index on classified secret bytes fails the run")]
[group("test")]
memcheck:
    zig build memcheck

[doc("Fuzz the native key loaders with an iteration budget, for example `just fuzz 10M`. Uses the built-in test runner, which testingx does not replace in fuzz mode")]
[group("test")]
fuzz LIMIT="10M":
    zig build fuzz -Doptimize=safe --fuzz={{ uppercase(LIMIT) }}

[doc("Compile and run the fuzz target once in safe mode, without a campaign")]
[group("test")]
fuzz-smoke:
    zig build fuzz -Doptimize=safe --fuzz=1

[doc("Cross-assemble every aarch64 kernel against Mach-O")]
[group("test")]
check-macos-asm:
    #!/usr/bin/env bash
    set -euo pipefail
    tmpdir="$(mktemp -d)"
    trap 'rm -rf "$tmpdir"' EXIT
    for f in src/asm/*armv8*.S src/asm/fastp_aarch64.S src/asm/fastpq_aarch64_*.S; do
        zig cc -target aarch64-macos -c "$f" -o "$tmpdir/$(basename "$f").o"
    done

[doc("Audit vendored assembly: inventory coverage, provenance headers, hidden symbols, ELF sections, and forbidden instructions")]
[group("test")]
check-asm:
    python3 tools/check_asm.py

[doc("Build and install scute, then run its info smoke test and CLI round-trips")]
[group("test")]
check-scute:
    zig build -Doptimize=fast
    ./zig-out/bin/scute info > /dev/null
    bash tools/scute_cli_test.sh ./zig-out/bin/scute
    python3 tools/scute_mtls_test.py ./zig-out/bin/scute

[doc("Build the scute Nix package in the sandbox with no network, and run it")]
[group("test")]
package:
    nix build .#scute --print-build-logs
    ./result/bin/scute info > /dev/null

[doc("Run the scute CLI (fast mode): e.g. `just scute speed` or `just scute info`")]
[group("tool")]
scute *ARGS:
    zig build run -Doptimize=fast -- {{ ARGS }}

[doc("Print the Nix package-set hash after a dependency bump. Cold-fetches every dependency with `--fetch=all` and hashes the result; put the value in nix/package.nix")]
[group("build")]
nix-hash:
    #!/usr/bin/env bash
    set -euo pipefail
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    mkdir -p "$tmp/src" "$tmp/global" "$tmp/local"
    cp build.zig build.zig.zon "$tmp/src/"
    cd "$tmp/src"
    ZIG_GLOBAL_CACHE_DIR="$tmp/global" ZIG_LOCAL_CACHE_DIR="$tmp/local" \
        zig build --fetch=all --pkg-dir "$tmp/p"
    mkdir -p "$tmp/p"
    nix hash path "$tmp/p"

[doc("Every backend's unit suite (including safe and approved-only), scute build, and lint, without benchmarks")]
[group("ci")]
check: test-native test-baseline test-safe fuzz-smoke test-entropy-unsupported check-macos-asm check-asm test-openssl test-openssl-approved test-openssl-4 test-aws-lc test-aws-lc-approved test-boringssl check-scute lint

[doc("Every backend's unit suite, lint, bounded parser fuzzing, and same-host benchmark comparison")]
[group("ci")]
ci: cpu check package bench-compare doc
    # 100k safe-mode iterations per CI lane bound the parser fuzz budget; use `just fuzz LIMIT` for longer local runs.
    just fuzz 100k

[doc("Build the site into zig-out/site/crypto/: the guide (Zola, from docs/) and the API reference (docgen JSON, rendered by the theme's api.html) under api/. The router in baskingspot/site serves /crypto/... from it")]
[group("docs")]
doc: api
    baskingspot-docs build crypto

[doc("Edit the guide with live reload (http://127.0.0.1:1111), API reference included")]
[group("docs")]
guide: api
    baskingspot-docs serve crypto

# The API reference data. docgen comes from the baskingspot flake's docs shell,
# so this is not a Zig build dependency.
[private]
api:
    docgen --root src/root.zig --title crypto --repo-url https://github.com/baskingspot/crypto --rev main --format json --out docs/data

[doc("Deploy the rendered docs to Cloudflare as an assets-only Worker (config in wrangler.jsonc). Needs CLOUDFLARE_API_TOKEN in the environment, plus CLOUDFLARE_ACCOUNT_ID if the token can see more than one account")]
[group("docs")]
doc-deploy: doc
    wrangler deploy

[doc("Run benchmarks (fast by default); args pass to the binary: just bench --benchtime=250ms --filter=aead")]
[group("bench")]
bench *ARGS:
    zig build bench -- {{ ARGS }}

[doc("Run the benchmarks against the OpenSSL backend, for a same-host comparison with `just bench`")]
[group("bench")]
bench-openssl *ARGS:
    PKG_CONFIG_PATH="$CRYPTO_OPENSSL_PKG_CONFIG_PATH" zig build bench -Dcrypto=openssl -- {{ ARGS }}

[doc("Run both benchmark lanes in one job, so one host measures native and OpenSSL")]
[group("bench")]
bench-compare *ARGS:
    just bench {{ ARGS }}
    just bench-openssl {{ ARGS }}

[doc("Run every benchmark once: proves the suite builds and runs, without measuring")]
[group("bench")]
bench-smoke:
    zig build bench -- --benchtime=8x --count=1 --no-env
