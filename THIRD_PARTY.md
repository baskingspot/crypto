# Third-Party Notices

The Apache-2.0 license in `LICENSE` covers the original baskingspot code.
Code adapted from Zig's standard library is covered by `LICENSE-ZIG`. The
remaining third-party source and derived files remain under the licenses listed
in this file.

`tools/asm_sources.toml` is the file-by-file pins for everything under
`src/asm/`; `just check-asm` verifies it. The two scrub probes
(`aes_gcm_scrub_probe_x86_64.S`, `chacha20_poly1305_scrub_probe_x86_64.S`) and
`armv8_platform.h` are local files, not upstream.

## AWS-LC s2n-bignum X25519 kernels and shim

`src/asm/x25519_s2n_bignum_armv8*.S`, `src/asm/x25519_s2n_bignum_x86_64*.S`,
and `src/x25519_s2n_bignum.zig` are derived from AWS-LC **v5.18.0**, commit
**aab3ef02096e74352532e22ed1664588d65aad90**, and its imported
**awslabs/s2n-bignum** commit **3ab28d28cda13171b41b572cb97091d9737810b9**:

- `crypto/fipsmodule/curve25519/curve25519_s2n_bignum_asm.c` (Amazon,
  Apache-2.0 OR ISC; clamping and scalar-copy composition translated to Zig)
- `third_party/s2n-bignum/s2n-bignum_aws-lc.h` (Amazon, Apache-2.0; runtime
  variant selection translated to Zig)
- `third_party/s2n-bignum/s2n-bignum-imported/arm/curve25519/curve25519_x25519_byte{,_alt}.S`
  and `curve25519_x25519base_byte{,_alt}.S` (Amazon, Apache-2.0 OR ISC OR MIT-0)
- `third_party/s2n-bignum/s2n-bignum-imported/x86_att/curve25519/curve25519_x25519{,_alt}.S`
  and `curve25519_x25519base{,_alt}.S` (Amazon, Apache-2.0 OR ISC OR MIT-0)

The generated assembly retains its source copyright, SPDX, CFI, arithmetic,
and fixed-base tables. Symbols and local labels are namespaced and hidden,
AWS-LC's platform macro headers are reduced to the required ELF and Mach-O definitions,
and the existing non-executable-stack notes are retained. The all-zero shared
secret check and secure erasure of the clamped scalar copy are in the Zig shim.
The aarch64 variable-point kernels retain their Emil Lenngren and SLOTHY
attribution comments. The AWS-LC notice, s2n-bignum ISC and MIT-0 licenses,
and Apache License 2.0 are reproduced in this file.

### AWS-LC and s2n-bignum NOTICE

AWS-LC and s2n-bignum

Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.

AWS-LC version: v5.18.0

AWS-LC commit: aab3ef02096e74352532e22ed1664588d65aad90

s2n-bignum commit: 3ab28d28cda13171b41b572cb97091d9737810b9

### s2n-bignum ISC License

Copyright Amazon.com, Inc. or its affiliates.

Permission to use, copy, modify, and/or distribute this software for any
purpose with or without fee is hereby granted, provided that the above
copyright notice and this permission notice appear in all copies.

THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR
ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF
OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.

### s2n-bignum MIT-0 License

Copyright 2021-2024 Amazon.com, Inc. or its affiliates.

Permission is hereby granted, free of charge, to any person obtaining a
copy of this software and associated documentation files (the "Software"),
to deal in the Software without restriction, including without limitation
the rights to use, copy, modify, merge, publish, distribute, sublicense,
and/or sell copies of the Software, and to permit persons to whom the
Software is furnished to do so.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER
DEALINGS IN THE SOFTWARE.

## AWS-LC P-256 nistz kernels and driver

`src/asm/p256_nistz_armv8.S`, `src/asm/p256_nistz_x86_64.S`,
`src/p256_nistz.zig`, and `src/p256_nistz_table.zig` are derived from AWS-LC
**v5.18.0**, commit **aab3ef02096e74352532e22ed1664588d65aad90**:

- `crypto/fipsmodule/ec/p256-nistz.c` and `p256-nistz.h` (OpenSSL Apache-2.0)
- `crypto/fipsmodule/ec/p256-nistz-table.h` (OpenSSL Apache-2.0)
- `crypto/fipsmodule/ec/asm/p256-armv8-asm.pl` and its generated
  `generated-src/linux-aarch64/crypto/fipsmodule/p256-armv8-asm.S` (OpenSSL
  Apache-2.0 OR ISC)
- `crypto/fipsmodule/ec/asm/p256-x86_64-asm.pl` and its generated
  `generated-src/linux-x86_64/crypto/fipsmodule/p256-x86_64-asm.S` (OpenSSL
  Apache-2.0)

