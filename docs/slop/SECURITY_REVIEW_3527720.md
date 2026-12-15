# Independent security review at 3527720

Agent note. This is the review record for the graduation gate (#31). It replaces
the earlier `security-audit` runner passes, which ran with the wrong toolchain
(only Zig 0.16.0 mounted while the repo requires 0.17.0) and a 32 MiB scratch /
256 MiB memory sandbox that could not compile or link the package. Those runs
produced no executable evidence for the toolchain-dependent questions.

## Setup

- Ref: `3527720` (the settled main after the #42 and #50 work; `git archive`ed
  to a clean tree). The follow-up fixes landed in `d1f32e9`.
- Environment: the repo's own `nix develop` shell (Zig 0.17.1, OpenSSL 3.5.9,
  AWS-LC 5.14, BoringSSL, Valgrind), so every reviewer could build and run the
  suite, memcheck, fuzz, and qemu lanes.
- Five surfaces, each reviewed independently by two different model families:
  AEAD; curves and signatures; post-quantum; parsing/key loading/hashes;
  facade/backends/platform. Reviewers read the raw source and ran tests.
- Families: Anthropic Claude Opus 5.5 and, after the OpenAI quota was
  exhausted, xAI Qwen 4 Max and Moonshot Kimi K3.1 Pro.
- Threat model: peer-supplied network bytes (certificates, signatures, keys,
  ciphertexts, MACs) and supplier-controlled key files; the in-process caller
  is trusted. The native backend is the production target and the libcrypto
  lanes are the reference implementation, so cross-lane divergence is in
  scope.

## Verdicts

| Surface | Opus 5.5 | Second family |
| --- | --- | --- |
| AEAD | FIX-FIRST | APPROVED |
| Curves and signatures | FIX-FIRST | FIX-FIRST (Kimi) |
| Post-quantum | FIX-FIRST | APPROVED |
| Parsing and hashes | FIX-FIRST | APPROVED (Kimi) |
| Facade and backends | FIX-FIRST | FIX-FIRST (Qwen) |

No memory-safety, authentication, FIPS/RFC conformance, or peer-reachable
constant-time defect was found. Every FIX-FIRST item was either a cross-lane
validation defect, a parser/canonicality bug, or secret-material residue on
dead stack memory.

## Fixed in d1f32e9

- ECDSA verification accepted non-canonical DER INTEGER encodings (extra
  leading zeroes, negative encoding without the sign pad). Now a strict RFC
  3279 parser rejects them on every lane.
- `der.parseU32` rejected valid positive INTEGERs that need the DER sign pad
  (PBKDF2 iteration counts 128-255 and 32768-65535, e.g. 50000) and accepted
  negative single-byte values.
- RSA `PublicKey.fromBytes` accepted a zero-padded modulus and later panicked
  in the PSS assertion.
- Libcrypto lanes could bypass the PBES2 work-factor preflight with an
  encrypted key larger than the 8192-byte DER bound; it now fails closed.
- Libcrypto key loading now applies the native key policy (RSA 2048-4096,
  P-256/P-384, Ed25519) and rejects trailing DER bytes. ECDSA verify requires
  the key curve to match the scheme. RSA-PSS SHA-384/512 verify through
  `sign.verify` as advertised.
- `rsa.zig`'s `isSha512` omitted the libcrypto SHA-512 wrapper.
- ECDSA nonce bytes and Ed25519 signing scalars are wiped. The AES-CBC decrypt
  key schedule is built in place and wiped. The software AES-GCM fallback
  wipes its key schedule, H, tag mask and GHASH state.
- The aarch64 AES-GCM per-call `State` and the two-pass ChaCha key are no
  longer copied through stack temporaries. The ChaCha SVE2 and AVX-512
  internal paths pass the key by pointer.
- Fuzzing covers `publicKeyFromSpkiDer`, `publicKeyFromPem` and `checkPem`.

## Tracked residuals

- #53: ML-DSA signing leaves the expanded signing key on the dead stack
  (by-value `expandSeed` and `Poly`/`PolyVec` helpers).
- #54: AEAD context setup copies key schedules and H tables through stack
  temporaries.
- #55: ML-KEM `SecretKey.fromBytes` lacks the FIPS 203 §7.3 decapsulation-key
  checks.
- #56: x86_64 stitched ChaCha kernels leave the key copy in their stack
  frame.
- #57: P-256 ECDH variable-point multiplication has an exceptional-case
  branch on secret intermediates; reviewers disagreed on severity and a
  memcheck case is missing.

## Validation run by reviewers

- `nix develop -c just test` — passed (native).
- `just test-openssl`, `just test-aws-lc`, `just test-boringssl` — passed.
- `just memcheck` — 13/13, 0 errors.
- `just fuzz 100k` — passed, no panic or out-of-bounds access.
- qemu x86_64 runs of the relevant surfaces under `QEMU_CPU=Haswell|max`;
  x86_64 ChaCha/AES kernels exercised under qemu.
