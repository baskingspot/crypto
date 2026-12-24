// SPDX-License-Identifier: MIT OR CC0-1.0
// Vendored from anthropics/crypto-notes a9d52cd52f439085d5bcb306a8c318cd258878e9
// (note 000003-fast-mlkem-mldsa). Changed for baskingspot: symbols are
// prefixed and generated include headers are renamed.
#include "fastpq_asm.h"
/* Written by gen/main.py.
 * Clearing memory in full 64-byte cache lines. */

FASTP_TEXT baskingspot_fastpq_edge_wipe_avx512
/* void wipe(void *p, size_t bytes): p and bytes are multiples of 64, bytes > 0. */
  .p2align 6
FASTP_LOCAL baskingspot_fastpq_edge_wipe_avx512
  vpxor %xmm0, %xmm0, %xmm0
  .p2align 4
Lbaskingspot_fastpq_edge_wipe_avx512_more:
  vmovdqa64 %zmm0, (%rdi)
  addq $64, %rdi
  subq $64, %rsi
  jne Lbaskingspot_fastpq_edge_wipe_avx512_more
  retq
FASTP_END baskingspot_fastpq_edge_wipe_avx512

FASTP_TEXT
