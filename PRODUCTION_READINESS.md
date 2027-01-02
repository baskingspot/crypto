# Production readiness

Crypto primitives for Zig with a native or libcrypto backend. The repository is
at the stable stage; the API is pre-1.0 and v0.1.0 is the first release tag.

The libcrypto backends (OpenSSL 3.5 and 4.1, AWS-LC, BoringSSL) are the
reference implementation. `native` is the production target: it links no
libcrypto, needs no headers or library, and implements the same facade with
in-tree code and runtime-dispatched kernels. The independent cross-family
review at ref `3527720` is recorded in
`docs/slop/SECURITY_REVIEW_3527720.md`, and the follow-up delta review at ref
`0c7fc5a` is recorded in `docs/slop/SECURITY_REVIEW_0c7fc5a.md`; all
actionable findings from both are fixed, and accepted limits are listed
below and in that record. No open GitHub issues remain.

## At a glance

| Surface                            | Status                          | Main evidence                                                     |
| ---------------------------------- | ------------------------------- | ----------------------------------------------------------------- |
| AES-128/256-GCM, ChaCha20-Poly1305 | Proven                          | CAVP, RFC 8439, Wycheproof, length and failure contracts          |
| X25519                             | Proven                          | RFC 7748, Wycheproof, low-order rejection                         |
| P-256, P-384, and P-521 ECDH       | Proven                          | Wycheproof, point validation, native/libcrypto differential       |
| ECDSA P-256, P-384, and P-521      | Proven for the seam             | RFC 6979, DER strictness, native/libcrypto differential           |
| Ed25519                            | Proven for the seam             | RFC 8032, raw and PKCS#8 keys, memcheck                           |
| ML-KEM-768 and ML-KEM-1024         | Proven for the native primitive | ACVP, implicit rejection, stack-residue checks                    |
| ML-DSA-44/65/87                    | Partial                         | ACVP verification; no byte-exact sigGen vector                    |
| SHA-256, SHA-384, SHA-512          | Proven                          | CAVP for SHA-256 and SHA-384, differential for SHA-512            |
| Key parsers                        | Proven                          | DER, PEM, PBES2, certificate and RSA parsing, fuzzed              |
| Constant-time memcheck             | Proven for covered paths        | Valgrind memcheck with `stdx.ct.classify`                         |
| Entropy                            | Proven                          | OS CSPRNG; unsupported targets fail at compile time               |
| RSA                                | Proven for the seam             | PSS, PKCS#1 v1.5, and OAEP-SHA-256, Wycheproof                    |
| Encrypted PEM                      | Proven                          | PBES2/PBKDF2 with bounded work factors                            |
| scrypt                             | Proven                          | RFC 7914 vectors on native and libcrypto, bounded parameters      |
| HPKE base mode                     | Proven                          | RFC 9180 and draft-ietf-hpke-pq vectors, all KEM suites           |
| Ed25519 to X25519                  | Proven                          | Independent conversion vectors, small-order and invalid encodings |
| AES key schedule                   | Proven                          | FIPS 197 vectors, no secret-indexed tables                        |
| Self-signed X.509                  | Proven for the seam             | libcrypto and `std.crypto.Certificate` verification, pinned bytes |
| P-384 test CA and TLS leaves       | Test profile only               | `std.crypto.Certificate`, OpenSSL, and local mutual TLS           |
| scute CLI                          | Built and installed             | `just check-scute` (round-trip CLI tests), `just package`         |
| Security review                    | Reviewed                        | Independent reviews at refs `3527720` and `0c7fc5a`               |

## What the native backend runs

Runtime CPU detection is provided by `baskingspot/arch`. On aarch64, native
AES-GCM uses OpenSSL's unroll8 EOR3 kernel when SHA3 is present and the 4x
kernel otherwise; ChaCha20-Poly1305 uses OpenSSL's SVE2 `xar` core with a
NEON Poly1305 pass on Linux SVE2 hosts. On x86_64 Linux, AES-GCM prefers the
AVX-512/VAES kernel and falls back to the AWS-LC SSE 6x kernel;
ChaCha20-Poly1305 prefers the AVX512F and AVX512-IFMA pair, then the
base-2^26 AVX-512 Poly1305, then the AVX2 and SSE kernels.

