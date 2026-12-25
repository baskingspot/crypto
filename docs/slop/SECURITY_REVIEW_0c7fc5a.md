# Independent security review at 0c7fc5a

Agent note. Follow-up to `SECURITY_REVIEW_3527720.md` covering the delta since
that review: fastp P-384/P-521, fastpq ML-KEM/ML-DSA, P-521, the directional
AEAD contexts and `encrypt2`, HMAC, HPKE, scrypt, RSA-OAEP, Ed25519 conversion,
scute, the parser/fuzz surface, the assembly refresh, and the switch to
`baskingspot/arch` CPU detection.

## Setup

- Ref: `0c7fc5aab96f464c972310939276496bda3445a9` (HEAD when the review
  started; the tree was clean). Fixes landed in the crypto commits after
  `96301d3` through `ca16a70` and in `baskingspot/arch` `40c8879`.
- Environment: the repo's own `nix develop` shell, Zig 0.17.1, OpenSSL 3.5.9
  and 4.1.1, AWS-LC, BoringSSL, Valgrind 3.27.1, and QEMU 11.1.2.
- Threat model: peer-supplied network bytes (certificates, signatures, public
  keys, ciphertexts, KEM inputs) and supplier-controlled key files are
  untrusted; the in-process caller is trusted. Native is the production target
  and libcrypto lanes are the reference, so cross-lane divergence and false
  capability claims are in scope.
- Preflight: authenticated pings to both reviewer models, then `just check`
  and `just memcheck` in the repo devshell before starting, so a bad toolchain
  or model route could not waste reviewer turns.
- Reviewers:
  - Opus 5.6: five surfaces, one read-only pass each: curves and signatures;
    post-quantum; symmetric and cross-cutting; high-level API additions;
    parsers and scute.
  - Mythos 5.2: two targeted passes, on curves/signatures and post-quantum.

## Verdicts

| Surface | Reviewer | Initial | After fixes and verification |
| --- | --- | --- | --- |
| Curves and signatures | Opus 5.6, Mythos 5.2 | FIX-FIRST | Approved |
| Post-quantum | Opus 5.6, Mythos 5.2 | FIX-FIRST | Approved |
| Symmetric and cross-cutting | Opus 5.6 | FIX-FIRST | Approved |
| Age / HPKE / scrypt / RSA-OAEP | Opus 5.6 | FIX-FIRST | Approved |
| Parsers and scute | Opus 5.6 | FIX-FIRST | Approved |

No peer-reachable memory-safety, authentication-bypass, or canonicality defect
was found. The reported P-521 arithmetic, RFC 6979, DER, point validation,
HPKE, RSA-OAEP, Ed25519 conversion, key_encode, and library parser behavior
held up under the reviewers' probes.

## Findings and disposition

### Blocking and high

- Libcrypto SPKI policy rejection freed the loaded `EVP_PKEY` twice
  (`openssl_sign.zig`): segfault on OpenSSL, use-after-free on AWS-LC and
  BoringSSL. Removed the duplicate `errdefer`; added rejected RSA-1024, X25519,
  and P-224 SPKI tests on every lane. Fixed in `b977632`.
- Native scrypt accepted `r * p` values at or above 2^23, overflowing the `u30`
  scratch-size arithmetic in std's scrypt (heap out of bounds in fast builds,
  panic in debug/safe). Bound `max_pr` to `maxInt(u30) / 128`; boundary tests at
  2^23 - 1 and 2^23. Fixed in `410c526`.
- `scute keygen --alg p521 --out` wrote a 132-character scalar into a 128-byte
  stack buffer, corrupting the key or panicking. Sized the buffer from the
  P-521 scalar and wiped it after writing. Fixed in `410c526`.

### Medium

- `arch` x86 detection restored AVX/AVX-512 features through AVX10 and
  SHA-512/SM3/SM4 dependencies after XCR0 gating. Gated those features on OS
  state and added synthetic-host tests. Fixed in `arch` `40c8879`; pinned in
  `96301d3`.
- `arch` macOS detection never reported DIT, SB, or SME, so fastp and fastpq
  ran secret work without PSTATE.DIT on Apple Silicon. Added the sysctls and a
  tested decoder. Fixed in `arch` `40c8879`.
- fastp selected SVE2 without requiring SVE; a host reporting SVE2 without SVE
  could execute an SVE instruction and trap. Fixed in `55c9355`.
