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
    @lscpu | grep -E "Model name|Flags"

[doc("Native suite with the baseline CPU: proves the stitched path is optional")]
[group("test")]
test-baseline:
    zig build test -Dcrypto=native -Dcpu=baseline --summary all

[doc("OpenSSL 3.5 LTS backend through pkg-config")]
[group("test")]
test-openssl:
    PKG_CONFIG_PATH="$TLS_OPENSSL_PKG_CONFIG_PATH" zig build test -Dcrypto=openssl --summary all

[doc("OpenSSL 4.1 backend through pkg-config")]
[group("test")]
test-openssl-4:
    PKG_CONFIG_PATH="$TLS_OPENSSL4_PKG_CONFIG_PATH" zig build test -Dcrypto=openssl --summary all

[doc("AWS-LC backend through pkg-config")]
[group("test")]
test-aws-lc:
    PKG_CONFIG_PATH="$TLS_AWS_LC_PKG_CONFIG_PATH" zig build test -Dcrypto=aws-lc --summary all

[doc("BoringSSL backend through pkg-config")]
[group("test")]
test-boringssl:
    PKG_CONFIG_PATH="$TLS_BORINGSSL_PKG_CONFIG_PATH" zig build test -Dcrypto=boringssl --summary all

[doc("Lint Zig, Nix, Markdown, the workflows, and this justfile: ziglint, zig fmt, nix fmt, oxfmt, actionlint, zizmor, and just --fmt")]
[group("lint")]
lint:
    ziglint
    zig fmt --check src build.zig
    nix fmt -- --ci
    oxfmt --check README.md AGENTS.md CHANGELOG.md PRODUCTION_READINESS.md .github
    actionlint
    zizmor .
    just --fmt --check

[doc("Format everything lint checks")]
[group("lint")]
fmt:
    zig fmt src build.zig
    nix fmt
    oxfmt README.md AGENTS.md CHANGELOG.md PRODUCTION_READINESS.md .github
    just --fmt

[doc("Fuzz the native key loaders with an iteration budget, for example `just fuzz 10M`. Uses the built-in test runner, which testingx does not replace in fuzz mode")]
[group("test")]
fuzz LIMIT="10M":
    zig build fuzz -Doptimize=safe --fuzz={{ LIMIT }}

[doc("Every backend's unit suite, then lint")]
[group("ci")]
ci: cpu test-native test-baseline test-openssl test-openssl-4 test-aws-lc test-boringssl lint bench-compare

[doc("Run benchmarks (fast by default); args pass to the binary: just bench --benchtime=250ms --filter=aead")]
[group("bench")]
bench *ARGS:
    zig build bench -- {{ ARGS }}

[doc("Run the benchmarks against the OpenSSL backend, for a same-host comparison with `just bench`")]
[group("bench")]
bench-openssl *ARGS:
    PKG_CONFIG_PATH="$TLS_OPENSSL_PKG_CONFIG_PATH" zig build bench -Dcrypto=openssl -- {{ ARGS }}

[doc("Run both benchmark lanes in one job, so one host measures native and OpenSSL")]
[group("bench")]
bench-compare *ARGS:
    just bench {{ ARGS }}
    just bench-openssl {{ ARGS }}

[doc("Run every benchmark once: proves the suite builds and runs, without measuring")]
[group("bench")]
bench-smoke:
    zig build bench -- --benchtime=8x --count=1 --no-env
