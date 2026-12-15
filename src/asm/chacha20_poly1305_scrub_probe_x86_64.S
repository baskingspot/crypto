# Copyright (c) 2026 baskingspot contributors.
# SPDX-License-Identifier: MIT
#
# Test-only probe for the stitched ChaCha20-Poly1305 epilogue scrub (#56).
#
# All four kernel entries share one prologue:
#
#     push %rbp / %rbx / %r12 / %r13 / %r14 / %r15   (48 bytes)
#     push %r9                                      (8 bytes)
#     sub  $320, %rsp
#     lea  32(%rsp), %rbp ; and $-32, %rbp
#
# With the caller's %rsp at the call equal to A, the frame base is A - 376.
# The epilogue wipe (#56) zeroes the 320 bytes from that base: the alignment
# gap below %rbp plus the 288-byte locals holding the ChaCha key copy, the
# Poly1305 r/s values, counters, and keystream. The AVX2 entries funnel into
# the same SSE epilogues, so one wipe covers all four kernels.
#
# This probe switches to a private 64-byte-aligned stack whose top is
# scratch + 384, where scratch = stack + 128. Then A - 376 = scratch exactly.
# The 128 bytes below scratch absorb the return address of the kernel's nested
# call to poly_hash_ad_internal. The probe paints scratch..scratch+384 with
# 0xAA (320 frame bytes + 56 saved registers + 8 return-address bytes), calls
# the kernel, restores the caller's stack, and returns -1 when
# scratch..scratch+320 is all zero, otherwise the index of the first byte that
# is not zero.
#
# Nothing here runs in a production build; build.zig adds this file to the test
# artifacts only.

.text
.p2align 4
.globl baskingspot_chacha20_poly1305_scrub_probe_seal_sse
.hidden baskingspot_chacha20_poly1305_scrub_probe_seal_sse
.type baskingspot_chacha20_poly1305_scrub_probe_seal_sse, @function
baskingspot_chacha20_poly1305_scrub_probe_seal_sse:
	xorl	%eax, %eax
	jmp	.Lchacha_probe_common
.size baskingspot_chacha20_poly1305_scrub_probe_seal_sse, .-baskingspot_chacha20_poly1305_scrub_probe_seal_sse

.globl baskingspot_chacha20_poly1305_scrub_probe_open_sse
.hidden baskingspot_chacha20_poly1305_scrub_probe_open_sse
.type baskingspot_chacha20_poly1305_scrub_probe_open_sse, @function
baskingspot_chacha20_poly1305_scrub_probe_open_sse:
	movl	$1, %eax
	jmp	.Lchacha_probe_common
.size baskingspot_chacha20_poly1305_scrub_probe_open_sse, .-baskingspot_chacha20_poly1305_scrub_probe_open_sse

.globl baskingspot_chacha20_poly1305_scrub_probe_seal_avx2
.hidden baskingspot_chacha20_poly1305_scrub_probe_seal_avx2
.type baskingspot_chacha20_poly1305_scrub_probe_seal_avx2, @function
baskingspot_chacha20_poly1305_scrub_probe_seal_avx2:
	movl	$2, %eax
	jmp	.Lchacha_probe_common
.size baskingspot_chacha20_poly1305_scrub_probe_seal_avx2, .-baskingspot_chacha20_poly1305_scrub_probe_seal_avx2

.globl baskingspot_chacha20_poly1305_scrub_probe_open_avx2
.hidden baskingspot_chacha20_poly1305_scrub_probe_open_avx2
.type baskingspot_chacha20_poly1305_scrub_probe_open_avx2, @function
baskingspot_chacha20_poly1305_scrub_probe_open_avx2:
	movl	$3, %eax
.Lchacha_probe_common:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	# Save the six kernel arguments on the caller's stack.
	pushq	%rdi
	pushq	%rsi
	pushq	%rdx
	pushq	%rcx
	pushq	%r8
	pushq	%r9
	movq	%rsp, %rbx
	movl	%eax, %r13d

	leaq	baskingspot_chacha_scrub_stack+128(%rip), %r12
	leaq	384(%r12), %rsp
	movq	%r12, %rdi
	movl	$384, %ecx
	movl	$0xaa, %eax
	cld
	rep stosb

	movq	40(%rbx), %rdi
	movq	32(%rbx), %rsi
	movq	24(%rbx), %rdx
	movq	16(%rbx), %rcx
	movq	8(%rbx), %r8
	movq	0(%rbx), %r9
	cmpl	$1, %r13d
	je	.Lchacha_probe_open_sse
	cmpl	$2, %r13d
	je	.Lchacha_probe_seal_avx2
	cmpl	$3, %r13d
	je	.Lchacha_probe_open_avx2
	call	baskingspot_chacha20_poly1305_seal_sse
	jmp	.Lchacha_probe_called
.Lchacha_probe_open_sse:
	call	baskingspot_chacha20_poly1305_open_sse
	jmp	.Lchacha_probe_called
.Lchacha_probe_seal_avx2:
	call	baskingspot_chacha20_poly1305_seal_avx2
	jmp	.Lchacha_probe_called
.Lchacha_probe_open_avx2:
	call	baskingspot_chacha20_poly1305_open_avx2
.Lchacha_probe_called:
	movq	%rbx, %rsp

	xorl	%ecx, %ecx
.Lchacha_probe_scan:
	cmpb	$0, (%r12,%rcx)
	jne	.Lchacha_probe_found
	incq	%rcx
	cmpq	$320, %rcx
	jb	.Lchacha_probe_scan
	movq	$-1, %rax
	jmp	.Lchacha_probe_done
.Lchacha_probe_found:
	movq	%rcx, %rax
.Lchacha_probe_done:
	addq	$48, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.size baskingspot_chacha20_poly1305_scrub_probe_open_avx2, .-baskingspot_chacha20_poly1305_scrub_probe_open_avx2

.bss
.p2align 6
.type baskingspot_chacha_scrub_stack, @object
.size baskingspot_chacha_scrub_stack, 1024
baskingspot_chacha_scrub_stack:
	.zero	1024
.section .note.GNU-stack,"",@progbits