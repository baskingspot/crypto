---
name: upstream-asm
description: Update and audit the assembly kernels in src/asm that are vendored from OpenSSL, AWS-LC, and s2n-bignum. Use during an upkeep pass, when bumping a pinned upstream version, or when checking assembly provenance and object hygiene.
---

# Upstream assembly

The kernels under `src/asm/` are mostly vendored from upstream projects, with
local changes for symbol names, runtime dispatch, CFI, platform macros, and
security scrubs. `tools/asm_sources.toml` is the file-by-file provenance
inventory; `THIRD_PARTY.md` holds the licenses and detailed change notes.
`just check-asm` verifies the inventory, headers, symbols, ELF sections, and
forbidden instructions.

## Current pins

- OpenSSL 4.1.1
- AWS-LC v5.18.0, commit `aab3ef02096e74352532e22ed1664588d65aad90`
- s2n-bignum commit `3ab28d28cda13171b41b572cb97091d9737810b9`
- Zig 0.17.1 for the non-assembly files derived from `std` (`src/mlkem_native.zig`, `src/ff.zig`)

## Upstream groups

| Group | Pinned source | Local files |
| --- | --- | --- |
| AWS-LC X25519 | AWS-LC s2n-bignum, `third_party/s2n-bignum/.../curve25519/` | `x25519_s2n_bignum_{armv8,x86_64}{,_alt,_base,_base_alt}.S` |
| AWS-LC P-256 nistz | AWS-LC `crypto/fipsmodule/ec/asm/p256-{armv8,x86_64}-asm.pl` and generated linux-aarch64/x86_64 output | `p256_nistz_{armv8,x86_64}.S` |
| AWS-LC SHA-512 arm | `crypto/fipsmodule/sha/asm/sha512-armv8.pl` and generated linux-aarch64 output | `sha512_armv8.S` |
| OpenSSL ChaCha arm | `crypto/chacha/asm/chacha-armv8.pl`, `chacha-armv8-sve.pl`, `crypto/poly1305/asm/poly1305-armv8.pl` (`linux64`) | `chacha20_{armv8,sve2_armv8}_openssl.S`, `poly1305_armv8_openssl.S` |
| OpenSSL Keccak | `crypto/sha/asm/keccak1600-{armv8,x86_64,avx2}.pl` | `keccak1600_{armv8,x86_64,avx2_x86_64}.S` |
| OpenSSL SHA-2 x86 | `crypto/sha/asm/sha{256,512}-x86_64.pl` (`elf`) | `sha256_x86_64.S`, `sha512_x86_64.S` |
| OpenSSL ChaCha x86 | `crypto/chacha/asm/chacha-x86_64.pl`, `crypto/poly1305/asm/poly1305-x86_64.pl` (`elf`) | `chacha20_avx512_x86_64.S`, `poly1305_avx512_x86_64.S`, `poly1305_ifma_avx512_x86_64.S` |
| AWS-LC ChaCha20-Poly1305 | AWS-LC generated ChaCha/Poly1305 kernels | `chacha20_poly1305_{armv8,x86_64}.S` |
| AWS-LC AES-GCM x86 | `crypto/fipsmodule/modes/asm/aesni-gcm-x86_64.pl`, `ghash-x86_64.pl`, `aesni-x86_64.pl` | `aes_gcm_x86_64.S` |
| OpenSSL AES-GCM x86 | `crypto/modes/asm/ghash-x86_64.pl`, `aes-gcm-avx512.pl` (`elf`) | `aes_gcm_x86_64_sse_openssl.S`, `aes_gcm_x86_64_avx512_openssl.S` |
| OpenSSL AES-GCM arm | `crypto/modes/asm/aes-gcm-armv8-unroll8_64.pl`, `ghashv8-armx.pl` (`linux64`) | `aes_gcm_armv8_unroll8_openssl.S` |
| AWS-LC AES-GCM arm | `crypto/fipsmodule/modes/asm/aesv8-gcm-armv8.pl`, `ghashv8-armx.pl`, `aesv8-armx.pl` | `aes_gcm_armv8.S` |

`src/asm/aes_gcm_armv8.S` remains on the AWS-LC v5.14.0 kernel: AWS-LC v5.16 moved AES-128/256 aarch64 GCM to new s2n-bignum kernels. Those kernels need a separate ABI port before this group moves forward.

In-tree files are not upstream and must not be replaced during an update:
`src/asm/armv8_platform.h`, `src/asm/aes_gcm_scrub_probe_x86_64.S`, and
`src/asm/chacha20_poly1305_scrub_probe_x86_64.S`.

## Update procedure

1. Fetch the new upstream release or commit in a temporary directory. Verify
   its tag, signature, or published checksum. Record the exact resolved commit.
2. Generate the needed assembly in the temporary directory with the commands
   in the file headers and `THIRD_PARTY.md`. Do not regenerate from a moving
   branch.
3. Diff the generated output against the checked-in file. Copy only the
   needed kernels, then reapply the local changes from the file header and
   `THIRD_PARTY.md`. Keep `baskingspot_` symbol names, hidden visibility,
   platform macros, CFI, `.note.GNU-stack`, removed capability dispatch, and
   the local security scrubs (including the AES-GCM AVX-512 H-power scrub and
   the x86_64 ChaCha frame wipe).
4. Update the provenance header in each changed `.S` file,
   `tools/asm_sources.toml` (`version` and `reference`), and
   `THIRD_PARTY.md` (pin, generator, and any license or notice change).
   Update `PRODUCTION_READINESS.md` if a claim or measurement changes.
5. Run:
   ```sh
   just check-asm
   just check-macos-asm
   just check
   just memcheck
   just bench-compare
   just lint
   ```
   Also run `just test-qemu-sse` when an x86_64 kernel changes, and the
   relevant CPU-specific tests on a host or qemu model that selects the
   changed kernel.
6. Commit the update as one signed line, for example
   `asm: refresh OpenSSL AES-GCM kernels to 3.5.10`. Add a changelog entry if
   behavior, supported hardware, or a benchmark row changes.

## Rules

- Never copy upstream dispatch, capability-vector polling, `__owur`, CET, or
  PAC/BTI wrapper code into a kernel. Zig owns runtime detection.
- Never edit a generated kernel to fix a test failure without checking the
  generator source and recording the reason in the header and
  `THIRD_PARTY.md`.
- Keep every defined global symbol hidden and prefixed `baskingspot_`; do not
  add external calls.
- `tools/asm_sources.toml` is the inventory. Add a new upstream file or group
  there before landing it, or `just check-asm` will fail.
- The two scrub probes are in-tree tests. Leave their behavior and stack
  layouts aligned with the kernels they probe.
- When updating the Zig toolchain, inspect `src/mlkem_native.zig` and
  `src/ff.zig` against `std.crypto` as a separate change; they are derived
  from Zig 0.17.1, not from OpenSSL or AWS-LC.