SHA-256 uses SHA-NI on x86_64 Linux. SHA-384 and SHA-512 use ARMv8.2
compression on aarch64 Linux and macOS, and AVX2+BMI1+BMI2 compression on
x86_64 Linux. P-256 ECDH, public-key derivation, signing, and verification use
AWS-LC's nistz assembly on aarch64 Linux and macOS and x86_64 Linux; x86_64
selects AVX2 table scans and BMI2/ADX arithmetic at runtime. P-384 ECDH,
public-key derivation, signing, and verification use the vendored
crypto-notes fastp engine (C plus generated shared assembly) on aarch64 Linux
and macOS and x86_64 Linux, with the backend selected from CPU features at
runtime. P-521 uses the same fastp engine for ECDH, public-key derivation,
signing, and verification; its ECDSA path has no std fallback, so
`supportsCurve(.p521)` is false where fastp is not compiled. ML-KEM-768/1024
and ML-DSA-44/65/87 use the vendored crypto-notes fastpq engine on the same
platforms, with the in-tree Zig implementations as the fallback on other
targets. X25519 uses AWS-LC's s2n-bignum kernels with the same platform split
and the high-multiplier-throughput variant on Apple Silicon and Neoverse
V1/V2/V3. Other targets keep the std implementations.

`-Dcrypto-approved-only=true` is an algorithm policy on OpenSSL and AWS-LC,
not a FIPS 140-3 validation claim. It hides ChaCha20-Poly1305, X25519, and
Ed25519. Native and BoringSSL reject the option at compile time. Signature
verification, ECDSA signing (the scalar is exported and signed in-tree),
key-path code above the primitive, OS entropy from `entropy.fill`, and on OpenSSL the
transcript hash and EC key construction run outside the linked module.
Capability predicates (`supports*`, `hpke.supports`, `mldsa.supports*`)
report the policy; callers gate on them, and primitive calls are not refused
on an approved-only build.

## Evidence

### Symmetric encryption and hashing

Native AES-GCM and x86_64 ChaCha20-Poly1305 match std for every length 0..4097
and at 16 KiB, including in-place operation. Both aarch64 AES-GCM kernels are
forced independently at 0..64 and around 128, 256, 1024, and 16384 bytes. The
aarch64 stitched and SVE2 two-pass compositions match std over 0..64 plus 128,
255, 256, 1024, the 4096 threshold, 8193, 8255, 8704+17, 16383, and 16384, with
partial AAD, exact-alias operation, and tamper rejection. The SVE2 core is
also forced against NEON at vector and remainder lengths including 8192.
AES-GCM covers 1000-byte AAD with a partial tail. A flipped tag returns
`AuthenticationFailed` and zeroes the output; mismatched lengths are rejected
before the backend call.

19 NIST CAVP byte vectors cover SHA-256 (9) and SHA-384 (10). A differential
against `std.crypto.hash.sha2` covers SHA-256, SHA-384, and SHA-512 for
lengths 0..300, 4 KiB, and 64 KiB, split updates, copy semantics, and
HMAC/HKDF on every lane. The SHA-256 dispatch tests pass under qemu-x86_64 with
`-cpu max` and `-cpu qemu64`.

The aarch64 and x86_64 AES key schedules use the AWS-LC hardware paths without
secret-indexed table lookups, checked against FIPS 197 Appendix A.1 and A.3.

### Curves and signatures

X25519 passes the RFC 7748 §5.2 and §6.1 vectors, Wycheproof tcId 1, and every
low-order public encoding. Both s2n-bignum variants match std over 64 random
scalar/point pairs and public-key recoveries, including exact-alias tests.
They pass on aarch64 and qemu-x86_64 with `-cpu max`; the generic x86 dispatch
passes with `-cpu qemu64`.

P-256, P-384, and P-521 ECDH pass Wycheproof vectors. Native P-256 runs tcId 1
and 3-6, native P-384 runs tcId 1, and native P-521 runs a Wycheproof ECDH
vector; all reject off-curve and identity points and check a native/libcrypto
differential. Native P-384 public-key derivation also matches std's base-point
multiplication on the fixed test scalar. The nistz variable-point path matches
std over 128 random scalar/point pairs, and the fixed-base table driver matches
over 64 random scalars. Both pass on aarch64 and qemu-x86_64.

