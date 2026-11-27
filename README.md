# crypto

Crypto primitives for Zig with a native or libcrypto backend behind one interface.

This project is incubating. It is unstable, its API will change, and it is not ready to depend on.

The exported surface includes the AEAD, key-exchange, signing, KEM, SHA-2,
ECDSA, and entropy primitives. `ecdsa` provides the shared deterministic-nonce
implementation used by providers and in-tree verifiers. `entropy.fill` is the
OS CSPRNG used by key generators.

## Work on it

`nix develop` provides the toolchain, and `just ci` runs what CI runs.

## License

MIT. See `LICENSE`.
