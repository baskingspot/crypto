<h1>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/static/logo-dark.svg">
    <img src="docs/static/logo.svg" alt="crypto" height="48">
  </picture>
</h1>

Crypto primitives for Zig with a native or libcrypto backend behind one interface.

Zig's standard library supplies primitive arithmetic, AEAD, hashes, and FIPS
203 and 204. A program still has to choose a provider, wire keys, parse DER
and PEM, and decide whether it links libcrypto. This package is that layer.
One facade covers AEAD, hashing, key agreement, signatures, key loading, and
key encoding, with a native backend and optional OpenSSL, AWS-LC, or BoringSSL
behind the same calls.

The backend is chosen at build time. `native` is the default and production
target; it needs no headers or library. `auto` detects OpenSSL, AWS-LC, or
BoringSSL from the selected headers. `openssl`, `aws-lc`, and `boringssl` name
one family.

The API is pre-1.0: pin a release tag, and expect it to move.

## What is in it

- [Backends](https://baskingspot.dev/crypto/#backends): `native`, `auto`, `openssl`, `aws-lc`, and `boringssl` choose at build time; `active`, `approved_only`, and the `supports*` predicates report what the build can do.
- [Before the first request](https://baskingspot.dev/crypto/#before-the-first-request): `crypto.rng.warm()` moves provider RNG setup to startup.
- [AEAD](https://baskingspot.dev/crypto/#aead): `aead.init` and `aead.encrypt` and `aead.decrypt` wrap AES-128-GCM, AES-256-GCM, and ChaCha20-Poly1305 over a reusable `Context`, and a failed open clears the plaintext.
- [Hashing](https://baskingspot.dev/crypto/#hashing): `sha2.Sha256`, `sha2.Sha384`, and `sha2.Sha512` follow the std hash interface, `hmac` provides prekeyed `Hmac(Hash)` with `HmacSha256` and `HmacSha384`, and `std.crypto.kdf.hkdf.Hkdf` instantiates over the hash types.
- [scrypt](https://baskingspot.dev/crypto/#scrypt): `scrypt.kdf` derives keys with RFC 7914 scrypt over the active backend, with a caller-set upper bound on log2(N).
- [Key agreement](https://baskingspot.dev/crypto/#key-agreement): `x25519`, `p256`, `p384`, and `p521` build keys from raw bytes and derive a shared secret; `ed25519` converts Ed25519 keys to X25519; a low-order or off-curve peer is rejected with `IdentityElement`.
- [Signatures](https://baskingspot.dev/crypto/#signatures): `sign` loads keys, signs, and verifies ECDSA P-256, P-384, and P-521, RSA-PSS, and Ed25519; `ecdsa` and `rsa` expose the primitive layers directly, including RSA-OAEP encryption.
- [Key formats](https://baskingspot.dev/crypto/#key-formats): `sign` loads PKCS#8, SEC1, PKCS#1, SPKI, and PBES2-encrypted PEM, and `key_encode` writes PKCS#8 and SPKI PEM or DER into caller buffers.
- [Certificates](https://baskingspot.dev/crypto/#certificates): `x509.selfSignedDer` encodes and signs a self-signed P-256 or Ed25519 certificate into a caller buffer.
- [ML-KEM](https://baskingspot.dev/crypto/#ml-kem): `kem` runs FIPS 203 ML-KEM-768 and ML-KEM-1024 key generation, deterministic seeds, encapsulation, and implicit-rejection decapsulation.
- [HPKE](https://baskingspot.dev/crypto/#hpke): `hpke` runs RFC 9180 base mode with HKDF-SHA256 and ChaCha20-Poly1305 for the age recipient KEMs `mlkem768x25519`, `p256`, and `mlkem768p256`.
- [ML-DSA](https://baskingspot.dev/crypto/#ml-dsa): `mldsa` signs and verifies FIPS 204 pure-mode ML-DSA-44, ML-DSA-65, and ML-DSA-87 with a context string up to 255 bytes.
- [scute](https://baskingspot.dev/crypto/#scute): the repository installs `scute`, a native command-line tool over the same primitives, as a Zig binary or a Nix package.
- [Performance](https://baskingspot.dev/crypto/#performance): the same-host measurements against OpenSSL and the kernel dispatch behind them.
- [Limits](https://baskingspot.dev/crypto/#limits): the parts of the problem this facade does not cover.

Not implemented:

- Legacy encrypted PEM on native: `EncryptedPrivateKeyUnsupported`; use PBES2/PBKDF2 PKCS#8 PEM.
- Key generation for ECDSA, Ed25519, and RSA: pass raw scalars or seeds; `scute keygen` builds test keys above the facade.
- X.509 parsing beyond key pairing: `privateKeyPairsWithCertificate` checks one leaf certificate, and `x509` only writes self-signed certificates; the library has no chain validation, CSR, or issuance.
- Streaming AEAD: `aead.encrypt` and `aead.decrypt` handle one message per call and do not manage nonces.
- RSA keys outside 2048-4096 bits or with more than two primes, and RSA key encoding in `key_encode`.
- HPKE modes and ML-DSA pre-hash mode: `hpke` covers base mode with HKDF-SHA256 and ChaCha20-Poly1305 only, `kem` is pure ML-KEM and the hybrid KEMs are under `hpke.kem`, and `mldsa` is pure mode with an optional context.

## Install

```sh
zig fetch --save https://baskingspot.dev/crypto/v0.2.0.tar.gz
```

Add the module in `build.zig`:

```zig
const crypto = b.dependency("crypto", .{
    .target = target,
    .optimize = optimize,
});
exe.root_module.addImport("crypto", crypto.module("crypto"));
```

The default backend is `native` and links no libcrypto. Set `.crypto = .auto`,
`.crypto = .openssl`, `.crypto = .@"aws-lc"`, or `.crypto = .boringssl` on the
dependency to choose another backend, or pass the same name to `-Dcrypto`. An
explicit libcrypto backend needs `pkg-config` and the library's headers and
library on the search path; the dev shell provides all three families. `crypto`
builds with Zig 0.17.

## Documentation

- The [guide](https://baskingspot.dev/crypto/) covers the backend choice, each primitive, key formats, scute, performance, and limits.
- The [API reference](https://baskingspot.dev/crypto/api/) documents every public symbol in `src/root.zig`.
- [`docs/examples/`](docs/examples/) is the test-verified code shown in the guide: `just test` compiles and runs it alongside the module's own tests.
- [`PRODUCTION_READINESS.md`](PRODUCTION_READINESS.md) records the evidence, the security review, and the measured limits.
- [`AGENTS.md`](AGENTS.md) has the working notes for the repository.

## Work on it

```sh
just ci
```

Direnv loads the dev shell from `.envrc`, which provides the toolchain and the
site tools. `just` lists the recipes, and `just ci` runs what CI runs: the
backend test lanes, lint, scute, the Nix package, the same-host benchmark
comparison, parser fuzzing, and the docs build. `just check` runs every test
lane and linter without benchmarks. `just doc` builds the site into
`zig-out/site/crypto/`, and `just guide` serves it with live reload. `just
scute info` runs the native CLI, `just memcheck` runs the Valgrind constant-time
suite (aarch64 covers fastp generic NEON P-384/P-521 signing; x86_64 covers
portable C and forced MULX/AVX2 fields; DIT/SVE2 and IFMA/AVX-512 variants are
outside Valgrind), and `just fuzz LIMIT` drives the parser fuzzer.

## License

Apache-2.0. See [`LICENSE`](LICENSE). Code adapted from Zig's standard library
is covered by [`LICENSE-ZIG`](LICENSE-ZIG). Third-party assembly kernels and
derived implementations are listed in [`THIRD_PARTY.md`](THIRD_PARTY.md). The
logo files in `docs/static/` are baskingspot marks and are not covered by either
license. See [`docs/static/LICENSE`](docs/static/LICENSE).

## How it's made

Built with LLM assistance. [How, in detail](https://github.com/baskingspot/.github/blob/main/docs/AI.md).

<a href="https://github.com/baskingspot"><img src="https://raw.githubusercontent.com/baskingspot/.github/main/brand/assets/badge.svg" alt="baskingspot" height="24"></a>