Deterministic and random ECDSA signing round-trip and verify through the
facade. P-256/SHA-256 matches RFC 6979 A.2.5, and native P-256 uses
`p256_nistz.baseMulX` for signing and `p256_nistz.doubleScalarMulX` for
verification on aarch64 and x86_64 Linux. Native P-384 signing and verification
use the vendored fastp engine; RFC 6979 nonce generation remains in
`src/ecdsa.zig`. P-521 signing and verification use `src/p521.zig` and the same
fastp engine; the deterministic signature matches RFC 6979 A.2.7 for
SHA-512 with message `sample`, and a Wycheproof P-521 verification vector
passes. Ed25519 constructs keys from raw
seeds and public keys, loads PKCS#8 PEM/DER, and advertises the scheme on every
lane; native signing uses the in-tree fixed-base comb in `src/ed25519.zig`,
while verification uses the strict std verifier on every lane. Approved-only
libcrypto builds do not advertise Ed25519.

Native RSA-PSS signing and verification and PKCS#1 v1.5 verification cover
SHA-256/384/512. Signing and verification cover 2048 and 3072-bit moduli;
verification covers 2048-4096-bit moduli. Twenty-four Wycheproof cases,
wrong-key and wrong-message controls, and native/libcrypto PSS
cross-verification pass. The private operation is fixed-width and blinded; an
independent Opus 5.5 timing review found no secret-dependent branches in
signing. Load-time Miller-Rabin and `e*d` checks were removed because they
branched on key bits, and the two-attempt bound keeps a 2048-bit key load near
7 ms.

RSA-OAEP-SHA-256 passes every case in the C2SP Wycheproof
`rsa_oaep_2048_sha256_mgf1sha256_test.json` file: valid plaintexts with and
without labels, constructed encodings, invalid padding, and invalid
ciphertexts. Every invalid case returns `DecryptionFailed`. An independent
encryption vector matches the age `ssh-rsa` label, and round trips cover 2048,
3072, and 4096-bit keys. Valgrind memcheck classifies the private exponent and
reports 0 errors on the decrypt and padding-check path. The public decoding
serializer has no branch on secret limbs.

### Adaptations

`crypto.ed25519` converts Ed25519 keys to X25519. Independent arithmetic
vectors cover four RFC 8032 keys, every canonical small-order point, and both
sign bits. Non-canonical `y`, negative zero, and off-curve encodings are
rejected. Canonical low-order points map to their Montgomery value, matching
Go's `filippo.io/edwards25519` `BytesMontgomery`.

scrypt passes RFC 7914 vectors 1-3 on native, OpenSSL 3.5/4.1, AWS-LC, and
BoringSSL. Vector 4 needs 1 GiB of scratch and is not part of the routine
suite. Parameters are validated identically on every lane before dispatch:
`log2_n` above the caller cap returns `WorkFactorTooHigh`, and impossible or
oversized parameters return `WeakParameters`. Native scratch allocations go
through a wipe-on-free allocator; libcrypto receives the exact `Blen + Vlen`
value as `maxmem`.

HPKE base mode passes RFC 9180 Appendix A.5 (DHKEM(P-256), HKDF-SHA256,
ChaCha20-Poly1305) and draft-ietf-hpke-pq Appendix A.4 and A.5
(MLKEM768-P256 KEM and MLKEM768-X25519 base mode) on native and every
libcrypto lane. The X-Wing and MLKEM768-P256 KEMs compose the selected
backend's ML-KEM, P-256, and X25519 primitives, so the native lane runs the
in-tree kernels and libcrypto lanes run the provider. All three age suites
round trip and reject tampered ciphertexts, wrong info, wrong keys, and short
buffers.

### Key formats and parsers

