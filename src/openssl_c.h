// Translate-c wrapper for the libcrypto-family C API (`b.addTranslateC`).
// One wrapper serves the provider module and its tests.
//
// opensslv.h is common to all three supported families. AWS-LC and BoringSSL
// reach their base.h identity macros through crypto.h, so the selected headers
// are the compile-time source of truth for the backend family. The family
// dispatch happens here in the C preprocessor: the macros the preprocessor
// sees are the same ones translate-c emits, so c_openssl.zig's @hasDecl
// detection stays in lockstep with this #if.
#include <openssl/opensslv.h>

#if defined(OPENSSL_IS_AWSLC) || defined(OPENSSL_IS_BORINGSSL)
#include <openssl/base.h>
// Zig 0.16 translate-c emits BoringSSL's expanded _Pragma tokens as C
// declarations. These macros only suppress C compiler warnings. They are
// defined by base.h above; neutered here, before any header that uses them.
#undef OPENSSL_BEGIN_ALLOW_DEPRECATED
#define OPENSSL_BEGIN_ALLOW_DEPRECATED
#undef OPENSSL_END_ALLOW_DEPRECATED
#define OPENSSL_END_ALLOW_DEPRECATED
#undef OPENSSL_GNUC_CLANG_PRAGMA
#define OPENSSL_GNUC_CLANG_PRAGMA(arg)
#undef OPENSSL_CLANG_PRAGMA
#define OPENSSL_CLANG_PRAGMA(arg)
#include <openssl/aead.h>
#include <openssl/curve25519.h>

// Clang folds these enum values to integer literals during translate-c. This
// gives Zig a comptime-readable ABI measurement taken by the C compiler,
// independently of its translation of EVP_AEAD_CTX's fields. The functions
// implemented in boringssl_abi.c expose the same measurements to tests.
enum {
    BASKINGSPOT_EVP_AEAD_CTX_SIZE = sizeof(EVP_AEAD_CTX),
    BASKINGSPOT_EVP_AEAD_CTX_ALIGN = _Alignof(EVP_AEAD_CTX),
};
size_t baskingspot_evp_aead_ctx_size(void);
size_t baskingspot_evp_aead_ctx_align(void);
#endif

#include <openssl/bio.h>
#include <openssl/bn.h>
#include <openssl/ec.h>
#include <openssl/err.h>
#include <openssl/evp.h>
#if !defined(OPENSSL_IS_AWSLC) && !defined(OPENSSL_IS_BORINGSSL)
// OSSL_PKEY_PARAM_ML_DSA_SEED (the FIPS 204 seed parameter). The provider
// API exists only on OpenSSL 3.x; the BoringSSL family has its own loaders.
#include <openssl/core_names.h>
#endif
#include <openssl/obj_mac.h>
#include <openssl/pem.h>
#include <openssl/rand.h>
#include <openssl/rsa.h>
#include <openssl/sha.h>
// X509_PURPOSE_*, for the certificate tests.
#include <openssl/x509v3.h>
