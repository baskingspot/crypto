# Changelog

All notable changes to crypto are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- The provider seam extracted from `tls`: AEAD, X25519, P-256, P-384, signing,
  ML-KEM, SHA-2, ECDSA, and entropy, with `native`, OpenSSL, AWS-LC, and
  BoringSSL backends behind one interface and a build-time family selection.

### Fixed

- Native Linux builds without libc use the kernel `getrandom` syscall for entropy.