The private-key loaders read PKCS#8, SEC1, and PKCS#1 from PEM or DER for
P-256, P-384, P-521, Ed25519, and two-prime RSA keys from 2048 to 4096 bits.
P-521 private-key files may carry a compressed embedded public point; raw
public keys and SPKI public keys must use the uncompressed SEC1 encoding.
`privateKeyFromPemWithPassword` handles PBES2/PBKDF2 encrypted PKCS#8 PEM with
HMAC-SHA1/224/256/384/512 and AES-128/256-CBC. Every facade lane parses the
bounded PEM/DER parameters before provider dispatch and rejects zero or
greater-than-1,000,000 PBKDF2 iterations, malformed PBES2 parameters, and
non-PBKDF2 KDFs with `InvalidDer`. The 1,000,001-iteration, malformed-params,
and scrypt fixtures reject before key derivation. Legacy OpenSSL encrypted PEM
is unsupported on native; encrypted PKCS#8 DER is rejected by
`privateKeyFromDer` because it has no password argument. Public keys load
through SPKI DER or PEM, and `privateKeyPairsWithCertificate` checks a private
key against one leaf certificate.

`x509.selfSignedDer` writes self-signed P-256, P-384, and Ed25519 certificates.
For P-256 and Ed25519, the output is checked by `std.crypto.Certificate` on every lane, and by each linked
libcrypto's parser and path verifier for TLS client and server purposes,
hostname, and IP address. A pinned SHA-256 of the DER holds every backend to
the same bytes. AWS-LC and BoringSSL verify an `end_entity` certificate against
itself only with `X509_V_FLAG_PARTIAL_CHAIN`; a `ca` certificate needs no flag.
`std.crypto.Certificate` does not check extensions other than the subject
alternative name.

