# Production readiness

Crypto primitives for Zig with a native or libcrypto backend. Incubating: the
API is unstable, there is no tag, and nothing here is ready to depend on.

This page answers one question: what does the package actually do, and what
proves it? Claims bind to committed tests and vectors. A later commit inherits
nothing automatically.

## The claim

The libcrypto backends are the production path. `native` is for development and
iteration: no independent security review exists. AES-128-GCM on aarch64 Linux
now uses a stitched kernel; AES-256-GCM and ChaCha20-Poly1305 still run the std
composition (#12).

`-Dcrypto-approved-only=true` is an algorithm policy. It is not a FIPS 140-3
validation claim. Signature verification, key-path code above the primitive, and
all randomness run outside the linked module.

## What works, and the evidence

| Surface                                     | Status                          | Evidence                                                                                                                                                                                                                                                                                                                                                                                                              |
| ------------------------------------------- | ------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| AES-128-GCM, AES-256-GCM, ChaCha20-Poly1305 | Proven                          | NIST CAVP AES-GCM blocks and the RFC 8439 §2.8.2 example on all five lanes. A flipped tag returns `AuthenticationFailed` and zeroes the output. `src/fixtures/aead.txtar`, `src/aead_conformance_tests.zig`                                                                                                                                                                                                           |
| X25519                                      | Proven                          | RFC 7748 §5.2 and §6.1 vectors, Wycheproof tcId 1, and low-order rejection. `src/backend/primitive_tests.zig`                                                                                                                                                                                                                                                                                                         |
| P-256 and P-384 ECDH                        | Proven                          | Wycheproof tcId 1 shared secrets on the libcrypto lanes, off-curve and identity rejection, and a native/libcrypto differential. `src/backend/primitive_tests.zig`, `src/backend/libcrypto_primitive_tests.zig`                                                                                                                                                                                                        |
| ECDSA P-256 and P-384                       | Proven for the seam             | Deterministic and random signing round-trip and verify, native/libcrypto differential. No RFC 6979 known-answer vector is committed. `src/backend/native.zig`, `src/backend/libcrypto_primitive_tests.zig`                                                                                                                                                                                                            |
| Ed25519                                     | Partial                         | Raw-seed sign and verify plus the RFC 8032 §7.1 TEST 1 vector exist as `backend_native.ed25519`. The `crypto.sign` facade does not advertise the scheme. `src/backend/native.zig`                                                                                                                                                                                                                                     |
| ML-KEM-768 and ML-KEM-1024                  | Proven for the native primitive | NIST ACVP key generation, encapsulation, and decapsulation for both sets, including the FIPS 203 §7.3 implicit-rejection path. The ACVP cases call the std primitive directly; the facade has a native/OpenSSL differential and a cross-backend contract test. `src/fixtures/mlkem_acvp.txtar`, `src/backend/native_mlkem_acvp_tests.zig`, `src/backend/native_mlkem_tests.zig`, `src/backend/kem_contract_tests.zig` |
| ML-DSA-44, ML-DSA-65, ML-DSA-87             | Partial                         | One valid and one invalid ACVP verification vector per set, with the vector's context, through `std.crypto.sign.mldsa`. The facade is empty-context only (#13). Signing hedges, so no byte-exact ACVP sigGen evidence. `src/fixtures/mldsa_acvp.txtar`, `src/backend/native_mldsa_acvp_tests.zig`                                                                                                                     |
| SHA-256 and SHA-384                         | Proven                          | 19 NIST CAVP byte-oriented vectors, plus a differential against `std.crypto.hash.sha2` for lengths 0..300, 4 KiB, and 64 KiB, split updates, copy semantics, and HMAC/HKDF. `src/fixtures/sha2_cavp.txtar`, `src/sha2_conformance_tests.zig`, `src/backend/primitive_tests.zig`                                                                                                                                       |
| Native DER and PEM key loaders              | Partial                         | The loaders run under the Zig fuzzer with the valid fixtures as corpus. A 100,000-run pass produced no panic. `src/backend/native_fuzz_tests.zig`                                                                                                                                                                                                                                                                     |
| Entropy                                     | Partial                         | The OS CSPRNG through `arc4random_buf` or `getrandom`, with a panic on failure. No statistical test. `src/entropy.zig`                                                                                                                                                                                                                                                                                                |
| RSA                                         | Not supported on native         | Libcrypto only. #10                                                                                                                                                                                                                                                                                                                                                                                                   |
| Encrypted PEM                               | Not supported on native         | Libcrypto only. #9                                                                                                                                                                                                                                                                                                                                                                                                    |
| Native AES-GCM performance                  | Partial                         | AES-128 on aarch64 Linux with AES and PMULL uses the stitched 4x kernel: 760 ns seal at 4 KiB against 3426 ns before, and 2719 ns at 16 KiB against 12046 ns. AES-256-GCM and ChaCha20-Poly1305 remain on the std composition. #12                                                                                                                                                                                    |
| Native AES-128 key schedule                 | Gap                             | The stitched path expands the key with a table lookup where the reference uses hardware instructions. #15                                                                                                                                                                                                                                                                                                             |
| Independent security review                 | None                            | No third-party review of the native backend exists.                                                                                                                                                                                                                                                                                                                                                                   |

## Running the evidence

`just ci` runs the native suite, both OpenSSL lines, AWS-LC, BoringSSL, and the
lint. `just bench` measures the primitives, `just bench-smoke` proves the suite
builds and runs, and `just fuzz LIMIT` drives the built-in fuzzer.

## Open gaps

- Native RSA-PSS and PKCS#1 v1.5: #10.
- Native encrypted PEM: #9.
- FIPS 204 context strings in the facade: #13.
- Native AES-GCM performance for AES-256 and ChaCha: #12.
- Native AES-128 key schedule timing surface: #15.
