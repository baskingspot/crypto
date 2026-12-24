// SPDX-License-Identifier: MIT OR CC0-1.0
// Prefixed entry points for compiler-generated calls from the x86-64 target assembly.
#include "fastpq_string.h"
void *baskingspot_fastpq_memcpy(void *restrict d, const void *restrict s, size_t n) { return memcpy(d, s, n); }
void *baskingspot_fastpq_memmove(void *d, const void *s, size_t n) { return memmove(d, s, n); }
void *baskingspot_fastpq_memset(void *d, int c, size_t n) { return memset(d, c, n); }
int baskingspot_fastpq_memcmp(const void *a, const void *b, size_t n) { return memcmp(a, b, n); }