`x509.issueDer` accepts a self-signed P-384 test CA without SANs or extended
key usage (#69). It checks the CA profile and self-signature against the
supplied key. It issues only P-384 end entities. `src/x509.zig` checks the
URI tag and bytes, authority key identifier, validity bounds, and key matches.
`tools/scute_mtls_test.py` uses fresh keys and strict OpenSSL path checks.
It checks both TLS roles, rejects the opposite role, and runs a mutual TLS
handshake with memory BIOs. It also checks that a key mismatch leaves no files.

Safe-mode fuzzing feeds variable-length inputs through 8192 bytes, the PEM
decoder's DER capacity; generated encrypted-PKCS#8 armor reaches 10999-byte
PEM inputs. Raw DER, clear and encrypted PEM, PBES2/PBKDF2 nesting, X.509
certificate pairing, the SPKI walk, public-key loaders, and RSA public-key DER
all receive attacker-shaped bytes. Certificate DER has no parser-specific cap
smaller than the reader's u32 offset bound, so it is fuzzed to 8192 bytes
rather than 4 GiB. Every x86_64 and aarch64 CI lane runs `just fuzz 100k`; the
`9f661b9` run completed 100,807 runs on x86_64 and 100,947 on aarch64 without
a panic or out-of-bounds access.

### Post-quantum

ML-KEM-768 and ML-KEM-1024 pass NIST ACVP key generation, encapsulation, and
decapsulation, including the FIPS 203 §7.3 implicit-rejection path on the
native primitive and on the fastpq engine directly. Eight random seeds per set
match std for key generation, deterministic encapsulation, valid
decapsulation, and implicit rejection. The facade has a native/OpenSSL
differential and a cross-backend contract test.
`SecretKey.fromBytes` enforces the FIPS 203 section 7.3 canonical `dk_PKE` and
`H(ek)` checks. The native `KemKey` handle is a 65-byte struct holding the
parameter set and the 64-byte `d || z` seed; `kemPublic` and `kemDecapsulate`
expand the key pair on demand and zero it before returning.

Painted-stack regressions allocate before painting and snapshot each operation
before checking it. Caller-storage primitive cases reject residue from `d`,
`z`, `sigma`, the full seed, `m`, both halves of `kr`, raw
`s`/`e`/`r`/`e1`/`e2` polynomials, NTT(s)/NTT(r), Decompress(m), and
decapsulation ciphertexts. By-value cases use the same needles except for
documented ABI copies and returned shared secrets; facade public-key derivation
and decapsulation derive and zero their temporary key pair. The scalar x86_64
200-byte state buffer and scalar ARMv8 16-byte offload slot are wiped in
assembly. The AVX2 and scalar x86_64 kernels and the scalar ARMv8 kernel match
the portable permutation.

ML-DSA-44, ML-DSA-65, and ML-DSA-87 run one valid and one invalid ACVP
verification vector per set, with the vector's context, through
`crypto.mldsa.verifyWithContext` on every lane. Native uses the vendored
fastpq engine on supported targets and the in-tree implementation over
`src/mlkem_keccak.zig` and `stdx.ct` on other targets; the fallback matches
`std.crypto.sign.mldsa` bit-for-bit on deterministic/fixed-noise signing across
all three sets and passes memcheck with 0 errors. Fastpq public keys match the
OpenSSL fixture seeds. Context-bound signing round-trips and rejects a changed
context. Signing hedges, so no byte-exact ACVP sigGen vector exists.
Painted-stack regressions paint 512 KiB below the stack pointer and run
noinline `signWithContext` and `publicKeyFromSeed` for every set, rejecting the
seed, `K`, and every aligned 64-byte window of raw `s1`, NTT(s1), NTT(s2), and
NTT(t0).

### Constant time, entropy, and review

Linux Valgrind memcheck (`just memcheck`) classifies secret inputs and covers
native AES-128/256-GCM (including `encrypt2` and the directional contexts),
the ChaCha20-Poly1305 stitched path, X25519 s2n-bignum, ML-KEM-768/1024
decapsulation and implicit rejection, ML-DSA-44/65/87 signing, P-256 nistz
Booth recoding, table selection, fixed-base scalar multiplication, ECDSA
P-256 deterministic signing, native fastp ECDSA P-384 and P-521 deterministic
signing (aarch64 generic NEON; x86_64 portable C plus forced MULX and
MULX|AVX2 fields), RSA-PSS blinded private exponentiation, and PBES2
AES-128/256-CBC decryption plus PKCS#7 unpadding. Runs report 0 errors and
0 leaks. On aarch64 the fastp test runs Valgrind over the generic NEON
P-384/P-521 routines (DIT-selected and SVE2 variants are masked by Valgrind's
HWCAP view). On x86_64 Valgrind's synthetic CPUID has no ADX, so the default
test selects the portable C field; a second test forces the `fp_mulx` and
`fp_mulx | fp_avx2` CPU bits and reinitializes the curve states, covering the
MULX and AVX2 assembly fields. IFMA/AVX-512 variants remain outside this lane.
Valgrind clears HWCAP2, so the SVE2 ChaCha core, the unroll8 GCM kernel, and the
fastp/fastpq variants that need those features are not memcheck-covered. The classified suite covers
variable-point P-256 ECDH; one narrow suppression names the exceptional-case
equality/infinity branch inherited from AWS-LC's `point_add`. The vendored
fastpq ML-KEM/ML-DSA engine remains outside the Valgrind suite. The fastpq
path has no committed painted-stack or memcheck test; the 0c7fc5a reviewers
ran probes that reported no residue on the runnable targets, and Valgrind
errors only in the upstream s1/s2 rejection sampler. Their upstream Lean
proofs cover the C and assembly in their processor models; this repository
does not replay those proofs. The assembly sets MXCSR and PSTATE.DIT around
work on keys and nonces, and P-384 and P-521 ECDH each draw a fresh 32-byte
blinding seed from `entropy` per call. Fastp routines use up to 56 KiB of
stack and fastpq signing can reach about 170 KiB; reserve 192 KiB for a fastpq
signing thread.

The optional `rng.warm()` call draws one byte from the linked provider RNG.
It does nothing on native. Provider operations such as ML-KEM key generation
can use that RNG independently of `entropy.fill`.

Entropy uses `arc4random_buf` where libc provides it and Linux `getrandom`
otherwise; unsupported targets fail at compile time. Short reads and `EINTR`
retry, and every other `getrandom` error panics, so entropy failure is
fail-closed. The code trusts the kernel CSPRNG rather than adding userspace
SP 800-90B-style health tests.

The independent review at ref `3527720` covered five surfaces with two model
families each. It found no memory-safety, authentication, FIPS/RFC conformance,
or peer-reachable constant-time defect. Confirmed defects were ECDSA
non-canonical DER, `der.parseU32` sign padding, RSA zero-padded modulus,
libcrypto PBES2 preflight bypass via oversized DER, and libcrypto key policy
and verify divergence; those and the stack-residue fixes landed in `d1f32e9`.
Residuals #53-#57 were fixed: ML-DSA caller-storage signing and stack wipe,
AEAD context storage and temporaries, ML-KEM FIPS 203 section 7.3 load checks,
x86_64 ChaCha frame wipe, and classified P-256 ECDH memcheck coverage with a
narrow suppression.

The follow-up review at ref `0c7fc5a` covered the delta since `3527720` (fastp
and fastpq integration, P-521, AEAD contexts and `encrypt2`, HMAC, HPKE,
scrypt, RSA-OAEP, Ed25519 conversion, scute, and the assembly refresh) with
Opus 5.6 on five surfaces and targeted Mythos 5.2 passes on curves and
post-quantum. It found no peer-reachable memory-safety or authentication
defect. Findings fixed: a libcrypto SPKI double free on policy rejection, the
native scrypt `r * p` overflow, the scute P-521 keygen buffer overflow,
missing OS-state gating in `arch` x86 AVX10/SHA-512 detection and missing
macOS DIT/SB/SME detection, libcrypto EC SPKI and private-key policy
divergence, strict ECDSA DER and error mapping, by-value EC key stack residue,
AEAD `encrypt2`/tag aliasing, AEAD/HMAC stack residue, the `test-qemu-sse`
lane, scrypt bounds documentation, HPKE/RSA-OAEP stack residue, malformed
ML-KEM recipient key classification, secret-file permissions and symlink
handling in scute, scute parser and option validation, canonical PBES2
parsing, the assembly audit tool, and fuzz/CLI coverage. The fixes landed in
arch `40c8879` and the crypto commits after `96301d3`.

`scute` is the native CLI in `src/main.zig` and `src/scute_speed.zig`. `zig
build` installs `zig-out/bin/scute`; `nix/package.nix` builds the same binary
and `just package` runs it in the sandbox. On Linux the binary is static with
no libc dependency. It always links the native backend and ignores `-Dcrypto`.
`just check-scute` builds it, runs `scute info`, and runs
`tools/scute_cli_test.sh`, which checks `scute cert self-signed` output with the
`openssl` command.

## Test map

The evidence lives beside the code, mostly under `src/`:

- AEAD vectors and contracts: `src/aead_conformance_tests.zig`,
  `src/backend/aead_tests.zig`, and the kernel files under `src/`.
- SHA-2 and AES schedule: `src/sha2_conformance_tests.zig`,
  `src/backend/sha2_tests.zig`, `src/sha2_native.zig`, and
  `src/aes_gcm_native.zig`.
- Curves and signatures: `src/backend/ec_tests.zig`,
  `src/backend/libcrypto_ec_tests.zig`, `src/backend/libcrypto_sign_tests.zig`,
  `src/p256_nistz.zig`, `src/ecdsa.zig`, `src/p521.zig`, `src/ed25519.zig`, and
  `src/rsa_wycheproof.zig`.
- Key parsing, RSA-OAEP, scrypt, and fuzzing: `src/backend/native_key_loader.zig`,
  `src/backend/native_key_loader_tests.zig`, `src/backend/encrypted_key.zig`,
  `src/rsa_oaep_wycheproof.zig`, `src/scrypt_tests.zig`, and
  `src/backend/native_fuzz_tests.zig`.
- Certificates: `src/x509.zig`, `src/der.zig`, `src/backend/libcrypto_x509_tests.zig`,
  and `tools/scute_mtls_test.py`.
- HPKE and Ed25519 conversion: `src/hpke.zig`, `src/ed25519_convert.zig`, and
  `src/scrypt_params.zig`.
- Post-quantum: `src/mlkem_native.zig`, `src/mldsa_native.zig`,
  `src/backend/native_mlkem_acvp_tests.zig`, `src/backend/mldsa_acvp_tests.zig`,
  `src/backend/kem_contract_tests.zig`, and the ACVP fixtures under
  `src/fixtures/`.
- Constant time and entropy: `src/ct_memcheck_tests.zig`, `src/aes_ct.zig`,
  `src/ff.zig`, `src/valgrind.supp`, and `src/entropy.zig`.

## Performance

These are same-host wall-clock medians in nanoseconds, native / OpenSSL. The
Neoverse-V3 column is three 250 ms runs on the development host. The
Neoverse-N2 and EPYC 9V45 columns are single CI runs from `9f661b9`, with
native and OpenSSL in the same job. ML-KEM rows are encapsulate/decapsulate,
and ML-DSA rows are sign/verify, each with native first and OpenSSL second.
Lower is better. The native ML-KEM rows predate #61; decapsulation now also
derives the key pair from the 64-byte seed on each call.

| Row                            |                        aarch64 V3 |                         aarch64 N2 |                  x86_64 EPYC 9V45 |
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

AES-GCM on aarch64 caches the expanded key and one 192-byte GHASH table
packing both kernel layouts in the context. The SHA3 unroll8 kernel is
selected at 16 bytes and above; the 4x kernel runs below that threshold or
without SHA3. The measured crossover is 256 bytes for seal and 256-384 bytes
for open. On
Neoverse-V3, OpenSSL's default armcap
allowlist omits V3 and uses the 4x kernel. Forcing its unroll8 kernel with
`OPENSSL_armcap=0x79fd` in one 250 ms run gave forced-OpenSSL seal/open times
of 577/572 ns for AES-128 at 4 KiB and 1956/1952 at 16 KiB, and 658/669 and
2330/2346 ns for AES-256; the native medians are 541/546, 1925/1926, 641/647,
and 2303/2310 ns. Native is at parity to 6% ahead there. Neoverse-N2 enables
unroll8 by default, and native leads all eight AES rows there by 1.8-8.6%.

ChaCha20-Poly1305 selects the SVE2 two-pass kernel at 4096 bytes and above on
SVE2 hosts and uses the stitched kernel elsewhere. V3 is within 0.7% of
OpenSSL, N2 is at parity, and EPYC is ahead. The x86_64 AVX-512 path uses
OpenSSL's ChaCha20 AVX512F and Poly1305 AVX512-IFMA kernels; other x86 paths
use the base-2^26 AVX-512, AVX2, or SSE kernels. The current x86_64 CI host
has AVX-512, so the no-AVX-512 SSE fallback is tested but not benchmarked.

SHA-256 is at parity on aarch64 and ahead on EPYC 9V45. SHA-384 at 16 KiB is
at parity on aarch64 and ahead on EPYC 9V45. No x86 CI host exposes
SHA512-NI, so no such kernel ships and that hardware is unmeasured. X25519,
P-256 ECDH, ECDSA P-256 signing, Ed25519 signing, ML-KEM-768/1024, and
ML-DSA-65 are at parity or ahead on all three hosts. ECDSA P-256 verification
is 0.3-8.4% behind. ML-DSA-44 and ML-DSA-87 are not in the benchmark suite.

On the aarch64 V3 host, the vendored P-384 engine takes 52.4 µs for ECDH,
16.0 µs for ECDSA signing, and 58.6 µs for verification (250 ms medians). The
same host's OpenSSL 3.5.9 lane takes 558, 314 and 482 µs. P-521 takes 78.8 µs
for ECDH, 27.0 µs for ECDSA signing, and 89.0 µs for verification; the OpenSSL
lane takes 1382, 27.0 and 1145 µs (ECDSA signing is the in-tree fastp signer
on every lane). On the same V3 host, fastpq takes 5.9 µs for ML-KEM-768
keygen, 6.4 µs for encapsulation, 12.9 µs for decapsulation, 72.9 µs for
ML-DSA-65 signing, and 19.7 µs for verification. P-384, P-521, ML-KEM, and
ML-DSA are not measured on the other two hosts yet.

## Running the evidence

`just check` runs the native suite in default, baseline CPU, and safe modes,
the entropy compile-error check, the macOS assembly check, the vendored
assembly audit (`just check-asm`), OpenSSL 3.5 and 4.1, AWS-LC, BoringSSL,
approved-only OpenSSL and AWS-LC, `check-scute`, and all linters. `just ci` adds CPU diagnostics, `just package`, the benchmark
comparison, and `just fuzz 100k` on both Linux CI lanes. `just memcheck` runs
the Valgrind constant-time suite on Linux. `just test-fast`, `just bench`,
`just bench-smoke`, `just fuzz LIMIT`, `just scute`, and `just package` are
also available. `just doc` builds the guide and API reference into
`zig-out/site/crypto/`; `just guide` serves them with live reload.

## Limits and open gaps

No open GitHub issues. The known limits and evidence gaps are:

- ML-DSA is Partial: signing hedges, so no byte-exact ACVP sigGen vector
  exists. ML-DSA-44 and ML-DSA-87 are not benchmarked.
- SHA-512 has no SHA512-NI kernel, and no CI host exposes that feature.
- The current x86_64 CI host has AVX-512. The no-AVX-512 SSE AEAD fallback and
  the other non-hardware fallbacks are tested but not benchmarked.
- ECDSA P-256 verification is 0.3-8.4% behind OpenSSL on the three measured
  hosts.
- P-384 and P-521 use the vendored crypto-notes fastp engine on aarch64 Linux
  and macOS and x86_64 Linux. ML-KEM and ML-DSA use the related fastpq engine
  on the same targets. The integrated builds were reviewed at `0c7fc5a`; the
  upstream Lean proofs are not replayed here. fastp uses up to 56 KiB of stack
  and fastpq signing up to about 170 KiB; reserve 192 KiB. Both initialise
  lazily, and curve initialisation is a spin wait that is not fork-safe. The
  fastpq s1/s2 rejection sampler branches on rejection counts, which upstream
  documents as permitted. `-ffixed-x18` does not stop Zig from allocating x18
  on the fastpq portable target, which is not a production target; the
  production aarch64 and x86-64 targets passed the upstream residue tests.
  x86_64 fastpq returns with MXCSR exception flags set, as upstream documents.
  On Granite Rapids, Emerald Rapids and client cores with the same prefetcher,
  callers must disable speculative store bypass process-wide; this crate does
  not provide that call. On native, P-521 has no std fallback where fastp is
  not compiled, so it is unavailable on other targets. Libcrypto builds still
  provide P-521 ECDH and key handles where the library supports them, but
  P-521 ECDSA signing uses fastp and advertises `ecdsa_p521_sha512` only when
  fastp is compiled. P-521 raw public keys and SPKI public keys accept only
  uncompressed SEC1 points; compressed embedded points in private-key files
  are accepted.
- The two independent reviews at refs `3527720` and `0c7fc5a` are recorded in
  `docs/slop/`. All actionable findings are fixed; accepted limits are listed
  in this section and in `docs/slop/SECURITY_REVIEW_0c7fc5a.md`. The `0c7fc5a`
  pass used Opus 5.6 and Mythos 5.2 (both Anthropic); the `3527720` pass
  carried two model families on each surface. A follow-up Opus 5.6
  verification pass found three remaining defects after the first fix
  round; they are fixed.
- scute has build, `info`, and per-command round-trip CLI tests in
  `tools/scute_cli_test.sh`, run by `just check-scute`. Secret outputs are
  created mode 0600 and exclusively; `--force` overwrites them. `scute cert
  self-signed` writes its four files sequentially, so a partial failure can
  leave mixed old and new files.
- Key constructors such as `privateKeyFromSecret` return the key handle by
  value. A caller that keeps that temporary outside its own key variable can
  leave a copy on its stack; pass the handle to facade functions by pointer
  and wipe or free it when finished.
- Legacy encrypted PEM is unsupported on native. Encrypted PKCS#8 DER is
  rejected by `privateKeyFromDer`; use `privateKeyFromPemWithPassword` with a
  PBES2/PBKDF2 PEM.
- The library takes raw scalars and seeds. It has no key generation API for
  ECDSA, Ed25519, or RSA; `scute keygen` builds test keys above the facade.
- `privateKeyPairsWithCertificate` only checks a key match. `x509.issueDer`
  supports the P-384 test CA profile only. The library does not validate a
  trust path, create CSRs, or track serial numbers.
- AEAD seals or opens one message per call. It has no streaming API and does
  not manage nonces.
- RSA covers two-prime moduli from 2048 to 4096 bits. Multi-prime keys return
  `RsaMultiPrimeUnsupported`, PSS salt length equals the digest length, OAEP
  supports SHA-256 and MGF1-SHA-256 only, and `key_encode` does not encode RSA
  keys.
- The PBES2 loader accepts PBKDF2 only. `crypto.scrypt` is a separate KDF.
- `crypto.kem` is pure FIPS 203 ML-KEM. The hybrid KEMs live under
  `crypto.hpke.kem`, and HPKE covers base mode with HKDF-SHA256 and
  ChaCha20-Poly1305 only; PSK and authenticated modes and the exporter API are
  absent.
- ML-DSA is pure mode with an optional context and no pre-hash mode.
  `approved_only` is an algorithm policy, not a FIPS 140-3 validation claim.
