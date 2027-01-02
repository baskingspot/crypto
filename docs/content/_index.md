+++
title = "crypto"
+++

Crypto primitives for Zig with a native or libcrypto backend behind one interface.

Zig's standard library supplies primitive arithmetic, AEAD, hashes, and FIPS
203 and 204. A program still has to choose a provider, wire keys, parse DER
and PEM, and decide whether it links libcrypto. This package is that layer.
One module picks a backend at build time: `native` uses the in-tree
implementations and hardware kernels, and `auto`, `openssl`, `aws-lc`, and
`boringssl` link one C family behind the same API. Calls use caller-owned
buffers and named errors, with no allocator argument.

The API is pre-1.0: pin a release tag, and expect it to move.

- [Backends](#backends): `native`, `auto`, `openssl`, `aws-lc`, and `boringssl` choose at build time; `active`, `approved_only`, and the `supports*` predicates report what the build can do.
- [Before the first request](#before-the-first-request): `crypto.rng.warm()` moves provider RNG setup to startup.
- [AEAD](#aead): `aead.init` and `aead.encrypt` and `aead.decrypt` wrap AES-128-GCM, AES-256-GCM, and ChaCha20-Poly1305 over a reusable `Context`, and a failed open clears the plaintext.
- [Hashing](#hashing): `sha2.Sha256`, `sha2.Sha384`, and `sha2.Sha512` follow the std hash interface, `hmac` provides prekeyed `Hmac(Hash)` with `HmacSha256` and `HmacSha384`, and `std.crypto.kdf.hkdf.Hkdf` instantiates over the hash types.
- [scrypt](#scrypt): `scrypt.kdf` derives keys with RFC 7914 scrypt over the active backend, with a caller-set upper bound on log2(N).
- [Key agreement](#key-agreement): `x25519`, `p256`, `p384`, and `p521` build keys from raw bytes and derive a shared secret; `ed25519` converts Ed25519 keys to X25519; a low-order or off-curve peer is rejected with `IdentityElement`.
- [Signatures](#signatures): `sign` loads keys, signs, and verifies ECDSA P-256, P-384, and P-521, RSA-PSS, and Ed25519; `ecdsa` and `rsa` expose the primitive layers directly, including RSA-OAEP encryption.
- [Key formats](#key-formats): `sign` loads PKCS#8, SEC1, PKCS#1, SPKI, and PBES2-encrypted PEM, and `key_encode` writes PKCS#8 and SPKI PEM or DER into caller buffers.
- [Certificates](#certificates): `x509.selfSignedDer` supports P-256, P-384, and Ed25519. `x509.issueDer` signs P-384 client or server leaves with a test CA.
- [ML-KEM](#ml-kem): `kem` runs FIPS 203 ML-KEM-768 and ML-KEM-1024 key generation, deterministic seeds, encapsulation, and implicit-rejection decapsulation.
- [HPKE](#hpke): `hpke` runs RFC 9180 base mode with HKDF-SHA256 and ChaCha20-Poly1305 for the age recipient KEMs `mlkem768x25519`, `p256`, and `mlkem768p256`.
- [ML-DSA](#ml-dsa): `mldsa` signs and verifies FIPS 204 pure-mode ML-DSA-44, ML-DSA-65, and ML-DSA-87 with a context string up to 255 bytes.
- [scute](#scute): the repository installs `scute`, a native command-line tool over the same primitives, as a Zig binary or a Nix package.
- [Performance](#performance): the same-host measurements against OpenSSL and the kernel dispatch behind them.
- [Limits](#limits): the parts of the problem this facade does not cover.

The [API reference](api/) documents every public symbol.

# Getting started

## Install

Add the package to `build.zig.zon`:

```sh
zig fetch --save https://baskingspot.dev/crypto/v0.2.0.tar.gz
```

Then wire the module in `build.zig`:

```zig
const crypto = b.dependency("crypto", .{
    .target = target,
    .optimize = optimize,
});
exe.root_module.addImport("crypto", crypto.module("crypto"));
```

The default backend is `native`. To choose another backend, pass its name to
`-Dcrypto` or set `.crypto` on the dependency:

```zig
const crypto = b.dependency("crypto", .{
    .target = target,
    .optimize = optimize,
    .crypto = .auto,
});
```

`-Dcrypto` accepts `native`, `auto`, `openssl`, `aws-lc`, and `boringssl`.
`auto` detects OpenSSL, AWS-LC, or BoringSSL from the selected headers.
Explicit libcrypto backends need `pkg-config` and the library's headers and
library on the search path. The dev shell provides OpenSSL 3.5, OpenSSL 4.1,
AWS-LC, and BoringSSL.

`crypto` builds with Zig 0.17.

## Import it

```zig
const crypto = @import("crypto");
```

`std.crypto` is nested under `std`, so `crypto` does not collide with it.

## Read the examples

The code blocks in this guide live in `docs/examples/`. `just test` compiles
and runs them with the module's own tests, so a block cannot drift from code
that builds.

# Backends

## The build choice

The provider is fixed at build time. `crypto.active` is the selected
`Backend`: `native`, `openssl`, `aws-lc`, `boringssl`, `openssl-approved`, or
`aws-lc-approved`. `crypto.approved_only` is true when the build restricts
negotiation to the approved algorithm set.

On OpenSSL and AWS-LC, `-Dcrypto-approved-only=true` is an algorithm policy,
not a FIPS 140-3 validation claim. It hides ChaCha20-Poly1305, X25519, and
Ed25519. Native and BoringSSL reject the option at compile time. The
capability predicates report this policy. Primitive calls are not refused on
an approved-only build, so a caller that needs the policy must check
`supports*` (and `hpke.supports`) before offering an algorithm.

## Capability checks

Each primitive has a matching predicate:

- `crypto.supportsAlg(.aes_128_gcm)` checks an `AeadAlgorithm`.
- `crypto.supportsCurve(.p256)` checks a `CurveId`.
- `crypto.supportsScheme(.ed25519)` checks a `SignatureAlgorithm`.
- `crypto.supportsParameterSet(.mlkem768)` checks an ML-KEM `ParameterSet`.
- `crypto.mldsa.supports` and `crypto.mldsa.supportsSign` check an ML-DSA
  parameter set.

Call these before you offer an algorithm. The error names can also differ
where the provider owns the failure: a wrong password from
`privateKeyFromPemWithPassword` is `InvalidPassword` on native and
`LibcryptoFailed` on a libcrypto backend.

# Before the first request

The first operation that needs provider randomness can take longer than the
rest. For example, AWS-LC can initialize its random number generator during
ML-KEM key generation. To pay that cost at startup, call `crypto.rng.warm()`
after provider configuration and before the first request.

```zig
{{ load_data(path="examples/rng.zig", format="plain") | trim_end }}
```

Each call draws and discards one byte through `RAND_bytes` on OpenSSL,
AWS-LC and BoringSSL. Native does nothing. This call does not change the OS
entropy source that `crypto.entropy.fill` uses.

A successful call does not test key generation. For example, OpenSSL uses
separate public and private generators. `RAND_bytes` uses the public one.

The provider can keep per-thread state or reseed after a fork. In a prefork
server, make the call in each worker after the fork. If the provider reports
failure, the call returns `error.LibcryptoFailed`. Some providers abort
internally instead.

# AEAD

`aead` exposes AES-128-GCM, AES-256-GCM, and ChaCha20-Poly1305 through one
keyed context. `AeadAlgorithm` names the cipher; `keyLen` returns 16 or 32
bytes, `nonceLen` returns 12, and `tagLen` returns 16.

## Seal and open

```zig
{{ load_data(path="examples/seal_open.zig", format="plain") | trim_end }}
```

`aead.init` copies the key schedule into a `Context`. `aead.deinit` wipes it.
`aead.initInto` writes the same context into caller-owned storage and avoids
a by-value copy of the expanded key. The context is reusable for records
under one key, and it is mutable, so give each thread its own context.

`encrypt` writes ciphertext of the plaintext length and a 16-byte tag.
`decrypt` verifies the tag before it returns plaintext. The exact same slice
is allowed for input and output. Partial overlap returns `InputAliasesOutput`,
a length mismatch returns `InputOutputLengthMismatch`, and a message past the
length bound returns `MessageTooLong`. A failed `decrypt` returns
`AuthenticationFailed` and clears the whole plaintext slice.

Nonce management belongs to the caller, and a nonce must never repeat under
one key. The API neither generates nor tracks nonces.

## Choose a cipher

AES-128-GCM takes a 16-byte key. AES-256-GCM and ChaCha20-Poly1305 take a
32-byte key. Error names are shared across the ciphers, and
`crypto.supportsAlg` tells you whether the selected backend and policy allow
the choice. On approved-only builds, ChaCha20-Poly1305 returns false.

# Hashing

`crypto.sha2` exposes `Sha256`, `Sha384`, and `Sha512` over the selected
backend. The types follow the `std.crypto.hash` interface: `init`, `update`,
`final`, `finalResult`, `peek`, and `hash`. Hash contexts are values, so a
copy is an independent snapshot of the running state.

## Hash and MAC

```zig
{{ load_data(path="examples/hash_hmac.zig", format="plain") | trim_end }}
```

`crypto.hmac` provides `Hmac(Hash)` with precomputed inner and outer pad
states, plus `HmacSha256` and `HmacSha384` bound to `crypto.sha2`. `init` absorbs
the key pads once; each `mac(out, parts)` or `mac2`/`macSlices` copies those
states for one message, so reuse costs two compressions instead of four.
`create` is the one-shot form, `createSlices` takes a runtime slice list, and
`secureZero` (or `clear`) wipes the keyed state.

The same hash types instantiate `std.crypto.auth.hmac.Hmac` and
`std.crypto.kdf.hkdf.Hkdf` when a streaming MAC or HKDF is needed:

```zig
const Hmac = std.crypto.auth.hmac.Hmac(crypto.sha2.Sha256);
const Hkdf = std.crypto.kdf.hkdf.Hkdf(Hmac);

var mac: [Hmac.mac_length]u8 = undefined;
Hmac.create(&mac, "message", "key");

const prk = Hkdf.extract("salt", "input key material");
var okm: [32]u8 = undefined;
Hkdf.expand(&okm, "context", prk);
```

Native SHA-256 uses SHA-NI on x86_64 Linux. Native SHA-384 and SHA-512 use
ARMv8.2 compression on aarch64 (Linux and macOS) and AVX2+BMI1+BMI2
compression on x86_64 Linux. The libcrypto backends use the provider's
runtime dispatch. The call shape stays the same on every lane.

# scrypt

```zig
{{ load_data(path="examples/scrypt.zig", format="plain") | trim_end }}
```

`crypto.scrypt.kdf(allocator, out, password, salt, params, max_log2_n)`
draws the scratch memory from `allocator` on the native lane and calls
`EVP_PBE_scrypt` on each libcrypto family. `params` holds `log2_n`, `r`, and
`p`; a `log2_n` above `max_log2_n` returns `WorkFactorTooHigh` before any
allocation. `max_log2_n` bounds only `log2(N)`: a caller that accepts `r` or
`p` from untrusted input must bound those and the total scratch memory before
the call. Parameters outside RFC 7914, `r * p` at or above 2^23, or a size
that would overflow the scratch buffer return `WeakParameters`. Native
scratch and intermediate buffers are wiped before their allocation is
returned. The libcrypto lanes take no allocator argument from the caller and
report a provider failure as `LibcryptoFailed`; a native allocation failure is
`OutOfMemory`.

The scratch size for `log2_n = 18, r = 8, p = 1` is 256 MiB plus a few
KiB. PBES2 loading still accepts PBKDF2 only; scrypt is exposed as a
separate KDF.

# Key agreement

Key agreement uses a caller-owned output buffer and a key handle per side.
`freeKey` wipes or frees the handle. The peer point is validated before the
scalar multiplication, so a low-order or off-curve peer returns
`IdentityElement`.

## X25519

`x25519` uses 32-byte scalars, public keys, and shared secrets.
`privateKeyFromSecret` builds a private handle and `publicKeyFromRaw` builds
a peer handle. `rawPublicKeyFromPrivate` derives the public bytes.
`sharedSecretDerive` writes the shared secret.

```zig
{{ load_data(path="examples/key_agreement.zig", format="plain") | trim_end }}
```

## Ed25519 keys

```zig
{{ load_data(path="examples/ed25519_x25519.zig", format="plain") | trim_end }}
```

`crypto.ed25519.secretKeyToCurve25519(seed)` hashes the 32-byte Ed25519 seed
with SHA-512 and clamps the first 32 bytes. `publicKeyToCurve25519(public_key)`
decodes the compressed Edwards point, rejects non-canonical encodings and
points not on the curve, and returns the Curve25519 u-coordinate. Canonical
low-order points map to their Montgomery value, matching Go's
`filippo.io/edwards25519`; a caller deriving a shared secret must reject the
resulting X25519 identity, which `crypto.x25519` does.

## P-256, P-384, and P-521

`p256` uses a 32-byte scalar, a 65-byte SEC1 uncompressed public key, and a
32-byte shared secret. `p384` uses a 48-byte scalar, a 97-byte SEC1
uncompressed public key, and a 48-byte shared secret. `p521` uses a 66-byte
scalar, a 133-byte SEC1 uncompressed public key, and a 66-byte shared secret.
`publicFromSecret` is a P-256 helper for fixed-base public-key derivation.
P-384 and P-521 derive the public key through a handle with
`rawPublicKeyFromPrivate`.

All three curves reject zero and out-of-range scalars, off-curve points, and
the identity encoding. `ecdhKeyFromSecret` is the P-256 ECDH constructor;
`privateKeyFromSecret` works on P-256, P-384, and P-521. On the native backend,
P-521 requires the fastp engine and is unavailable on targets where it is not
compiled.

# Signatures

`crypto.sign` needs a key handle, a `SignatureAlgorithm`, a message, and a
caller buffer when signing. `freeKey` wipes or frees the handle on every
backend.

## Sign and verify

```zig
{{ load_data(path="examples/sign_verify.zig", format="plain") | trim_end }}
```

The supported schemes are `ecdsa_p256_sha256`, `ecdsa_p384_sha384`,
`ecdsa_p521_sha512`, `rsa_pss_sha256`, `rsa_pss_sha384`, `rsa_pss_sha512`, and
`ed25519`.
`sign` returns the signature slice. `verify` takes a public key handle; RSA
and Ed25519 also accept a private key handle. It returns
`SignatureVerificationFailed` on a bad signature. `InvalidEncoding` means the signature or key bytes could
not be decoded.

`NonceMode` is `.random` or `.deterministic`. ECDSA signing supports both on
every backend. Ed25519 is always deterministic and
ignores the mode. RSA-PSS generates a fresh random salt on every backend, so
pass `.random` for it; libcrypto returns `DeterministicNonceUnsupported` for
the other mode.

## Raw keys and direct primitives

`sign.privateKeyFromP256Scalar` and `sign.privateKeyFromP384Scalar` construct
a handle from a private scalar. `sign.privateKeyFromEd25519Seed`,
`sign.publicKeyFromEd25519Raw`, and `sign.ed25519RawPublicKeyFromPrivate`
handle 32-byte Ed25519 seeds and public keys. You can also use `crypto.ecdsa`
directly: `ecdsa.Ecdsa(Curve, Hash)` has `sign` and `verify` over raw bytes,
with strict RFC 3279 DER on verification.

## RSA directly

`crypto.rsa` exposes allocation-free RSA-PSS signing and verification and
PKCS#1 v1.5 verification. `PublicKey.fromDer` and `PublicKey.fromBytes`
parse a public key. `verifyPss(Hash, msg, signature)` uses a salt length
equal to the digest length, as TLS 1.3 requires. `verifyPkcs1` verifies
RSASSA-PKCS1-v1_5 with SHA-256, SHA-384, or SHA-512. `PrivateKey.fromBytes`
builds a two-prime private key, `signPss` generates a fresh salt, and
`publicKey` returns its public half. Moduli must be 2048 to 4096 bits.

`PublicKey.encryptOaep(dst, msg, label, random)` implements RSAES-OAEP with
SHA-256 and MGF1-SHA-256. `random` is the 32-byte OAEP seed. The destination
must hold the modulus length, and `msg` must fit in `k - 66` bytes.
`PrivateKey.decryptOaep(out, ciphertext, label)` returns the plaintext slice;
`out` must hold the maximum message length (`k - 66` bytes, 190 for a
2048-bit key). Every ciphertext or padding failure returns
`DecryptionFailed`, and the padding scan runs in constant time.

# Key formats

## Load private keys

`sign.privateKeyFromPem` and `sign.privateKeyFromDer` load P-256, P-384,
P-521, Ed25519, and RSA keys from PKCS#8, SEC1 (`EC PRIVATE KEY`), and PKCS#1
(`RSA PRIVATE KEY`) encodings. `sign.privateKeyFromPemWithPassword` loads a
PBES2/PBKDF2 encrypted PKCS#8 PEM. It accepts HMAC-SHA1/224/256/384/512 and
AES-128-CBC/AES-256-CBC, and rejects zero or greater-than-1,000,000 PBKDF2
iterations, malformed PBES2 parameters, and every non-PBKDF2 KDF with
`InvalidDer` before deriving a key. A wrong password is `InvalidPassword` on
native and `LibcryptoFailed` on libcrypto.

The loaders accept P-256, P-384, P-521, Ed25519, and two-prime RSA keys from
2048 to 4096 bits. `sign.privateKeyFromDer` does not accept an encrypted PKCS#8 DER
container because it has no password argument. Legacy OpenSSL encrypted PEM
returns `EncryptedPrivateKeyUnsupported` on native.

## Load public keys and pair a certificate

`sign.publicKeyFromSpkiDer` and `sign.publicKeyFromPem` load SPKI public keys
for the same key types. Trailing DER bytes are rejected.
`sign.privateKeyPairsWithCertificate(key, leaf_cert_der)` checks whether a
private key matches the public key in an X.509 leaf certificate. It returns
`false` for a mismatch and `InvalidEncoding` for malformed certificate DER.

## Encode keys

```zig
{{ load_data(path="examples/key_encode.zig", format="plain") | trim_end }}
```

`crypto.key_encode` has allocation-free encoders for P-256, P-384, P-521, and Ed25519
PKCS#8 private keys and SPKI public keys. The DER functions write into a
caller buffer and return the encoded slice. The `*Pem` helpers compose the
DER function with `encodePem` and wipe their temporary private-key DER.
`Pkcs8DerBuffer`, `SpkiDerBuffer`, `Pkcs8PemBuffer`, and `SpkiPemBuffer` are
sized for the largest supported key. A short buffer returns `BufferTooShort`.

# Certificates

`crypto.x509.selfSignedDer(&template, out)` writes a self-signed X.509 v3
certificate in DER and returns the slice of `out` that holds it. The caller
supplies everything: the private key, the serial number, the validity interval,
and the names. It reads no clock, draws no entropy, touches no file, and
allocates nothing.

```zig
{{ load_data(path="examples/x509.zig", format="plain") | trim_end }}
```

`Template.key` is a P-256 or P-384 scalar, or an Ed25519 seed. `serial` is an unsigned
big-endian integer of at most 20 octets, and not zero. `not_before` and
`not_after` are Unix seconds from 0 through `time_max`, the RFC 5280 value for
"no expiration date". `common_name` is both subject and issuer.
`subject_alt_names` accepts DNS names, IP addresses, and URIs. `purposes`
takes `server_auth` and `client_auth`. An empty list omits the extension.

A `.uri` SAN takes `scheme://host` with an optional path. The host must use
DNS label syntax without a wildcard. `isValidUri` rejects credentials, ports,
queries, fragments, and malformed percent escapes. The encoder preserves
the original ASCII bytes. It does not interpret SPIFFE identities.

Every certificate carries a subject key identifier, the RFC 7093 truncated
SHA-256 of the public key.

The signature is deterministic, so the same template gives the same bytes on
every backend. A different serial number gives a different certificate, and a
different fingerprint, for the same key.

`kind` is `.end_entity` by default: CA:FALSE, `digitalSignature`. Use it when
the peer pins the certificate. Use `.ca` when the peer treats the certificate
as a trust root. It adds CA:TRUE and `keyCertSign`. AWS-LC and BoringSSL need
those to verify a self-signed certificate against itself.

Invalid input is `InvalidPrivateKey`, `InvalidSerial`, `InvalidValidity`,
`InvalidCommonName`, `InvalidDnsName`, or `InvalidUri`. `selfSignedDerLenMax(&template)`
gives a buffer length that always fits. A shorter buffer can return
`BufferTooShort`. `isValidCommonName` and `isValidDnsName` check a name before
you build a template.

## Issue a test certificate

`crypto.x509.issueDer(&issuer, &leaf, out)` signs a P-384 client or server
certificate with ECDSA and SHA-384. `issueDerLenMax(&leaf)` gives the buffer
size. `Issuer` borrows a DER certificate and a private `sign.pkey` handle.
The certificate must match the P-384 `selfSignedDer` profile with `.kind = .ca`,
no SANs, and no extended key usage. A different key returns `IssuerKeyMismatch`.
An invalid CA profile or self-signature returns `InvalidIssuer`.

`Leaf.public_key` takes the uncompressed P-384 public point, not the leaf
private key. The point must differ from the CA key. Each leaf has one
`purpose`: `.client_auth` or `.server_auth`. Its serial must be unique for
this CA. Its validity interval must fit inside the CA validity interval.
The caller tracks serial numbers and supplies the time bounds.

# ML-KEM

`crypto.kem` implements FIPS 203 ML-KEM-768 and ML-KEM-1024. `ParameterSet`
names the set. `publicKeyLen`, `ciphertextLen`, and `sharedSecretLen` give the
encoded sizes; `max_public_key_len` and `max_ciphertext_len` are 1568, and
`shared_secret_len` is 32.

## Generate and encode a key

`kemKeygen(set)` draws a new key pair from the OS CSPRNG and returns a
`KemKey`. `kemKeyFromSeed(set, &seed)` creates the same key from a 64-byte
FIPS 203 `d || z` seed. `kemPublic(&key, out)` writes the encapsulation key
and returns the exact-length slice. `freeKey(&key)` clears or frees the
handle.

## Encapsulate and decapsulate

```zig
{{ load_data(path="examples/mlkem.zig", format="plain") | trim_end }}
```

`kemLoadPublic(set, public_key)` returns a `KemPeerKey`. `kemEncapsulate`
takes the peer key and two caller buffers, then returns a struct with
`ciphertext` and `secret` slices. `kemDecapsulate` takes our key, the
ciphertext, and a shared-secret buffer. An invalid ciphertext is not an
error: FIPS 203 implicit rejection returns a pseudorandom shared secret, so
the caller compares the two sides with `std.mem.eql`. A wrong ciphertext
length or a mismatched parameter set returns an error.

# HPKE

`crypto.hpke` implements RFC 9180 base mode with HKDF-SHA256 and
ChaCha20-Poly1305. `crypto.hpke.Suite` names the KEM: `mlkem768x25519`
(MLKEM768-X25519, KEM ID 0x647a), `p256` (DHKEM(P-256, HKDF-SHA256), KEM ID
0x0010), or `mlkem768p256` (MLKEM768-P256, KEM ID 0x0050). The hybrid KEMs
follow `draft-ietf-hpke-pq` and `filippo.io/hpke-pq`.

```zig
{{ load_data(path="examples/hpke.zig", format="plain") | trim_end }}
```

`crypto.hpke.kem` is the primitive layer: `deriveKeyPair(suite, ikm, ...)`
implements RFC 9180 `DeriveKeyPair`, `publicFromSecret(suite, secret, out)`
derives the encapsulation key from a raw 32-byte seed or P-256 scalar,
`encapsulate` runs the KEM, and `decapsulate` recovers the shared secret.
`sealBase` and `openBase` are one-shot conveniences over that layer: sequence
number 0, the derived key and base nonce, and the ciphertext in the RFC 9180
`ct || tag` form. `info` and `aad` are caller slices; age passes its label
as `info` and an empty `aad`.

A hybrid public key is the ML-KEM encapsulation key followed by the group
public key: 1216 bytes for `mlkem768x25519`, 1249 for `mlkem768p256`, and 65
uncompressed SEC1 bytes for `p256`. The encapsulated key is the ML-KEM
ciphertext followed by the group public key or point: 1120, 1153, or 65
bytes. The age `p256tag` recipient is a compressed 33-byte point on the
wire; decompress it before passing the 65-byte uncompressed point here.
`supports(suite)` is false on an approved-only build, because every suite
uses ChaCha20-Poly1305.

# ML-DSA

`crypto.mldsa` implements FIPS 204 pure-mode ML-DSA-44, ML-DSA-65, and
ML-DSA-87. A private key is a 32-byte seed. `ParameterSet` names the set,
`publicKeyLen` and `signatureLen` give the encoded sizes, and
`max_context_len` is 255.

## Sign and verify

```zig
{{ load_data(path="examples/mldsa.zig", format="plain") | trim_end }}
```

`publicFromSeed(set, &seed, out)` derives the public key deterministically on
every backend. `sign` and `signWithContext` take the seed, message, optional
context, and a signature buffer. They return the exact-length signature.
`verify` and `verifyWithContext` check the encoded public-key and signature
lengths before the backend runs and return `InvalidEncoding` for a wrong
length, `SignatureVerificationFailed` for a bad signature, and
`ContextTooLong` past 255 bytes.

Signing hedges: it draws fresh randomness on every backend, so signatures are
interoperable but not byte-identical across calls or backends. `supports` and
`supportsSign` report whether the selected backend has the primitive.

# scute

`scute` is the native command-line tool built from this repository. It uses
the native backend and ignores `-Dcrypto`. On Linux the binary is static and
has no libc dependency.

Install it with Zig:

```sh
zig build -Doptimize=fast --prefix $HOME/.local
```

Run it from the checkout with `just scute info`, or with Nix:

```sh
nix run github:baskingspot/crypto -- info
```

Commands are `info`, `speed`, `rand`, `dgst`, `kdf`, `seal`, `open`,
`keygen`, `key-encode`, `cert`, `dh`, `sign`, `verify`, `key-inspect`, and
`kem`. Most commands take hex values or files with options such as
`--key-file`, `--in`, and `--out`. `scute speed --json` writes benchmark rows
as JSON, and `scute keygen --seed` produces deterministic test keys. Key,
shared-secret, and decrypted outputs are created with mode 0600 and fail if
the path already exists; pass `--force` to overwrite. Passwords can be read
from a file with `--pass-file`. `scute cert self-signed --out <prefix>` writes
a P-256 key and a self-signed X.509 v3 certificate as `<prefix>.key`,
`<prefix>.pub`, `<prefix>.crt`, and `<prefix>.crt.der`; `--cn` sets the common
name and repeatable `--san` options add names. The certificate comes from
[`crypto.x509`](#certificates): a CA for server authentication, valid for ten years.

## Local mutual TLS

Use a fresh directory for each test. Use these keys only for local tests.

1. Create the CA: `scute cert ca --key p384 --out ca`.
2. Issue the server certificate: `scute cert sign --key p384 --ca ca.crt --ca-key ca.key --eku serverAuth --san dns:localhost --out server`.
3. Issue the client certificate: `scute cert sign --key p384 --ca ca.crt --ca-key ca.key --eku clientAuth --san uri:spiffe://example.org/ns/edge/sa/proxy --out client`.

Each command creates a distinct key and the same four file types as
`self-signed`. Neither `ca` nor `sign` overwrites files. `--ca` accepts
`ca.crt` or `ca.crt.der`. The root lasts ten years and the leaves last one year.
The `--san` option accepts `dns:`, `ip:`, and `uri:`.

# Performance

Native AEAD, SHA-2, X25519, P-256, P-384, and P-521 ECDH and ECDSA, Ed25519,
and ML-KEM dispatch to runtime-selected hardware kernels on aarch64 Linux and
x86_64 Linux.
Performance is measured against OpenSSL in the same job on the same host. On
Neoverse-V3, AES-128-GCM at 4 KiB seals in 541 ns against OpenSSL's 747 ns.
ECDSA P-256 verification is 0.3-8.4% behind OpenSSL across the measured hosts.
The full table, the dispatch rules, and the measured limits are in
[`PRODUCTION_READINESS.md`](https://github.com/baskingspot/crypto/blob/main/PRODUCTION_READINESS.md).

# Limits

## Legacy encrypted PEM

The native backend reads PBES2/PBKDF2 encrypted PKCS#8 PEM only. Legacy
OpenSSL encrypted PEM returns `EncryptedPrivateKeyUnsupported`. Encrypted
PKCS#8 DER is rejected by `privateKeyFromDer` because the function has no
password argument.

## Key generation

The library takes raw scalars and seeds. It has no key generation API for
ECDSA, Ed25519, or RSA; use `scute keygen` or generate key material above the
library. ML-KEM has `kemKeygen` and ML-DSA has deterministic seed derivation.

## Certificates

`x509.issueDer` accepts only the test CA profile. Neither `issueDer` nor
`sign.privateKeyPairsWithCertificate` validates a trust path. The library
does not build CSRs or issue intermediate CA certificates.

## AEAD streaming

`crypto.aead` seals or opens one message per call. It has no streaming or
incremental AEAD state, and it does not manage nonces.

## RSA formats

RSA support covers two-prime moduli from 2048 to 4096 bits. Multi-prime keys
return `RsaMultiPrimeUnsupported`. RSA-PSS uses a salt length equal to the
digest length, and `key_encode` does not encode RSA keys.

## HPKE modes and pre-hash signatures

`crypto.hpke` covers base mode with HKDF-SHA256 and ChaCha20-Poly1305 only.
It has no PSK or authenticated modes, no exporter API, and no multi-message
context. `crypto.kem` remains pure FIPS 203 ML-KEM; the hybrid KEMs are
under `crypto.hpke.kem`. `crypto.mldsa` is pure mode with an optional
context; pre-hash mode is not implemented. `approved_only` is an algorithm
policy, not a FIPS 140-3 validation claim.
