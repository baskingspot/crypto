// Provider-compiled ABI probes for the BoringSSL-family Zig backend.
#include "openssl_c.h"

size_t baskingspot_evp_aead_ctx_size(void) {
    return BASKINGSPOT_EVP_AEAD_CTX_SIZE;
}

size_t baskingspot_evp_aead_ctx_align(void) {
    return BASKINGSPOT_EVP_AEAD_CTX_ALIGN;
}
