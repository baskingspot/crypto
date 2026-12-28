# AGENTS.md

Working notes for AI coding agents in baskingspot/crypto.

## What this is

Crypto primitives for Zig with a native or libcrypto backend behind one interface. The repository is stable; the API is pre-1.0 and v0.1.0 is the first tag.

## Environment

Zig 0.17, the current stable. The flake is the tool contract, from `baskingspot/nix`: direnv loads the dev shell from `.envrc`, which provides Zig, `ziglint`, `baskingspot-lint`, and the base tools. Nothing comes from the system PATH. The shell is already in it, so run commands directly. For another directory's dev shell, use `direnv exec <dir> <command>`. The justfile is the command interface: `just test`, `just test-safe`, `just test-fast`, `just check`, `just bench`, `just fuzz`, `just lint`, `just scute`, `just package`, `just check-asm`, `just doc`, `just guide`, `just ci`. `just test-openssl`, `just test-openssl-approved`, `just test-openssl-4`, `just test-aws-lc`, `just test-aws-lc-approved`, and `just test-boringssl` run the same suite against one library. `just check` runs every test suite and lint; `just ci` runs CPU diagnostics, `just check`, `just package`, `just bench-compare`, and `just doc`. The OpenSSL lane runs 3.5 LTS and 4.1 side by side, because nixpkgs' plain `openssl` is still 3.5. Run `just fmt` before you commit.

The guide is `docs/content/_index.md` on the baskingspot docs theme. `just doc` builds the site into `zig-out/site/crypto/`, `just guide` serves it with live reload, and the API reference comes from docgen over `src/root.zig`. The guide's code blocks are files in `docs/examples/`, embedded with `load_data` and compiled by `just test`, so a block in the guide cannot drift from code that builds. Add an example there, not inline.

## Project state

Read `PRODUCTION_READINESS.md` before starting. It is the single source of truth
for what is proven and what is not. Update it in the same change that moves the
evidence behind a claim.

Committed files cite GitHub issues (`#NN`), never pi todos. Search open issues
before filing one. A closed issue means the committed evidence satisfies it, not
that a slice landed.

A repo that must also build on the previous release follows the dual-version pattern: import `zig."0.16"` and `zig."0.17"`, give the older one its own `zig-old` shell, hold the shims in `src/compat.zig`, run `just ci` on the default shell and `just check` on the compatibility lane, and set `minimum_zig_version` to the older one. `baskingspot/cli`, `baskingspot/json5`, and `baskingspot/toml` do that today. Write down which versions the repo supports here, in this paragraph, so there is one place to look.

## Rules

- `scute` is the native CLI in `src/main.zig`; `zig build` installs it to `zig-out/bin/scute`. It always links the native backend regardless of `-Dcrypto`, and on Linux it is static and libc-free. `nix/package.nix` builds the same binary; `just package` runs that build in the sandbox, and `just nix-hash` prints the package-set hash to update in `nix/package.nix` after a dependency bump.
- `src/asm/` is mostly vendored from OpenSSL, AWS-LC, s2n-bignum, and crypto-notes. `tools/asm_sources.toml` is the provenance inventory; `just check-asm` checks coverage, headers, hidden symbols, ELF sections, and forbidden instructions. Update vendored kernels with the `upstream-asm` skill; the two scrub probes and `armv8_platform.h` are local files.
- Commit messages are one line, `area: summary`, and every commit is signed. Do not rewrite pushed history.
- Gate commands on their exit codes, and claim only what you ran.
- Format with `ziglint fmt` and lint with `ziglint`. `just fmt` and `just lint` run both.
- A dependency a user does not need is lazy. Call `b.dependencyLazy`, and put every use that needs a value inside `if (dep) |d| { ... }`. The first configure pass returns null, and the build runner fetches the package after it. An unwrap outside that block panics, and it reads as a broken build script. A warm `zig-pkg` hides this, so check with `rm -rf zig-pkg .zig-cache && zig build test`.
- This repo's GitHub settings come from `baskingspot/.github`, with `just settings`. Do not change them by hand.

## Changelog

`CHANGELOG.md` is one file, Keep a Changelog format, newest first. Add a bullet
under `## [Unreleased]` in the same change that alters something a user can
notice: the public API, expected behavior, performance a benchmark row would
show, a supported backend, or the build requirements. Docs, CI, and internal
refactors do not need one unless they change how someone uses the package.

Write from the user's side: what changed, and what they must do about it. Name
the symbol, flag, or error. One line, under Added, Changed, Fixed, or Removed.

To release, run `release-prep.py VERSION` in the repo, with the script from
`baskingspot/.github`, review the diff, commit it signed, push, then
`gh workflow run release.yml -f version=X.Y.Z`. The prep moves the Unreleased
section into a dated heading, sets `.version` in `build.zig.zon`, and points the
install command at the tag. The workflow changes no files and creates no commit,
and it refuses a version the changelog does not carry. Do not tag by hand.
