# Copyright (c) 2026 baskingspot contributors.
# SPDX-License-Identifier: MIT
#
# Test-only probe for the AES-GCM AVX-512 kernel's epilogue scrub (#41).
#
# The kernel's prologue is fixed:
#
#     push %rbx / %rbp / %r12 / %r13 / %r14 / %r15   (48 bytes)
#     lea  0(%rsp), %rbp
#     sub  $1588, %rsp
#     and  $-64, %rsp
#
# With the caller's %rsp at the call equal to A, the frame base after the
# alignment is floor64(A - 56 - 1588). The epilogue zeroes the twelve 64-byte
# H-power slots at 0..704(%rsp), i.e. the 768 bytes from the frame base.
#
# This probe switches to a private 64-byte-aligned stack whose top is
# scratch + 1664. Then A - 1644 = scratch + 20, and the kernel's frame base is
# exactly scratch. The probe paints scratch..scratch+1664 with 0xAA, calls the
# kernel, restores the caller's stack, and returns -1 when scratch..scratch+768
# is all zero, otherwise the index of the first byte that is not zero.
#
# Nothing here runs in a production build; build.zig adds this file to the test
# artifacts only.

.text
.p2align 4
.globl baskingspot_aes_gcm_scrub_probe_enc
.hidden baskingspot_aes_gcm_scrub_probe_enc
.type baskingspot_aes_gcm_scrub_probe_enc, @function
baskingspot_aes_gcm_scrub_probe_enc:
	xorl	%eax, %eax
	jmp	.Lprobe_common
.size baskingspot_aes_gcm_scrub_probe_enc, .-baskingspot_aes_gcm_scrub_probe_enc

.globl baskingspot_aes_gcm_scrub_probe_dec
.hidden baskingspot_aes_gcm_scrub_probe_dec
.type baskingspot_aes_gcm_scrub_probe_dec, @function
baskingspot_aes_gcm_scrub_probe_dec:
	movl	$1, %eax
.Lprobe_common:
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

	leaq	baskingspot_aes_gcm_scrub_stack(%rip), %r12
	leaq	1664(%r12), %rsp
	movq	%r12, %rdi
	movl	$1664, %ecx
	movl	$0xaa, %eax
	cld
	rep stosb

	movq	40(%rbx), %rdi
	movq	32(%rbx), %rsi
	movq	24(%rbx), %rdx
	movq	16(%rbx), %rcx
	movq	8(%rbx), %r8
	movq	0(%rbx), %r9
	testl	%r13d, %r13d
	jnz	.Lprobe_call_dec
	call	baskingspot_aes_gcm_encrypt_avx512
	jmp	.Lprobe_called
.Lprobe_call_dec:
	call	baskingspot_aes_gcm_decrypt_avx512
.Lprobe_called:
	movq	%rbx, %rsp

	xorl	%ecx, %ecx
.Lprobe_scan:
	cmpb	$0, (%r12,%rcx)
	jne	.Lprobe_found
	incq	%rcx
	cmpq	$768, %rcx
	jb	.Lprobe_scan
	movq	$-1, %rax
	jmp	.Lprobe_done
.Lprobe_found:
	movq	%rcx, %rax
.Lprobe_done:
	addq	$48, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.size baskingspot_aes_gcm_scrub_probe_dec, .-baskingspot_aes_gcm_scrub_probe_dec

.bss
.p2align 6
.type baskingspot_aes_gcm_scrub_stack, @object
.size baskingspot_aes_gcm_scrub_stack, 2048
baskingspot_aes_gcm_scrub_stack:
	.zero	2048
.section .note.GNU-stack,"",@progbits