- Libcrypto lanes accepted compressed/hybrid/explicit-parameter EC SPKI keys,
  accepted inconsistent or out-of-range EC private scalars, and returned
  `LibcryptoFailed` for intentional ECDSA signature rejections. Added the
  shared SPKI policy preflight, EC consistency checks, strict DER validation,
  and `SignatureVerificationFailed` mapping. Fixed in `b977632`.
- Native EC private-key entry points took the `pkey` handle by value, leaving
  the private scalar on dead stack after signing and ECDH. The first fix in
  `b977632` changed only the backend entry points; the follow-up verification
  found the public facade still took the handle by value and copied it in the
  caller frame. Changed the public `p256`/`p384`/`p521` and `sign` APIs to
  `*const pkey` and updated all call sites. Fixed in `ca16a70`.
- `encrypt2` fell back to copying plaintext before reading AAD when AAD
  overlapped the output, and decrypt tag overlap diverged by lane. Added
  consistent `InputAliasesOutput` checks. Fixed in `55c9355`.
- AEAD keys, H tables, E(J0), and HMAC/SHA-2 midstates remained on the dead
  stack in fast builds. Passed keys by pointer, moved work areas to
  out-parameters, and wiped the reported temporaries; painted-stack probes
  reported clean. Fixed in `55c9355`.
- HPKE left shared secrets, AEAD keys, exporter secrets, group secrets, and
  P-256 scalar candidates on dead stack. Wiped the SHA-3 state, filled a
  caller-owned schedule, used `aead.initInto`, and wrote scalars through
  pointers. The verification pass found the P-256 recipient scalar still tied
  to the by-value facade and `p256ValidScalar`; fixed with the pointer facade
  and a bytes-level scalar check in `ca16a70`.
- RSA-OAEP left the encoded message and RSA key loading left `d`, `p`, and `q`
  on dead stack. Wiped the locals and OAEP field temporaries. Fixed in the
  final review commit.
- scute created private-key files as 0666 & ~umask and followed symlinks on
  overwrite. Added a 0600 exclusive secret writer with explicit `--force`
  overwrites. Fixed in `68c9496`.
- `build.zig.zon.nix` was stale after the stdx 0.10.0 pin bump, failing
  `just package` and CI. Regenerated with `just zon2nix` and pinned `arch`
  40c8879 in `96301d3`.

### Low and informational

- `max_log2_n` documentation implied it bounded all scrypt work; it bounds
  `log2(N)` only. Corrected the code comment and guide; callers must bound `r`,
  `p`, and memory. Fixed in `410c526` and the final docs commit.
- `scute` ignored `--context` and `--deterministic` for unsupported schemes;
  rejected them as usage errors in `68c9496`.
- `scute verify` used a second, laxer PEM/DER parser for PKCS#1; routed SPKI
  through the library loaders and deleted the duplicate parser in `68c9496`.
- Failed stdout writes exited 0; now returns 1. Fixed in `68c9496`.
- `scute speed --seconds` overflowed; now checked. `seal` could write a box
  `open` refused; fixed the size limit. Certificate CN/SAN validation now
  enforces LDH labels and a 64-character CN cap. PBES2 parsing now requires
  canonical order and NULL/absent PRF parameters. Fixed in `68c9496`.
- CLI secret buffers and `decryptCbc` plaintext blocks are wiped; `--pass-file`
  was added. Fixed in `68c9496`.
- P-521 fixtures and P-384/P-521/Ed25519 pairing entered the fuzz corpus;
  `tools/scute_cli_test.sh` adds per-command round-trip tests and runs from
  `just check-scute`. Fixed in `68c9496`.
- `nix/package.nix` now declares all bundled licenses and installs `LICENSE`,
  `LICENSE-ZIG`, and `THIRD_PARTY.md`. Fixed in `68c9496`.
- `check_asm.py` now matches x86 size suffixes, rejects undecodable
  instructions, forbids the missing system, cache, and control-register
  instructions, and restricts `mrs`/`msr` to DIT, FPSR, and the encoded DIT
  register. Fixed in the final review commit. Per-file content hashes and
  SPDX coverage for header/inc files remain open.
- P-521 private-key export with a compressed embedded point now uses
  uncompressed SEC1 on every libcrypto lane in `b977632`. `crypto.ecdsa`
  P-384 verification accepts compressed SEC1 keys on native fastp targets in
  `ca16a70`.
