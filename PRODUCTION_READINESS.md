# Production readiness

Crypto primitives for Zig with a native or libcrypto backend. Incubating: the
API is unstable, there is no tag, and nothing here is ready to depend on.

This page answers one question: what does the package actually do, and what
proves it? Claims bind to committed tests and vectors. A later commit inherits
nothing automatically.

## The claim

The libcrypto backends are the reference implementation. `native` is the
production target, not a development shim. The independent cross-family
security review of ref `3527720` is recorded in
`docs/slop/SECURITY_REVIEW_3527720.md`. Its confirmed findings and residuals
are fixed. The repository remains incubating: the API is unstable and untagged.

Runtime CPU detection lives in `baskingspot/arch` (#52). AES-128-GCM,
AES-256-GCM, and ChaCha20-Poly1305 use hardware kernels on aarch64 (Linux,
macOS) and x86_64 Linux. On aarch64, the kernels include OpenSSL's unroll8
EOR3 AES-GCM kernel on CPUs with SHA3. On aarch64 Linux with SVE2, ChaCha20
uses the SVE2 `xar` core with a radix-2^26 NEON Poly1305 pass. On x86_64,
AES-GCM prefers the AVX-512/VAES kernel, then the AWS-LC SSE 6x kernel.
ChaCha20-Poly1305 prefers the AVX512F/AVX512-IFMA pair, then the base-2^26
AVX-512 Poly1305, then the AVX2 and SSE stitched kernels (#12, #17, #21, #27,
#48, #50).

Native SHA-256 uses SHA-NI compression on x86_64 Linux when runtime detection
reports support (#24). Native SHA-384 and SHA-512 use ARMv8.2 compression on
aarch64 (Linux, macOS) and AVX2+BMI1+BMI2 compression on x86_64 Linux when
runtime CPU and OS detection reports support (#22, #27). Native P-256 ECDH,
public-key derivation, ECDSA P-256 signing, and ECDSA P-256 verification use
AWS-LC's nistz assembly on aarch64 (Linux, macOS) and x86_64 Linux. x86_64
selects AVX2 table scans and BMI2/ADX arithmetic at runtime. Other targets
retain std (#20, #26, #27, #49). Native X25519 uses AWS-LC's s2n-bignum
variable-point and fixed-base kernels on aarch64 (Linux, macOS) and x86_64
Linux. x86_64 selects BMI2/ADX arithmetic at runtime. aarch64 selects the
high-multiplier-throughput variant on Apple Silicon and Neoverse V1/V2/V3.
Other targets retain std (#19, #27).

On OpenSSL and AWS-LC, `-Dcrypto-approved-only=true` is an algorithm policy.
It is not a FIPS 140-3 validation claim. Native and BoringSSL reject the
option at compile time. Signature verification, key-path code above the
primitive, all randomness, and on OpenSSL the transcript hash and EC key
construction run outside the linked module.

## What works, and the evidence

`crypto.sign.verify` handles ECDSA P-256/P-384, RSA-PSS SHA-256/384/512,
and Ed25519 on all five lanes. Every lane uses the strict std Ed25519
verifier, including rejection of identity and small-order results.

### AES-128-GCM, AES-256-GCM, ChaCha20-Poly1305 — Proven

NIST CAVP AES-GCM blocks, the RFC 8439 §2.8.2 example, and a Wycheproof
ChaCha20-Poly1305 boundary vector run on all five lanes. Native AES-GCM and
x86_64 ChaCha20-Poly1305 match std for every length 0..4097 and at 16 KiB,
including in-place operation. Both aarch64 AES-GCM kernels are forced
independently at lengths 0..64, 127..129, 255..257, 1023..1025, and
16383..16385. The aarch64 stitched and SVE2 two-pass compositions match std
for lengths 0..64, 128, 255, 256, 1024, the 4096 threshold, 8193, 8255,
8704+17, 16383, and 16384. Those tests cover AAD lengths 0, 1, 15, 16, 17, 31,
32, and 33, exact-alias operation at selected sizes, and ciphertext/AAD tamper
rejection. The SVE2 core is forced against NEON at vector and remainder
lengths including 8192. AES-GCM also covers 1000-byte AAD with a partial tail.
A flipped tag returns `AuthenticationFailed` and zeroes the output. Mismatched
input and output lengths are rejected before any backend call. Evidence:
`src/fixtures/aead.txtar`, `src/aead_conformance_tests.zig`,
`src/aes_gcm_native.zig`, `src/aes_gcm_armv8.zig`,
`src/chacha20_poly1305_armv8.zig`, `src/chacha20_poly1305_x86_64.zig`,
`src/backend/aead_tests.zig`.

### X25519 — Proven

RFC 7748 §5.2 and §6.1 vectors, Wycheproof tcId 1, and rejection of every
low-order public encoding pass. Both s2n-bignum variants match std over 64
random scalar/point pairs and public-key recoveries. They pass exact-alias
tests and pass on aarch64 and qemu-x86_64 with `-cpu max`. The generic x86
dispatch passes with `-cpu qemu64`. Evidence: `src/backend/ec_tests.zig`,
`src/x25519_s2n_bignum.zig`.

### P-256 and P-384 ECDH — Proven

Wycheproof tcId 1 shared secrets run on the libcrypto lanes. Native P-256
runs tcId 1 and 3-6, rejects off-curve and identity points, and checks a
native/libcrypto differential. The nistz variable-point path matches std over
128 random scalar/point pairs. The fixed-base table driver matches over 64
random scalars. Both pass on aarch64 and qemu-x86_64 with `-cpu max` and
`-cpu qemu64`. Evidence: `src/backend/ec_tests.zig`,
`src/backend/libcrypto_ec_tests.zig`, `src/p256_nistz.zig`.

### ECDSA P-256 and P-384 — Proven for the seam

Deterministic and random signing round-trip and verification pass across the
facade. The RFC 6979 A.2.5 P-256/SHA-256 vector and a native/libcrypto
differential pass. Native P-256 ECDSA uses `p256_nistz.baseMulX` for signing
and `p256_nistz.doubleScalarMulX` for verification on aarch64 and x86_64
Linux (#26, #49). Signing reads 19.5 us on Neoverse-V3, down from 111.8 us.
Verification reads 50.1/49.9 us on V3, 66.8/64.4 us on N2, and 46.5/42.9 us
on EPYC 9V45 (native/OpenSSL). Evidence: `src/ecdsa.zig`,
`src/p256_nistz.zig`, `src/backend/native.zig`, `src/backend/ec_tests.zig`,
`src/backend/libcrypto_sign_tests.zig`.

### Ed25519 — Proven for the seam

`crypto.sign` constructs keys from raw seeds and raw public keys, extracts
public keys, signs, verifies, and advertises the scheme on all five lanes.
Approved-only libcrypto builds do not advertise it. Native signing uses the
in-tree constant-time fixed-base comb in `src/ed25519.zig` with a 32x8 Niels
table (#47). Verification uses the strict std verifier on every lane. The RFC
8032 §7.1 TEST 1 vector, deterministic round-trip, wrong-message and wrong-key
rejection, PKCS#8 PEM/DER loading, a native/libcrypto differential, and
Valgrind memcheck for key generation and signing pass. Evidence:
`src/backend/native.zig`, `src/backend/openssl_sign.zig`, `src/ed25519.zig`,
`src/backend/ec_tests.zig`, `src/backend/libcrypto_sign_tests.zig`.

### ML-KEM-768 and ML-KEM-1024 — Proven for the native primitive

NIST ACVP key generation, encapsulation, and decapsulation cover both sets,
including the FIPS 203 §7.3 implicit-rejection path. The ACVP cases call the
native primitive directly. Eight random seeds per set match std for key
generation, deterministic encapsulation, valid decapsulation, and implicit
rejection. The facade has a native/OpenSSL differential and a cross-backend
contract test.

Painted-stack regressions allocate before painting and snapshot each operation
before checking it. Caller-storage primitive cases reject residue from `d`,
`z`, `sigma`, the full seed, `m`, both halves of `kr`, complete raw
`s`/`e`/`r`/`e1`/`e2` polynomials, NTT(s)/NTT(r), Decompress(m), and
decapsulation ciphertexts. By-value cases use the same needles except for
documented ABI copies and returned shared secrets. Native facade cases cover
`kemKeyFromSeedInto`, by-value `kemKeyFromSeed`, and decapsulation. Documented
exclusions are by-value argument/return copies (including keys and returned
encapsulation/decapsulation outputs), plus Debug facade decapsulation's
tagged-union key copy. The scalar x86_64 200-byte state buffer and scalar
ARMv8 16-byte offload slot are wiped in assembly. The AVX2 and scalar x86_64
kernels and the scalar ARMv8 kernel match the portable permutation.
`SecretKey.fromBytes` enforces the FIPS 203 section 7.3 canonical `dk_PKE` and
`H(ek)` checks (#55). Evidence: `src/fixtures/mlkem_acvp.txtar`,
`src/mlkem_native.zig`, `src/backend/native_mlkem_acvp_tests.zig`,
`src/backend/native_mlkem_tests.zig`, `src/backend/kem_contract_tests.zig`.

### ML-DSA-44, ML-DSA-65, ML-DSA-87 — Partial

One valid and one invalid ACVP verification vector per set run with the
vector's context through `crypto.mldsa.verifyWithContext` on every lane.
Native uses an in-tree constant-time implementation (`src/mldsa_native.zig`)
over `src/mlkem_keccak.zig` and `stdx.ct`. It matches
`std.crypto.sign.mldsa` bit-for-bit on deterministic/fixed-noise signing
across all three sets and passes Valgrind memcheck with 0 errors.
Context-bound signing round-trips and rejects a changed context. Signing
hedges, so byte-exact ACVP sigGen evidence does not exist.

Painted-stack regressions paint 512 KiB below the stack pointer and run
noinline `signWithContext` and `publicKeyFromSeed` for every set. They reject
the seed, `K`, and every aligned 64-byte window of raw `s1`, NTT(s1), NTT(s2),
and NTT(t0). Removing the caller-owned key wipe fails the probe. Evidence:
`src/mldsa_native.zig`, `src/fixtures/mldsa_acvp.txtar`,
`src/backend/mldsa_acvp_tests.zig`, `src/backend/mldsa_tests.zig` (#30, #53).

### SHA-256, SHA-384, and SHA-512 — Proven

19 NIST CAVP byte-oriented vectors cover SHA-256 (9) and SHA-384 (10). A
differential against `std.crypto.hash.sha2` covers SHA-256, SHA-384, and
SHA-512 for lengths 0..300, 4 KiB, and 64 KiB. It also covers split updates,
copy semantics, and HMAC/HKDF across all lanes. `Sha512` is exposed on native
and libcrypto. The SHA-256 differential and dispatch tests pass under
qemu-x86_64 with `-cpu max` (SHA-NI) and `-cpu qemu64` (std fallback).
Evidence: `src/fixtures/sha2_cavp.txtar`, `src/sha2_conformance_tests.zig`,
`src/backend/sha2_tests.zig`, `src/sha2.zig`, `src/sha2_native.zig` (#36).

### Native DER, PEM, certificate, and RSA parsers — Proven

Safe-mode Zig fuzzing covers variable-length inputs through 8192 bytes, the
PEM decoder's DER capacity. Generated encrypted-PKCS#8 armor reaches
10999-byte PEM inputs at that full decode capacity. Raw DER, clear and
encrypted PEM, PBES2/PBKDF2 nesting, X.509 certificate pairing with valid
P-256 and RSA fixture keys, the certificate SPKI walk, public-key SPKI/PEM
loaders, and RSA public-key DER all receive attacker-shaped bytes. The corpus
includes EC, Ed25519, RSA-2048/3072, certificate, one-iteration PBES2,
over-limit-work-factor, and malformed-parameter fixtures. Certificate DER has
no smaller parser-specific cap than the reader's u32 offset bound. It is
fuzzed to the practical 8192-byte bound, not to 4 GiB. Every x86_64 and
aarch64 CI lane runs `just fuzz 100k`. The `9f661b9` job completed 100,807
runs on x86_64 and 100,947 on aarch64 with no panic or out-of-bounds access.
Evidence: `src/backend/native_key_loader.zig`,
`src/backend/native_key_loader_tests.zig`, `src/backend/native_fuzz_tests.zig`
(#35).

### Constant-time memcheck — Proven for covered paths

Linux Valgrind memcheck (`just memcheck`, x86_64 and aarch64 CI) runs
`stdx.ct.classify` over secret inputs. Covered paths are native
AES-128/256-GCM, the ChaCha20-Poly1305 stitched path, X25519 s2n-bignum,
ML-KEM-768/1024 decapsulation and implicit rejection, ML-DSA-44/65/87
signing, P-256 nistz Booth recoding, table selection, fixed-base scalar
multiplication, ECDSA P-256 deterministic signing, RSA-PSS blinded private
exponentiation (`src/ff.zig`), and PBES2 AES-128/256-CBC decryption plus
PKCS#7 unpadding (`src/aes_ct.zig`). Runs report 0 errors and 0 leaks.
Valgrind clears HWCAP2, so the SVE2 ChaCha core and two-pass composition are
not memcheck-covered. The classified suite covers variable-point P-256 ECDH.
One narrow suppression covers the exceptional-case equality/infinity branch
inherited from AWS-LC `point_add` (#57).

Audited `std.crypto` primitives: P-384 scalar multiplication has no secret
branches in the loop. Only public `rejectIdentity` checks lack `declassify`
in std. Native Ed25519 key generation and signing are covered by a classified
test. Verification uses std. Evidence: `src/ct_memcheck_tests.zig`,
`src/aes_ct.zig`, `src/ecdsa.zig`, `src/ff.zig`, `src/mldsa_native.zig`,
`src/p256_nistz.zig`, `src/valgrind.supp` (#26, #28, #29, #30, #57).

### Entropy — Proven

The OS CSPRNG is `arc4random_buf` where libc provides it, or Linux `getrandom`
(libc wrapper or syscall). Unsupported targets fail at compile time. The
implementation trusts kernel initialization and the OS CSPRNG health design.
It does not add userspace SP 800-90B-style checks: `arc4random_buf` cannot
report failure, `getrandom` with flags=0 waits for initialization, short reads
and `EINTR` are retried, and every other `getrandom` error panics. Entropy
failure is fail-closed. No homegrown statistical test is presented as a
startup or continuous health test. Evidence: `src/entropy.zig`,
`just test-entropy-unsupported` (#34, #44).

### RSA — Proven for the seam

Native RSA-PSS signing and verification plus PKCS#1 v1.5 verification support
SHA-256/384/512. Signing and verification cover 2048 and 3072-bit moduli.
Verification covers 2048-4096-bit moduli. Twenty-four representative
Wycheproof cases, wrong-key and wrong-message controls, and native/libcrypto PSS
cross-verification pass. The private operation is fixed-width and blinded. An
independent Opus 5.5 timing review found no secret-dependent branches in
signing and confirmed the blinding construction. It found that load-time
Miller-Rabin and `e*d` checks branched on key bits. Those checks were removed
in favor of the two-attempt bound, which restores a 7 ms 2048-bit key load
(#33). Evidence: `src/rsa.zig`, `src/rsa_wycheproof.zig`,
`src/backend/native.zig`, `src/backend/libcrypto_sign_tests.zig` (#10).

### Encrypted PEM — Proven

PBES2/PBKDF2 encrypted PKCS#8 PEM decrypts on native and the libcrypto
backends. The native parser supports HMAC-SHA1/224/256/384/512 and
constant-time bitsliced AES-128/256-CBC (`src/aes_ct.zig`) with constant-time
PKCS#7 unpadding. The fixture signs after loading. Every facade lane parses
the bounded PEM/DER parameters before provider dispatch. It rejects a zero or
greater-than-1,000,000 iteration count, malformed PBES2 parameters, or a
non-PBKDF2 KDF with `InvalidDer`. The 1,000,001-iteration, malformed-params,
and scrypt fixtures reject without key derivation. `privateKeyFromDer`
accepts no encrypted PKCS#8 DER on any lane because it has no password
argument. Evidence: `src/aes_ct.zig`, `src/backend/encrypted_key.zig`,
`src/backend/native_key_loader.zig`, `src/backend/ec_tests.zig` (#29, #43).

### Native AES key schedule — Proven

The aarch64 and x86_64 paths use the AWS-LC hardware schedules without
secret-indexed table lookups. FIPS 197 Appendix A.1 and A.3 round keys and
block vectors pass. Evidence: `src/asm/aes_gcm_armv8.S`,
`src/aes_gcm_armv8.zig`, `src/asm/aes_gcm_x86_64.S`,
`src/aes_gcm_x86_64.zig`, `src/aes_gcm_native.zig` (#15).

### scute CLI — Built and installed

`src/main.zig` and `src/scute_speed.zig` implement the native command-line
tool. `zig build` installs `zig-out/bin/scute`. `nix/package.nix` builds the
same binary, and `just package` runs it in the sandbox. On Linux the binary
is static and has no libc dependency. The tool always links the native
backend and ignores `-Dcrypto`. `just check-scute` builds the binary and runs
`scute info`. No committed per-command CLI tests exist.

### Security audit — Reviewed

An independent cross-family review of the settled main at ref `3527720`
covered five surfaces with two model families each. See
`docs/slop/SECURITY_REVIEW_3527720.md`. It found no memory-safety,
authentication, FIPS/RFC conformance, or peer-reachable constant-time defect.
The confirmed defects were ECDSA non-canonical DER, `der.parseU32` sign
padding, RSA zero-padded modulus, libcrypto PBES2 preflight bypass via
oversized DER, and libcrypto key policy and verify divergence. The
stack-residue fixes landed in `d1f32e9`.

Review residuals #53-#57 were fixed: ML-DSA caller-storage signing and stack
wipe (#53), AEAD context storage and temporaries (#54), ML-KEM FIPS 203
section 7.3 load checks (#55), x86_64 ChaCha kernel frame wipe (#56), and
classified P-256 ECDH memcheck coverage with a narrow suppression (#57). The
review predates the arch detection switch (#52, reviewed in its PR) and the
scute tool. No independent review of the current revision ran. The earlier
`security-audit` runner passes used Zig 0.16.0 against a 0.17 repository and a
sandbox too small to build the package. Their source-only findings are
superseded by this review.

## Measured performance

Medians from `just bench` and `just bench-openssl` on the same host. The
Neoverse-V3 column is three 250 ms runs on the development host. The
Neoverse-N2 and EPYC 9V45 columns are single CI runs from `9f661b9`, with
native and OpenSSL in one job. Values are native/OpenSSL nanoseconds, lower is
better. ML-KEM rows are encapsulate/decapsulate native vs OpenSSL. ML-DSA
rows are sign/verify native vs OpenSSL.

| Row                            |         aarch64 V3 native/OpenSSL |          aarch64 N2 native/OpenSSL |   x86_64 EPYC 9V45 native/OpenSSL |
| ------------------------------ | --------------------------------: | ---------------------------------: | --------------------------------: |
| AES-128-GCM seal, 4 KiB        |                         541 / 747 |                         955 / 1045 |                         224 / 262 |
| AES-128-GCM open, 4 KiB        |                         546 / 715 |                         969 / 1057 |                         242 / 280 |
| AES-128-GCM seal, 16 KiB       |                       1925 / 2689 |                        3603 / 3691 |                         682 / 719 |
| AES-256-GCM seal, 4 KiB        |                         641 / 848 |                        1116 / 1203 |                         270 / 311 |
| AES-256-GCM open, 4 KiB        |                         647 / 810 |                        1110 / 1190 |                         288 / 315 |
| AES-256-GCM seal, 16 KiB       |                       2303 / 3099 |                        4232 / 4316 |                         796 / 853 |
| ChaCha20-Poly1305 seal, 4 KiB  |                       2385 / 2392 |                        3550 / 3607 |                        919 / 1100 |
| ChaCha20-Poly1305 seal, 16 KiB |                       8900 / 8837 |                      13399 / 13371 |                       3302 / 3488 |
| SHA-256, 4 KiB                 |                       2003 / 1978 |                        1952 / 1932 |                       2001 / 2105 |
| SHA-384, 16 KiB                |                     12820 / 12820 |                      12462 / 12455 |                     13435 / 14321 |
| X25519                         |                     22234 / 31733 |                      32166 / 37759 |                     16737 / 24498 |
| P-256 ECDH                     |                     36318 / 41480 |                      47731 / 53414 |                     29874 / 35222 |
| ECDSA P-256 sign               |                    19478 / 111993 |                     25377 / 143138 |                    20190 / 106827 |
| ECDSA P-256 verify             |                     50068 / 49929 |                      66813 / 64445 |                     46459 / 42872 |
| Ed25519 sign                   |                     14213 / 19422 |                      16281 / 23039 |                     11265 / 19408 |
| ML-KEM-768 encap/decap         |     8988 / 13062 vs 11163 / 17219 |     13761 / 19838 vs 16784 / 25665 |    10473 / 14281 vs 15862 / 23605 |
| ML-KEM-1024 encap/decap        |    12741 / 18112 vs 14564 / 22452 |     19190 / 27073 vs 21899 / 33508 |    14335 / 19486 vs 20366 / 30807 |
| ML-DSA-65 sign/verify          | 323887 / 57137 vs 774325 / 128351 | 474549 / 81660 vs 1104047 / 177690 | 319609 / 62742 vs 858808 / 149034 |

AES-GCM on aarch64 caches the expanded key and both GHASH tables in the
context. The SHA3 unroll8 EOR3 kernel runs at 512 bytes and above. The 4x
kernel runs below that cutoff or without SHA3. The measured crossover from
#50 is 256 bytes for seal and 256-384 bytes for open. On Neoverse-V3,
OpenSSL's default armcap allowlist omits V3 and uses the 4x kernel. A single
250 ms run on Neoverse-V3 with `OPENSSL_armcap=0x79fd` forced OpenSSL's unroll8
kernel. The forced-OpenSSL seal/open reads were 577/572 ns for AES-128 at
4 KiB and 1956/1952 ns at 16 KiB. AES-256 read 658/669 and 2330/2346 ns. The
native medians for the same rows are 541/546 and 1925/1926 ns for AES-128, and
641/647 and 2303/2310 ns for AES-256. Native is at parity to 6% ahead. On
Neoverse-N2, OpenSSL enables unroll8 by default. Native is ahead on all eight
AES rows there by 1.8-8.6%.

ChaCha20-Poly1305 selects the SVE2 two-pass kernel at 4096 bytes and above on
SVE2 hosts. Other hosts use the stitched kernel. On Neoverse-V3, native/default
OpenSSL seal reads 2385/2392 ns at 4 KiB and 8900/8837 ns at 16 KiB, within
0.7%. Neoverse-N2 reads 3550/3607 at 4 KiB and 13399/13371 at 16 KiB. On EPYC
9V45, native seal reads 919/1100 at 4 KiB and 3302/3488 at 16 KiB. The x86_64 AVX-512
path uses OpenSSL's ChaCha20 AVX512F and Poly1305 AVX512-IFMA kernels. Other
x86 paths use the base-2^26 AVX-512, AVX2, or SSE stitched kernels. The
current CI host has AVX-512, so the no-AVX-512 SSE fallback is tested but not
benchmarked here.

SHA-256 is at parity on aarch64 (2003/1978 on V3, 1952/1932 on N2) and ahead
on EPYC 9V45 (2001/2105 at 4 KiB, 7558/8324 at 16 KiB). SHA-384 at 16 KiB is
at parity on aarch64 (12820/12820 on V3, 12462/12455 on N2) and reads
13435/14321 on EPYC 9V45. No x86 CI host exposes SHA512-NI, so no
SHA512-NI kernel ships and the hardware gap is unmeasured.

X25519 and P-256 ECDH are faster than OpenSSL on all three hosts. ECDSA P-256
signing is much faster (19.5/112.0 us on V3, 25.4/143.1 us on N2, and
20.2/106.8 us on EPYC 9V45). Verification is 0.3-8.4% behind (50.1/49.9,
66.8/64.4, and 46.5/42.9 us). Ed25519 signing is faster (14.2/19.4,
16.3/23.0, and 11.3/19.4 us).

ML-KEM-768 and ML-KEM-1024 are faster on every operation on all three hosts.
ML-KEM-1024 encapsulation reads 12.7/14.6 us on V3, 19.2/21.9 us on N2, and
14.3/20.4 us on EPYC 9V45. ML-DSA-65 signing and verification are faster on
all three hosts. ML-DSA-44 and ML-DSA-87 are not in the
benchmark suite.

## Running the evidence

`just check` runs the native suite in default, baseline CPU, and safe modes.
It also runs the entropy compile-error check, the macOS assembly
cross-assemble, OpenSSL 3.5 and 4.1, AWS-LC, BoringSSL, approved-only OpenSSL
and AWS-LC, `check-scute`, and all linters. `just ci` runs CPU diagnostics,
`just check`, `just package`, the same-host benchmark comparison, and
`just fuzz 100k` on both Linux CI lanes. `just memcheck` runs the Valgrind
constant-time suite on Linux. `just test-fast` runs the native suite in fast
mode. `just bench`, `just bench-smoke`, and `just fuzz LIMIT` are the
benchmark and fuzz tools. `just scute` runs the CLI. `just package` builds
`nix/package.nix` in the sandbox. `just zon2nix` regenerates
`build.zig.zon.nix` after a dependency bump.

## Open gaps

No open GitHub issues. Known evidence limits:

- ML-DSA is Partial. ACVP verification coverage and native/std differentials
  exist, but signing hedges, so no byte-exact ACVP sigGen vector exists.
  ML-DSA-44 and ML-DSA-87 are not in the benchmark suite.
- Native SHA-512 has no SHA512-NI kernel. No CI host exposes that feature.
- The current x86_64 CI host has AVX-512. The no-AVX-512 SSE AEAD fallback is
  tested but not benchmarked. Other non-hardware fallbacks are also unmeasured.
- ECDSA P-256 verification is 0.3-8.4% behind OpenSSL on the three measured
  hosts.
- The independent security review covers ref `3527720`. Later changes are the
  confirmed-finding fixes, the arch detection switch (#52, reviewed in its
  PR), and the scute tool. No independent review of the current revision ran.
- scute has build and `info` checks, but no committed per-command CLI tests.
