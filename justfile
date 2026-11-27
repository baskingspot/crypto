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

[doc("OpenSSL backend through pkg-config")]
[group("test")]
test-openssl:
    zig build test -Dcrypto=openssl --summary all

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
    oxfmt --check README.md AGENTS.md .github
    actionlint
    zizmor .
    just --fmt --check

[doc("Format everything lint checks")]
[group("lint")]
fmt:
    zig fmt src build.zig
    nix fmt
    oxfmt README.md AGENTS.md .github
    just --fmt

[doc("Every backend's unit suite, then lint")]
[group("ci")]
ci: test-native test-openssl test-aws-lc test-boringssl lint
