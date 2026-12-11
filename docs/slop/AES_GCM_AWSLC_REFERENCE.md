# AES-GCM stitched reference: AWS-LC

Agent research note. The public claim lives in issue #12. This file records the
reference, the license, and the first port slice.

## Pinned reference

- AWS-LC v5.14.0, commit `7821a7544c6dce1bb5fc927aa273d4ee7a536988`. The
  nixpkgs expression selects the same tag; the realized source is
  `/nix/store/bpjw5hf1qrm9v46mq0dwvhp30alyf7wg-source`.
- Zig 0.17.1 std: `/nix/store/5hhlg5dv4xqlm4ksvfjbqlmflvqa36bi-zig-0.17.1/lib`.

Paths below are relative to the AWS-LC source root.

## What is stitched, and what is not

AWS-LC stitches only the payload loop. AAD stays separate
(`crypto/fipsmodule/modes/gcm.c:366-427`), and length-block plus tag
finalization stays separate (`gcm.c:805-832`). The stitched kernels update the
counter, the output, and the GHASH accumulator together.

- aarch64: `aes_gcm_enc_kernel` and `aes_gcm_dec_kernel` in
  `crypto/fipsmodule/modes/asm/aesv8-gcm-armv8.pl:268-875,884-1484`.
  Four blocks per iteration, one aggregated reduction.
- H powers: `crypto/fipsmodule/modes/asm/ghashv8-armx.pl:79-282`.
  The table holds twisted H powers and packed Karatsuba values, not `u128`
  powers as Zig std does.
- x86_64: `_aesni_ctr32_ghash_6x` and the `aesni_gcm_encrypt` /
  `aesni_gcm_decrypt` entries in
  `crypto/fipsmodule/modes/asm/aesni-gcm-x86_64.pl:97-429,433-614,711-1065`.
  Six blocks per iteration. Decrypt requires at least 96 bytes; encrypt
  requires at least 288 because it starts with two CTR-only calls.
- Runtime dispatch and the bulk-count split:
  `crypto/fipsmodule/modes/gcm.c:90-180,596-803`.

Defer the aarch64 8x path. Its file header says Apache-2.0, but line 7208
embeds `SPDX BSD-3-Clause`. That conflict is unresolved.

## License

The repository is MIT (`LICENSE`). Porting is permitted with notices.

- `gcm.c`, `internal.h`, `aesni-gcm-x86_64.pl`, `ghash-x86_64.pl`, and
  `ghashv8-armx.pl` carry Apache-2.0 headers.
- The aarch64 4x kernel file is ISC, copyright 2022 ARM Inc.
  (`aesv8-gcm-armv8.pl:3-9`).
- The public AEAD error-clearing wrapper is ISC, copyright 2014 Google
  (`crypto/fipsmodule/cipher/aead.c:1-2`).

A compliant port keeps the original copyright and SPDX headers, marks the
translated file as changed, ships the Apache-2.0 and ISC texts, and includes an
AWS-LC NOTICE with the source tag and commit. The rest of AWS-LC's third-party
licenses do not travel.

## Why Zig std cannot simply be reused

- `std.crypto.aes_gcm` is multi-pass by design
  (`std/crypto/aes_gcm.zig:32-110`). It CTRs the whole payload, then GHASHes
  the ciphertext.
- The stitched kernel needs the AES round schedule inside the loop. Zig's
  public AES API exposes `encryptWide`/`xorWide` but not the round keys; the
  key schedule fields are private (`std/crypto/aes/aesni.zig:421-425`,
  `std/crypto/aes/armcrypto.zig:430-434`).
- Zig's GHASH already uses `pmull`/`pmull2` or `vpclmulqdq` in private helpers
  (`std/crypto/ghash_polyval.zig:91-155`), but the block internals are not
  public.
- The H-power layouts differ: Zig stores `u128` powers with thresholds at 2,
  4, 8, and 16 blocks (`std/crypto/ghash_polyval.zig:33-81`).

A port therefore needs its own round schedule and GHASH table, or inline
assembly translated from the reference.

## First slice

aarch64, AES-128, the 4x encrypt/decrypt pair plus the `gcm_init_v8` H1-H4
table subset. Keep AAD, partial blocks, length block, tag, and authentication
outside the kernel, as AWS-LC does. Fall back to the current path for AES-256,
ChaCha20-Poly1305, x86_64, and targets without the required features.

Prove it with:

1. The AES-GCM vectors already in `src/fixtures/aead.txtar`.
2. A differential against the current native path at full-block lengths 16,
   32, 48, 64, 80, 128, 144, 256 and partial lengths 1, 15, 17, 63, 65, 143,
   145.
3. In-place encrypt and decrypt, tag corruption, and the existing zero-on-
   failure contract.
4. `just bench` before and after on the same host.

If the measured gain does not justify a context that grows from 33 bytes to
the round keys plus the H table, revert the slice and record the number.