The generated assembly is checked in with namespaced symbols and a
non-executable-stack note. The x86_64 file retains its CFI and runtime
BMI2/ADX and AVX2 branches, with a private capability vector initialized by
Zig CPUID/OSXSAVE detection. The aarch64 file adds CFI and removes PAC/BTI
wrappers. The C window drivers, Booth recoding, conditional selection, and
inversion addition chain are translated to Zig; the fixed-base table retains
its original limb values and 4096-byte alignment. The variable-point ECDH path
does not use the `p256_beeu` assembly or Euclidean inversion. The OpenSSL
Apache License 2.0 is reproduced below.

## AWS-LC SHA-512 aarch64 kernel

`src/asm/sha512_armv8.S` and the aarch64 SHA-512 path in `src/sha2_native.zig` are derived from AWS-LC
**v5.18.0**, commit **aab3ef02096e74352532e22ed1664588d65aad90**:

- `crypto/fipsmodule/sha/asm/sha512-armv8.pl` (OpenSSL Apache-2.0)
- `generated-src/linux-aarch64/crypto/fipsmodule/sha512-armv8.S` (OpenSSL
  Apache-2.0)

The assembly retains the source copyright and SPDX header and records the Zig
changes. Only the hardware compression kernel and its round constants are
included; symbols are namespaced and dispatch/PAC wrappers are removed. The
AWS-LC notice and OpenSSL Apache License 2.0 are reproduced below.

## OpenSSL aarch64 ChaCha20 and Poly1305 kernels

`src/asm/chacha20_armv8_openssl.S`,
`src/asm/chacha20_sve2_armv8_openssl.S`, `src/asm/poly1305_armv8_openssl.S`,
and the large-message composition in `src/chacha20_poly1305_armv8.zig` are
derived from **OpenSSL 4.1.1**:

- `crypto/chacha/asm/chacha-armv8.pl` (OpenSSL Apache-2.0),
  generated for GNU as with
  `perl crypto/chacha/asm/chacha-armv8.pl linux64 chacha-armv8.s`
- `crypto/chacha/asm/chacha-armv8-sve.pl` (OpenSSL Apache-2.0),
  generated for GNU as with
  `perl crypto/chacha/asm/chacha-armv8-sve.pl linux64 chacha-armv8-sve.s`
- `crypto/poly1305/asm/poly1305-armv8.pl` (OpenSSL Apache-2.0),
  generated for GNU as with
  `perl crypto/poly1305/asm/poly1305-armv8.pl linux64 poly1305-armv8.s`
- `providers/implementations/ciphers/cipher_chacha20_poly1305_hw.c`
  (OpenSSL Apache-2.0), whose separate encrypt/authenticate passes and AEAD
  padding are translated to Zig.

The NEON ChaCha20 port retains the scalar tail, 4+1 NEON tail, and 6+2 NEON
512-byte core. The SVE2 port retains the runtime-vector-length runtime-vector-length core and
scalar mixin block, with a read-only-counter wrapper and NEON residual tail.
The Poly1305 port retains scalar short-block support, the four-block radix-2^26
NEON pass, and both emit paths. Symbols and local labels are namespaced,
OpenSSL capability dispatch and PAC/BTI wrappers are removed, and ELF/Mach-O
platform macros and CFI are added. The arithmetic is otherwise unchanged. The
OpenSSL Apache License 2.0 is reproduced below.

OpenSSL 4.1.1 adds an SVE2 Poly1305 path. This tree keeps the NEON Poly1305
pass paired with the SVE2 ChaCha core.

## OpenSSL Keccak-f[1600] kernels

`src/asm/keccak1600_armv8.S`, `src/asm/keccak1600_x86_64.S`,
`src/asm/keccak1600_avx2_x86_64.S`, and the dispatch in `src/mlkem_keccak.zig` are
derived from **OpenSSL 4.1.1**:

- `crypto/sha/asm/keccak1600-armv8.pl` (Apache-2.0), generated for GNU as with
  `perl crypto/sha/asm/keccak1600-armv8.pl linux64`
- `crypto/sha/asm/keccak1600-x86_64.pl` (Apache-2.0), generated for GNU as with
  `perl crypto/sha/asm/keccak1600-x86_64.pl elf`
- `crypto/sha/asm/keccak1600-avx2.pl` (Apache-2.0), generated for GNU as with
  `perl crypto/sha/asm/keccak1600-avx2.pl elf`

