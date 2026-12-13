//! Provider-neutral ML-KEM parameter sets used by the backend facade.

pub const ParameterSet = enum {
    mlkem768,
    mlkem1024,

    /// Largest encoded encapsulation key across all supported sets.
    pub const max_public_key_len = 1568;

    /// Largest encoded ciphertext across all supported sets.
    pub const max_ciphertext_len = 1568;

    /// Shared secret length for every FIPS 203 parameter set.
    pub const shared_secret_len = 32;

    /// Deterministic keygen seed length (`d || z`, FIPS 203 §7.1).
    pub const seed_len = 64;

    pub fn publicKeyLen(self: ParameterSet) u16 {
        return switch (self) {
            .mlkem768 => 1184,
            .mlkem1024 => 1568,
        };
    }

    pub fn ciphertextLen(self: ParameterSet) u16 {
        return switch (self) {
            .mlkem768 => 1088,
            .mlkem1024 => 1568,
        };
    }

    pub fn sharedSecretLen(_: ParameterSet) u8 {
        return shared_secret_len;
    }
};

comptime {
    const assert = @import("std").debug.assert;
    assert(ParameterSet.mlkem768.publicKeyLen() <= ParameterSet.max_public_key_len);
    assert(ParameterSet.mlkem1024.publicKeyLen() == ParameterSet.max_public_key_len);
    assert(ParameterSet.mlkem768.ciphertextLen() <= ParameterSet.max_ciphertext_len);
    assert(ParameterSet.mlkem1024.ciphertextLen() == ParameterSet.max_ciphertext_len);
}
