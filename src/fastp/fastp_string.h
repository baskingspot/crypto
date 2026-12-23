// SPDX-License-Identifier: MIT OR CC0-1.0
// Freestanding declarations for the four string functions the vendored C uses.
// The Zig build provides these through compiler_rt when libc is not linked.
#ifndef FASTP_STRING_H
#define FASTP_STRING_H
#include <stddef.h>
void *memcpy(void *restrict dst, const void *restrict src, size_t n);
void *memmove(void *dst, const void *src, size_t n);
void *memset(void *dst, int value, size_t n);
int memcmp(const void *a, const void *b, size_t n);
#endif
