# Changelog

All notable changes to crypto are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- `crypto.rng.warm()` moves lazy libcrypto RNG setup to startup. Native does nothing (#72).
- `crypto.x509.issueDer`, `scute cert ca`, and `scute cert sign` support P-384 test certificates for mutual TLS with URI SANs (#69).

## [0.2.0] - 2026-12-28

### Added

- `crypto.x509.selfSignedDer` writes a self-signed X.509 v3 certificate for a P-256 scalar or Ed25519 seed into a caller buffer, with a caller-supplied serial number, validity interval, common name, `dns`/`ip4`/`ip6` subject alternative names, `server_auth`/`client_auth` purposes, and `.end_entity` or `.ca` basic constraints; the signature is deterministic, so one template is one byte string on every backend (#68).
- `scute cert self-signed` certificates carry a subject key identifier, which RFC 5280 requires of a CA certificate.

## [0.1.1] - 2026-12-26

### Fixed

- Native fastp ECDSA P-384 and P-521 signing now declassify the signing result and output before branching or DER encoding, and the Valgrind memcheck suite runs both deterministic signing paths on aarch64 generic NEON and x86_64 portable C plus forced MULX/AVX2 assembly fields.

## [0.1.0] - 2026-12-25

### Added

- `scute cert self-signed` generates a P-256 key and a self-signed X.509 v3 certificate as `<prefix>.key`, `<prefix>.pub`, `<prefix>.crt`, and `<prefix>.crt.der`, with `--cn` and repeatable `--san dns:<name>`/`--san ip:<address>` options and `CN=localhost`, `dns:localhost`, `ip:127.0.0.1` defaults (#67).
- `crypto.p521` adds P-521 ECDH and public-key handles with a 66-byte scalar, 133-byte SEC1 public key and 66-byte shared secret, and `crypto.sign` adds `ecdsa_p521_sha512` with RFC 6979 nonces, strict DER, PKCS#8/SPKI loading and `key_encode` support; the native backend uses the vendored fastp engine.
- `crypto.hpke` implements RFC 9180 base mode with HKDF-SHA256 and ChaCha20-Poly1305 for the age recipient KEMs MLKEM768-X25519, P-256, and MLKEM768-P256, with `hpke.kem` exposing key derivation, encapsulation, and decapsulation; a malformed ML-KEM recipient key returns `InvalidPublicKey` (#66).
- `crypto.scrypt.kdf` derives keys with RFC 7914 scrypt over the active backend, taking a caller-set upper bound on log2(N) (callers must bound `r` and `p` separately) and rejecting `r * p` at or above 2^23 on every lane; native wipes scratch storage and libcrypto calls `EVP_PBE_scrypt` with the exact required memory limit (#64).
- `crypto.rsa.PublicKey.encryptOaep` and `crypto.rsa.PrivateKey.decryptOaep` implement RSAES-OAEP with SHA-256 and MGF1-SHA-256, with one `DecryptionFailed` error for every ciphertext or padding failure and a constant-time padding scan (#65).
- `crypto.ed25519` exposes `publicKeyToCurve25519` and `secretKeyToCurve25519` for the age `ssh-ed25519` recipient, rejecting non-canonical and invalid points and mapping canonical low-order points like Go's `filippo.io/edwards25519` (#63).
- `crypto.aead.EncryptContext` and `crypto.aead.DecryptContext` provide unidirectional AEAD handles (`init`, `initInto`, `deinit`, and `encrypt` or `decrypt`), so OpenSSL allocates one `EVP_CIPHER_CTX` per handle instead of two (#60).
- `crypto.aead.encrypt2` and `EncryptContext.encrypt2` reject an `ad` that overlaps the ciphertext output or tag with `InputAliasesOutput`, and `decrypt` rejects a `tag` that overlaps the output, consistently across native and libcrypto lanes.
- `crypto.hmac` provides prekeyed `Hmac(Hash)` plus `HmacSha256` and `HmacSha384` over `crypto.sha2`, with multi-part `mac`, one-shot `create`, `mac2`/`macSlices`/`createSlices`, and `secureZero`/`clear` (#58).
- `scute` is installed as a native command-line binary from `src/main.zig`; `zig build` installs it to `zig-out/bin/scute`, and the Nix package is `nix run .#scute`. It always links the native backend, ignores `-Dcrypto`, and is static and libc-free on Linux; `scute-openssl` is removed.
- `scute` adds `key-encode`, public-key/DER/`--raw` inspection in `key-inspect`, file-based key and input options, deterministic `--seed` key generation, RSA PKCS#1 v1.5 verification, HKDF-SHA512, `dgst --hmac-file`, and `scute speed --json`. Secret outputs are created mode 0600 exclusively (`--force` overwrites), and `--pass-file` reads passwords from a file.
- `crypto.key_encode` provides allocation-free PKCS#8 private-key and SPKI public-key DER and PEM encoders for P-256, P-384, and Ed25519 (`encodePem`, `{p256,p384,ed25519}{Pkcs8,Spki}{Der,Pem}`, and named buffer aliases) (#40).
- `crypto.sign.privateKeyFromP384Scalar`, `crypto.sign.publicKeyFromSpkiDer`, and `crypto.sign.publicKeyFromPem` load raw P-384 private scalars and SPKI DER/PEM public keys (ECDSA P-256/P-384, Ed25519, and RSA) across native and libcrypto backends (#39).
- `crypto.kem.kemKeyFromSeed` deterministically loads an ML-KEM-768 or ML-KEM-1024 keypair from a 64-byte FIPS 203 `d || z` seed (`crypto.kem.Seed`) across native, OpenSSL 3.5/4.1, AWS-LC, and BoringSSL (#37).
- `crypto.mldsa.publicFromSeed` derives raw FIPS 204 public-key bytes from a 32-byte seed across native, OpenSSL 3.5/4.1, AWS-LC, and BoringSSL (#38).
- `crypto.sha2.Sha512` is now exposed on the libcrypto backends (`openssl`, `aws-lc`, `boringssl`) in addition to `native` (#36).
- `crypto.sign` supports Ed25519 on native, OpenSSL 3.5/4.1, AWS-LC, and
  BoringSSL: raw-seed and raw-public key construction, public-key extraction,
  deterministic signing, verification, and `supportsScheme(.ed25519)`. Existing
  PKCS#8 PEM/DER Ed25519 keys sign through the same facade. `crypto.sign.verify`
  verifies ECDSA P-256/P-384 and RSA-PSS SHA-256 on the libcrypto lanes as well
  as native; all lanes retain the strict std Ed25519 verifier.
- Named fixed-size buffer aliases and length constants across the public facade (`crypto.aead.{KeyBuffer,Nonce,Tag}`, `crypto.x25519.{SecretKey,PublicKey,SharedSecret}`, `crypto.p256`/`p384.{Scalar,PublicKey,SharedSecret}`, `crypto.kem.{PublicKeyBuffer,CiphertextBuffer,SharedSecret}`, `crypto.mldsa.{Seed,PublicKeyBuffer,SignatureBuffer}`, `crypto.sign.{EcdsaP256SignatureBuffer,EcdsaP384SignatureBuffer,SignatureBuffer}`, and `crypto.ParameterSet.{max_public_key_len,max_ciphertext_len,shared_secret_len,seed_len}`). `crypto.aead.initInto` initialises caller-owned AEAD context storage (#54).
- Native RSA supports RSA-PSS signing and verification and PKCS#1 v1.5
  verification with SHA-256/384/512, plus PKCS#1 and PKCS#8 private-key loading
  for 2048-4096-bit moduli. `crypto.rsa` exposes the allocation-free primitive,
  and `crypto.sign` now signs the three TLS RSA-PSS schemes on native (#10).
- `crypto.kem` supports ML-KEM-1024 on the native backend, the second FIPS 203
  parameter set. Key generation, encapsulation, and decapsulation match the
  NIST ACVP vectors.
  `crypto.kem.freeKey` takes a pointer to the handle, so it wipes the native
  seed and frees the libcrypto key through one call.
  `crypto.kem.kemPublic` and `kemDecapsulate` take the private-key handle by
  pointer, so neither copies the native seed.
  `crypto.supportsParameterSet` on an approved-only build now reports both
  ML-KEM parameter sets as supported on the libcrypto backends, because the
  predicate answers about the primitive (approved by FIPS 203) and not about
  hybrid composition.
- The provider seam extracted from `tls`: AEAD, X25519, P-256, P-384, signing,
  ML-KEM, SHA-2, ECDSA, and entropy, with `native`, OpenSSL, AWS-LC, and
  BoringSSL backends behind one interface and a build-time family selection.
  `crypto.aead` rejects an AAD longer than the `c_int` ceiling before any backend call, so the libcrypto lanes cannot narrow an unchecked length.
  `crypto.aead.encrypt` and `decrypt` reject a ciphertext/plaintext length
  mismatch before any backend call, reject partial overlap on encrypt, and
  return `MessageTooLong` above the 32-bit counter bound. Previously the
  OpenSSL lane wrote past a short output slice in every build mode, and the
  other lanes relied on a Debug-only assert.
  Native `crypto.sha2.Sha256` uses SHA-NI compression on x86_64 Linux when
  CPUID leaf 7 reports support; other targets and CPUs retain the std
  implementation (#24).
  Native `crypto.sha2.Sha384` and `Sha512` use ARMv8.2 SHA-512 hardware
  compression on supported aarch64 Linux CPUs and AVX2+BMI compression on
  x86_64 Linux when CPUID and OSXSAVE/XGETBV report support; other targets and
  CPUs retain the std implementation (#22).
- ML-DSA verification: `crypto.mldsa.verify` checks FIPS 204 pure-mode signatures
  (empty context) for ML-DSA-44, ML-DSA-65, and ML-DSA-87 from raw public-key
  bytes on every backend, and `crypto.mldsa.supports` reports header-backed
  availability.
- ML-DSA signing: `crypto.mldsa.sign` signs FIPS 204 pure-mode messages (empty
  context) from a 32-byte seed (`crypto.mldsa.seed_len`) for all three sets,
  and `crypto.mldsa.supportsSign` reports header-backed availability. Every
  backend hedges: the libcrypto backends use the provider RNG, and native
  draws its noise from the entropy seam.
- ML-DSA context strings: `crypto.mldsa.verifyWithContext` and
  `signWithContext` carry the FIPS 204 context up to `max_context_len` (255)
  bytes. The plain `verify` and `sign` calls keep the empty-context form.
- PBES2-encrypted PKCS#8 PEM loading: `crypto.sign.privateKeyFromPemWithPassword` decrypts PBKDF2 with HMAC-SHA1/224/256/384/512 and constant-time bitsliced AES-128/256-CBC on native and the libcrypto backends, rejecting iteration counts above 1,000,000, malformed PBES2 parameters, or scrypt and other non-PBKDF2 KDFs with `InvalidDer` before key derivation or libcrypto dispatch (#29, #43).

### Changed

- Native ML-KEM-768/1024 and ML-DSA-44/65/87 now use the vendored crypto-notes fastpq engine (C plus generated assembly) on aarch64 Linux and macOS and x86_64 Linux, with the previous Zig implementations as fallback on other targets; ML-DSA-65 signing and verification are about 4x and 3x faster on aarch64.
- Native P-384 ECDH, public-key derivation, ECDSA signing and verification now use the vendored crypto-notes fastp engine on aarch64 Linux and macOS and x86_64 Linux; P-384 ECDH also draws a fresh 32-byte blinding seed from the OS CSPRNG per call.
- Native aarch64 AES-GCM reduces per-packet overhead on cached contexts: `CachedKey` stores `xi` immediately before the native unroll8 GHASH table (496-byte native context, within the 512-byte bound) so unroll8 runs in place from 16 bytes upward without copying or shuffling the 192-byte table per packet, unrolls fused `aese`/`aesmc` block encryption, inlines PMULL single-block GHASH for AAD/tail/length blocks, uses 128-bit volatile stack scrubbing and constant-time tag comparison, and outlines cold fallback paths (cutting Neoverse-V3 AES-128-GCM 1,424-byte seal/open from 241/247 ns to 189/194 ns).
- Native AEAD contexts are now a tagged union and aarch64 caches one GHASH table instead of two, shrinking the native context from 720 to 464 bytes per direction (#59).
- Native ML-KEM `KemKey` handles now store the 64-byte FIPS 203 `d || z` seed and parameter set (65 bytes, down from 22,690), expanding the key pair on demand instead of at key generation (#61).
- The project is licensed under Apache-2.0 instead of MIT. Code adapted from Zig's standard library remains under the MIT license in `LICENSE-ZIG`; third-party notices remain in `THIRD_PARTY.md`.
- Native CPU feature detection now comes from `baskingspot/arch`: the in-tree CPUID, XGETBV, HWCAP, sysctl, and MIDR helpers are removed and the package depends on `arch`. Behavior on every supported target is unchanged.
- Native Ed25519 key generation and deterministic signing now use an in-tree constant-time 30,720-byte fixed-base table while retaining std verification, cutting Neoverse-V3 signing time from 44.25 us to 13.82 us against OpenSSL's 19.33 us and passing Valgrind memcheck with zero errors (#47).
- All nine aarch64 hardware assembly kernels (AES-GCM, ChaCha20-Poly1305, SHA-512, Keccak-f[1600], P-256 nistz, and X25519 s2n-bignum) are now enabled on macOS arm64 (Apple Silicon) via Mach-O/ELF macros (`src/asm/armv8_platform.h`) and Darwin `sysctlbyname` feature detection (#27).
- Native ML-DSA-44, ML-DSA-65, and ML-DSA-87 signing and verification now use an in-tree constant-time implementation (`src/mldsa_native.zig`) over `stdx.ct` and `src/mlkem_keccak.zig` instead of `std.crypto.sign.mldsa`, eliminating secret rejection-sampling and short-circuit norm-check branches and passing Linux Valgrind memcheck across all three parameter sets with zero errors (#30).
- Native PBES2 encrypted-PEM AES-128/256-CBC decryption now uses an in-tree constant-time bitsliced AES decryptor (`src/aes_ct.zig`) instead of `std.crypto.core.aes`, eliminating secret-indexed S-box/T-table lookups on baseline CPUs; native ECDSA P-256 signing and PEM AES-CBC decryption now pass Linux Valgrind memcheck with zero errors (#29).
- Native P-256 public-key derivation (`p256.publicFromSecret`, `p256.rawPublicKeyFromPrivate`) and native ECDSA P-256 signing (`ecdsa.Ecdsa(P256, ...).sign`) now use AWS-LC's `p256-nistz` 7-bit fixed-base assembly on aarch64 and x86_64 Linux, cutting Neoverse-V3 ECDSA P-256 sign time from 111.8 us to 19.5 us (#26).
- Native RSA private exponentiation now uses an in-tree constant-time finite-field module (`src/ff.zig`) backed by `stdx.ct` value barriers instead of `std.crypto.ff`, passing Linux Valgrind memcheck with zero errors (#28).
- Native X25519 shared-secret and public-key derivation use AWS-LC's s2n-bignum
  kernels on aarch64 and x86_64 Linux, with runtime BMI2/ADX and aarch64
  multiplier-throughput selection; other targets retain std (#19).
- Native P-256 ECDH uses AWS-LC's nistz arbitrary-point multiplication on
  aarch64 and x86_64 Linux, with runtime AVX2 and BMI2/ADX selection on x86_64;
  other targets retain std, as do key validation and ECDSA (#20).
- Native ML-KEM-768/1024 use a native FIPS 203 implementation with SIMD NTT
  and basemul arithmetic plus OpenSSL's AVX2 (Intel), scalar x86_64 (AMD), and
  scalar ARMv8 Keccak-f[1600] kernels on x86_64 and aarch64 Linux. Runtime feature detection and the portable
  implementation preserve fallback behavior; other targets retain std (#23).
- Native ML-KEM handles keep the expanded key pair instead of the 64-byte seed.
  This removes the per-call NTT expansion; ML-KEM-768 encapsulation drops from
  about 25 us to 14 us and decapsulation from 41 us to 20 us on the benchmark
  host. The handle grows to the provider key-pair size.
- Native AES-128-GCM and AES-256-GCM seal and open use stitched hardware
  kernels on supported aarch64 and x86_64 Linux targets. aarch64 prefers
  OpenSSL 3.5.9's unroll8 EOR3 kernel when SHA3 is available, then the AWS-LC
  4x kernel. x86_64 prefers OpenSSL 3.5.9's AVX-512/VAES kernel when CPUID and
  OS ZMM-state detection allow it, then the AWS-LC SSE 6x kernel; other targets
  and CPUs retain the existing path (#21, #50).
- Native AES-GCM contexts cache the expanded AES key and GHASH H table,
  removing key-dependent setup from each seal and open without allocation.
  aarch64 packs both table layouts into one cached table and selects unroll8
  at 16 bytes and above, leaving smaller records on the 4x kernel (#21, #50).
- Native x86_64 AES-GCM without AVX-512 now keeps the cached H table out of
  per-call state and uses batched GHASH plus a four-block AES-CTR tail, removing
  fixed per-call copies and separate tail-block multiplies (#21).
- Native aarch64 ChaCha20-Poly1305 selects OpenSSL 3.5.9's SVE2 ChaCha core
  with the NEON Poly1305 pass for messages of at least 4 KiB when Linux
  advertises SVE2. Other hosts retain the stitched NEON kernel. On Neoverse-V3,
  16 KiB seal/open reads 8894/8897 ns against default OpenSSL's 8835/8839 ns;
  Neoverse-N2 remains unmeasured with this dispatch (#48).
  On x86_64 Linux they prefer OpenSSL's AVX512-IFMA Poly1305
  with AVX512F ChaCha20 when AVX2, AVX512F/VL/BW/DQ/IFMA, and OS ZMM-state
  detection allow it, then the base-2^26 AVX512F Poly1305 path, AVX2+BMI2, or
  SSE4.1 kernel; other targets retain the existing path (#21).

### Fixed

- Libcrypto SPKI loads now reject compressed, hybrid, and explicit-parameter EC keys on every lane, matching the native named-curve uncompressed-point policy; policy-rejected RSA-1024, X25519, and P-224 SPKIs return `InvalidEncoding` instead of double-freeing the loaded key.
- Libcrypto EC private-key loading now rejects scalars outside [1, n-1] and scalars inconsistent with the embedded public point, and crafted ECDSA signatures now return `InvalidEncoding` or `SignatureVerificationFailed` instead of `LibcryptoFailed`.
- `p521.rawPublicKeyFromPrivate` exports the uncompressed public point for a private key with a compressed embedded point on OpenSSL 4.1, AWS-LC, and BoringSSL, and `crypto.ecdsa` P-384 verification accepts compressed SEC1 keys on native fastp targets.
- ML-KEM `SecretKey.fromBytes` now enforces the FIPS 203 section 7.3 checks: the dk_PKE encoding must be canonical and the stored H(ek) must hash the stored encapsulation key (#55).
- AEAD context construction writes the expanded AES key schedule and GHASH table into caller storage instead of returning them by value, and temporary H values are wiped (#54).
- The constant-time memcheck suite now exercises P-256 ECDH with the scalar classified. A narrow suppression covers only the exceptional-case equality/infinity branch inherited from AWS-LC's `point_add` (#57).
- Native ML-DSA key expansion and signing build the expanded key in caller-owned storage, use in-place polynomial arithmetic, and wipe secret temporaries so `K`, raw `s1`, and NTT key vectors do not remain on the dead stack (#53).
- ECDSA verification rejects non-canonical DER INTEGER encodings (extra leading zeroes, missing sign padding) on every lane, matching RFC 3279 canonical DER.
- The DER reader's `parseU32` accepts valid positive INTEGERs that require a sign pad (for example PBKDF2 iteration counts 128-255 and 32768-65535) and rejects negative encodings.
- RSA `PublicKey.fromBytes` rejects zero-padded moduli instead of failing later in a PSS assertion.
- The PBES2 work-factor preflight fails closed on an encrypted key too large to parse; libcrypto lanes no longer hand an unchecked iteration count to the provider.
- Libcrypto key loading applies the native key policy: RSA 2048-4096 bits, P-256 or P-384, or Ed25519, and rejects trailing DER bytes. ECDSA verification requires the key's curve to match the scheme, and RSA-PSS SHA-384/512 verify through `sign.verify`.
- Public-key Ed25519 signing and ECDSA signing wipe their secret intermediates; AES-CBC decrypt context round keys are built in place; the software AES-GCM fallback wipes its key schedule and GHASH state.
- The aarch64 AES-GCM `State` and the two-pass ChaCha key path no longer copy key material through stack temporaries.
- The x86_64 stitched SSE and AVX2 ChaCha20-Poly1305 kernels zero their 320-byte stack frame (ChaCha key copy, Poly1305 r/s, counters, keystream) before returning (#56).
- Native aarch64 AES-GCM carries the kernel bit length in 64 bits, preventing overflow for messages of 512 MiB or more on ILP32 targets (#45).
- Native RSA-PSS signing performs at most two blinding-inverse exponentiations instead of 128, and the blinding candidate is masked to the modulus bit length, so a malformed key cannot spend a full signing budget on failed retries. Private-key loading still rejects equal factors and a factor product that does not match the modulus (#46).
- Native ML-KEM caller-storage key generation, encapsulation, and decapsulation wipe secret seeds, sponge states, raw and NTT polynomial temporaries, re-encrypted ciphertexts, and scalar Keccak kernel stack state. `kemKeygenInto` and `kemKeyFromSeedInto` build native facade keys in caller-owned storage. By-value APIs retain their ABI argument/return copies (including key material and returned encapsulation/decapsulation outputs), and Debug facade decapsulation copies the key while checking its tagged-union tag (#42).
- Native certificate key pairing uses bounded DER parsing, returning `InvalidEncoding` for truncated certificates instead of panicking or reading out of bounds.
- The native DER reader rejects an element whose declared length overruns the
  buffer, and a dispatch element after the version is checked for presence.
  Malformed 5-byte inputs now return `InvalidDer` instead of panicking or
  reading out of bounds.
- The libcrypto PEM loaders bound the length to `c_int`, reject over-long
  passwords, and fail instead of falling back to the SM2 distinguishing-ID
  control for the ML-DSA context. PBES2 `keyLength` parsing and the legacy
  `Proc-Type` probe are scoped to the correct elements and blocks.
- Native aarch64 AES-128 key expansion now uses hardware instructions instead
  of secret-indexed S-box lookups (#15).
- Entropy uses libc `arc4random_buf` where available and Linux `getrandom` otherwise; targets without either now fail at compile time instead of emitting a Linux syscall for the wrong kernel (#44).