- ML-KEM `SecretKey.fromBytes` now compares the canonical encoding in constant
  time and wipes it; the in-tree ML-DSA fallback uses the 1024-attempt bound;
  `WipeAllocator.resize`/`remap` decline in-place changes; malformed ML-KEM
  recipient keys return `InvalidPublicKey`. Fixed in `410c526` and the final
  review commit.
- `-ffixed-x18` does not reserve x18 under Zig; the portable fastpq target is
  documented as a non-production gap. The readiness document records the
  fastpq sampler branch, the MXCSR flags, the 192 KiB signing stack reserve,
  and the fastp 56 KiB stack and lazy-init limits.
- `test-qemu-sse` now runs the x86_64 tests explicitly under
  `qemu-x86_64 -cpu Haswell,-avx2` and asserts the SSE kernels. Memcheck now
  covers `encrypt2` and directional contexts; the unroll8 threshold and
  Valgrind coverage gaps are documented. Fixed in `55c9355` and the final docs
  commit.

## Verification pass

The first round of fixes landed through `3aca775`. An independent Opus 5.6
verification pass over `0c7fc5a..3aca775` plus arch `40c8879` re-read the fix
diff and ran targeted probes in a scratch tree. It confirmed the high findings
and most medium/low fixes, and found three remaining defects and several
documentation mismatches:

- the public key facade still took `pkey` by value, so the caller frame kept a
  copy of the private scalar after `freeKey`;
- `crypto.ecdsa` P-384 compressed SEC1 verification was still rejected on
  native fastp;
- the HPKE P-256 recipient scalar was still copied through `p256ValidScalar`
  and the by-value key facade.

All three are fixed in `ca16a70`: the public facade takes `*const pkey`, the
P-384 verifier passes the uncompressed point to fastp, and `p256ValidScalar`
checks range and nonzero bytes in constant time. The verification pass also
led to correcting the approved-only and P-521 comments in `src/backend.zig` and
the by-value key constructor note in this record.

## Residual disposition

- Accepted low-severity stack residue: by-value field temporaries inside
  `ff.zig` multiplication remain unwiped. Wiping them on every field multiply
  would slow RSA exponentiation; the OAEP encoded message and key-load locals
  are wiped.
- By-value-returning key constructors such as `privateKeyFromSecret` can leave
  a return-value temporary in a caller or helper frame until it is overwritten
  or wiped. The public facade now takes `*const pkey`; callers should keep the
  handle in one owned variable and free or wipe it there.
- `scute cert self-signed` writes its four output files sequentially; a partial
  failure can leave mixed old and new files.
- `check_asm.py` does not yet record per-file content hashes or check SPDX on
  header/inc files.
- fastp curve initialization is a one-time spin wait; a forked child that
  inherits an in-progress initialization waits without an error. Fastp and
  fastpq are lazy-initialized; callers may call them before forking.
- Upstream fastp/fastpq Lean proofs were not replayed; AVX-512 fastpq targets
  and macOS were not executed under test hardware; no timing measurement was
  taken. The vendored C and assembly provenance matched upstream in the
  reviewers' normalized comparisons, and the x86 fastpq target assembly was
  regenerated with no instruction differences.
- The `0c7fc5a` review used two Anthropic models (Opus 5.6 and Mythos 5.2) and
  a follow-up Opus 5.6 verification pass; the earlier `3527720` pass carried
  two model families per surface.

## Validation run after fixes

- `just check` (all backends, baseline/safe modes, fuzz smoke, entropy check,
  macOS asm, check-asm, scute CLI tests, lint) passed after `3aca775` and after
  `ca16a70`.
- `just memcheck` passed with 0 errors (16/16 tests).
- `just package` built the Nix package and ran `scute info`.
- `just test-qemu-sse` passed under `qemu-x86_64 -cpu Haswell,-avx2` with the
  AEAD filter, printing the SSE kernel selections.
- Reviewer probes for the fixed findings (libcrypto SPKI rejection, scrypt
  boundaries, SPKI-form matrix, P-521 vectors, AEAD exhaustive lengths,
  aliasing, painted-stack residue, HPKE/RSA residue, scute file modes and
  parser probes) passed in their scratch trees. The verification probes for
  the facade residue, P-384 compressed verify, and HPKE scalar residue were
  clean after `ca16a70`.
