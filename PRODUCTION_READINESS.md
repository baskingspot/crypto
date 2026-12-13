# Production readiness

Crypto primitives for Zig with a native or libcrypto backend. Incubating: the
API is unstable, there is no tag, and nothing here is ready to depend on.

This page answers one question: what does the package actually do, and what
proves it? Claims bind to committed tests and vectors. A later commit inherits
nothing automatically.

## The claim

The libcrypto backends are the production path. `native` is for development and
iteration: no independent security review exists. AES-128-GCM, AES-256-GCM,
and ChaCha20-Poly1305 on aarch64 Linux and x86_64 Linux use stitched kernels
(#12, #17). Native SHA-384 and SHA-512 use ARMv8.2 hardware compression on
aarch64 Linux and AVX2+BMI compression on x86_64 Linux when runtime CPU and OS
feature detection reports support (#22).

`-Dcrypto-approved-only=true` is an algorithm policy. It is not a FIPS 140-3
validation claim. Signature verification, key-path code above the primitive, and
all randomness run outside the linked module.

## What works, and the evidence

| Surface                                     | Status                          | Evidence                                                                                                                                                                                                                                                                                                                                                                                                                                      |
| ------------------------------------------- | ------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| AES-128-GCM, AES-256-GCM, ChaCha20-Poly1305 | Proven                          | NIST CAVP AES-GCM blocks and the RFC 8439 §2.8.2 example on all five lanes. A flipped tag returns `AuthenticationFailed` and zeroes the output; mismatched input and output lengths are rejected before any backend call. `src/fixtures/aead.txtar`, `src/aead_conformance_tests.zig`                                                                                                                                                         |
| X25519                                      | Proven                          | RFC 7748 §5.2 and §6.1 vectors, Wycheproof tcId 1, and low-order rejection. `src/backend/primitive_tests.zig`                                                                                                                                                                                                                                                                                                                                 |
| P-256 and P-384 ECDH                        | Proven                          | Wycheproof tcId 1 shared secrets on the libcrypto lanes, off-curve and identity rejection, and a native/libcrypto differential. `src/backend/primitive_tests.zig`, `src/backend/libcrypto_primitive_tests.zig`                                                                                                                                                                                                                                |
| ECDSA P-256 and P-384                       | Proven for the seam             | Deterministic and random signing round-trip and verify, native/libcrypto differential. No RFC 6979 known-answer vector is committed. `src/backend/native.zig`, `src/backend/libcrypto_primitive_tests.zig`                                                                                                                                                                                                                                    |
| Ed25519                                     | Partial                         | Raw-seed sign and verify plus the RFC 8032 §7.1 TEST 1 vector exist as `backend_native.ed25519`. The `crypto.sign` facade does not advertise the scheme. `src/backend/native.zig`                                                                                                                                                                                                                                                             |
| ML-KEM-768 and ML-KEM-1024                  | Proven for the native primitive | NIST ACVP key generation, encapsulation, and decapsulation for both sets, including the FIPS 203 §7.3 implicit-rejection path. The ACVP cases call the std primitive directly; the facade has a native/OpenSSL differential and a cross-backend contract test. `src/fixtures/mlkem_acvp.txtar`, `src/backend/native_mlkem_acvp_tests.zig`, `src/backend/native_mlkem_tests.zig`, `src/backend/kem_contract_tests.zig`                         |
| ML-DSA-44, ML-DSA-65, ML-DSA-87             | Partial                         | One valid and one invalid ACVP verification vector per set, with the vector's context, through `crypto.mldsa.verifyWithContext` on every lane. Context-bound signing round-trips and rejects a changed context. Signing hedges, so no byte-exact ACVP sigGen evidence. `src/fixtures/mldsa_acvp.txtar`, `src/backend/mldsa_acvp_tests.zig`                                                                                                    |
| SHA-256 and SHA-384                         | Proven                          | 19 NIST CAVP byte-oriented vectors, plus a differential against `std.crypto.hash.sha2` for lengths 0..300, 4 KiB, and 64 KiB, split updates, copy semantics, and HMAC/HKDF. Native SHA-512 runs the same differential. `src/fixtures/sha2_cavp.txtar`, `src/sha2_conformance_tests.zig`, `src/backend/primitive_tests.zig`                                                                                                                    |
| Native DER and PEM key loaders              | Partial                         | The loaders run under the Zig fuzzer with the valid fixtures as corpus. A 100,000-run pass produced no panic. `src/backend/native_fuzz_tests.zig`                                                                                                                                                                                                                                                                                             |
| Entropy                                     | Partial                         | The OS CSPRNG through `arc4random_buf` or `getrandom`, with a panic on failure. No statistical test. `src/entropy.zig`                                                                                                                                                                                                                                                                                                                        |
| RSA                                         | Proven for the seam             | Native RSA-PSS signing and verification plus PKCS#1 v1.5 verification with SHA-256/384/512; 2048/3072-bit sign/verify and 2048-4096-bit verification. Twenty-four representative Wycheproof cases, wrong-key/message/tag controls, and native/libcrypto PSS cross-verification. The private operation is fixed-width and blinded; no independent timing review exists. `src/rsa.zig`, `src/rsa_wycheproof.zig`, `src/backend/native.zig`. #10 |
| Encrypted PEM                               | Proven                          | PBES2/PBKDF2 encrypted PKCS#8 PEM decrypts on native and the libcrypto backends; the native parser supports HMAC-SHA1/224/256/384/512 and AES-128/256-CBC, and the fixture signs after loading. `src/backend/primitive_tests.zig`                                                                                                                                                                                                             |
| Native AEAD performance                     | Partial                         | AES-128 and AES-256 on aarch64 with AES and PMULL use the stitched 4x kernel; AES-256 reads 884/847 ns at 4 KiB from 3430/3494, and 3140/2983 at 16 KiB from 12888/13100. ChaCha20-Poly1305 reads 2609/2687 ns at 4 KiB from 5543/5326, and 9982/10135 at 16 KiB from 21485/20798. On x86_64 with AES-NI, PCLMULQDQ, MOVBE, SSSE3, and AVX, all three use the stitched kernels; no x86_64 benchmark is committed. #12, #17                    |
| Native SHA-384 performance                  | Partial                         | At parity on aarch64 with SHA-512 support: 16 KiB reads 12824 ns against OpenSSL 12812. On x86_64 the AVX2 path is at parity on the same Zen 3 host: 21346 against 21810 ns, and 21823 against 21815 ns in the earlier run. No CI machine exposes SHA512-NI, so that path is not shipped and the gap on SHA512-NI hardware is unmeasured. #22                                                                                                 |
| Native PQC performance                      | Partial                         | ML-KEM-768 keygen/encapsulate/decapsulate: 23/14/20 us native against 145/14/18 OpenSSL; ML-KEM-1024: 37/21/29 against 34/15/23. ML-DSA-65 sign/verify: 276/66 us against 580/128. `just bench`, 8 iterations. No optimization applied. #18                                                                                                                                                                                                   |
| Native AES key schedule                     | Proven                          | The aarch64 and x86_64 paths use the AWS-LC hardware schedules without secret-indexed table lookups. FIPS 197 Appendix A.1 and A.3 round keys and block vectors pass. `src/aes_gcm_armv8.S`, `src/aes_gcm_armv8.zig`, `src/aes_gcm_x86_64.S`, `src/aes_gcm_x86_64.zig`. #15                                                                                                                                                                   |
| Security audit                              | Partial                         | A Cloudflare-method run found one confirmed native DER reader bounds finding and two validation leads (AEAD output length, PEM length narrowing). All three are fixed; the run was budget-limited and did not complete the final critic. The hardening notes remain reviewable in the runner output.                                                                                                                                          |

## Measured parity

Medians from `just bench` and `just bench-openssl`. The aarch64 column is
three 250 ms runs on the development host; the x86_64 column is the CI runner.

| Row                                 |             aarch64 native / OpenSSL |                x86_64 native / OpenSSL |
| ----------------------------------- | -----------------------------------: | -------------------------------------: |
| AES-128-GCM seal, 4 KiB             |                         773 / 746 ns |                           956 / 492 ns |
| AES-128-GCM open, 4 KiB             |                         735 / 716 ns |                           916 / 493 ns |
| AES-128-GCM seal, 16 KiB            |                       2733 / 2689 ns |                         3118 / 1369 ns |
| AES-256-GCM seal, 4 KiB             |                         883 / 849 ns |                          1118 / 534 ns |
| ChaCha20-Poly1305 seal, 4 KiB       |                       2609 / 2395 ns |                         2343 / 1399 ns |
| SHA-256, 4 KiB                      |                       2004 / 1977 ns |                         3238 / 3154 ns |
| SHA-384, 16 KiB                     |                     12824 / 12812 ns |               21346 / 21810 ns (Zen 3) |
| X25519                              |                     37947 / 31712 ns |                       48400 / 35229 ns |
| P-256 ECDH                          |                    106238 / 41434 ns |                      147381 / 58312 ns |
| ECDSA P-256 sign                    |                   111788 / 112559 ns |                     160309 / 170604 ns |
| ML-KEM-768 encapsulate/decapsulate  |    14187 / 19976 vs 11159 / 17223 ns |      23979 / 36187 vs 22963 / 35793 ns |
| ML-KEM-1024 encapsulate/decapsulate |    21046 / 29366 vs 14546 / 22445 ns |      33431 / 49500 vs 30303 / 46712 ns |
| ML-DSA-65 sign/verify               | 272550 / 64372 vs 763411 / 128226 ns | 551524 / 166706 vs 1243590 / 208327 ns |

The aarch64 AEAD and SHA-384 paths are at parity. On x86_64 the SHA-384 AVX2
path is at parity on the same Zen 3 host; no CI machine exposes SHA512-NI, so
that path is not shipped (#22). The x86_64 AEAD paths use the SSE 6x kernels
and are about 2x behind OpenSSL on the CI runner (#21). P-256, X25519, and
ML-KEM-1024 are still behind (#20, #19, #23).

## Running the evidence

`just ci` runs the native suite, both OpenSSL lines, AWS-LC, BoringSSL, and the
lint. `just bench` measures the primitives, `just bench-smoke` proves the suite
builds and runs, and `just fuzz LIMIT` drives the built-in fuzzer.

## Open gaps

No feature gaps. Performance parity gaps are #19, #20, #21, #22, and #23. The independent security review remains.
