# crypto

Crypto primitives for Zig with a native or libcrypto backend behind one interface.

This project is incubating. It is unstable, its API will change, and it is not ready to depend on.

The provider is chosen at build time. `native` is the default and production
target; it uses `std.crypto` and in-tree primitives and needs no headers or
library. `auto` detects OpenSSL, AWS-LC, or BoringSSL from the selected headers,
and `openssl`, `aws-lc`, and `boringssl` name a family explicitly.

On aarch64 and x86_64 Linux, native AEAD, SHA-2, X25519, P-256 ECDH, and
ML-KEM dispatch to hardware assembly kernels; other targets retain pure-Zig
fallbacks.

## Install

```sh
zig fetch --save git+https://github.com/baskingspot/crypto
```

```zig
const crypto = b.dependency("crypto", .{
    .target = target,
    .optimize = optimize,
    .crypto = .auto,
});
exe.root_module.addImport("crypto", crypto.module("crypto"));
```

`auto` detects OpenSSL, AWS-LC, or BoringSSL from the selected headers. Name
`.openssl` or `.aws-lc` to pin the family. An explicit libcrypto backend needs
`pkg-config` and the library's headers and library on the search path. The
devshell provides all three families.

## scute

`scute` is the native command-line tool built from this repo, in the shape of
OpenSSL's command line: `info`, `speed`, `rand`, `dgst`, `kdf`, `seal`, `open`,
`keygen`, `key-encode`, `dh`, `sign`, `verify`, `key-inspect`, and `kem`. It
always links the native backend; `-Dcrypto` and `-Dcrypto-approved-only`
configure the library module only. On Linux the binary is static and libc-free.

Install it with Zig:

```sh
zig build -Doptimize=fast --prefix $HOME/.local
```

Run it from the checkout with `just scute info`, or with Nix:

```sh
nix run github:baskingspot/crypto -- info
```

`nix build .#scute` builds the same binary in the sandbox; `just package` runs
that build and `just zon2nix` regenerates its dependency pins after a bump.

## Surface

- `aead`: AES-128-GCM, AES-256-GCM, and ChaCha20-Poly1305 over a keyed context,
  with caller-supplied nonce, associated data, and a distinct argument-error set
  from authentication failure. A failed open clears the whole output slice.
- `x25519`, `p256`, `p384`: key agreement.
- `sign`: private-key loading, including PBES2-encrypted PKCS#8 PEM, signing, and certificate key pairing.
- `mldsa`: FIPS 204 pure-mode signing and verification for ML-DSA-44/65/87,
  with a context string up to 255 bytes.
- `kem`: ML-KEM parameter sets.
- `sha2`: SHA-256 and SHA-384 over the selected backend.
- `ecdsa`: the deterministic-nonce implementation the provider signs through
  and in-tree verifiers use.
- `rsa`: allocation-free RSA-PSS signing and verification plus PKCS#1 v1.5
  verification for 2048-4096-bit moduli.
- `entropy`: the OS CSPRNG used by the key generators.
- `Backend`, `active`, `approved_only`, and the `supports*` predicates.

## Work on it

`nix develop` provides the toolchain. `just check` runs every test lane
(including baseline CPU, safe mode, and approved-only builds) and all linters;
`just ci` adds CPU diagnostics and same-host benchmark comparison.
`just test-aws-lc` and `just test-openssl` run the unit suite against one
family. `just bench` measures the primitives, `just bench-openssl` measures the
same rows against OpenSSL, and `just fuzz LIMIT` fuzzes the native key loaders
with the built-in runner. `just scute` runs the native CLI, and `just package`
builds the Nix package.

## License

MIT. See `LICENSE`. Third-party assembly kernels and derived implementations
carry their upstream notices in `THIRD_PARTY_NOTICES.md`.