Only the permutation kernels and constants are included. Symbols are
namespaced, PAC/dispatch wrappers are removed, and the x86_64 entry point is a
load/store wrapper around the original AVX2 core. As local security
modifications, the scalar x86_64 wrapper zeroes its 200-byte state buffer and
the scalar ARMv8 core zeroes its 16-byte offload slot before returning. The Zig
shim converts the
AVX2 kernel's jagged lane layout at the permutation boundary and performs
HWCAP or CPUID/OSXSAVE/XGETBV runtime detection. AMD x86_64 CPUs use the scalar
kernel, as recommended by the AVX2 source; other capable x86_64 CPUs use AVX2.
The OpenSSL Apache License 2.0 is reproduced below.

## Zig ML-KEM and finite-field implementations

`src/mlkem_native.zig` is derived from **Zig 0.17.1**
`lib/std/crypto/ml_kem.zig`. The FIPS 203 K-PKE, NTT, sampling, encoding, and
implicit-rejection logic is retained; SHA-3/SHAKE calls use the native Keccak
shim, implicit-rejection selection uses `stdx.ct`, and the NTT, basemul, and
reduction loops have explicit SIMD batches.

`src/ff.zig` is derived from **Zig 0.17.1** `lib/std/crypto/ff.zig` (itself
derived in part from Go's BSD-licensed `crypto/internal/bigmod/nat.go`). Every
secret selection, comparison, and fixed-window `cmov` routes through `stdx.ct`
masks and `valueBarrier`, and `Modulus.powSecret` accepts pre-validated secret
exponent bytes directly.

`src/mldsa_native.zig` is derived from **Zig 0.17.1** `lib/std/crypto/ml_dsa.zig`.
SHAKE-128 and SHAKE-256 route through `src/mlkem_keccak.zig`, `expandS` uses
constant-time oblivious butterfly compaction, `sampleInBallSecret` scans and
shuffles obliviously with SIMD masks so `c_tilde` stays classified across
rejected attempts, and signing evaluates all four Fiat-Shamir checks with
branchless `stdx.ct` masks before declassifying only the combined retry bit and
the accepted signature.

The original Zig MIT license applies to all three derived files; see
`LICENSE-ZIG`. `src/ff.zig` also contains portions ported from Go's
BSD-licensed `crypto/internal/bigmod/nat.go`, covered by the Go BSD license
below.

### Go BSD License

Copyright 2009 The Go Authors.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are met:

- Redistributions of source code must retain the above copyright notice, this
  list of conditions and the following disclaimer.
- Redistributions in binary form must reproduce the above copyright notice,
  this list of conditions and the following disclaimer in the documentation
  and/or other materials provided with the distribution.
- Neither the name of Google LLC nor the names of its contributors may be used
  to endorse or promote products derived from this software without specific
  prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS BE LIABLE FOR
ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
(INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON
ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.

## OpenSSL SHA-256 x86_64 kernel

`src/asm/sha256_x86_64.S` and the x86_64 SHA-256 path in `src/sha2_native.zig` are derived from
**OpenSSL 4.1.1**:

- `crypto/sha/asm/sha512-x86_64.pl` (Apache-2.0), which generates both the
  SHA-256 and SHA-512 x86_64 kernels

The SHA-NI kernel is generated from the Perl source for GNU as. Only
`sha256_block_data_order_shaext`, its round constants, and its byte-shuffle mask
are included. Symbols and local labels are namespaced and dispatch/CET wrappers
are removed; the CFI annotations and compression arithmetic are unchanged. The
AVX2 variant is not included because SHA-NI is the preferred path on the target
hardware.

### OpenSSL NOTICE

Copyright 2005-2026 The OpenSSL Project Authors. All Rights Reserved.

The OpenSSL Apache License 2.0 is reproduced below.

## OpenSSL SHA-512 x86_64 kernel

`src/asm/sha512_x86_64.S` is derived from **OpenSSL 4.1.1**:

- `crypto/sha/asm/sha512-x86_64.pl` (Apache-2.0)

The AVX2 kernel is generated from the Perl source with `$avx=2` for GNU as.
Only `sha512_block_data_order_avx2` and its round constants are included.
Symbols and local labels are namespaced and dispatch/CET wrappers are removed;
all CFI annotations and frame-pointer copy instructions are retained. The
compression arithmetic is unchanged.

OpenSSL 4.1.1 adds a SHA512 extensions kernel. It is not included because no CI
host exposes SHA512-NI; the AVX2 kernel remains the shipped path.

### OpenSSL NOTICE

Copyright 2005-2026 The OpenSSL Project Authors. All Rights Reserved.

The OpenSSL Apache License 2.0 is reproduced below.

## OpenSSL ChaCha20 and Poly1305 AVX-512 x86_64 kernels

`src/asm/chacha20_avx512_x86_64.S`, `src/asm/poly1305_avx512_x86_64.S`, and
`src/asm/poly1305_ifma_avx512_x86_64.S` are derived from **OpenSSL 4.1.1**:

- `crypto/chacha/asm/chacha-x86_64.pl` (Apache-2.0), generated for GNU as with
  `perl crypto/chacha/asm/chacha-x86_64.pl elf chacha-x86_64.s`
- `crypto/poly1305/asm/poly1305-x86_64.pl` (Apache-2.0), generated for GNU as
  with `perl crypto/poly1305/asm/poly1305-x86_64.pl elf poly1305-x86_64.s`

The ChaCha20 file retains `ChaCha20_avx512`, its 16-block loop, constants, and
CFI. The base Poly1305 file retains the base-2^64 initialization, scalar tail,
AVX2 setup and conversion, AVX512F block loop, emit routines, constants, and
CFI. The IFMA file retains the base-2^44 initialization, 1x/4x/8x VPMADD52
block loops, emit routine, constants, and CFI. Symbols are namespaced, OpenSSL
capability-vector and function-pointer dispatch is replaced by Zig
CPUID/OSXSAVE/XGETBV detection, and all three files have non-executable-stack
notes. `src/chacha20_poly1305_x86_64.zig` composes the separate primitives with
the RFC 8439 AAD/ciphertext padding and length block. The OpenSSL Apache
License 2.0 is reproduced below.

## AWS-LC ChaCha20-Poly1305 x86_64 kernels

`src/asm/chacha20_poly1305_x86_64.S` and `src/chacha20_poly1305_x86_64.zig` are
derived from AWS-LC **v5.18.0**, commit
**aab3ef02096e74352532e22ed1664588d65aad90**:

- `generated-src/linux-x86_64/crypto/cipher_extra/chacha20_poly1305_x86_64.S`
  and its source `crypto/cipher_extra/asm/chacha20_poly1305_x86_64.pl`
  (CloudFlare ISC)
- `crypto/cipher_extra/e_chacha20poly1305.c` (Google ISC)
- `crypto/cipher_extra/internal.h` (union ABI layout; Eric Young 1995 /
  OpenSSL Apache-2.0, reproduced below)

The files retain the source copyright and SPDX headers and record the Zig
changes. The stitched seal/open arithmetic is unchanged; symbols are
namespaced, the `OPENSSL_ia32cap_P` dependency is replaced by Zig CPU dispatch,
and the C composition is translated to Zig with `extra_ciphertext_len` fixed to
zero. As a local security modification (#56), both shared seal/open epilogues
zero the 320-byte stack frame (ChaCha key copy, Poly1305 r/s, counters,
keystream) before restoring `rsp` and returning; the SSE and AVX2 entries
return through them, and CFI is unchanged. The AWS-LC notice and
CloudFlare/Google ISC license are reproduced with the aarch64 kernels below.

## AWS-LC ChaCha20-Poly1305 aarch64 kernels

`src/asm/chacha20_poly1305_armv8.S` and `src/chacha20_poly1305_armv8.zig` are
derived from AWS-LC **v5.18.0**, commit
**aab3ef02096e74352532e22ed1664588d65aad90**:

- `generated-src/linux-aarch64/crypto/cipher_extra/chacha20_poly1305_armv8.S`
  and its source `crypto/cipher_extra/asm/chacha20_poly1305_armv8.pl`
  (CloudFlare ISC)
- `crypto/cipher_extra/e_chacha20poly1305.c` (Google ISC)
- `crypto/cipher_extra/internal.h` (union ABI layout; Eric Young 1995 /
  OpenSSL Apache-2.0, reproduced below)

The files retain the source copyright and SPDX headers and record the Zig
changes. The stitched seal/open arithmetic is unchanged; symbols are
namespaced, dispatch/PAC wrappers are removed, and the C composition is
translated to Zig with `extra_ciphertext_len` fixed to zero.

### AWS-LC NOTICE

AWS-LC

Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.

Version: v5.18.0

Commit: aab3ef02096e74352532e22ed1664588d65aad90

### CloudFlare and Google ISC License

Copyright (c) 2020, CloudFlare Ltd.

Copyright (c) 2014, Google Inc.

Permission to use, copy, modify, and/or distribute this software for
any purpose with or without fee is hereby granted, provided that the
above copyright notice and this permission notice appear in all copies.

THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL
WARRANTIES WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED
WARRANTIES OF MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE
AUTHOR BE LIABLE FOR ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL
DAMAGES OR ANY DAMAGES WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR
PROFITS, WHETHER IN AN ACTION OF CONTRACT, NEGLIGENCE OR OTHER
TORTIOUS ACTION, ARISING OUT OF OR IN CONNECTION WITH THE USE OR
PERFORMANCE OF THIS SOFTWARE.

## AWS-LC and OpenSSL AES-GCM x86_64 kernels

`src/asm/aes_gcm_x86_64.S` and the SSE composition in
`src/aes_gcm_x86_64.zig` are derived from AWS-LC **v5.18.0**, commit
**aab3ef02096e74352532e22ed1664588d65aad90**:

- `crypto/fipsmodule/modes/asm/aesni-gcm-x86_64.pl` and its generated
  `generated-src/linux-x86_64/crypto/fipsmodule/aesni-gcm-x86_64.S`
  (OpenSSL Apache-2.0)
- `crypto/fipsmodule/modes/asm/ghash-x86_64.pl` and its generated assembly
  (OpenSSL Apache-2.0)
- `crypto/fipsmodule/aes/asm/aesni-x86_64.pl` and its generated assembly
  (OpenSSL Apache-2.0)
- `crypto/fipsmodule/modes/gcm.c` (OpenSSL Apache-2.0; Zig composition)

`src/asm/aes_gcm_x86_64_sse_openssl.S` and the batched SSE AAD/tail composition
in `src/aes_gcm_x86_64.zig` also use **OpenSSL 4.1.1**:

- `crypto/modes/asm/ghash-x86_64.pl`, generated for GNU as with
  `perl crypto/modes/asm/ghash-x86_64.pl elf ghash-x86_64.s`; only
  `gcm_ghash_avx` and its constants are retained (OpenSSL Apache-2.0)
- `crypto/modes/gcm128.c` and
  `providers/implementations/ciphers/cipher_aes_gcm_hw.c` (OpenSSL Apache-2.0;
  CTR-then-GHASH composition). The four-block CTR helper is local code using
  the existing AES-NI counter convention.

`src/asm/aes_gcm_x86_64_avx512_openssl.S` and the AVX-512 composition in
`src/aes_gcm_x86_64.zig` are derived from **OpenSSL 4.1.1**:

- `crypto/modes/asm/aes-gcm-avx512.pl` (OpenSSL/Intel Apache-2.0, based on Intel
  Multi-Buffer Crypto for IPsec Library v1.1), generated for GNU as with
  `perl crypto/modes/asm/aes-gcm-avx512.pl elf aes-gcm-avx512.s`
- `providers/implementations/ciphers/cipher_aes_gcm_hw_vaes_avx512.inc`
  (OpenSSL/Intel Apache-2.0; Zig context and partial-block composition)

The files retain the source copyright and SPDX headers and record the Zig
changes. Symbols are namespaced, dispatch/CET wrappers and AES-192 are removed
from the SSE file, and its H table retains H1-H8 for the 6x kernel and batched
GHASH. The AVX-512 file retains its generated CFI and sixteen-entry H-table
initialization, set-IV, AAD, encrypt/decrypt, finalization, and multiply entry
points. The additional SSE file retains generated CFI, and both new entries
have a non-executable-stack note. OpenSSL capability-vector dispatch is
replaced by Zig CPUID/XCR0 detection. The stitched arithmetic and hardware key
expansion are unchanged. The encrypt/decrypt epilogue H-power scrub is local:
the upstream gate on the consumed length register is removed so the twelve zero
stores always run before return.

### AWS-LC NOTICE

AWS-LC

Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.

Version: v5.18.0

Commit: aab3ef02096e74352532e22ed1664588d65aad90

### Intel Apache License 2.0

Copyright (c) 2021, Intel Corporation. All Rights Reserved.

Original author: Tomasz Kantecki <tomasz.kantecki@intel.com>.

The Apache License 2.0 is reproduced below.

### OpenSSL Apache License 2.0

Copyright (c) 2008 The OpenSSL Project. All rights reserved.

Copyright 2009-2016 The OpenSSL Project Authors. All Rights Reserved.

Copyright 2010-2016 The OpenSSL Project Authors. All Rights Reserved.

Copyright 2013-2016 The OpenSSL Project Authors. All Rights Reserved.

Copyright 2021-2026 The OpenSSL Project Authors. All Rights Reserved.

The Apache License 2.0 is reproduced below.

## OpenSSL AES-GCM aarch64 unroll8 kernels

`src/asm/aes_gcm_armv8_unroll8_openssl.S` and the unroll8 composition in
`src/aes_gcm_armv8.zig` are derived from **OpenSSL 4.1.1**:

- `crypto/modes/asm/aes-gcm-armv8-unroll8_64.pl` (OpenSSL Apache-2.0),
  generated for GNU as with
  `perl crypto/modes/asm/aes-gcm-armv8-unroll8_64.pl linux64 out.S`; only the
  AES-128/256 encrypt/decrypt kernels are retained
- `crypto/modes/asm/ghashv8-armx.pl` (OpenSSL Apache-2.0), generated for GNU as
  with `perl crypto/modes/asm/ghashv8-armx.pl linux64 ghash.S`; only
  `gcm_init_v8` and `gcm_gmult_v8` are retained for the matching H1-H8 schedule
  and AAD/partial-block composition
- `include/crypto/modes.h` and
  `providers/implementations/ciphers/cipher_aes_gcm_hw_armv8.inc` (OpenSSL
  Apache-2.0; Xi-relative H-table layout and kernel dispatch)

The files retain the source copyright and SPDX headers and record the Zig
changes. Symbols are namespaced, PAC/capability-vector dispatch and AES-192 are
removed, and CFI plus a non-executable-stack note are added. Zig performs
AES+PMULL and SHA3/EOR3 detection. The stitched arithmetic is unchanged.

### OpenSSL NOTICE

Copyright 2020-2026 The OpenSSL Project Authors. All Rights Reserved.

Copyright 2014-2026 The OpenSSL Project Authors. All Rights Reserved.

The Apache License 2.0 is reproduced below.

## AWS-LC AES-GCM aarch64 kernels

`src/asm/aes_gcm_armv8.S` is derived from AWS-LC **v5.14.0**, commit
**7821a7544c6dce1bb5fc927aa273d4ee7a536988**:

- `crypto/fipsmodule/modes/asm/aesv8-gcm-armv8.pl` (ARM ISC)
- `crypto/fipsmodule/modes/asm/ghashv8-armx.pl` (OpenSSL Apache-2.0)
- `crypto/fipsmodule/aes/asm/aesv8-armx.pl` (OpenSSL Apache-2.0)

AWS-LC v5.16 replaced the AES-128/256 aarch64 GCM kernels with s2n-bignum
kernels. This file stays on the v5.14.0 4x kernel until that ABI is ported.

The AES-GCM file retains the source copyright and SPDX headers and records the
Zig changes. No other AWS-LC code is included in that file set.

### AWS-LC NOTICE

AWS-LC

Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.

Version: v5.14.0

Commit: 7821a7544c6dce1bb5fc927aa273d4ee7a536988

### ARM ISC License

Copyright (c) 2022, ARM Inc.

Permission to use, copy, modify, and/or distribute this software for
any purpose with or without fee is hereby granted, provided that the
above copyright notice and this permission notice appear in all copies.

THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL
WARRANTIES WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED
WARRANTIES OF MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE
AUTHOR BE LIABLE FOR ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL
DAMAGES OR ANY DAMAGES WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR
PROFITS, WHETHER IN AN ACTION OF CONTRACT, NEGLIGENCE OR OTHER
TORTIOUS ACTION, ARISING OUT OF OR IN CONNECTION WITH THE USE OR
PERFORMANCE OF THIS SOFTWARE.

### OpenSSL Apache License 2.0

Copyright 2014-2020 The OpenSSL Project Authors. All Rights Reserved.

Apache License
Version 2.0, January 2004
http://www.apache.org/licenses/

TERMS AND CONDITIONS FOR USE, REPRODUCTION, AND DISTRIBUTION

    1. Definitions.

        "License" shall mean the terms and conditions for use, reproduction, and distribution as defined by Sections 1 through 9 of this document.

        "Licensor" shall mean the copyright owner or entity authorized by the copyright owner that is granting the License.

        "Legal Entity" shall mean the union of the acting entity and all other entities that control, are controlled by, or are under common control with that entity. For the purposes of this definition, "control" means (i) the power, direct or indirect, to cause the direction or management of such entity, whether by contract or otherwise, or (ii) ownership of fifty percent (50%) or more of the outstanding shares, or (iii) beneficial ownership of such entity.

        "You" (or "Your") shall mean an individual or Legal Entity exercising permissions granted by this License.

        "Source" form shall mean the preferred form for making modifications, including but not limited to software source code, documentation source, and configuration files.

        "Object" form shall mean any form resulting from mechanical transformation or translation of a Source form, including but not limited to compiled object code, generated documentation, and conversions to other media types.

        "Work" shall mean the work of authorship, whether in Source or Object form, made available under the License, as indicated by a copyright notice that is included in or attached to the work (an example is provided in the Appendix below).

        "Derivative Works" shall mean any work, whether in Source or Object form, that is based on (or derived from) the Work and for which the editorial revisions, annotations, elaborations, or other modifications represent, as a whole, an original work of authorship. For the purposes of this License, Derivative Works shall not include works that remain separable from, or merely link (or bind by name) to the interfaces of, the Work and Derivative Works thereof.

        "Contribution" shall mean any work of authorship, including the original version of the Work and any modifications or additions to that Work or Derivative Works thereof, that is intentionally submitted to Licensor for inclusion in the Work by the copyright owner or by an individual or Legal Entity authorized to submit on behalf of the copyright owner. For the purposes of this definition, "submitted" means any form of electronic, verbal, or written communication sent to the Licensor or its representatives, including but not limited to communication on electronic mailing lists, source code control systems, and issue tracking systems that are managed by, or on behalf of, the Licensor for the purpose of discussing and improving the Work, but excluding communication that is conspicuously marked or otherwise designated in writing by the copyright owner as "Not a Contribution."

        "Contributor" shall mean Licensor and any individual or Legal Entity on behalf of whom a Contribution has been received by Licensor and subsequently incorporated within the Work.
    2. Grant of Copyright License. Subject to the terms and conditions of this License, each Contributor hereby grants to You a perpetual, worldwide, non-exclusive, no-charge, royalty-free, irrevocable copyright license to reproduce, prepare Derivative Works of, publicly display, publicly perform, sublicense, and distribute the Work and such Derivative Works in Source or Object form.
    3. Grant of Patent License. Subject to the terms and conditions of this License, each Contributor hereby grants to You a perpetual, worldwide, non-exclusive, no-charge, royalty-free, irrevocable (except as stated in this section) patent license to make, have made, use, offer to sell, sell, import, and otherwise transfer the Work, where such license applies only to those patent claims licensable by such Contributor that are necessarily infringed by their Contribution(s) alone or by combination of their Contribution(s) with the Work to which such Contribution(s) was submitted. If You institute patent litigation against any entity (including a cross-claim or counterclaim in a lawsuit) alleging that the Work or a Contribution incorporated within the Work constitutes direct or contributory patent infringement, then any patent licenses granted to You under this License for that Work shall terminate as of the date such litigation is filed.
    4. Redistribution. You may reproduce and distribute copies of the Work or Derivative Works thereof in any medium, with or without modifications, and in Source or Object form, provided that You meet the following conditions:
        (a) You must give any other recipients of the Work or Derivative Works a copy of this License; and
        (b) You must cause any modified files to carry prominent notices stating that You changed the files; and
        (c) You must retain, in the Source form of any Derivative Works that You distribute, all copyright, patent, trademark, and attribution notices from the Source form of the Work, excluding those notices that do not pertain to any part of the Derivative Works; and
        (d) If the Work includes a "NOTICE" text file as part of its distribution, then any Derivative Works that You distribute must include a readable copy of the attribution notices contained within such NOTICE file, excluding those notices that do not pertain to any part of the Derivative Works, in at least one of the following places: within a NOTICE text file distributed as part of the Derivative Works; within the Source form or documentation, if provided along with the Derivative Works; or, within a display generated by the Derivative Works, if and wherever such third-party notices normally appear. The contents of the NOTICE file are for informational purposes only and do not modify the License. You may add Your own attribution notices within Derivative Works that You distribute, alongside or as an addendum to the NOTICE text from the Work, provided that such additional attribution notices cannot be construed as modifying the License.

    You may add Your own copyright statement to Your modifications and may provide additional or different license terms and conditions for use, reproduction, or distribution of Your modifications, or for any such Derivative Works as a whole, provided Your use, reproduction, and distribution of the Work otherwise complies with the conditions stated in this License.
    5. Submission of Contributions. Unless You explicitly state otherwise, any Contribution intentionally submitted for inclusion in the Work by You to the Licensor shall be under the terms and conditions of this License, without any additional terms or conditions. Notwithstanding the above, nothing herein shall supersede or modify the terms of any separate license agreement you may have executed with Licensor regarding such Contributions.
    6. Trademarks. This License does not grant permission to use the trade names, trademarks, service marks, or product names of the Licensor, except as required for reasonable and customary use in describing the origin of the Work and reproducing the content of the NOTICE file.
    7. Disclaimer of Warranty. Unless required by applicable law or agreed to in writing, Licensor provides the Work (and each Contributor provides its Contributions) on an "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied, including, without limitation, any warranties or conditions of TITLE, NON-INFRINGEMENT, MERCHANTABILITY, or FITNESS FOR A PARTICULAR PURPOSE. You are solely responsible for determining the appropriateness of using or redistributing the Work and assume any risks associated with Your exercise of permissions under this License.
    8. Limitation of Liability. In no event and under no legal theory, whether in tort (including negligence), contract, or otherwise, unless required by applicable law (such as deliberate and grossly negligent acts) or agreed to in writing, shall any Contributor be liable to You for damages, including any direct, indirect, special, incidental, or consequential damages of any character arising as a result of this License or out of the use or inability to use the Work (including but not limited to damages for loss of goodwill, work stoppage, computer failure or malfunction, or any and all other commercial damages or losses), even if such Contributor has been advised of the possibility of such damages.
    9. Accepting Warranty or Additional Liability. While redistributing the Work or Derivative Works thereof, You may choose to offer, and charge a fee for, acceptance of support, warranty, indemnity, or other liability obligations and/or rights consistent with this License. However, in accepting such obligations, You may act only on Your own behalf and on Your sole responsibility, not on behalf of any other Contributor, and only if You agree to indemnify, defend, and hold each Contributor harmless for any liability incurred by, or claims asserted against, such Contributor by reason of your accepting any such warranty or additional liability.

END OF TERMS AND CONDITIONS

APPENDIX: How to apply the Apache License to your work.

To apply the Apache License to your work, attach the following boilerplate notice, with the fields enclosed by brackets "[]" replaced with your own identifying information. (Don't include the brackets!) The text should be enclosed in the appropriate comment syntax for the file format. We also recommend that a file or class name and description of purpose be included on the same "printed page" as the copyright notice for easier identification within third-party archives.

Copyright [yyyy] [name of copyright owner]

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.

## crypto-notes fastpq ML-KEM, ML-DSA and SHA-3 engine

`src/fastpq/` and `src/asm/fastpq_*` are derived from
**anthropics/crypto-notes**, commit
**a9d52cd52f439085d5bcb306a8c318cd258878e9**, note
`notes/000003-fast-mlkem-mldsa`, dual-licensed MIT or CC0-1.0. The C files
under `src/fastpq/` are the note's `code/c/` sources minus `cpu.c` and the four
x86 target C files. The shared assembly under `src/asm/fastpq_aarch64_*.S` and
`src/asm/fastpq_x86_64_*.S` is the note's generated output, with symbols
prefixed `baskingspot_fastpq_` and include headers renamed. The four x86 target
files are compiled with Zig's clang at `-O2` and passed through the note's
`tools/loads.awk`, then checked in as `src/asm/fastpq_x86_64_target_*.S`.

Changes for this repository:

- the note's `cpu.c` detection is replaced by the Zig mapping in
  `src/fastpq.zig` over `baskingspot/arch`;
- symbols are prefixed and hidden, and a small freestanding `fastpq_string.h`
  plus `fastpq_bridge.c` supplies the compiler-rt memory entry points;
- the assembly provenance audit permits the generated INT3/BRK padding and
  the AArch64 DIT and barrier instructions;
- the code and generated assembly are otherwise unchanged.

The upstream note's Lean proofs cover its C and assembly; those proofs are not
replayed by this repository.

### MIT License

Copyright (c) 2026 Anthropic PBC

Permission is hereby granted, free of charge, to any person obtaining a copy of
this software and associated documentation files (the "Software"), to deal in
the Software without restriction, including without limitation the rights to
use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of
the Software, and to permit persons to whom the Software is furnished to do so,
subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

## crypto-notes fastp P-384 and P-521 engine

`src/fastp/` and `src/asm/fastp_*` are derived from
**anthropics/crypto-notes**, commit
**a9d52cd52f439085d5bcb306a8c318cd258878e9**, note
`notes/000002-fast-p521-p384`, dual-licensed MIT or CC0-1.0. The C files under
`src/fastp/` are the note's `code/small/c/` implementation minus `cpu.c`.
`src/asm/fastp_aarch64.S` joins the note's two AArch64 assembly parts, and
`src/asm/fastp_x86_64.S` is the x86-64 assembly.

Changes for this repository:

- the note's `cpu.c` detection is replaced by the Zig mapping in `src/fastp.zig`
  over `baskingspot/arch`;
- assembly symbols are prefixed `baskingspot_fastp_` and hidden;
- the one `strlen` call is replaced with a loop, and a freestanding
  `fastp_string.h` declares the compiler-rt memory functions;
- the assembly provenance audit permits the generated INT3 padding, the BRK
  trap on an unknown bytecode instruction, and the AArch64 DIT and barrier
  instructions;
- the arithmetic, generated code, tables, and formulas are otherwise unchanged.

The upstream note's Lean proofs cover its C and Rust implementations, Go
implementation, and shared assembly relative to the note's processor model.
Those proofs are not replayed by this repository.

### MIT License

Copyright (c) 2026 Anthropic PBC

Permission is hereby granted, free of charge, to any person obtaining a copy of
this software and associated documentation files (the "Software"), to deal in
the Software without restriction, including without limitation the rights to
use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of
the Software, and to permit persons to whom the Software is furnished to do so,
subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
