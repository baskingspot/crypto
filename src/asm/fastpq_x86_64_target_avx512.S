// SPDX-License-Identifier: MIT OR CC0-1.0
// Generated from src/fastpq/target_avx512.c by zig cc -target x86_64-linux-gnu
// and tools/loads.awk; vendored from anthropics/crypto-notes
// a9d52cd52f439085d5bcb306a8c318cd258878e9 (note 000003-fast-mlkem-mldsa).
	.file	"target_avx512.c"
	.text
	.hidden	baskingspot_fastpq_sha3_absorb_avx512 # -- Begin function baskingspot_fastpq_sha3_absorb_avx512
	.globl	baskingspot_fastpq_sha3_absorb_avx512
	.p2align	4
	.type	baskingspot_fastpq_sha3_absorb_avx512,@function
baskingspot_fastpq_sha3_absorb_avx512:  # @baskingspot_fastpq_sha3_absorb_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	pushq	%rax
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdi, %rbx
	vmovd	208(%rdi), %xmm15
	vmovd	%xmm15, %eax
	testq	%rdx, %rdx
	je	.LBB0_44
# %bb.1:
	movq	%rdx, %r14
	movq	%rsi, %r15
	vmovd	204(%rbx), %xmm15
	vmovd	%xmm15, %r13d
	movq	%r13, -48(%rbp)                 # 8-byte Spill
	jmp	.LBB0_2
	.p2align	4
.LBB0_11:                               #   in Loop: Header=BB0_2 Depth=1
	movq	%rbx, %rdi
	movq	%r15, %rsi
	movq	%r13, %rdx
	callq	*%rax
	imulq	%r13, %r12
	xorl	%eax, %eax
	vmovq	-48(%rbp), %xmm15
	vmovq	%xmm15, %r13
.LBB0_43:                               #   in Loop: Header=BB0_2 Depth=1
	addq	%r12, %r15
	subq	%r12, %r14
	je	.LBB0_44
.LBB0_2:                                # =>This Loop Header: Depth=1
                                        #     Child Loop BB0_45 Depth 2
                                        #     Child Loop BB0_40 Depth 2
	movq	%r13, %r12
	subq	%rax, %r12
	testq	%rax, %rax
	jne	.LBB0_12
# %bb.3:                                #   in Loop: Header=BB0_2 Depth=1
	cmpq	%r12, %r14
	jb	.LBB0_12
# %bb.4:                                #   in Loop: Header=BB0_2 Depth=1
	movl	%r13d, %ecx
	orl	$32, %ecx
	cmpl	$168, %ecx
	jne	.LBB0_5
# %bb.6:                                #   in Loop: Header=BB0_2 Depth=1
	movq	%r14, %rax
	orq	%r12, %rax
	shrq	$32, %rax
	je	.LBB0_7
# %bb.8:                                #   in Loop: Header=BB0_2 Depth=1
	movq	%r14, %rax
	xorl	%edx, %edx
	divq	%r12
	movq	%rax, %r13
	jmp	.LBB0_9
	.p2align	4
.LBB0_12:                               #   in Loop: Header=BB0_2 Depth=1
	cmpq	%r12, %r14
	cmovbq	%r14, %r12
	cmpq	%rax, %r13
	setne	%dl
	movq	%rax, %rcx
	andq	$7, %rcx
	setne	%sil
	testb	%sil, %dl
	je	.LBB0_13
# %bb.22:                               #   in Loop: Header=BB0_2 Depth=1
	vpinsrb	$0, (%r15), %xmm15, %xmm15
	vpextrb	$0, %xmm15, %edx
	shll	$3, %ecx
	shlxq	%rcx, %rdx, %rcx
	movq	%rax, %rdx
	andq	$-8, %rdx
	xorq	%rcx, (%rbx,%rdx)
	lfence
	leaq	1(%r15), %rdx
	leaq	1(%rax), %rcx
	movq	%r12, %rsi
	addq	$-1, %rsi
	je	.LBB0_15
# %bb.23:                               #   in Loop: Header=BB0_2 Depth=1
	movl	%ecx, %edi
	andl	$7, %edi
	je	.LBB0_15
# %bb.24:                               #   in Loop: Header=BB0_2 Depth=1
	vpinsrb	$0, 1(%r15), %xmm15, %xmm15
	vpextrb	$0, %xmm15, %edx
	shll	$3, %edi
	shlxq	%rdi, %rdx, %rdx
	andq	$-8, %rcx
	xorq	%rdx, (%rbx,%rcx)
	lfence
	leaq	2(%r15), %rdx
	leaq	2(%rax), %rcx
	movq	%r12, %rsi
	addq	$-2, %rsi
	je	.LBB0_15
# %bb.25:                               #   in Loop: Header=BB0_2 Depth=1
	movl	%ecx, %edi
	andl	$7, %edi
	je	.LBB0_15
# %bb.26:                               #   in Loop: Header=BB0_2 Depth=1
	vpinsrb	$0, 2(%r15), %xmm15, %xmm15
	vpextrb	$0, %xmm15, %edx
	shll	$3, %edi
	shlxq	%rdi, %rdx, %rdx
	andq	$-8, %rcx
	xorq	%rdx, (%rbx,%rcx)
	lfence
	leaq	3(%r15), %rdx
	leaq	3(%rax), %rcx
	movq	%r12, %rsi
	addq	$-3, %rsi
	je	.LBB0_15
# %bb.27:                               #   in Loop: Header=BB0_2 Depth=1
	movl	%ecx, %edi
	andl	$7, %edi
	je	.LBB0_15
# %bb.28:                               #   in Loop: Header=BB0_2 Depth=1
	vpinsrb	$0, 3(%r15), %xmm15, %xmm15
	vpextrb	$0, %xmm15, %edx
	shll	$3, %edi
	shlxq	%rdi, %rdx, %rdx
	andq	$-8, %rcx
	xorq	%rdx, (%rbx,%rcx)
	lfence
	leaq	4(%r15), %rdx
	leaq	4(%rax), %rcx
	movq	%r12, %rsi
	addq	$-4, %rsi
	je	.LBB0_15
# %bb.29:                               #   in Loop: Header=BB0_2 Depth=1
	movl	%ecx, %edi
	andl	$7, %edi
	je	.LBB0_15
# %bb.30:                               #   in Loop: Header=BB0_2 Depth=1
	vpinsrb	$0, 4(%r15), %xmm15, %xmm15
	vpextrb	$0, %xmm15, %edx
	shll	$3, %edi
	shlxq	%rdi, %rdx, %rdx
	andq	$-8, %rcx
	xorq	%rdx, (%rbx,%rcx)
	lfence
	leaq	5(%r15), %rdx
	leaq	5(%rax), %rcx
	movq	%r12, %rsi
	addq	$-5, %rsi
	je	.LBB0_15
# %bb.31:                               #   in Loop: Header=BB0_2 Depth=1
	movl	%ecx, %edi
	andl	$7, %edi
	je	.LBB0_15
# %bb.32:                               #   in Loop: Header=BB0_2 Depth=1
	vpinsrb	$0, 5(%r15), %xmm15, %xmm15
	vpextrb	$0, %xmm15, %edx
	shll	$3, %edi
	shlxq	%rdi, %rdx, %rdx
	andq	$-8, %rcx
	xorq	%rdx, (%rbx,%rcx)
	lfence
	leaq	6(%r15), %rdx
	leaq	6(%rax), %rcx
	movq	%r12, %rsi
	addq	$-6, %rsi
	je	.LBB0_15
# %bb.33:                               #   in Loop: Header=BB0_2 Depth=1
	movl	%ecx, %edi
	andl	$7, %edi
	je	.LBB0_15
# %bb.34:                               #   in Loop: Header=BB0_2 Depth=1
	vpinsrb	$0, 6(%r15), %xmm15, %xmm15
	vpextrb	$0, %xmm15, %edx
	shll	$3, %edi
	shlxq	%rdi, %rdx, %rdx
	andq	$-8, %rcx
	xorq	%rdx, (%rbx,%rcx)
	lfence
	leaq	7(%r15), %rdx
	leaq	7(%rax), %rcx
	movq	%r12, %rsi
	addq	$-7, %rsi
	je	.LBB0_15
# %bb.35:                               #   in Loop: Header=BB0_2 Depth=1
	movl	%ecx, %edi
	andl	$7, %edi
	je	.LBB0_15
# %bb.36:                               #   in Loop: Header=BB0_2 Depth=1
	vpinsrb	$0, 7(%r15), %xmm15, %xmm15
	vpextrb	$0, %xmm15, %edx
	shll	$3, %edi
	shlxq	%rdi, %rdx, %rdx
	andq	$-8, %rcx
	xorq	%rdx, (%rbx,%rcx)
	lfence
	leaq	8(%r15), %rdx
	leaq	-8(%r12), %rsi
	leaq	8(%rax), %rcx
	jmp	.LBB0_15
	.p2align	4
.LBB0_13:                               #   in Loop: Header=BB0_2 Depth=1
	movq	%rax, %rcx
	jmp	.LBB0_14
.LBB0_5:                                #   in Loop: Header=BB0_2 Depth=1
	cmpq	%r12, %r14
	cmovbq	%r14, %r12
	xorl	%ecx, %ecx
.LBB0_14:                               #   in Loop: Header=BB0_2 Depth=1
	movq	%r15, %rdx
	movq	%r12, %rsi
.LBB0_15:                               #   in Loop: Header=BB0_2 Depth=1
	cmpq	$8, %rsi
	jb	.LBB0_19
# %bb.16:                               #   in Loop: Header=BB0_2 Depth=1
	leaq	-8(%rsi), %r8
	testb	$8, %r8b
	jne	.LBB0_18
# %bb.17:                               #   in Loop: Header=BB0_2 Depth=1
	vmovq	(%rdx), %xmm15
	vmovq	%xmm15, %rsi
	movq	%rcx, %rdi
	andq	$-8, %rdi
	xorq	%rsi, (%rbx,%rdi)
	lfence
	addq	$8, %rcx
	addq	$8, %rdx
	movq	%r8, %rsi
.LBB0_18:                               #   in Loop: Header=BB0_2 Depth=1
	movq	%rsi, %rdi
	movq	%r8, %rsi
	cmpq	$8, %r8
	jb	.LBB0_19
	.p2align	4
.LBB0_45:                               #   Parent Loop BB0_2 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	vmovq	(%rdx), %xmm15
	vmovq	%xmm15, %rsi
	movq	%rcx, %r8
	andq	$-8, %r8
	xorq	%rsi, (%rbx,%r8)
	lfence
	leaq	8(%rcx), %rsi
	vmovq	8(%rdx), %xmm15
	vmovq	%xmm15, %r8
	andq	$-8, %rsi
	xorq	%r8, (%rbx,%rsi)
	lfence
	addq	$-16, %rdi
	addq	$16, %rcx
	addq	$16, %rdx
	movq	%rdi, %rsi
	cmpq	$7, %rdi
	ja	.LBB0_45
.LBB0_19:                               #   in Loop: Header=BB0_2 Depth=1
	testq	%rsi, %rsi
	je	.LBB0_41
# %bb.20:                               #   in Loop: Header=BB0_2 Depth=1
	testb	$1, %sil
	jne	.LBB0_37
# %bb.21:                               #   in Loop: Header=BB0_2 Depth=1
	movq	%rsi, %rdi
	cmpq	$1, %rsi
	jne	.LBB0_39
	jmp	.LBB0_41
	.p2align	4
.LBB0_37:                               #   in Loop: Header=BB0_2 Depth=1
	vpinsrb	$0, (%rdx), %xmm15, %xmm15
	vpextrb	$0, %xmm15, %edi
	leal	(,%rcx,8), %r8d
	shlxq	%r8, %rdi, %rdi
	movq	%rcx, %r8
	andq	$-8, %r8
	xorq	%rdi, (%rbx,%r8)
	lfence
	addq	$1, %rdx
	leaq	-1(%rsi), %rdi
	addq	$1, %rcx
	cmpq	$1, %rsi
	je	.LBB0_41
.LBB0_39:                               #   in Loop: Header=BB0_2 Depth=1
	negq	%rdi
	leaq	(,%rcx,8), %rsi
	movl	$1, %r8d
	.p2align	4
.LBB0_40:                               #   Parent Loop BB0_2 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	vpinsrb	$0, -1(%rdx,%r8), %xmm15, %xmm15
	vpextrb	$0, %xmm15, %r9d
	movl	%esi, %r10d
	andb	$56, %r10b
	shlxq	%r10, %r9, %r9
	movq	%rcx, %r10
	andq	$-8, %r10
	xorq	%r9, (%rbx,%r10)
	lfence
	leaq	1(%rcx), %r9
	vpinsrb	$0, (%rdx,%r8), %xmm15, %xmm15
	vpextrb	$0, %xmm15, %r10d
	leal	8(%rsi), %r11d
	andb	$56, %r11b
	shlxq	%r11, %r10, %r10
	andq	$-8, %r9
	xorq	%r10, (%rbx,%r9)
	lfence
	addq	$2, %rcx
	leaq	(%rdi,%r8), %r9
	addq	$2, %r9
	addq	$2, %r8
	addq	$16, %rsi
	cmpq	$1, %r9
	jne	.LBB0_40
.LBB0_41:                               #   in Loop: Header=BB0_2 Depth=1
	addq	%r12, %rax
	cmpq	%r13, %rax
	jne	.LBB0_43
# %bb.42:                               #   in Loop: Header=BB0_2 Depth=1
	movl	$1, %edx
	movq	%rbx, %rdi
	leaq	nothing(%rip), %rsi
	callq	baskingspot_fastpq_keccak_one136_avx512@PLT
	xorl	%eax, %eax
	jmp	.LBB0_43
.LBB0_7:                                #   in Loop: Header=BB0_2 Depth=1
	movl	%r14d, %eax
	xorl	%edx, %edx
	divl	%r12d
	movl	%eax, %r13d
.LBB0_9:                                #   in Loop: Header=BB0_2 Depth=1
	cmpq	$12, %r13
	movl	$12, %eax
	cmovaeq	%rax, %r13
	vmovq	baskingspot_fastpq_keccak_one168_avx512@GOTPCREL(%rip), %xmm15
	vmovq	%xmm15, %rax
	cmpq	$136, %r12
	jne	.LBB0_11
# %bb.10:                               #   in Loop: Header=BB0_2 Depth=1
	vmovq	baskingspot_fastpq_keccak_one136_avx512@GOTPCREL(%rip), %xmm15
	vmovq	%xmm15, %rax
	jmp	.LBB0_11
.LBB0_44:
	movl	%eax, 208(%rbx)
	addq	$8, %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end0:
	.size	baskingspot_fastpq_sha3_absorb_avx512, .Lfunc_end0-baskingspot_fastpq_sha3_absorb_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_sha3_squeeze_avx512 # -- Begin function baskingspot_fastpq_sha3_squeeze_avx512
	.globl	baskingspot_fastpq_sha3_squeeze_avx512
	.p2align	4
	.type	baskingspot_fastpq_sha3_squeeze_avx512,@function
baskingspot_fastpq_sha3_squeeze_avx512: # @baskingspot_fastpq_sha3_squeeze_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	pushq	%rax
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r14
	movq	%rsi, %r15
	vmovd	204(%rdi), %xmm15
	vmovd	%xmm15, %ebx
	vmovd	208(%rdi), %xmm15
	vmovd	%xmm15, %r12d
	vmovd	216(%rdi), %xmm15
	vmovd	%xmm15, %r11d
	cmpl	$0, %r11d
	jne	.LBB1_2
# %bb.1:
	vmovd	212(%rdi), %xmm15
	vmovd	%xmm15, %eax
	leal	(,%r12,8), %ecx
	shlxq	%rcx, %rax, %rax
	andl	$-8, %r12d
	vmovq	(%rdi,%r12), %xmm15
	vmovq	%xmm15, %r11
	xorq	%rax, %r11
	movq	%r11, (%rdi,%r12)
	movl	%ebx, %eax
	andl	$-8, %eax
	vpinsrb	$0, -1(%rdi,%rax), %xmm15, %xmm15
	vmovd	%xmm15, %r11d
	xorb	$-128, %r11b
	movb	%r11b, -1(%rdi,%rax)
	movq	%rbx, %r12
.LBB1_2:
	testq	%r14, %r14
	je	.LBB1_7
# %bb.3:
	movq	%rdi, -48(%rbp)                 # 8-byte Spill
	jmp	.LBB1_4
	.p2align	4
.LBB1_6:                                #   in Loop: Header=BB1_4 Depth=1
	movq	%rbx, %r13
	subq	%r12, %r13
	cmpq	%r14, %r13
	cmovaeq	%r14, %r13
	leaq	(%rdi,%r12), %rsi
	movq	%r15, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_memcpy@PLT
	vmovq	-48(%rbp), %xmm15
	vmovq	%xmm15, %rdi
	addq	%r13, %r12
	addq	%r13, %r15
	subq	%r13, %r14
	je	.LBB1_7
.LBB1_4:                                # =>This Inner Loop Header: Depth=1
	cmpq	%rbx, %r12
	jne	.LBB1_6
# %bb.5:                                #   in Loop: Header=BB1_4 Depth=1
	movl	$1, %edx
	vmovq	-48(%rbp), %xmm15
	vmovq	%xmm15, %rdi
	leaq	nothing(%rip), %rsi
	callq	baskingspot_fastpq_keccak_one136_avx512@PLT
	vmovq	-48(%rbp), %xmm15
	vmovq	%xmm15, %rdi
	xorl	%r12d, %r12d
	jmp	.LBB1_6
.LBB1_7:
	movl	%r12d, 208(%rdi)
	movl	$1, 216(%rdi)
	addq	$8, %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end1:
	.size	baskingspot_fastpq_sha3_squeeze_avx512, .Lfunc_end1-baskingspot_fastpq_sha3_squeeze_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem512_keygen_avx512 # -- Begin function baskingspot_fastpq_mlkem512_keygen_avx512
	.globl	baskingspot_fastpq_mlkem512_keygen_avx512
	.p2align	4
	.type	baskingspot_fastpq_mlkem512_keygen_avx512,@function
baskingspot_fastpq_mlkem512_keygen_avx512: # @baskingspot_fastpq_mlkem512_keygen_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%rbx
	andq	$-64, %rsp
	subq	$3584, %rsp                     # imm = 0xE00
	.cfi_offset %rbx, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %rbx
	movq	%rsi, %r14
	movq	%rdi, %r15
	movq	%rsp, %rcx
	xorl	%edx, %edx
	movq	%rbx, %r8
	callq	generate2
	leaq	768(%r14), %rdi
	movl	$800, %edx                      # imm = 0x320
	movq	%r15, %rsi
	callq	baskingspot_fastpq_memcpy@PLT
	vmovaps	32(%rsp), %ymm0
	vmovups	%ymm0, 1568(%r14)
	addq	$1600, %r14                     # imm = 0x640
	addq	$32, %rbx
	movl	$32, %edx
	movq	%r14, %rdi
	movq	%rbx, %rsi
	vzeroupper
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	-24(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end2:
	.size	baskingspot_fastpq_mlkem512_keygen_avx512, .Lfunc_end2-baskingspot_fastpq_mlkem512_keygen_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function generate2
	.type	generate2,@function
generate2:                              # @generate2
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$3584, %rsp                     # imm = 0xE00
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rcx, 24(%rsp)                  # 8-byte Spill
	movq	%rdx, 8(%rsp)                   # 8-byte Spill
	movq	%rsi, %r13
	movq	%rdi, %r14
	leaq	generate2.tail(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$257, %esi                      # imm = 0x101
	movq	%rbx, %rdi
	movq	%r8, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2240(%rsp), %r12
	leaq	zeros(%rip), %rdx
	movl	$1, %ecx
	movq	%rbx, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	leaq	13568(%rsp), %r15
	movl	$64, %edx
	movq	%r15, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovaps	13568(%rsp), %ymm0
	movq	%r14, 16(%rsp)                  # 8-byte Spill
	vmovups	%ymm0, 768(%r14)
	leaq	13600(%rsp), %rdx
	leaq	generate2.tail.42(%rip), %rcx
	movl	$15728880, %esi                 # imm = 0xF000F0
	movq	%rbx, %rdi
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	generate2.tail.43(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$770, %r8d                      # imm = 0x302
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r12, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	13632(%rsp), %r15
	leaq	14208(%rsp), %r12
	leaq	5824(%rsp), %rbx
	leaq	5960(%rsp), %rdi
	leaq	5992(%rsp), %rsi
	movl	$56, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	12352(%rsp), %r14
	movq	%r12, %rdi
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r12
	movq	%rbx, %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_ntt3_avx512@PLT
	leaq	6720(%rsp), %rbx
	leaq	6856(%rsp), %rdi
	leaq	6888(%rsp), %rsi
	movl	$56, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	%r15, %rdi
	movq	%rbx, %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_ntt3_avx512@PLT
	leaq	7616(%rsp), %r15
	leaq	7752(%rsp), %rdi
	leaq	7784(%rsp), %rsi
	movl	$56, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	12928(%rsp), %rbx
	movq	%rbx, %rdi
	movq	%r15, %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_ntt3_avx512@PLT
	leaq	11328(%rsp), %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
	leaq	384(%r13), %rdi
	testq	%r13, %r13
	cmoveq	%r14, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_pack12_avx512@PLT
	testq	%r12, %r12
	je	.LBB3_2
# %bb.1:
	movq	%rbx, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	4608(%r12), %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
.LBB3_2:
	leaq	8512(%rsp), %r15
	leaq	8648(%rsp), %rdi
	leaq	8680(%rsp), %rsi
	movl	$56, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	%rbx, %rdi
	movq	%r15, %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_ntt3_avx512@PLT
	leaq	10304(%rsp), %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
	testq	%r13, %r13
	cmoveq	%r14, %r13
	movq	%r13, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_pack12_avx512@PLT
	testq	%r12, %r12
	je	.LBB3_4
# %bb.3:
	movq	%rbx, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	addq	$3584, %r12                     # imm = 0xE00
	movq	%r12, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
.LBB3_4:
	leaq	2576(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	leaq	192(%rsp), %rdi
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	1792(%r15), %rbx
	movl	$3, %edx
	movq	%rbx, %rdi
	leaq	2240(%rsp), %rsi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB3_6
# %bb.5:
	leaq	192(%rsp), %rdx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	xorl	%ecx, %ecx
	callq	kem_more
.LBB3_6:
	leaq	640(%r15), %r12
	leaq	3136(%rsp), %rsi
	movl	$3, %edx
	movq	%r12, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB3_8
# %bb.7:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%r12, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB3_8:
	leaq	64(%r15), %r13
	leaq	1216(%r15), %rbx
	leaq	4032(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB3_10
# %bb.9:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB3_10:
	leaq	4928(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB3_12
# %bb.11:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB3_12:
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	384(%r14), %rdi
	leaq	10304(%rsp), %rbx
	movl	$2, %r8d
	movq	%r12, %rsi
	movq	%rbx, %rdx
	leaq	14208(%rsp), %rcx
	callq	baskingspot_fastpq_kem_key_row_avx512@PLT
	movl	$2, %r8d
	movq	%r14, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %r13
	leaq	13632(%rsp), %rcx
	callq	baskingspot_fastpq_kem_key_row_avx512@PLT
	vmovups	680(%r14), %ymm0
	vmovups	712(%r14), %ymm1
	vmovups	744(%r14), %ymm2
	vmovups	768(%r14), %ymm3
	vmovups	%ymm3, 120(%rsp)
	vmovaps	%ymm2, 96(%rsp)
	vmovaps	%ymm1, 64(%rsp)
	vmovaps	%ymm0, 32(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%xmm0, 152(%rsp)
	movb	$6, 152(%rsp)
	movb	$-128, 167(%rsp)
	leaq	nothing(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$1, %esi
	movq	%rbx, %rdi
	movq	%rcx, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$5, %ecx
	movq	%rbx, %rdi
	leaq	2240(%rsp), %r12
	movq	%r12, %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	leaq	32(%rsp), %rdx
	movl	$1, %ecx
	movq	%rbx, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	vmovaps	(%r12), %ymm0
	vmovaps	%ymm0, 32(%r15)
	movl	$192, %esi
	movq	%r12, %rdi
	vzeroupper
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	5824(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	6720(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	7616(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	8512(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$2048, %esi                     # imm = 0x800
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$4480, %esi                     # imm = 0x1180
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end3:
	.size	generate2, .Lfunc_end3-generate2
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem512_keygen_prepared_avx512 # -- Begin function baskingspot_fastpq_mlkem512_keygen_prepared_avx512
	.globl	baskingspot_fastpq_mlkem512_keygen_prepared_avx512
	.p2align	4
	.type	baskingspot_fastpq_mlkem512_keygen_prepared_avx512,@function
baskingspot_fastpq_mlkem512_keygen_prepared_avx512: # @baskingspot_fastpq_mlkem512_keygen_prepared_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%rbx
	pushq	%rax
	.cfi_offset %rbx, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %rbx
	movq	%rsi, %r14
	movq	%rdi, %r15
	xorl	%esi, %esi
	movq	%r14, %rdx
	movq	%r14, %rcx
	movq	%rbx, %r8
	callq	generate2
	leaq	2368(%r14), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	2944(%r14), %rdi
	addq	$384, %r15                      # imm = 0x180
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	addq	$3520, %r14                     # imm = 0xDC0
	addq	$32, %rbx
	movl	$32, %edx
	movq	%r14, %rdi
	movq	%rbx, %rsi
	addq	$8, %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	jmp	baskingspot_fastpq_edge_copy_avx2@PLT # TAILCALL
.Lfunc_end4:
	.size	baskingspot_fastpq_mlkem512_keygen_prepared_avx512, .Lfunc_end4-baskingspot_fastpq_mlkem512_keygen_prepared_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem512_prepare_ek_avx512 # -- Begin function baskingspot_fastpq_mlkem512_prepare_ek_avx512
	.globl	baskingspot_fastpq_mlkem512_prepare_ek_avx512
	.p2align	4
	.type	baskingspot_fastpq_mlkem512_prepare_ek_avx512,@function
baskingspot_fastpq_mlkem512_prepare_ek_avx512: # @baskingspot_fastpq_mlkem512_prepare_ek_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%rbx
	pushq	%rax
	.cfi_offset %rbx, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %rbx
	movq	%rdi, %r14
	addq	$2368, %rdi                     # imm = 0x940
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	movq	%rax, %r15
	leaq	2944(%r14), %rdi
	leaq	384(%rbx), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	movq	%rax, %rcx
	xorl	%eax, %eax
	orq	%r15, %rcx
	jne	.LBB5_2
# %bb.1:
	movq	%r14, %rdi
	movq	%rbx, %rsi
	callq	prepare2
	movl	$1, %eax
.LBB5_2:
	addq	$8, %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end5:
	.size	baskingspot_fastpq_mlkem512_prepare_ek_avx512, .Lfunc_end5-baskingspot_fastpq_mlkem512_prepare_ek_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function prepare2
	.type	prepare2,@function
prepare2:                               # @prepare2
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$2240, %rsp                     # imm = 0x8C0
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %r14
	movq	%rdi, %rbx
	vmovups	680(%rsi), %ymm0
	vmovups	712(%rsi), %ymm1
	vmovups	744(%rsi), %ymm2
	vmovups	768(%rsi), %ymm3
	vmovups	%ymm3, 120(%rsp)
	vmovaps	%ymm2, 96(%rsp)
	vmovaps	%ymm1, 64(%rsp)
	vmovaps	%ymm0, 32(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%xmm0, 152(%rsp)
	movb	$6, 152(%rsp)
	movb	$-128, 167(%rsp)
	leaq	768(%rsi), %r15
	leaq	prepare2.tail(%rip), %rcx
	leaq	192(%rsp), %r13
	movl	$100663302, %esi                # imm = 0x6000006
	movq	%r13, %rdi
	movq	%r15, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r13, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2240(%rsp), %r12
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r12, %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	64(%rbx), %r13
	leaq	3136(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB6_2
# %bb.1:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB6_2:
	leaq	640(%rbx), %r13
	leaq	4032(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB6_4
# %bb.3:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB6_4:
	leaq	prepare2.tail.44(%rip), %rcx
	leaq	192(%rsp), %r13
	movl	$100663302, %esi                # imm = 0x6000006
	movq	%r13, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	addq	$408, %r14                      # imm = 0x198
	leaq	zeros(%rip), %r15
	movl	$514, %r8d                      # imm = 0x202
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r12, %rsi
	movq	%r14, %rdx
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	2576(%rsp), %rsi
	leaq	32(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	vmovups	2576(%rsp), %ymm0
	vmovups	%ymm0, 32(%rbx)
	leaq	1216(%rbx), %r14
	leaq	3136(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	vzeroupper
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB6_6
# %bb.5:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB6_6:
	addq	$1792, %rbx                     # imm = 0x700
	leaq	4032(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB6_8
# %bb.7:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB6_8:
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end6:
	.size	prepare2, .Lfunc_end6-prepare2
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem512_prepare_dk_avx512 # -- Begin function baskingspot_fastpq_mlkem512_prepare_dk_avx512
	.globl	baskingspot_fastpq_mlkem512_prepare_dk_avx512
	.p2align	4
	.type	baskingspot_fastpq_mlkem512_prepare_dk_avx512,@function
baskingspot_fastpq_mlkem512_prepare_dk_avx512: # @baskingspot_fastpq_mlkem512_prepare_dk_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$640, %rsp                      # imm = 0x280
	.cfi_offset %rbx, -48
	.cfi_offset %r12, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %r14
	movq	%rdi, %rbx
	leaq	768(%rsi), %r15
	movq	%r15, %rsi
	callq	prepare2
	vmovdqu	32(%rbx), %ymm0
	vpxor	1568(%r14), %ymm0, %ymm0
	xorl	%eax, %eax
	vptest	%ymm0, %ymm0
	jne	.LBB7_2
# %bb.1:
	leaq	2368(%rbx), %rdi
	movq	%r15, %rsi
	vzeroupper
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	2944(%rbx), %rdi
	leaq	1152(%r14), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	3520(%rbx), %rdi
	leaq	1600(%r14), %rsi
	movl	$32, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3584(%rbx), %r15
	movq	%rsp, %r12
	movq	%r12, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	movq	%r15, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
	addq	$384, %r14                      # imm = 0x180
	movq	%r12, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	addq	$4608, %rbx                     # imm = 0x1200
	movq	%rbx, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
	movl	$576, %esi                      # imm = 0x240
	movq	%r12, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$1, %eax
.LBB7_2:
	leaq	-32(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	vzeroupper
	retq
.Lfunc_end7:
	.size	baskingspot_fastpq_mlkem512_prepare_dk_avx512, .Lfunc_end7-baskingspot_fastpq_mlkem512_prepare_dk_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem512_encaps_avx512 # -- Begin function baskingspot_fastpq_mlkem512_encaps_avx512
	.globl	baskingspot_fastpq_mlkem512_encaps_avx512
	.p2align	4
	.type	baskingspot_fastpq_mlkem512_encaps_avx512,@function
baskingspot_fastpq_mlkem512_encaps_avx512: # @baskingspot_fastpq_mlkem512_encaps_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$3008, %rsp                     # imm = 0xBC0
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rcx, %rbx
	movq	%rdx, %r12
	movq	%rsi, %r13
	movq	%rdi, %r15
	leaq	12672(%rsp), %rdi
	movq	%rdx, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	movq	%rax, %r14
	leaq	13248(%rsp), %rdi
	leaq	384(%r12), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	movq	%rax, %rcx
	xorl	%eax, %eax
	orq	%r14, %rcx
	jne	.LBB8_10
# %bb.1:
	leaq	17024(%rsp), %rdi
	movl	$32, %edx
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovups	680(%r12), %ymm0
	vmovups	712(%r12), %ymm1
	vmovups	744(%r12), %ymm2
	vmovups	768(%r12), %ymm3
	vmovups	%ymm3, 120(%rsp)
	vmovaps	%ymm2, 96(%rsp)
	vmovaps	%ymm1, 64(%rsp)
	vmovaps	%ymm0, 32(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%xmm0, 152(%rsp)
	movb	$6, 152(%rsp)
	movb	$-128, 167(%rsp)
	leaq	768(%r12), %r14
	leaq	baskingspot_fastpq_mlkem512_encaps_avx512.tail(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	movq	%r14, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%rbx, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2240(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	10368(%rsp), %rbx
	leaq	3136(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB8_3
# %bb.2:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB8_3:
	leaq	10944(%rsp), %rbx
	leaq	4032(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB8_5
# %bb.4:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB8_5:
	movq	%r13, 24(%rsp)                  # 8-byte Spill
	leaq	11520(%rsp), %rbx
	leaq	4928(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB8_7
# %bb.6:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB8_7:
	addq	$408, %r12                      # imm = 0x198
	leaq	192(%rsp), %rbx
	movl	$2, %ecx
	movq	%rbx, %rdi
	leaq	2240(%rsp), %r13
	movq	%r13, %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	leaq	baskingspot_fastpq_mlkem512_encaps_avx512.tail.1(%rip), %rcx
	movl	$134217736, %esi                # imm = 0x8000008
	movq	%rbx, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	zeros(%rip), %r14
	leaq	32(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	vmovaps	(%r13), %ymm0
	vmovaps	%ymm0, 17056(%rsp)
	leaq	baskingspot_fastpq_mlkem512_encaps_avx512.tail.2(%rip), %rcx
	movl	$257, %esi                      # imm = 0x101
	movq	%rbx, %rdi
	leaq	17024(%rsp), %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	leaq	2408(%rsp), %r12
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r12, %rsi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	17088(%rsp), %rdi
	movl	$64, %edx
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	17120(%rsp), %r12
	leaq	baskingspot_fastpq_mlkem512_encaps_avx512.tail.3(%rip), %rcx
	movl	$458759, %esi                   # imm = 0x70007
	movq	%rbx, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2576(%rsp), %r13
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	12096(%rsp), %rbx
	leaq	4928(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB8_9
# %bb.8:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB8_9:
	leaq	baskingspot_fastpq_mlkem512_encaps_avx512.tail.4(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$786444, %esi                   # imm = 0xC000C
	movq	%rbx, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2744(%rsp), %r14
	leaq	zeros(%rip), %rcx
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r14, %rsi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	2712(%rsp), %rdi
	movl	$56, %edx
	movq	%r14, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	15872(%rsp), %r12
	leaq	13824(%rsp), %r14
	movq	%r14, %rdi
	movq	%r13, %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare3_avx512@PLT
	leaq	14848(%rsp), %r13
	leaq	3472(%rsp), %rbx
	leaq	3608(%rsp), %rdi
	leaq	3640(%rsp), %rsi
	movl	$56, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	%r13, %rdi
	movq	%rbx, %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare3_avx512@PLT
	leaq	4032(%rsp), %r13
	leaq	4368(%rsp), %rcx
	movl	$2, %r9d
	movq	%r15, %rdi
	leaq	10368(%rsp), %rsi
	movq	%r14, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress10_avx512@PLT
	leaq	320(%r15), %rdi
	leaq	11520(%rsp), %rsi
	leaq	4536(%rsp), %rcx
	movl	$2, %r9d
	movq	%r14, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress10_avx512@PLT
	addq	$640, %r15                      # imm = 0x280
	leaq	4928(%rsp), %r12
	leaq	5432(%rsp), %rcx
	movl	$2, %r9d
	movq	%r15, %rdi
	leaq	12672(%rsp), %rsi
	movq	%r14, %rdx
	leaq	17024(%rsp), %r8
	callq	baskingspot_fastpq_kem_compress4_avx512@PLT
	movl	$704, %esi                      # imm = 0x2C0
	leaq	2240(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$704, %esi                      # imm = 0x2C0
	leaq	3136(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$704, %esi                      # imm = 0x2C0
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$704, %esi                      # imm = 0x2C0
	movq	%r12, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$32, %edx
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	leaq	17088(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$2048, %esi                     # imm = 0x800
	leaq	192(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$3328, %esi                     # imm = 0xD00
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$1, %eax
.LBB8_10:
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end8:
	.size	baskingspot_fastpq_mlkem512_encaps_avx512, .Lfunc_end8-baskingspot_fastpq_mlkem512_encaps_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem512_encaps_prepared_avx512 # -- Begin function baskingspot_fastpq_mlkem512_encaps_prepared_avx512
	.globl	baskingspot_fastpq_mlkem512_encaps_prepared_avx512
	.p2align	4
	.type	baskingspot_fastpq_mlkem512_encaps_prepared_avx512,@function
baskingspot_fastpq_mlkem512_encaps_prepared_avx512: # @baskingspot_fastpq_mlkem512_encaps_prepared_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$3456, %rsp                     # imm = 0xD80
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r12
	movq	%rsi, 56(%rsp)                  # 8-byte Spill
	movq	%rdi, %r13
	leaq	3264(%rsp), %r14
	movl	$32, %edx
	movq	%r14, %rdi
	movq	%rcx, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovaps	32(%r12), %ymm0
	vmovaps	%ymm0, 3296(%rsp)
	leaq	baskingspot_fastpq_mlkem512_encaps_prepared_avx512.tail(%rip), %rcx
	leaq	5504(%rsp), %rbx
	movl	$257, %esi                      # imm = 0x101
	movq	%rbx, %rdi
	movq	%r14, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	leaq	7552(%rsp), %rsi
	leaq	zeros(%rip), %r15
	movl	$1, %ecx
	movq	%rbx, %rdi
	movq	%rbx, %r14
	movq	%rsi, %rbx
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	leaq	3328(%rsp), %rdi
	movl	$64, %edx
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3360(%rsp), %rdx
	leaq	baskingspot_fastpq_mlkem512_encaps_prepared_avx512.tail.5(%rip), %rcx
	movl	$458759, %esi                   # imm = 0x70007
	movq	%r14, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%rbx, %rsi
	movq	%r15, %rdx
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	baskingspot_fastpq_mlkem512_encaps_prepared_avx512.tail.6(%rip), %rcx
	movl	$786444, %esi                   # imm = 0xC000C
	movq	%r14, %rdi
	leaq	3360(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	7720(%rsp), %rbx
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%rbx, %rsi
	movq	%r15, %rdx
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	7688(%rsp), %rdi
	movl	$56, %edx
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2112(%rsp), %rbx
	leaq	64(%rsp), %rdi
	leaq	7552(%rsp), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare3_avx512@PLT
	leaq	1088(%rsp), %r15
	leaq	8448(%rsp), %r14
	leaq	8584(%rsp), %rdi
	leaq	8616(%rsp), %rsi
	movl	$56, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	%r15, %rdi
	movq	%r14, %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare3_avx512@PLT
	leaq	64(%r12), %rsi
	leaq	9344(%rsp), %r15
	movl	$2, %r9d
	movq	%r13, %rdi
	leaq	64(%rsp), %rdx
	movq	%r15, %rcx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress10_avx512@PLT
	leaq	320(%r13), %rdi
	leaq	1216(%r12), %rsi
	leaq	9512(%rsp), %rcx
	movl	$2, %r9d
	leaq	64(%rsp), %rdx
	movq	%rdx, %rbx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress10_avx512@PLT
	addq	$640, %r13                      # imm = 0x280
	addq	$2368, %r12                     # imm = 0x940
	leaq	10408(%rsp), %rcx
	movl	$2, %r9d
	movq	%r13, %rdi
	movq	%r12, %rsi
	movq	%rbx, %rdx
	leaq	3264(%rsp), %r8
	callq	baskingspot_fastpq_kem_compress4_avx512@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	7552(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$384, %esi                      # imm = 0x180
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$384, %esi                      # imm = 0x180
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	10240(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$32, %edx
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	leaq	3328(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$2048, %esi                     # imm = 0x800
	leaq	5504(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$3328, %esi                     # imm = 0xD00
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end9:
	.size	baskingspot_fastpq_mlkem512_encaps_prepared_avx512, .Lfunc_end9-baskingspot_fastpq_mlkem512_encaps_prepared_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem512_decaps_avx512 # -- Begin function baskingspot_fastpq_mlkem512_decaps_avx512
	.globl	baskingspot_fastpq_mlkem512_decaps_avx512
	.p2align	4
	.type	baskingspot_fastpq_mlkem512_decaps_avx512,@function
baskingspot_fastpq_mlkem512_decaps_avx512: # @baskingspot_fastpq_mlkem512_decaps_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$3200, %rsp                     # imm = 0xC80
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r15
	movq	%rsi, %rbx
	movq	%rdi, 56(%rsp)                  # 8-byte Spill
	leaq	3712(%rsp), %r13
	leaq	1600(%rdx), %rsi
	vmovups	1568(%rdx), %ymm0
	vmovaps	%ymm0, 3616(%rsp)
	leaq	4864(%rsp), %rdi
	movl	$32, %edx
	vzeroupper
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	96(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 4992(%rsp)
	vmovups	(%rbx), %ymm0
	vmovups	32(%rbx), %ymm1
	vmovups	64(%rbx), %ymm2
	vmovaps	%ymm2, 4960(%rsp)
	vmovups	%ymm1, 4928(%rsp)
	vmovaps	%ymm0, 4896(%rsp)
	vmovups	648(%rbx), %ymm0
	vmovups	680(%rbx), %ymm1
	vmovups	712(%rbx), %ymm2
	vmovups	736(%rbx), %ymm3
	vmovaps	%ymm0, 64(%rsp)
	vmovaps	%ymm1, 96(%rsp)
	vmovaps	%ymm2, 128(%rsp)
	vmovups	%ymm3, 152(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%xmm0, 184(%rsp)
	movb	$31, 184(%rsp)
	movb	$-128, 199(%rsp)
	vmovups	1448(%r15), %ymm1
	vmovups	1480(%r15), %ymm2
	vmovups	1512(%r15), %ymm3
	vmovups	1536(%r15), %ymm4
	vmovaps	%ymm1, 224(%rsp)
	vmovaps	%ymm2, 256(%rsp)
	vmovaps	%ymm3, 288(%rsp)
	vmovups	%ymm4, 312(%rsp)
	vmovups	%xmm0, 344(%rsp)
	movb	$6, 344(%rsp)
	movb	$-128, 359(%rsp)
	movq	%r13, %rdi
	movq	%r15, %rsi
	vzeroupper
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	4288(%rsp), %rdi
	leaq	384(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	768(%r15), %rsi
	leaq	18304(%rsp), %rdi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	18880(%rsp), %rdi
	leaq	1152(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	2432(%rsp), %r12
	leaq	384(%rsp), %r14
	movq	%r14, %rdi
	movq	%rbx, %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_kem_expand_prepare10_avx512@PLT
	leaq	1408(%rsp), %rdi
	leaq	320(%rbx), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_kem_expand_prepare10_avx512@PLT
	leaq	3584(%rsp), %r12
	leaq	640(%rbx), %rcx
	movl	$2, %r9d
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%r14, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_recover4_avx512@PLT
	leaq	baskingspot_fastpq_mlkem512_decaps_avx512.tail(%rip), %rcx
	leaq	5824(%rsp), %r13
	movl	$1028, %esi                     # imm = 0x404
	movq	%r13, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	leaq	nothing(%rip), %rcx
	movl	$3, %esi
	movq	%r13, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	7872(%rsp), %r14
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r14, %rsi
	leaq	768(%r15), %rdx
	leaq	4864(%rsp), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	3648(%rsp), %rdi
	leaq	9664(%rsp), %rsi
	movl	$64, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1536(%r15), %r12
	leaq	baskingspot_fastpq_mlkem512_decaps_avx512.tail.7(%rip), %rcx
	movl	$201326604, %esi                # imm = 0xC00000C
	movq	%r13, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	904(%r15), %rdx
	leaq	104(%rbx), %rcx
	movl	$2, %r8d
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	3680(%rsp), %rdx
	leaq	baskingspot_fastpq_mlkem512_decaps_avx512.tail.8(%rip), %rcx
	movl	$3145776, %esi                  # imm = 0x300030
	movq	%r13, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	baskingspot_fastpq_mlkem512_decaps_avx512.tail.9(%rip), %rcx
	movl	$3221225664, %esi               # imm = 0xC00000C0
	movq	%r13, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	8208(%rsp), %rsi
	leaq	1176(%r15), %rdx
	leaq	376(%rbx), %rcx
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r13, %rdi
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	16000(%rsp), %r14
	movl	$3, %edx
	movq	%r14, %rdi
	leaq	9664(%rsp), %rsi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB10_2
# %bb.1:
	leaq	5824(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB10_2:
	leaq	16576(%rsp), %r12
	leaq	10560(%rsp), %rsi
	movl	$3, %edx
	movq	%r12, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB10_4
# %bb.3:
	leaq	5824(%rsp), %rdx
	movl	$3, %ecx
	movq	%r12, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB10_4:
	leaq	8376(%rsp), %rsi
	leaq	1312(%r15), %rdx
	leaq	512(%rbx), %rcx
	leaq	5824(%rsp), %r12
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r12, %rdi
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	11792(%rsp), %r13
	leaq	11928(%rsp), %rdi
	leaq	11960(%rsp), %rsi
	movl	$56, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	384(%rsp), %rdi
	movq	%r13, %rsi
	leaq	2432(%rsp), %r14
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare3_avx512@PLT
	leaq	12688(%rsp), %r13
	leaq	12824(%rsp), %rdi
	leaq	12856(%rsp), %rsi
	movl	$56, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1408(%rsp), %rdi
	movq	%r13, %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare3_avx512@PLT
	leaq	baskingspot_fastpq_mlkem512_decaps_avx512.tail.10(%rip), %rcx
	movl	$1835036, %esi                  # imm = 0x1C001C
	movq	%r12, %rdi
	leaq	3680(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	8544(%rsp), %rsi
	leaq	224(%rsp), %rdx
	leaq	64(%rsp), %rcx
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r12, %rdi
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	vmovaps	8544(%rsp), %ymm0
	vmovaps	%ymm0, 15968(%rsp)
	leaq	5000(%rsp), %rdi
	leaq	9440(%rsp), %rsi
	movl	$32, %edx
	vzeroupper
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	17152(%rsp), %r14
	leaq	13584(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB10_6
# %bb.5:
	leaq	5824(%rsp), %rdx
	movl	$6, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB10_6:
	addq	$1568, %r15                     # imm = 0x620
	leaq	17728(%rsp), %r14
	leaq	14480(%rsp), %rsi
	xorl	%r12d, %r12d
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB10_8
# %bb.7:
	leaq	5824(%rsp), %rdx
	movl	$7, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB10_8:
	leaq	5056(%rsp), %rdi
	leaq	10336(%rsp), %rcx
	leaq	384(%rsp), %r14
	movl	$2, %r9d
	leaq	16000(%rsp), %rsi
	movq	%r14, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress10_avx512@PLT
	leaq	5696(%rsp), %rdi
	leaq	12128(%rsp), %rcx
	movl	$2, %r9d
	leaq	18304(%rsp), %rsi
	movq	%r14, %rdx
	leaq	3584(%rsp), %r8
	callq	baskingspot_fastpq_kem_compress4_avx512@PLT
	leaq	5376(%rsp), %rdi
	leaq	17152(%rsp), %rsi
	leaq	10560(%rsp), %r13
	leaq	11232(%rsp), %rcx
	movl	$2, %r9d
	movq	%r14, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress10_avx512@PLT
	movl	$896, %esi                      # imm = 0x380
	leaq	8768(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$896, %esi                      # imm = 0x380
	leaq	9664(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$896, %esi                      # imm = 0x380
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$896, %esi                      # imm = 0x380
	leaq	11456(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$896, %esi                      # imm = 0x380
	leaq	12352(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	vmovdqa	15968(%rsp), %ymm0
	vpxor	(%r15), %ymm0, %ymm0
	vptest	%ymm0, %ymm0
	jne	.LBB10_10
# %bb.9:
	movl	$768, %r9d                      # imm = 0x300
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	leaq	3648(%rsp), %rsi
	leaq	5000(%rsp), %rdx
	movq	%rbx, %rcx
	leaq	5056(%rsp), %r8
	vzeroupper
	callq	baskingspot_fastpq_kem_select_avx512@PLT
	movl	$1, %r12d
.LBB10_10:
	leaq	5824(%rsp), %rdi
	movl	$2048, %esi                     # imm = 0x800
	vzeroupper
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	leaq	384(%rsp), %rdi
	movl	$5440, %esi                     # imm = 0x1540
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	%r12d, %eax
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end10:
	.size	baskingspot_fastpq_mlkem512_decaps_avx512, .Lfunc_end10-baskingspot_fastpq_mlkem512_decaps_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem512_decaps_prepared_avx512 # -- Begin function baskingspot_fastpq_mlkem512_decaps_prepared_avx512
	.globl	baskingspot_fastpq_mlkem512_decaps_prepared_avx512
	.p2align	4
	.type	baskingspot_fastpq_mlkem512_decaps_prepared_avx512,@function
baskingspot_fastpq_mlkem512_decaps_prepared_avx512: # @baskingspot_fastpq_mlkem512_decaps_prepared_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$3584, %rsp                     # imm = 0xE00
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r12
	movq	%rsi, %rbx
	movq	%rdi, 24(%rsp)                  # 8-byte Spill
	leaq	3520(%rdx), %rsi
	vmovups	32(%rdx), %ymm0
	vmovaps	%ymm0, 3424(%rsp)
	leaq	4672(%rsp), %rdi
	movl	$32, %edx
	vzeroupper
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	96(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 4800(%rsp)
	vmovups	(%rbx), %ymm0
	vmovups	32(%rbx), %ymm1
	vmovups	64(%rbx), %ymm2
	vmovaps	%ymm2, 4768(%rsp)
	vmovups	%ymm1, 4736(%rsp)
	vmovaps	%ymm0, 4704(%rsp)
	vmovups	648(%rbx), %ymm0
	vmovups	680(%rbx), %ymm1
	vmovups	712(%rbx), %ymm2
	vmovups	736(%rbx), %ymm3
	vmovaps	%ymm0, 32(%rsp)
	vmovaps	%ymm1, 64(%rsp)
	vmovaps	%ymm2, 96(%rsp)
	vmovups	%ymm3, 120(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%xmm0, 152(%rsp)
	movb	$31, 152(%rsp)
	movb	$-128, 167(%rsp)
	leaq	3520(%rsp), %r15
	leaq	2240(%rsp), %r14
	movq	%r15, %rdi
	movq	%rbx, %rsi
	movq	%r14, %rdx
	vzeroupper
	callq	baskingspot_fastpq_kem_expand_ntt10_avx512@PLT
	leaq	4096(%rsp), %rdi
	leaq	320(%rbx), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_expand_ntt10_avx512@PLT
	leaq	3392(%rsp), %r14
	leaq	3584(%r12), %rdx
	leaq	640(%rbx), %rcx
	movl	$2, %r9d
	movq	%r14, %rdi
	movq	%r15, %rsi
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_recover4_avx512@PLT
	leaq	baskingspot_fastpq_mlkem512_decaps_prepared_avx512.tail(%rip), %rcx
	leaq	5632(%rsp), %r13
	movl	$514, %esi                      # imm = 0x202
	movq	%r13, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r13, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	7680(%rsp), %rsi
	leaq	zeros(%rip), %r14
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%rsi, %r15
	leaq	4672(%rsp), %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	3456(%rsp), %rdi
	leaq	8576(%rsp), %rsi
	movl	$64, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3488(%rsp), %rdx
	leaq	baskingspot_fastpq_mlkem512_decaps_prepared_avx512.tail.11(%rip), %rcx
	movl	$393222, %esi                   # imm = 0x60006
	movq	%r13, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	104(%rbx), %rdx
	movl	$514, %r8d                      # imm = 0x202
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r15, %rsi
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	8712(%rsp), %rdi
	leaq	8744(%rsp), %rsi
	movl	$56, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	192(%rsp), %rdi
	leaq	8576(%rsp), %rsi
	leaq	2240(%rsp), %r13
	movq	%r13, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare3_avx512@PLT
	leaq	1216(%rsp), %r14
	leaq	9472(%rsp), %r15
	leaq	9608(%rsp), %rdi
	leaq	9640(%rsp), %rsi
	movl	$56, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	%r14, %rdi
	movq	%r15, %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare3_avx512@PLT
	leaq	376(%rbx), %rdx
	movl	$2, %ecx
	leaq	5632(%rsp), %r13
	movq	%r13, %rdi
	leaq	7680(%rsp), %r14
	movq	%r14, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	leaq	baskingspot_fastpq_mlkem512_decaps_prepared_avx512.tail.12(%rip), %rcx
	movl	$917518, %esi                   # imm = 0xE000E
	movq	%r13, %rdi
	leaq	3488(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	32(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r14, %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	4808(%rsp), %rdi
	movl	$32, %edx
	movq	%r14, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	64(%r12), %rsi
	movl	$2, %r9d
	leaq	4864(%rsp), %rdi
	leaq	192(%rsp), %r14
	movq	%r14, %rdx
	leaq	8576(%rsp), %rcx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress10_avx512@PLT
	leaq	5184(%rsp), %rdi
	leaq	1216(%r12), %rsi
	movl	$2, %r9d
	movq	%r14, %rdx
	leaq	9472(%rsp), %r13
	movq	%r13, %rcx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress10_avx512@PLT
	leaq	5504(%rsp), %rdi
	addq	$2368, %r12                     # imm = 0x940
	leaq	10368(%rsp), %r15
	movl	$2, %r9d
	movq	%r12, %rsi
	movq	%r14, %rdx
	movq	%r15, %rcx
	leaq	3392(%rsp), %r8
	callq	baskingspot_fastpq_kem_compress4_avx512@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	7680(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	8576(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$384, %esi                      # imm = 0x180
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$768, %r9d                      # imm = 0x300
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	leaq	3456(%rsp), %rsi
	leaq	4808(%rsp), %rdx
	movq	%rbx, %rcx
	leaq	4864(%rsp), %r8
	callq	baskingspot_fastpq_kem_select_avx512@PLT
	movl	$2048, %esi                     # imm = 0x800
	leaq	5632(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$5440, %esi                     # imm = 0x1540
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end11:
	.size	baskingspot_fastpq_mlkem512_decaps_prepared_avx512, .Lfunc_end11-baskingspot_fastpq_mlkem512_decaps_prepared_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem768_keygen_avx512 # -- Begin function baskingspot_fastpq_mlkem768_keygen_avx512
	.globl	baskingspot_fastpq_mlkem768_keygen_avx512
	.p2align	4
	.type	baskingspot_fastpq_mlkem768_keygen_avx512,@function
baskingspot_fastpq_mlkem768_keygen_avx512: # @baskingspot_fastpq_mlkem768_keygen_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$3008, %rsp                     # imm = 0xBC0
	.cfi_offset %rbx, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %rbx
	movq	%rsi, %r14
	movq	%rdi, %r15
	movq	%rsp, %rcx
	xorl	%edx, %edx
	movq	%rbx, %r8
	callq	generate3
	leaq	1152(%r14), %rdi
	movl	$1184, %edx                     # imm = 0x4A0
	movq	%r15, %rsi
	callq	baskingspot_fastpq_memcpy@PLT
	vmovaps	32(%rsp), %ymm0
	vmovups	%ymm0, 2336(%r14)
	addq	$2368, %r14                     # imm = 0x940
	addq	$32, %rbx
	movl	$32, %edx
	movq	%r14, %rdi
	movq	%rbx, %rsi
	vzeroupper
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	-24(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end12:
	.size	baskingspot_fastpq_mlkem768_keygen_avx512, .Lfunc_end12-baskingspot_fastpq_mlkem768_keygen_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function generate3
	.type	generate3,@function
generate3:                              # @generate3
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$1408, %rsp                     # imm = 0x580
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rcx, 16(%rsp)                  # 8-byte Spill
	movq	%rdx, 24(%rsp)                  # 8-byte Spill
	movq	%rsi, %r14
	movq	%rdi, %rbx
	leaq	generate3.tail(%rip), %rcx
	leaq	192(%rsp), %r12
	movl	$257, %esi                      # imm = 0x101
	movq	%r12, %rdi
	movq	%r8, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2240(%rsp), %r15
	leaq	zeros(%rip), %rdx
	movl	$1, %ecx
	movq	%r12, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	leaq	14592(%rsp), %r13
	movl	$64, %edx
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovaps	14592(%rsp), %ymm0
	movq	%rbx, 8(%rsp)                   # 8-byte Spill
	vmovups	%ymm0, 1152(%rbx)
	leaq	14624(%rsp), %rdx
	leaq	generate3.tail.45(%rip), %rcx
	movl	$196611, %esi                   # imm = 0x30003
	movq	%r12, %rdi
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	generate3.tail.46(%rip), %rcx
	movl	$4227858684, %esi               # imm = 0xFC0000FC
	movq	%r12, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r15, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	13376(%rsp), %r13
	leaq	13952(%rsp), %r12
	movq	%r12, %rdi
	movq	%r15, %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_kem_noise_ntt2_avx512@PLT
	leaq	10304(%rsp), %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
	testq	%r14, %r14
	movq	%r14, %rdi
	cmoveq	%r13, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_pack12_avx512@PLT
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, %r15
	testq	%rax, %rax
	je	.LBB13_2
# %bb.1:
	movq	%r12, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	7040(%r15), %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
.LBB13_2:
	leaq	3136(%rsp), %rsi
	movq	%r12, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_kem_noise_ntt2_avx512@PLT
	leaq	11328(%rsp), %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
	leaq	384(%r14), %rdi
	testq	%r14, %r14
	cmoveq	%r13, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_pack12_avx512@PLT
	testq	%r15, %r15
	je	.LBB13_4
# %bb.3:
	movq	%r12, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	8064(%r15), %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
	leaq	generate3.tail.47(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$196611, %esi                   # imm = 0x30003
	movq	%rbx, %rdi
	leaq	14624(%rsp), %r13
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2408(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%rsi, %rbx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	%r12, %rdi
	movq	%rbx, %rsi
	leaq	13376(%rsp), %rbx
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_kem_noise_ntt2_avx512@PLT
	leaq	12352(%rsp), %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
	leaq	768(%r14), %rdi
	testq	%r14, %r14
	cmoveq	%rbx, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_pack12_avx512@PLT
	movq	%r12, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	addq	$9088, %r15                     # imm = 0x2380
	movq	%r15, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
	jmp	.LBB13_5
.LBB13_4:
	leaq	generate3.tail.47(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$196611, %esi                   # imm = 0x30003
	movq	%rbx, %rdi
	leaq	14624(%rsp), %r13
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2408(%rsp), %r15
	leaq	zeros(%rip), %rcx
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r15, %rsi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	%r12, %rdi
	movq	%r15, %rsi
	leaq	13376(%rsp), %rbx
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_kem_noise_ntt2_avx512@PLT
	leaq	12352(%rsp), %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
	leaq	768(%r14), %rdi
	testq	%r14, %r14
	cmoveq	%rbx, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_pack12_avx512@PLT
.LBB13_5:
	leaq	14656(%rsp), %rdi
	leaq	3304(%rsp), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_kem_noise_ntt2_avx512@PLT
	leaq	generate3.tail.48(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$196611, %esi                   # imm = 0x30003
	movq	%rbx, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2576(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	64(%r15), %r12
	leaq	4032(%rsp), %rsi
	movl	$3, %edx
	movq	%r12, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB13_7
# %bb.6:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%r12, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB13_7:
	leaq	1792(%r15), %rbx
	leaq	4928(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB13_9
# %bb.8:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB13_9:
	leaq	13376(%rsp), %r14
	leaq	3520(%r15), %rbx
	leaq	5824(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB13_11
# %bb.10:
	leaq	192(%rsp), %rdx
	movl	$4, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB13_11:
	leaq	640(%r15), %r13
	leaq	6720(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB13_13
# %bb.12:
	leaq	192(%rsp), %rdx
	movl	$5, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB13_13:
	leaq	2368(%r15), %rbx
	leaq	7616(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB13_15
# %bb.14:
	leaq	192(%rsp), %rdx
	movl	$6, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB13_15:
	leaq	4096(%r15), %rbx
	leaq	8512(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB13_17
# %bb.16:
	leaq	192(%rsp), %rdx
	movl	$7, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB13_17:
	leaq	15232(%rsp), %rbx
	movq	%rbx, %rdi
	leaq	2576(%rsp), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_ntt2_avx512@PLT
	leaq	15808(%rsp), %rdi
	leaq	3472(%rsp), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_ntt2_avx512@PLT
	leaq	10304(%rsp), %r15
	movl	$3, %r8d
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r14
	movq	%r14, %rdi
	movq	%r12, %rsi
	movq	%r15, %rdx
	leaq	14656(%rsp), %rcx
	callq	baskingspot_fastpq_kem_key_row_avx512@PLT
	leaq	384(%r14), %rdi
	movl	$3, %r8d
	movq	%r13, %rsi
	movq	%r15, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_kem_key_row_avx512@PLT
	leaq	generate3.tail.49(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	leaq	14592(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%rbx, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	2240(%rsp), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	1216(%r15), %r14
	leaq	3136(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB13_19
# %bb.18:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB13_19:
	leaq	2944(%r15), %rbx
	leaq	4032(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB13_21
# %bb.20:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB13_21:
	leaq	4672(%r15), %rbx
	leaq	4928(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB13_23
# %bb.22:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB13_23:
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	768(%r12), %rdi
	leaq	10304(%rsp), %r13
	movl	$3, %r8d
	movq	%r14, %rsi
	movq	%r13, %rdx
	leaq	15808(%rsp), %rcx
	callq	baskingspot_fastpq_kem_key_row_avx512@PLT
	vmovups	1088(%r12), %ymm0
	vmovups	1120(%r12), %ymm1
	vmovups	1152(%r12), %ymm2
	vmovaps	%ymm2, 96(%rsp)
	vmovaps	%ymm1, 64(%rsp)
	vmovaps	%ymm0, 32(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 128(%rsp)
	movq	$0, 160(%rsp)
	movb	$6, 128(%rsp)
	movb	$-128, 167(%rsp)
	addq	$408, %r12                      # imm = 0x198
	leaq	192(%rsp), %rbx
	movl	$5, %ecx
	movq	%rbx, %rdi
	leaq	2240(%rsp), %r14
	movq	%r14, %rsi
	movq	%r12, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	leaq	32(%rsp), %rdx
	movl	$1, %ecx
	movq	%rbx, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	vmovaps	(%r14), %ymm0
	vmovaps	%ymm0, 32(%r15)
	movl	$512, %esi                      # imm = 0x200
	movq	%r14, %rdi
	vzeroupper
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$512, %esi                      # imm = 0x200
	leaq	3136(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$2048, %esi                     # imm = 0x800
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$6080, %esi                     # imm = 0x17C0
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end13:
	.size	generate3, .Lfunc_end13-generate3
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem768_keygen_prepared_avx512 # -- Begin function baskingspot_fastpq_mlkem768_keygen_prepared_avx512
	.globl	baskingspot_fastpq_mlkem768_keygen_prepared_avx512
	.p2align	4
	.type	baskingspot_fastpq_mlkem768_keygen_prepared_avx512,@function
baskingspot_fastpq_mlkem768_keygen_prepared_avx512: # @baskingspot_fastpq_mlkem768_keygen_prepared_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%rbx
	pushq	%rax
	.cfi_offset %rbx, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %rbx
	movq	%rsi, %r14
	movq	%rdi, %r15
	xorl	%esi, %esi
	movq	%r14, %rdx
	movq	%r14, %rcx
	movq	%rbx, %r8
	callq	generate3
	leaq	5248(%r14), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	5824(%r14), %rdi
	leaq	384(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	6400(%r14), %rdi
	addq	$768, %r15                      # imm = 0x300
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	addq	$6976, %r14                     # imm = 0x1B40
	addq	$32, %rbx
	movl	$32, %edx
	movq	%r14, %rdi
	movq	%rbx, %rsi
	addq	$8, %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	jmp	baskingspot_fastpq_edge_copy_avx2@PLT # TAILCALL
.Lfunc_end14:
	.size	baskingspot_fastpq_mlkem768_keygen_prepared_avx512, .Lfunc_end14-baskingspot_fastpq_mlkem768_keygen_prepared_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem768_prepare_ek_avx512 # -- Begin function baskingspot_fastpq_mlkem768_prepare_ek_avx512
	.globl	baskingspot_fastpq_mlkem768_prepare_ek_avx512
	.p2align	4
	.type	baskingspot_fastpq_mlkem768_prepare_ek_avx512,@function
baskingspot_fastpq_mlkem768_prepare_ek_avx512: # @baskingspot_fastpq_mlkem768_prepare_ek_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r12
	pushq	%rbx
	.cfi_offset %rbx, -48
	.cfi_offset %r12, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %rbx
	movq	%rdi, %r14
	addq	$5248, %rdi                     # imm = 0x1480
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	movq	%rax, %r15
	leaq	5824(%r14), %rdi
	leaq	384(%rbx), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	movq	%rax, %r12
	orq	%r15, %r12
	leaq	6400(%r14), %rdi
	leaq	768(%rbx), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	movq	%rax, %rcx
	xorl	%eax, %eax
	orq	%r12, %rcx
	jne	.LBB15_2
# %bb.1:
	movq	%r14, %rdi
	movq	%rbx, %rsi
	callq	prepare3
	movl	$1, %eax
.LBB15_2:
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end15:
	.size	baskingspot_fastpq_mlkem768_prepare_ek_avx512, .Lfunc_end15-baskingspot_fastpq_mlkem768_prepare_ek_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function prepare3
	.type	prepare3,@function
prepare3:                               # @prepare3
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$2240, %rsp                     # imm = 0x8C0
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %r14
	movq	%rdi, %rbx
	vmovups	1088(%rsi), %ymm0
	vmovups	1120(%rsi), %ymm1
	vmovups	1152(%rsi), %ymm2
	vmovaps	%ymm2, 96(%rsp)
	vmovaps	%ymm1, 64(%rsp)
	vmovaps	%ymm0, 32(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 128(%rsp)
	movq	$0, 160(%rsp)
	movb	$6, 128(%rsp)
	movb	$-128, 167(%rsp)
	leaq	1152(%rsi), %r15
	leaq	prepare3.tail(%rip), %rcx
	leaq	192(%rsp), %r13
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%r13, %rdi
	movq	%r15, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r13, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2240(%rsp), %r12
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r12, %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	64(%rbx), %r13
	leaq	3136(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB16_2
# %bb.1:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB16_2:
	leaq	640(%rbx), %r13
	leaq	4032(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB16_4
# %bb.3:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB16_4:
	leaq	1216(%rbx), %r13
	leaq	4928(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB16_6
# %bb.5:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB16_6:
	leaq	prepare3.tail.50(%rip), %rcx
	leaq	192(%rsp), %r13
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%r13, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	408(%r14), %rdx
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	1792(%rbx), %r13
	leaq	3136(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB16_8
# %bb.7:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB16_8:
	leaq	2368(%rbx), %r13
	leaq	4032(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB16_10
# %bb.9:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB16_10:
	leaq	2944(%rbx), %r13
	leaq	4928(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB16_12
# %bb.11:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB16_12:
	leaq	prepare3.tail.51(%rip), %rcx
	leaq	192(%rsp), %r13
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%r13, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	addq	$816, %r14                      # imm = 0x330
	leaq	zeros(%rip), %r15
	movl	$514, %r8d                      # imm = 0x202
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r12, %rsi
	movq	%r14, %rdx
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	2576(%rsp), %rsi
	leaq	32(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	vmovups	2576(%rsp), %ymm0
	vmovups	%ymm0, 32(%rbx)
	leaq	3520(%rbx), %r14
	leaq	3136(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	vzeroupper
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB16_14
# %bb.13:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB16_14:
	leaq	4096(%rbx), %r14
	leaq	4032(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB16_16
# %bb.15:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB16_16:
	addq	$4672, %rbx                     # imm = 0x1240
	leaq	4928(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB16_18
# %bb.17:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB16_18:
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end16:
	.size	prepare3, .Lfunc_end16-prepare3
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem768_prepare_dk_avx512 # -- Begin function baskingspot_fastpq_mlkem768_prepare_dk_avx512
	.globl	baskingspot_fastpq_mlkem768_prepare_dk_avx512
	.p2align	4
	.type	baskingspot_fastpq_mlkem768_prepare_dk_avx512,@function
baskingspot_fastpq_mlkem768_prepare_dk_avx512: # @baskingspot_fastpq_mlkem768_prepare_dk_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$640, %rsp                      # imm = 0x280
	.cfi_offset %rbx, -48
	.cfi_offset %r12, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %r14
	movq	%rdi, %rbx
	leaq	1152(%rsi), %r15
	movq	%r15, %rsi
	callq	prepare3
	vmovdqu	32(%rbx), %ymm0
	vpxor	2336(%r14), %ymm0, %ymm0
	xorl	%eax, %eax
	vptest	%ymm0, %ymm0
	jne	.LBB17_2
# %bb.1:
	leaq	5248(%rbx), %rdi
	movq	%r15, %rsi
	vzeroupper
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	5824(%rbx), %rdi
	leaq	1536(%r14), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	6400(%rbx), %rdi
	leaq	1920(%r14), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	6976(%rbx), %rdi
	leaq	2368(%r14), %rsi
	movl	$32, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	7040(%rbx), %r12
	movq	%rsp, %r15
	movq	%r15, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	movq	%r12, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
	leaq	384(%r14), %rsi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	8064(%rbx), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
	addq	$768, %r14                      # imm = 0x300
	movq	%r15, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	addq	$9088, %rbx                     # imm = 0x2380
	movq	%rbx, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
	movl	$576, %esi                      # imm = 0x240
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$1, %eax
.LBB17_2:
	leaq	-32(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	vzeroupper
	retq
.Lfunc_end17:
	.size	baskingspot_fastpq_mlkem768_prepare_dk_avx512, .Lfunc_end17-baskingspot_fastpq_mlkem768_prepare_dk_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem768_encaps_avx512 # -- Begin function baskingspot_fastpq_mlkem768_encaps_avx512
	.globl	baskingspot_fastpq_mlkem768_encaps_avx512
	.p2align	4
	.type	baskingspot_fastpq_mlkem768_encaps_avx512,@function
baskingspot_fastpq_mlkem768_encaps_avx512: # @baskingspot_fastpq_mlkem768_encaps_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$192, %rsp
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rcx, 24(%rsp)                  # 8-byte Spill
	movq	%rdx, %r12
	movq	%rsi, %r15
	movq	%rdi, %rbx
	leaq	15552(%rsp), %rdi
	movq	%rdx, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	movq	%rax, %r14
	leaq	16128(%rsp), %rdi
	leaq	384(%r12), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	movq	%rax, %r13
	orq	%r14, %r13
	leaq	16704(%rsp), %rdi
	leaq	768(%r12), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	movq	%rax, %rcx
	xorl	%eax, %eax
	orq	%r13, %rcx
	jne	.LBB18_20
# %bb.1:
	movq	%rbx, 8(%rsp)                   # 8-byte Spill
	movq	%r15, 16(%rsp)                  # 8-byte Spill
	leaq	21504(%rsp), %rdi
	movl	$32, %edx
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovups	1088(%r12), %ymm0
	vmovups	1120(%r12), %ymm1
	vmovups	1152(%r12), %ymm2
	vmovaps	%ymm2, 96(%rsp)
	vmovaps	%ymm1, 64(%rsp)
	vmovaps	%ymm0, 32(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 128(%rsp)
	movq	$0, 160(%rsp)
	movb	$6, 128(%rsp)
	movb	$-128, 167(%rsp)
	leaq	1152(%r12), %r15
	leaq	baskingspot_fastpq_mlkem768_encaps_avx512.tail(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	movq	%r15, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%rbx, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2240(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%rsi, %r13
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	10368(%rsp), %rbx
	leaq	3136(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB18_3
# %bb.2:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB18_3:
	leaq	10944(%rsp), %rbx
	leaq	4032(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB18_5
# %bb.4:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB18_5:
	leaq	11520(%rsp), %rbx
	leaq	4928(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB18_7
# %bb.6:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB18_7:
	leaq	baskingspot_fastpq_mlkem768_encaps_avx512.tail.13(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	408(%r12), %rdx
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	12096(%rsp), %rbx
	leaq	3136(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB18_9
# %bb.8:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB18_9:
	leaq	12672(%rsp), %rbx
	leaq	4032(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB18_11
# %bb.10:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB18_11:
	leaq	13248(%rsp), %rbx
	leaq	4928(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB18_13
# %bb.12:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB18_13:
	leaq	baskingspot_fastpq_mlkem768_encaps_avx512.tail.14(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	addq	$816, %r12                      # imm = 0x330
	leaq	zeros(%rip), %r14
	movl	$514, %r8d                      # imm = 0x202
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movq	%r12, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	2576(%rsp), %rsi
	leaq	32(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	vmovups	2576(%rsp), %ymm0
	vmovaps	%ymm0, 21536(%rsp)
	leaq	13824(%rsp), %rbx
	leaq	3136(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	vzeroupper
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB18_15
# %bb.14:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB18_15:
	leaq	14400(%rsp), %rbx
	leaq	4032(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r12
	ja	.LBB18_17
# %bb.16:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB18_17:
	leaq	14976(%rsp), %rbx
	leaq	4928(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB18_19
# %bb.18:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB18_19:
	leaq	baskingspot_fastpq_mlkem768_encaps_avx512.tail.15(%rip), %rcx
	leaq	192(%rsp), %r14
	movl	$257, %esi                      # imm = 0x101
	movq	%r14, %rdi
	leaq	21504(%rsp), %r15
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	leaq	zeros(%rip), %rbx
	movl	$1, %ecx
	movq	%r14, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	leaq	21568(%rsp), %rdi
	movl	$64, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	21600(%rsp), %rdx
	leaq	baskingspot_fastpq_mlkem768_encaps_avx512.tail.16(%rip), %rcx
	movl	$8323199, %esi                  # imm = 0x7F007F
	movq	%r14, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	20352(%rsp), %r14
	leaq	17280(%rsp), %rbx
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	18304(%rsp), %rdi
	leaq	3136(%rsp), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	19328(%rsp), %rdi
	leaq	4032(%rsp), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	4928(%rsp), %rcx
	movl	$3, %r9d
	movq	%r12, %rdi
	leaq	10368(%rsp), %rsi
	movq	%rbx, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress10_avx512@PLT
	leaq	320(%r12), %rdi
	leaq	12096(%rsp), %rsi
	leaq	5824(%rsp), %rcx
	movl	$3, %r9d
	movq	%rbx, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress10_avx512@PLT
	leaq	640(%r12), %rdi
	leaq	13824(%rsp), %rsi
	leaq	6720(%rsp), %rcx
	movl	$3, %r9d
	movq	%rbx, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress10_avx512@PLT
	addq	$960, %r12                      # imm = 0x3C0
	leaq	7616(%rsp), %r14
	movl	$3, %r9d
	movq	%r12, %rdi
	leaq	15552(%rsp), %rsi
	movq	%rbx, %rdx
	movq	%r14, %rcx
	movq	%r15, %r8
	callq	baskingspot_fastpq_kem_compress4_avx512@PLT
	movl	$192, %esi
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	3136(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	4032(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	4928(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	5824(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	6720(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$32, %edx
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	leaq	21568(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$2048, %esi                     # imm = 0x800
	leaq	192(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$4352, %esi                     # imm = 0x1100
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$1, %eax
.LBB18_20:
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end18:
	.size	baskingspot_fastpq_mlkem768_encaps_avx512, .Lfunc_end18-baskingspot_fastpq_mlkem768_encaps_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem768_encaps_prepared_avx512 # -- Begin function baskingspot_fastpq_mlkem768_encaps_prepared_avx512
	.globl	baskingspot_fastpq_mlkem768_encaps_prepared_avx512
	.p2align	4
	.type	baskingspot_fastpq_mlkem768_encaps_prepared_avx512,@function
baskingspot_fastpq_mlkem768_encaps_prepared_avx512: # @baskingspot_fastpq_mlkem768_encaps_prepared_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$1280, %rsp                     # imm = 0x500
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r13
	movq	%rsi, 56(%rsp)                  # 8-byte Spill
	movq	%rdi, %r15
	leaq	14400(%rsp), %rbx
	movl	$32, %edx
	movq	%rbx, %rdi
	movq	%rcx, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovaps	32(%r13), %ymm0
	vmovaps	%ymm0, 14432(%rsp)
	leaq	baskingspot_fastpq_mlkem768_encaps_prepared_avx512.tail(%rip), %rcx
	leaq	64(%rsp), %r14
	movl	$257, %esi                      # imm = 0x101
	movq	%r14, %rdi
	movq	%rbx, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	leaq	2112(%rsp), %r12
	leaq	zeros(%rip), %rbx
	movl	$1, %ecx
	movq	%r14, %rdi
	movq	%r12, %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	leaq	14464(%rsp), %rdi
	movl	$64, %edx
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	14496(%rsp), %rdx
	leaq	baskingspot_fastpq_mlkem768_encaps_prepared_avx512.tail.17(%rip), %rcx
	movl	$8323199, %esi                  # imm = 0x7F007F
	movq	%r14, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r12, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	13248(%rsp), %r14
	leaq	10176(%rsp), %rbx
	movq	%rbx, %rdi
	movq	%r12, %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	11200(%rsp), %rdi
	leaq	3008(%rsp), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	12224(%rsp), %rdi
	leaq	3904(%rsp), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	64(%r13), %rsi
	leaq	4800(%rsp), %rcx
	movl	$3, %r9d
	movq	%r15, %rdi
	movq	%rbx, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress10_avx512@PLT
	leaq	320(%r15), %rdi
	leaq	1792(%r13), %rsi
	leaq	5696(%rsp), %rcx
	movl	$3, %r9d
	movq	%rbx, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress10_avx512@PLT
	leaq	640(%r15), %rdi
	leaq	3520(%r13), %rsi
	leaq	6592(%rsp), %rcx
	movl	$3, %r9d
	movq	%rbx, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress10_avx512@PLT
	addq	$960, %r15                      # imm = 0x3C0
	addq	$5248, %r13                     # imm = 0x1480
	leaq	7488(%rsp), %r14
	movl	$3, %r9d
	movq	%r15, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rdx
	movq	%r14, %rcx
	leaq	14400(%rsp), %r8
	callq	baskingspot_fastpq_kem_compress4_avx512@PLT
	movl	$192, %esi
	movq	%r12, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	3008(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	3904(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	4800(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	5696(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	6592(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$32, %edx
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	leaq	14464(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$2048, %esi                     # imm = 0x800
	leaq	64(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$4352, %esi                     # imm = 0x1100
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end19:
	.size	baskingspot_fastpq_mlkem768_encaps_prepared_avx512, .Lfunc_end19-baskingspot_fastpq_mlkem768_encaps_prepared_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem768_decaps_avx512 # -- Begin function baskingspot_fastpq_mlkem768_decaps_avx512
	.globl	baskingspot_fastpq_mlkem768_decaps_avx512
	.p2align	4
	.type	baskingspot_fastpq_mlkem768_decaps_avx512,@function
baskingspot_fastpq_mlkem768_decaps_avx512: # @baskingspot_fastpq_mlkem768_decaps_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$384, %rsp                      # imm = 0x180
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r15
	movq	%rsi, %rbx
	movq	%rdi, 56(%rsp)                  # 8-byte Spill
	leaq	4736(%rsp), %r13
	leaq	2368(%rdx), %rsi
	vmovups	2336(%rdx), %ymm0
	vmovaps	%ymm0, 4640(%rsp)
	leaq	6464(%rsp), %rdi
	movl	$32, %edx
	vzeroupper
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	96(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 6592(%rsp)
	vmovups	(%rbx), %ymm0
	vmovups	32(%rbx), %ymm1
	vmovups	64(%rbx), %ymm2
	vmovaps	%ymm2, 6560(%rsp)
	vmovups	%ymm1, 6528(%rsp)
	vmovaps	%ymm0, 6496(%rsp)
	vmovups	1056(%rbx), %ymm0
	vmovaps	%ymm0, 64(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 96(%rsp)
	vmovaps	%ymm0, 160(%rsp)
	vmovaps	%ymm0, 128(%rsp)
	movq	$0, 192(%rsp)
	movb	$31, 96(%rsp)
	movb	$-128, 199(%rsp)
	vmovups	2240(%r15), %ymm1
	vmovups	2272(%r15), %ymm2
	vmovups	2304(%r15), %ymm3
	vmovaps	%ymm3, 288(%rsp)
	vmovaps	%ymm2, 256(%rsp)
	vmovaps	%ymm1, 224(%rsp)
	vmovaps	%ymm0, 320(%rsp)
	movq	$0, 352(%rsp)
	movb	$6, 320(%rsp)
	movb	$-128, 359(%rsp)
	movq	%r13, %rdi
	movq	%r15, %rsi
	vzeroupper
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	5312(%rsp), %rdi
	leaq	384(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	5888(%rsp), %rdi
	leaq	768(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	1152(%r15), %rsi
	leaq	23104(%rsp), %rdi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	23680(%rsp), %rdi
	leaq	1536(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	24256(%rsp), %rdi
	leaq	1920(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	3456(%rsp), %r12
	leaq	384(%rsp), %r14
	movq	%r14, %rdi
	movq	%rbx, %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_kem_expand_prepare10_avx512@PLT
	leaq	1408(%rsp), %rdi
	leaq	320(%rbx), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_kem_expand_prepare10_avx512@PLT
	leaq	2432(%rsp), %rdi
	leaq	640(%rbx), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_kem_expand_prepare10_avx512@PLT
	leaq	4608(%rsp), %r12
	leaq	960(%rbx), %rcx
	movl	$3, %r9d
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%r14, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_recover4_avx512@PLT
	leaq	2304(%r15), %rdx
	leaq	baskingspot_fastpq_mlkem768_decaps_avx512.tail(%rip), %rcx
	leaq	7744(%rsp), %r13
	movl	$4160749816, %esi               # imm = 0xF80000F8
	movq	%r13, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	baskingspot_fastpq_mlkem768_decaps_avx512.tail.18(%rip), %rcx
	movl	$1028, %esi                     # imm = 0x404
	movq	%r13, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	leaq	nothing(%rip), %rcx
	movl	$3, %esi
	movq	%r13, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	9792(%rsp), %rsi
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r13, %rdi
	leaq	1152(%r15), %rdx
	leaq	6464(%rsp), %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	4672(%rsp), %rdi
	leaq	11584(%rsp), %rsi
	movl	$64, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	9960(%rsp), %rsi
	leaq	1288(%r15), %rdx
	leaq	104(%rbx), %rcx
	movl	$2, %r8d
	movl	$168, %r9d
	movq	%r13, %rdi
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	17920(%rsp), %r14
	leaq	12480(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB20_2
# %bb.1:
	leaq	7744(%rsp), %rdx
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB20_2:
	leaq	18496(%rsp), %r14
	leaq	13376(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB20_4
# %bb.3:
	leaq	7744(%rsp), %rdx
	movl	$4, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB20_4:
	leaq	19072(%rsp), %r14
	leaq	14272(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB20_6
# %bb.5:
	leaq	7744(%rsp), %rdx
	movl	$5, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB20_6:
	leaq	19648(%rsp), %r14
	leaq	15168(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB20_8
# %bb.7:
	leaq	7744(%rsp), %rdx
	movl	$6, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB20_8:
	leaq	20224(%rsp), %r14
	leaq	16064(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB20_10
# %bb.9:
	leaq	7744(%rsp), %rdx
	movl	$7, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB20_10:
	leaq	4704(%rsp), %rdx
	leaq	baskingspot_fastpq_mlkem768_decaps_avx512.tail.19(%rip), %rcx
	leaq	7744(%rsp), %r12
	movl	$15728880, %esi                 # imm = 0xF000F0
	movq	%r12, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	baskingspot_fastpq_mlkem768_decaps_avx512.tail.20(%rip), %rcx
	movl	$201326604, %esi                # imm = 0xC00000C
	movq	%r12, %rdi
	leaq	2304(%r15), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	1560(%r15), %rdx
	leaq	376(%rbx), %rcx
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r12, %rdi
	leaq	9792(%rsp), %rsi
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	14272(%rsp), %rsi
	leaq	2432(%rsp), %rdi
	leaq	3456(%rsp), %r13
	movq	%r13, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	15168(%rsp), %rsi
	leaq	1408(%rsp), %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	16064(%rsp), %rsi
	leaq	384(%rsp), %r14
	movq	%r14, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	13376(%rsp), %rcx
	movl	$3, %r9d
	leaq	6656(%rsp), %rdi
	leaq	17920(%rsp), %rsi
	movq	%r14, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress10_avx512@PLT
	leaq	1696(%r15), %rdx
	leaq	512(%rbx), %rcx
	movl	$2, %r8d
	movl	$168, %r9d
	movq	%r12, %rdi
	leaq	9960(%rsp), %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	21376(%rsp), %r14
	leaq	11584(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB20_12
# %bb.11:
	leaq	7744(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB20_12:
	leaq	20800(%rsp), %r14
	leaq	12480(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB20_14
# %bb.13:
	leaq	7744(%rsp), %rdx
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB20_14:
	leaq	baskingspot_fastpq_mlkem768_decaps_avx512.tail.21(%rip), %rcx
	leaq	7744(%rsp), %r14
	movl	$201326604, %esi                # imm = 0xC00000C
	movq	%r14, %rdi
	leaq	2304(%r15), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	1968(%r15), %rdx
	leaq	784(%rbx), %rcx
	movl	$2, %r8d
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	9792(%rsp), %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	baskingspot_fastpq_mlkem768_decaps_avx512.tail.22(%rip), %rcx
	movl	$7340144, %esi                  # imm = 0x700070
	movq	%r14, %rdi
	leaq	4704(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	10128(%rsp), %rsi
	leaq	224(%rsp), %rdx
	leaq	64(%rsp), %rcx
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r14, %rdi
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	vmovups	10128(%rsp), %ymm0
	vmovaps	%ymm0, 17888(%rsp)
	leaq	6600(%rsp), %rdi
	leaq	11024(%rsp), %rsi
	movl	$32, %edx
	vzeroupper
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	21952(%rsp), %r14
	leaq	11584(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB20_16
# %bb.15:
	leaq	7744(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB20_16:
	addq	$2336, %r15                     # imm = 0x920
	leaq	22528(%rsp), %r14
	leaq	12480(%rsp), %rsi
	xorl	%r13d, %r13d
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB20_18
# %bb.17:
	leaq	7744(%rsp), %rdx
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB20_18:
	leaq	10688(%rsp), %r14
	leaq	6976(%rsp), %rdi
	leaq	19648(%rsp), %rsi
	leaq	13712(%rsp), %rcx
	leaq	384(%rsp), %r12
	movl	$3, %r9d
	movq	%r12, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress10_avx512@PLT
	leaq	7616(%rsp), %rdi
	leaq	15504(%rsp), %rcx
	movl	$3, %r9d
	leaq	23104(%rsp), %rsi
	movq	%r12, %rdx
	leaq	4608(%rsp), %r8
	callq	baskingspot_fastpq_kem_compress4_avx512@PLT
	leaq	7296(%rsp), %rdi
	leaq	21376(%rsp), %rsi
	leaq	14608(%rsp), %rcx
	movl	$3, %r9d
	movq	%r12, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress10_avx512@PLT
	movl	$512, %esi                      # imm = 0x200
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$512, %esi                      # imm = 0x200
	leaq	11584(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$512, %esi                      # imm = 0x200
	leaq	13376(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$512, %esi                      # imm = 0x200
	leaq	14272(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$512, %esi                      # imm = 0x200
	leaq	15168(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$512, %esi                      # imm = 0x200
	leaq	16064(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	vmovdqa	17888(%rsp), %ymm0
	vpxor	(%r15), %ymm0, %ymm0
	vptest	%ymm0, %ymm0
	jne	.LBB20_20
# %bb.19:
	movl	$1088, %r9d                     # imm = 0x440
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	leaq	4672(%rsp), %rsi
	leaq	6600(%rsp), %rdx
	movq	%rbx, %rcx
	leaq	6656(%rsp), %r8
	vzeroupper
	callq	baskingspot_fastpq_kem_select_avx512@PLT
	movl	$1, %r13d
.LBB20_20:
	leaq	7744(%rsp), %rdi
	movl	$2048, %esi                     # imm = 0x800
	vzeroupper
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	leaq	384(%rsp), %rdi
	movl	$7360, %esi                     # imm = 0x1CC0
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	%r13d, %eax
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end20:
	.size	baskingspot_fastpq_mlkem768_decaps_avx512, .Lfunc_end20-baskingspot_fastpq_mlkem768_decaps_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem768_decaps_prepared_avx512 # -- Begin function baskingspot_fastpq_mlkem768_decaps_prepared_avx512
	.globl	baskingspot_fastpq_mlkem768_decaps_prepared_avx512
	.p2align	4
	.type	baskingspot_fastpq_mlkem768_decaps_prepared_avx512,@function
baskingspot_fastpq_mlkem768_decaps_prepared_avx512: # @baskingspot_fastpq_mlkem768_decaps_prepared_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$1408, %rsp                     # imm = 0x580
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r12
	movq	%rsi, %rbx
	movq	%rdi, 24(%rsp)                  # 8-byte Spill
	leaq	6976(%rdx), %rsi
	vmovups	32(%rdx), %ymm0
	vmovaps	%ymm0, 4448(%rsp)
	leaq	6272(%rsp), %rdi
	movl	$32, %edx
	vzeroupper
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	96(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 6400(%rsp)
	vmovups	(%rbx), %ymm0
	vmovups	32(%rbx), %ymm1
	vmovups	64(%rbx), %ymm2
	vmovaps	%ymm2, 6368(%rsp)
	vmovups	%ymm1, 6336(%rsp)
	vmovaps	%ymm0, 6304(%rsp)
	vmovups	1056(%rbx), %ymm0
	vmovaps	%ymm0, 32(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 64(%rsp)
	vmovaps	%ymm0, 128(%rsp)
	vmovaps	%ymm0, 96(%rsp)
	movq	$0, 160(%rsp)
	movb	$31, 64(%rsp)
	movb	$-128, 167(%rsp)
	leaq	4544(%rsp), %r14
	leaq	3264(%rsp), %r13
	movq	%r14, %rdi
	movq	%rbx, %rsi
	movq	%r13, %rdx
	vzeroupper
	callq	baskingspot_fastpq_kem_expand_ntt10_avx512@PLT
	leaq	5120(%rsp), %rdi
	leaq	320(%rbx), %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_kem_expand_ntt10_avx512@PLT
	leaq	5696(%rsp), %rdi
	leaq	640(%rbx), %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_kem_expand_ntt10_avx512@PLT
	leaq	4416(%rsp), %r15
	leaq	7040(%r12), %rdx
	leaq	960(%rbx), %rcx
	movl	$3, %r9d
	movq	%r15, %rdi
	movq	%r14, %rsi
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_recover4_avx512@PLT
	leaq	baskingspot_fastpq_mlkem768_decaps_prepared_avx512.tail(%rip), %rcx
	leaq	7552(%rsp), %r14
	movl	$514, %esi                      # imm = 0x202
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r14, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	9600(%rsp), %r15
	leaq	zeros(%rip), %rcx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r15, %rsi
	leaq	6272(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	4480(%rsp), %rdi
	leaq	10496(%rsp), %rsi
	movl	$64, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	104(%rbx), %rdx
	movl	$7, %ecx
	movq	%r14, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	leaq	4512(%rsp), %rdx
	leaq	baskingspot_fastpq_mlkem768_decaps_prepared_avx512.tail.23(%rip), %rcx
	movl	$16646398, %esi                 # imm = 0xFE00FE
	movq	%r14, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	32(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r15, %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	6408(%rsp), %rdi
	movl	$32, %edx
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	192(%rsp), %r15
	movq	%r15, %rdi
	leaq	10496(%rsp), %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	1216(%rsp), %rdi
	leaq	11392(%rsp), %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	2240(%rsp), %rdi
	leaq	12288(%rsp), %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	64(%r12), %rsi
	leaq	13184(%rsp), %rcx
	movl	$3, %r9d
	leaq	6464(%rsp), %rdi
	movq	%r15, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress10_avx512@PLT
	leaq	6784(%rsp), %rdi
	leaq	1792(%r12), %rsi
	leaq	14080(%rsp), %rcx
	movl	$3, %r9d
	movq	%r15, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress10_avx512@PLT
	leaq	7104(%rsp), %rdi
	leaq	3520(%r12), %rsi
	leaq	14976(%rsp), %r14
	movl	$3, %r9d
	movq	%r15, %rdx
	movq	%r14, %rcx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress10_avx512@PLT
	leaq	7424(%rsp), %rdi
	addq	$5248, %r12                     # imm = 0x1480
	leaq	15872(%rsp), %r13
	movl	$3, %r9d
	movq	%r12, %rsi
	movq	%r15, %rdx
	movq	%r13, %rcx
	leaq	4416(%rsp), %r8
	callq	baskingspot_fastpq_kem_compress4_avx512@PLT
	movl	$192, %esi
	leaq	9600(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	10496(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	11392(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	12288(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	13184(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	14080(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$1088, %r9d                     # imm = 0x440
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	leaq	4480(%rsp), %rsi
	leaq	6408(%rsp), %rdx
	movq	%rbx, %rcx
	leaq	6464(%rsp), %r8
	callq	baskingspot_fastpq_kem_select_avx512@PLT
	movl	$2048, %esi                     # imm = 0x800
	leaq	7552(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$7360, %esi                     # imm = 0x1CC0
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end21:
	.size	baskingspot_fastpq_mlkem768_decaps_prepared_avx512, .Lfunc_end21-baskingspot_fastpq_mlkem768_decaps_prepared_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem1024_keygen_avx512 # -- Begin function baskingspot_fastpq_mlkem1024_keygen_avx512
	.globl	baskingspot_fastpq_mlkem1024_keygen_avx512
	.p2align	4
	.type	baskingspot_fastpq_mlkem1024_keygen_avx512,@function
baskingspot_fastpq_mlkem1024_keygen_avx512: # @baskingspot_fastpq_mlkem1024_keygen_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$3520, %rsp                     # imm = 0xDC0
	.cfi_offset %rbx, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %rbx
	movq	%rsi, %r14
	movq	%rdi, %r15
	movq	%rsp, %rcx
	xorl	%edx, %edx
	movq	%rbx, %r8
	callq	generate4
	leaq	1536(%r14), %rdi
	movl	$1568, %edx                     # imm = 0x620
	movq	%r15, %rsi
	callq	baskingspot_fastpq_memcpy@PLT
	vmovaps	32(%rsp), %ymm0
	vmovups	%ymm0, 3104(%r14)
	addq	$3136, %r14                     # imm = 0xC40
	addq	$32, %rbx
	movl	$32, %edx
	movq	%r14, %rdi
	movq	%rbx, %rsi
	vzeroupper
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	-24(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end22:
	.size	baskingspot_fastpq_mlkem1024_keygen_avx512, .Lfunc_end22-baskingspot_fastpq_mlkem1024_keygen_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function generate4
	.type	generate4,@function
generate4:                              # @generate4
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$3584, %rsp                     # imm = 0xE00
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rcx, %r12
	movq	%rdx, 88(%rsp)                  # 8-byte Spill
	movq	%rsi, 80(%rsp)                  # 8-byte Spill
	movq	%rdi, %rbx
	leaq	generate4.tail(%rip), %rcx
	leaq	256(%rsp), %r14
	movl	$257, %esi                      # imm = 0x101
	movq	%r14, %rdi
	movq	%r8, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2304(%rsp), %r13
	leaq	zeros(%rip), %rdx
	movl	$1, %ecx
	movq	%r14, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	leaq	15680(%rsp), %r15
	movl	$64, %edx
	movq	%r15, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovaps	15680(%rsp), %ymm0
	movq	%rbx, 48(%rsp)                  # 8-byte Spill
	vmovups	%ymm0, 1536(%rbx)
	movl	$3221225664, %eax               # imm = 0xC00000C0
	leaq	1056964671(%rax), %rsi
	leaq	generate4.tail.52(%rip), %rcx
	movq	%r14, %rdi
	movq	%r15, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$771, %r8d                      # imm = 0x303
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r13, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	64(%r12), %rbx
	movl	$3, %edx
	movq	%rbx, %rdi
	movq	%r13, %rsi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB23_2
# %bb.1:
	leaq	256(%rsp), %rdx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	xorl	%ecx, %ecx
	callq	kem_more
.LBB23_2:
	movq	%rbx, 72(%rsp)                  # 8-byte Spill
	leaq	2368(%r12), %r14
	leaq	3200(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB23_4
# %bb.3:
	leaq	256(%rsp), %rdx
	movl	$1, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_4:
	leaq	4672(%r12), %r14
	leaq	4096(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	vmovq	88(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	ja	.LBB23_6
# %bb.5:
	leaq	256(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_6:
	leaq	6976(%r12), %r14
	leaq	4992(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB23_8
# %bb.7:
	leaq	256(%rsp), %rdx
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_8:
	leaq	640(%r12), %r14
	leaq	5888(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB23_10
# %bb.9:
	leaq	256(%rsp), %rdx
	movl	$4, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_10:
	movq	%r14, 64(%rsp)                  # 8-byte Spill
	leaq	2944(%r12), %r14
	leaq	6784(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB23_12
# %bb.11:
	leaq	256(%rsp), %rdx
	movl	$5, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_12:
	leaq	5248(%r12), %r14
	leaq	7680(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB23_14
# %bb.13:
	leaq	256(%rsp), %rdx
	movl	$6, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_14:
	leaq	7552(%r12), %r14
	leaq	8576(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB23_16
# %bb.15:
	leaq	256(%rsp), %rdx
	movl	$7, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_16:
	leaq	15712(%rsp), %rdx
	leaq	generate4.tail.53(%rip), %rcx
	leaq	256(%rsp), %r14
	movl	$4128831, %esi                  # imm = 0x3F003F
	movq	%r14, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	generate4.tail.54(%rip), %rcx
	movl	$3221225664, %esi               # imm = 0xC00000C0
	movq	%r14, %rdi
	leaq	15680(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	zeros(%rip), %rcx
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	2304(%rsp), %r13
	movq	%r13, %rsi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	14464(%rsp), %r14
	leaq	15040(%rsp), %r15
	movq	%r15, %rdi
	movq	%r13, %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_ntt2_avx512@PLT
	leaq	10368(%rsp), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
	vmovq	80(%rsp), %xmm15
	vmovq	%xmm15, %r13
	testq	%r13, %r13
	movq	%r13, %rdi
	cmoveq	%r14, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_pack12_avx512@PLT
	testq	%rbx, %rbx
	je	.LBB23_18
# %bb.17:
	movq	%r15, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	11648(%rbx), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
.LBB23_18:
	leaq	3200(%rsp), %rsi
	movq	%r15, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_ntt2_avx512@PLT
	leaq	11392(%rsp), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
	leaq	384(%r13), %rdi
	testq	%r13, %r13
	cmoveq	%r14, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_pack12_avx512@PLT
	testq	%rbx, %rbx
	je	.LBB23_20
# %bb.19:
	movq	%r15, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	12672(%rbx), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
.LBB23_20:
	leaq	4096(%rsp), %rsi
	movq	%r15, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_ntt2_avx512@PLT
	leaq	12416(%rsp), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
	leaq	768(%r13), %rdi
	testq	%r13, %r13
	cmoveq	%r14, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_pack12_avx512@PLT
	testq	%rbx, %rbx
	je	.LBB23_22
# %bb.21:
	movq	%r15, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	13696(%rbx), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
.LBB23_22:
	movq	%r12, 56(%rsp)                  # 8-byte Spill
	leaq	4992(%rsp), %rsi
	movq	%r15, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_ntt2_avx512@PLT
	leaq	13440(%rsp), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
	leaq	1152(%r13), %rdi
	testq	%r13, %r13
	cmoveq	%r14, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_pack12_avx512@PLT
	testq	%rbx, %rbx
	je	.LBB23_24
# %bb.23:
	movq	%r15, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	addq	$14720, %rbx                    # imm = 0x3980
	movq	%rbx, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
.LBB23_24:
	leaq	15744(%rsp), %r12
	leaq	5888(%rsp), %rsi
	movq	%r12, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_ntt2_avx512@PLT
	leaq	16320(%rsp), %r15
	leaq	6784(%rsp), %rsi
	movq	%r15, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_ntt2_avx512@PLT
	leaq	10368(%rsp), %r13
	movl	$4, %r8d
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	movq	%rbx, %rdi
	vmovq	72(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	movq	%r13, %rdx
	movq	%r12, %rcx
	callq	baskingspot_fastpq_kem_key_row_avx512@PLT
	leaq	384(%rbx), %rdi
	movl	$4, %r8d
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	movq	%r13, %rdx
	movq	%r15, %rcx
	callq	baskingspot_fastpq_kem_key_row_avx512@PLT
	leaq	generate4.tail.55(%rip), %rcx
	leaq	256(%rsp), %r15
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%r15, %rdi
	leaq	15680(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r15, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2472(%rsp), %rsi
	leaq	zeros(%rip), %r12
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%rbx, %rdx
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	generate4.tail.56(%rip), %rcx
	movl	$3145776, %esi                  # imm = 0x300030
	movq	%r15, %rdi
	leaq	15712(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2640(%rsp), %rsi
	leaq	136(%rbx), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	1216(%rbx), %r13
	leaq	7680(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB23_26
# %bb.25:
	leaq	256(%rsp), %rdx
	movl	$6, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_26:
	leaq	3520(%rbx), %r15
	leaq	8576(%rsp), %rsi
	movl	$3, %edx
	movq	%r15, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB23_28
# %bb.27:
	leaq	256(%rsp), %rdx
	movl	$7, %ecx
	movq	%r15, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_28:
	leaq	16896(%rsp), %r15
	leaq	6224(%rsp), %rsi
	movq	%r15, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_ntt2_avx512@PLT
	leaq	17472(%rsp), %r12
	leaq	7120(%rsp), %rsi
	movq	%r12, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_ntt2_avx512@PLT
	leaq	2808(%rsp), %rsi
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %rax
	leaq	272(%rax), %rdx
	leaq	zeros(%rip), %rcx
	leaq	256(%rsp), %rdi
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	5824(%rbx), %r14
	leaq	3368(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB23_30
# %bb.29:
	leaq	256(%rsp), %rdx
	movl	$1, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_30:
	leaq	8128(%rbx), %r14
	leaq	4264(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB23_32
# %bb.31:
	leaq	256(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_32:
	leaq	1792(%rbx), %r14
	leaq	5160(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB23_34
# %bb.33:
	leaq	256(%rsp), %rdx
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_34:
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	768(%rbx), %rdi
	leaq	10368(%rsp), %rdx
	movl	$4, %r8d
	movq	%r13, %rsi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_kem_key_row_avx512@PLT
	leaq	generate4.tail.57(%rip), %rcx
	leaq	256(%rsp), %r15
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%r15, %rdi
	leaq	15680(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	408(%rbx), %rdx
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%r15, %rdi
	leaq	2304(%rsp), %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	4096(%rbx), %r15
	leaq	3200(%rsp), %rsi
	movl	$3, %edx
	movq	%r15, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB23_36
# %bb.35:
	leaq	256(%rsp), %rdx
	movl	$1, %ecx
	movq	%r15, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_36:
	leaq	6400(%rbx), %r15
	leaq	4096(%rsp), %rsi
	movl	$3, %edx
	movq	%r15, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB23_38
# %bb.37:
	leaq	256(%rsp), %rdx
	movl	$2, %ecx
	movq	%r15, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_38:
	leaq	8704(%rbx), %r15
	leaq	4992(%rsp), %rsi
	movl	$3, %edx
	movq	%r15, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB23_40
# %bb.39:
	leaq	256(%rsp), %rdx
	movl	$3, %ecx
	movq	%r15, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_40:
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	1152(%rbx), %rdi
	leaq	10368(%rsp), %r15
	movl	$4, %r8d
	movq	%r14, %rsi
	movq	%r15, %rdx
	movq	%r12, %rcx
	callq	baskingspot_fastpq_kem_key_row_avx512@PLT
	vmovq	1560(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 160(%rsp)
	vmovups	1496(%rbx), %ymm0
	vmovups	1528(%rbx), %ymm1
	vmovaps	%ymm1, 128(%rsp)
	vmovaps	%ymm0, 96(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 168(%rsp)
	vmovups	%ymm0, 200(%rsp)
	movb	$6, 168(%rsp)
	movb	$-128, 231(%rsp)
	addq	$816, %rbx                      # imm = 0x330
	leaq	256(%rsp), %r14
	movl	$5, %ecx
	movq	%r14, %rdi
	leaq	2304(%rsp), %r12
	movq	%r12, %rsi
	movq	%rbx, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	leaq	96(%rsp), %rdx
	movl	$1, %ecx
	movq	%r14, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	vmovaps	(%r12), %ymm0
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovaps	%ymm0, 32(%rax)
	movl	$192, %esi
	movq	%r12, %rdi
	vzeroupper
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	3200(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	4096(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	4992(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$512, %esi                      # imm = 0x200
	leaq	5888(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$512, %esi                      # imm = 0x200
	leaq	6784(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$2048, %esi                     # imm = 0x800
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$7680, %esi                     # imm = 0x1E00
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end23:
	.size	generate4, .Lfunc_end23-generate4
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem1024_keygen_prepared_avx512 # -- Begin function baskingspot_fastpq_mlkem1024_keygen_prepared_avx512
	.globl	baskingspot_fastpq_mlkem1024_keygen_prepared_avx512
	.p2align	4
	.type	baskingspot_fastpq_mlkem1024_keygen_prepared_avx512,@function
baskingspot_fastpq_mlkem1024_keygen_prepared_avx512: # @baskingspot_fastpq_mlkem1024_keygen_prepared_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%rbx
	pushq	%rax
	.cfi_offset %rbx, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %rbx
	movq	%rsi, %r14
	movq	%rdi, %r15
	xorl	%esi, %esi
	movq	%r14, %rdx
	movq	%r14, %rcx
	movq	%rbx, %r8
	callq	generate4
	leaq	9280(%r14), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	9856(%r14), %rdi
	leaq	384(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	10432(%r14), %rdi
	leaq	768(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	11008(%r14), %rdi
	addq	$1152, %r15                     # imm = 0x480
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	addq	$11584, %r14                    # imm = 0x2D40
	addq	$32, %rbx
	movl	$32, %edx
	movq	%r14, %rdi
	movq	%rbx, %rsi
	addq	$8, %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	jmp	baskingspot_fastpq_edge_copy_avx2@PLT # TAILCALL
.Lfunc_end24:
	.size	baskingspot_fastpq_mlkem1024_keygen_prepared_avx512, .Lfunc_end24-baskingspot_fastpq_mlkem1024_keygen_prepared_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem1024_prepare_ek_avx512 # -- Begin function baskingspot_fastpq_mlkem1024_prepare_ek_avx512
	.globl	baskingspot_fastpq_mlkem1024_prepare_ek_avx512
	.p2align	4
	.type	baskingspot_fastpq_mlkem1024_prepare_ek_avx512,@function
baskingspot_fastpq_mlkem1024_prepare_ek_avx512: # @baskingspot_fastpq_mlkem1024_prepare_ek_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r12
	pushq	%rbx
	.cfi_offset %rbx, -48
	.cfi_offset %r12, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %rbx
	movq	%rdi, %r14
	addq	$9280, %rdi                     # imm = 0x2440
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	movq	%rax, %r15
	leaq	9856(%r14), %rdi
	leaq	384(%rbx), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	movq	%rax, %r12
	orq	%r15, %r12
	leaq	10432(%r14), %rdi
	leaq	768(%rbx), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	movq	%rax, %r15
	orq	%r12, %r15
	leaq	11008(%r14), %rdi
	leaq	1152(%rbx), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	movq	%rax, %rcx
	xorl	%eax, %eax
	orq	%r15, %rcx
	jne	.LBB25_2
# %bb.1:
	movq	%r14, %rdi
	movq	%rbx, %rsi
	callq	prepare4
	movl	$1, %eax
.LBB25_2:
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end25:
	.size	baskingspot_fastpq_mlkem1024_prepare_ek_avx512, .Lfunc_end25-baskingspot_fastpq_mlkem1024_prepare_ek_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function prepare4
	.type	prepare4,@function
prepare4:                               # @prepare4
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$2240, %rsp                     # imm = 0x8C0
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %r14
	movq	%rdi, %rbx
	vmovq	1560(%rsi), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 96(%rsp)
	vmovups	1496(%rsi), %ymm0
	vmovups	1528(%rsi), %ymm1
	vmovaps	%ymm1, 64(%rsp)
	vmovaps	%ymm0, 32(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 104(%rsp)
	vmovups	%ymm0, 136(%rsp)
	movb	$6, 104(%rsp)
	movb	$-128, 167(%rsp)
	leaq	1536(%rsi), %r15
	leaq	prepare4.tail(%rip), %rcx
	leaq	192(%rsp), %r13
	movl	$4261413118, %esi               # imm = 0xFE0000FE
	movq	%r13, %rdi
	movq	%r15, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r13, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2240(%rsp), %r12
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r12, %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	64(%rbx), %r13
	leaq	3136(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB26_2
# %bb.1:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB26_2:
	leaq	640(%rbx), %r13
	leaq	4032(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB26_4
# %bb.3:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB26_4:
	leaq	1216(%rbx), %r13
	leaq	4928(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB26_6
# %bb.5:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB26_6:
	leaq	1792(%rbx), %r13
	leaq	5824(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB26_8
# %bb.7:
	leaq	192(%rsp), %rdx
	movl	$4, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB26_8:
	leaq	2368(%rbx), %r13
	leaq	6720(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB26_10
# %bb.9:
	leaq	192(%rsp), %rdx
	movl	$5, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB26_10:
	leaq	2944(%rbx), %r13
	leaq	7616(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB26_12
# %bb.11:
	leaq	192(%rsp), %rdx
	movl	$6, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB26_12:
	leaq	3520(%rbx), %r13
	leaq	8512(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB26_14
# %bb.13:
	leaq	192(%rsp), %rdx
	movl	$7, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB26_14:
	leaq	prepare4.tail.58(%rip), %rcx
	leaq	192(%rsp), %r13
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%r13, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	408(%r14), %rdx
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	4096(%rbx), %r13
	leaq	3136(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB26_16
# %bb.15:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB26_16:
	leaq	4672(%rbx), %r13
	leaq	4032(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB26_18
# %bb.17:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB26_18:
	leaq	5248(%rbx), %r13
	leaq	4928(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB26_20
# %bb.19:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB26_20:
	leaq	prepare4.tail.59(%rip), %rcx
	leaq	192(%rsp), %r13
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%r13, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	816(%r14), %rdx
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	5824(%rbx), %r13
	leaq	3136(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB26_22
# %bb.21:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB26_22:
	leaq	6400(%rbx), %r13
	leaq	4032(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB26_24
# %bb.23:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB26_24:
	leaq	6976(%rbx), %r13
	leaq	4928(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB26_26
# %bb.25:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB26_26:
	leaq	prepare4.tail.60(%rip), %rcx
	leaq	192(%rsp), %r13
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%r13, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	addq	$1224, %r14                     # imm = 0x4C8
	leaq	zeros(%rip), %r15
	movl	$514, %r8d                      # imm = 0x202
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r12, %rsi
	movq	%r14, %rdx
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	2576(%rsp), %rsi
	leaq	32(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	vmovups	2576(%rsp), %ymm0
	vmovups	%ymm0, 32(%rbx)
	leaq	7552(%rbx), %r14
	leaq	3136(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	vzeroupper
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB26_28
# %bb.27:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB26_28:
	leaq	8128(%rbx), %r14
	leaq	4032(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB26_30
# %bb.29:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB26_30:
	addq	$8704, %rbx                     # imm = 0x2200
	leaq	4928(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB26_32
# %bb.31:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB26_32:
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end26:
	.size	prepare4, .Lfunc_end26-prepare4
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem1024_prepare_dk_avx512 # -- Begin function baskingspot_fastpq_mlkem1024_prepare_dk_avx512
	.globl	baskingspot_fastpq_mlkem1024_prepare_dk_avx512
	.p2align	4
	.type	baskingspot_fastpq_mlkem1024_prepare_dk_avx512,@function
baskingspot_fastpq_mlkem1024_prepare_dk_avx512: # @baskingspot_fastpq_mlkem1024_prepare_dk_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$640, %rsp                      # imm = 0x280
	.cfi_offset %rbx, -48
	.cfi_offset %r12, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %r14
	movq	%rdi, %rbx
	leaq	1536(%rsi), %r15
	movq	%r15, %rsi
	callq	prepare4
	vmovdqu	32(%rbx), %ymm0
	vpxor	3104(%r14), %ymm0, %ymm0
	xorl	%eax, %eax
	vptest	%ymm0, %ymm0
	jne	.LBB27_2
# %bb.1:
	leaq	9280(%rbx), %rdi
	movq	%r15, %rsi
	vzeroupper
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	9856(%rbx), %rdi
	leaq	1920(%r14), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	10432(%rbx), %rdi
	leaq	2304(%r14), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	11008(%rbx), %rdi
	leaq	2688(%r14), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	11584(%rbx), %rdi
	leaq	3136(%r14), %rsi
	movl	$32, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	11648(%rbx), %r12
	movq	%rsp, %r15
	movq	%r15, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	movq	%r12, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
	leaq	384(%r14), %rsi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	12672(%rbx), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
	leaq	768(%r14), %rsi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	13696(%rbx), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
	addq	$1152, %r14                     # imm = 0x480
	movq	%r15, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	addq	$14720, %rbx                    # imm = 0x3980
	movq	%rbx, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512@PLT
	movl	$576, %esi                      # imm = 0x240
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$1, %eax
.LBB27_2:
	leaq	-32(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	vzeroupper
	retq
.Lfunc_end27:
	.size	baskingspot_fastpq_mlkem1024_prepare_dk_avx512, .Lfunc_end27-baskingspot_fastpq_mlkem1024_prepare_dk_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem1024_encaps_avx512 # -- Begin function baskingspot_fastpq_mlkem1024_encaps_avx512
	.globl	baskingspot_fastpq_mlkem1024_encaps_avx512
	.p2align	4
	.type	baskingspot_fastpq_mlkem1024_encaps_avx512,@function
baskingspot_fastpq_mlkem1024_encaps_avx512: # @baskingspot_fastpq_mlkem1024_encaps_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$2816, %rsp                     # imm = 0xB00
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rcx, 24(%rsp)                  # 8-byte Spill
	movq	%rdx, %r12
	movq	%rsi, %rbx
	movq	%rdi, %r13
	leaq	19584(%rsp), %rdi
	movq	%rdx, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	movq	%rax, %r14
	leaq	20160(%rsp), %rdi
	leaq	384(%r12), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	movq	%rax, %r15
	orq	%r14, %r15
	leaq	20736(%rsp), %rdi
	leaq	768(%r12), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	movq	%rax, %r14
	orq	%r15, %r14
	leaq	21312(%rsp), %rdi
	leaq	1152(%r12), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	movq	%rax, %rcx
	xorl	%eax, %eax
	orq	%r14, %rcx
	jne	.LBB28_34
# %bb.1:
	movq	%rbx, 16(%rsp)                  # 8-byte Spill
	movq	%r13, 8(%rsp)                   # 8-byte Spill
	leaq	27136(%rsp), %rdi
	movl	$32, %edx
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	1560(%r12), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 96(%rsp)
	vmovups	1496(%r12), %ymm0
	vmovups	1528(%r12), %ymm1
	vmovaps	%ymm1, 64(%rsp)
	vmovaps	%ymm0, 32(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 104(%rsp)
	vmovups	%ymm0, 136(%rsp)
	movb	$6, 104(%rsp)
	movb	$-128, 167(%rsp)
	leaq	1536(%r12), %r14
	leaq	baskingspot_fastpq_mlkem1024_encaps_avx512.tail(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$4261413118, %esi               # imm = 0xFE0000FE
	movq	%rbx, %rdi
	movq	%r14, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%rbx, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2240(%rsp), %r13
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	10368(%rsp), %rbx
	leaq	3136(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB28_3
# %bb.2:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_3:
	leaq	10944(%rsp), %rbx
	leaq	4032(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB28_5
# %bb.4:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_5:
	leaq	11520(%rsp), %rbx
	leaq	4928(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB28_7
# %bb.6:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_7:
	leaq	12096(%rsp), %rbx
	leaq	5824(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB28_9
# %bb.8:
	leaq	192(%rsp), %rdx
	movl	$4, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_9:
	leaq	12672(%rsp), %rbx
	leaq	6720(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB28_11
# %bb.10:
	leaq	192(%rsp), %rdx
	movl	$5, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_11:
	leaq	13248(%rsp), %rbx
	leaq	7616(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB28_13
# %bb.12:
	leaq	192(%rsp), %rdx
	movl	$6, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_13:
	leaq	13824(%rsp), %rbx
	leaq	8512(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB28_15
# %bb.14:
	leaq	192(%rsp), %rdx
	movl	$7, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_15:
	leaq	baskingspot_fastpq_mlkem1024_encaps_avx512.tail.24(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	408(%r12), %rdx
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	14400(%rsp), %rbx
	leaq	3136(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB28_17
# %bb.16:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_17:
	leaq	14976(%rsp), %rbx
	leaq	4032(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB28_19
# %bb.18:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_19:
	leaq	15552(%rsp), %rbx
	leaq	4928(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB28_21
# %bb.20:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_21:
	leaq	baskingspot_fastpq_mlkem1024_encaps_avx512.tail.25(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	816(%r12), %rdx
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	16128(%rsp), %rbx
	leaq	3136(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB28_23
# %bb.22:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_23:
	leaq	16704(%rsp), %rbx
	leaq	4032(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB28_25
# %bb.24:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_25:
	leaq	17280(%rsp), %rbx
	leaq	4928(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB28_27
# %bb.26:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_27:
	addq	$1224, %r12                     # imm = 0x4C8
	leaq	192(%rsp), %r15
	movl	$2, %ecx
	movq	%r15, %rdi
	movq	%r13, %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	leaq	baskingspot_fastpq_mlkem1024_encaps_avx512.tail.26(%rip), %rcx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%r15, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	zeros(%rip), %r12
	leaq	32(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%r13, %rsi
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	vmovaps	(%r13), %ymm0
	vmovaps	%ymm0, 27168(%rsp)
	leaq	baskingspot_fastpq_mlkem1024_encaps_avx512.tail.27(%rip), %rcx
	movl	$257, %esi                      # imm = 0x101
	movq	%r15, %rdi
	leaq	27136(%rsp), %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	leaq	2408(%rsp), %rbx
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%rbx, %rsi
	movq	%r12, %rdx
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	27200(%rsp), %rdi
	movl	$64, %edx
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	27232(%rsp), %r14
	leaq	baskingspot_fastpq_mlkem1024_encaps_avx512.tail.28(%rip), %rcx
	movl	$65537, %esi                    # imm = 0x10001
	movq	%r15, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2576(%rsp), %rbx
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%rbx, %rsi
	movq	%r12, %rdx
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	17856(%rsp), %r15
	leaq	3136(%rsp), %rsi
	movl	$3, %edx
	movq	%r15, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB28_29
# %bb.28:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%r15, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_29:
	leaq	18432(%rsp), %r15
	leaq	4032(%rsp), %rsi
	movl	$3, %edx
	movq	%r15, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB28_31
# %bb.30:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%r15, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_31:
	leaq	19008(%rsp), %r15
	leaq	4928(%rsp), %rsi
	movl	$3, %edx
	movq	%r15, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB28_33
# %bb.32:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%r15, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_33:
	leaq	25984(%rsp), %r15
	leaq	21888(%rsp), %r12
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	baskingspot_fastpq_mlkem1024_encaps_avx512.tail.29(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$16711935, %esi                 # imm = 0xFF00FF
	movq	%rbx, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	zeros(%rip), %rcx
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %r14
	movq	%r13, %rsi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	22912(%rsp), %rdi
	movq	%r13, %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	23936(%rsp), %rdi
	leaq	3136(%rsp), %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	24960(%rsp), %rdi
	leaq	4032(%rsp), %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	4928(%rsp), %rcx
	movl	$4, %r9d
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r15
	movq	%r15, %rdi
	leaq	10368(%rsp), %rsi
	movq	%r12, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress11_avx512@PLT
	leaq	352(%r15), %rdi
	leaq	12672(%rsp), %rsi
	leaq	5824(%rsp), %rcx
	movl	$4, %r9d
	movq	%r12, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress11_avx512@PLT
	leaq	704(%r15), %rdi
	leaq	14976(%rsp), %rsi
	leaq	6720(%rsp), %rcx
	movl	$4, %r9d
	movq	%r12, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress11_avx512@PLT
	leaq	1056(%r15), %rdi
	leaq	17280(%rsp), %rsi
	leaq	7616(%rsp), %r13
	movl	$4, %r9d
	movq	%r12, %rdx
	movq	%r13, %rcx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress11_avx512@PLT
	addq	$1408, %r15                     # imm = 0x580
	leaq	8512(%rsp), %rbx
	movl	$4, %r9d
	movq	%r15, %rdi
	leaq	19584(%rsp), %rsi
	movq	%r12, %rdx
	movq	%rbx, %rcx
	leaq	27136(%rsp), %r8
	callq	baskingspot_fastpq_kem_compress5_avx512@PLT
	movl	$512, %esi                      # imm = 0x200
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	3136(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	4032(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	4928(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	5824(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	6720(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$32, %edx
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	leaq	27200(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$2048, %esi                     # imm = 0x800
	leaq	192(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$5376, %esi                     # imm = 0x1500
	movq	%r12, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$1, %eax
.LBB28_34:
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end28:
	.size	baskingspot_fastpq_mlkem1024_encaps_avx512, .Lfunc_end28-baskingspot_fastpq_mlkem1024_encaps_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512 # -- Begin function baskingspot_fastpq_mlkem1024_encaps_prepared_avx512
	.globl	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512
	.p2align	4
	.type	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512,@function
baskingspot_fastpq_mlkem1024_encaps_prepared_avx512: # @baskingspot_fastpq_mlkem1024_encaps_prepared_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$3392, %rsp                     # imm = 0xD40
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r15
	movq	%rsi, 56(%rsp)                  # 8-byte Spill
	movq	%rdi, %rbx
	leaq	15424(%rsp), %r14
	movl	$32, %edx
	movq	%r14, %rdi
	movq	%rcx, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovaps	32(%r15), %ymm0
	vmovaps	%ymm0, 15456(%rsp)
	leaq	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512.tail(%rip), %rcx
	leaq	64(%rsp), %r12
	movl	$257, %esi                      # imm = 0x101
	movq	%r12, %rdi
	movq	%r14, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	leaq	2112(%rsp), %r13
	leaq	zeros(%rip), %r14
	movl	$1, %ecx
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	leaq	15488(%rsp), %rdi
	movl	$64, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	15520(%rsp), %rdx
	leaq	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512.tail.30(%rip), %rcx
	movl	$65537, %esi                    # imm = 0x10001
	movq	%r12, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run1_avx512@PLT
	leaq	14272(%rsp), %r14
	leaq	10176(%rsp), %rdi
	movq	%r13, %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512.tail.31(%rip), %rcx
	movl	$16711935, %esi                 # imm = 0xFF00FF
	movq	%r12, %rdi
	leaq	15520(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r13, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	11200(%rsp), %rdi
	movq	%r13, %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	12224(%rsp), %rdi
	leaq	3008(%rsp), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	13248(%rsp), %rdi
	leaq	3904(%rsp), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	64(%r15), %rsi
	leaq	4800(%rsp), %rcx
	movl	$4, %r9d
	movq	%rbx, %rdi
	leaq	10176(%rsp), %r13
	movq	%r13, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress11_avx512@PLT
	leaq	352(%rbx), %rdi
	leaq	2368(%r15), %rsi
	leaq	5696(%rsp), %rcx
	movl	$4, %r9d
	movq	%r13, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress11_avx512@PLT
	leaq	704(%rbx), %rdi
	leaq	4672(%r15), %rsi
	leaq	6592(%rsp), %rcx
	movl	$4, %r9d
	movq	%r13, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress11_avx512@PLT
	leaq	1056(%rbx), %rdi
	leaq	6976(%r15), %rsi
	leaq	7488(%rsp), %r12
	movl	$4, %r9d
	movq	%r13, %rdx
	movq	%r12, %rcx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress11_avx512@PLT
	addq	$1408, %rbx                     # imm = 0x580
	addq	$9280, %r15                     # imm = 0x2440
	leaq	8384(%rsp), %r14
	movl	$4, %r9d
	movq	%rbx, %rdi
	movq	%r15, %rsi
	movq	%r13, %rdx
	movq	%r14, %rcx
	leaq	15424(%rsp), %r8
	callq	baskingspot_fastpq_kem_compress5_avx512@PLT
	movl	$192, %esi
	leaq	2112(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	3008(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	3904(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	4800(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	5696(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	6592(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	movq	%r12, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$32, %edx
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	leaq	15488(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$2048, %esi                     # imm = 0x800
	leaq	64(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$5376, %esi                     # imm = 0x1500
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end29:
	.size	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512, .Lfunc_end29-baskingspot_fastpq_mlkem1024_encaps_prepared_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem1024_decaps_avx512 # -- Begin function baskingspot_fastpq_mlkem1024_decaps_avx512
	.globl	baskingspot_fastpq_mlkem1024_decaps_avx512
	.p2align	4
	.type	baskingspot_fastpq_mlkem1024_decaps_avx512,@function
baskingspot_fastpq_mlkem1024_decaps_avx512: # @baskingspot_fastpq_mlkem1024_decaps_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$3008, %rsp                     # imm = 0xBC0
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r15
	movq	%rsi, %rbx
	movq	%rdi, 56(%rsp)                  # 8-byte Spill
	leaq	15872(%rsp), %r14
	leaq	3136(%rdx), %rsi
	vmovups	3104(%rdx), %ymm0
	vmovaps	%ymm0, 15776(%rsp)
	leaq	18176(%rsp), %rdi
	movl	$32, %edx
	vzeroupper
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	96(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 18304(%rsp)
	vmovups	(%rbx), %ymm0
	vmovups	32(%rbx), %ymm1
	vmovups	64(%rbx), %ymm2
	vmovaps	%ymm2, 18272(%rsp)
	vmovups	%ymm1, 18240(%rsp)
	vmovaps	%ymm0, 18208(%rsp)
	vmovups	1464(%rbx), %ymm0
	vmovups	1496(%rbx), %ymm1
	vmovups	1528(%rbx), %ymm2
	vmovaps	%ymm0, 64(%rsp)
	vmovaps	%ymm1, 96(%rsp)
	vmovaps	%ymm2, 128(%rsp)
	vmovq	1560(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 160(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 168(%rsp)
	movb	$31, 168(%rsp)
	movb	$-128, 199(%rsp)
	vmovups	3032(%r15), %ymm1
	vmovups	3064(%r15), %ymm2
	vmovaps	%ymm2, 256(%rsp)
	vmovq	3096(%r15), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 288(%rsp)
	vmovaps	%ymm1, 224(%rsp)
	vmovups	%ymm0, 296(%rsp)
	vmovups	%ymm0, 328(%rsp)
	movb	$6, 296(%rsp)
	movb	$-128, 359(%rsp)
	movq	%r14, %rdi
	movq	%r15, %rsi
	vzeroupper
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	16448(%rsp), %rdi
	leaq	384(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	17024(%rsp), %rdi
	leaq	768(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	17600(%rsp), %rdi
	leaq	1152(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	1536(%r15), %r13
	leaq	29248(%rsp), %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	29824(%rsp), %rdi
	leaq	1920(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	30400(%rsp), %rdi
	leaq	2304(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	30976(%rsp), %rdi
	leaq	2688(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512@PLT
	leaq	14592(%rsp), %r14
	leaq	10496(%rsp), %r12
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_expand_prepare11_avx512@PLT
	leaq	11520(%rsp), %rdi
	leaq	352(%rbx), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_expand_prepare11_avx512@PLT
	leaq	12544(%rsp), %rdi
	leaq	704(%rbx), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_expand_prepare11_avx512@PLT
	leaq	13568(%rsp), %rdi
	leaq	1056(%rbx), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_expand_prepare11_avx512@PLT
	leaq	15744(%rsp), %rdi
	leaq	1408(%rbx), %rcx
	movl	$4, %r9d
	leaq	15872(%rsp), %rsi
	movq	%r12, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_recover5_avx512@PLT
	leaq	3072(%r15), %r12
	leaq	baskingspot_fastpq_mlkem1024_decaps_avx512.tail(%rip), %rcx
	leaq	384(%rsp), %r14
	movl	$4227858684, %esi               # imm = 0xFC0000FC
	movq	%r14, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	nothing(%rip), %rcx
	movl	$3, %esi
	movq	%r14, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2432(%rsp), %rsi
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r13, %rdx
	leaq	18176(%rsp), %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	2600(%rsp), %rsi
	leaq	1672(%r15), %rdx
	leaq	104(%rbx), %rcx
	movl	$2, %r8d
	movl	$168, %r9d
	movq	%r14, %rdi
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	20032(%rsp), %r14
	leaq	4224(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB30_2
# %bb.1:
	leaq	384(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_2:
	leaq	20608(%rsp), %r14
	leaq	5120(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB30_4
# %bb.3:
	leaq	384(%rsp), %rdx
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_4:
	leaq	21184(%rsp), %r14
	leaq	6016(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB30_6
# %bb.5:
	leaq	384(%rsp), %rdx
	movl	$4, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_6:
	leaq	21760(%rsp), %r14
	leaq	6912(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB30_8
# %bb.7:
	leaq	384(%rsp), %rdx
	movl	$5, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_8:
	leaq	22336(%rsp), %r14
	leaq	7808(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB30_10
# %bb.9:
	leaq	384(%rsp), %rdx
	movl	$6, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_10:
	leaq	22912(%rsp), %r14
	leaq	8704(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB30_12
# %bb.11:
	leaq	384(%rsp), %rdx
	movl	$7, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_12:
	leaq	baskingspot_fastpq_mlkem1024_decaps_avx512.tail.32(%rip), %rcx
	leaq	384(%rsp), %r14
	movl	$4227858684, %esi               # imm = 0xFC0000FC
	movq	%r14, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	1944(%r15), %rdx
	leaq	376(%rbx), %rcx
	movl	$3, %r8d
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	2432(%rsp), %rsi
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	23488(%rsp), %r14
	leaq	4224(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB30_14
# %bb.13:
	leaq	384(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_14:
	leaq	24064(%rsp), %r14
	leaq	5120(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB30_16
# %bb.15:
	leaq	384(%rsp), %rdx
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_16:
	leaq	24640(%rsp), %r14
	leaq	6016(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB30_18
# %bb.17:
	leaq	384(%rsp), %rdx
	movl	$4, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_18:
	leaq	25216(%rsp), %r14
	leaq	6912(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB30_20
# %bb.19:
	leaq	384(%rsp), %rdx
	movl	$5, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_20:
	leaq	25792(%rsp), %r14
	leaq	7808(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB30_22
# %bb.21:
	leaq	384(%rsp), %rdx
	movl	$6, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_22:
	leaq	26368(%rsp), %r14
	leaq	8704(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB30_24
# %bb.23:
	leaq	384(%rsp), %rdx
	movl	$7, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_24:
	leaq	baskingspot_fastpq_mlkem1024_decaps_avx512.tail.33(%rip), %rcx
	leaq	384(%rsp), %r12
	movl	$1028, %esi                     # imm = 0x404
	movq	%r12, %rdi
	leaq	15744(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	leaq	2352(%r15), %rdx
	leaq	784(%rbx), %rcx
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r12, %rdi
	leaq	2432(%rsp), %r14
	movq	%r14, %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	15808(%rsp), %rdi
	leaq	4224(%rsp), %r13
	movl	$64, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	15840(%rsp), %rdx
	leaq	baskingspot_fastpq_mlkem1024_decaps_avx512.tail.34(%rip), %rcx
	movl	$3932220, %esi                  # imm = 0x3C003C
	movq	%r12, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$4227858684, %esi               # imm = 0xFC0000FC
	addq	$-1006633020, %rsi              # imm = 0xC3FFFFC4
	leaq	baskingspot_fastpq_mlkem1024_decaps_avx512.tail.35(%rip), %rcx
	movq	%r12, %rdi
	leaq	3072(%r15), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2488(%r15), %rdx
	leaq	920(%rbx), %rcx
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	10496(%rsp), %rdi
	movq	%r13, %rsi
	leaq	14592(%rsp), %r14
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	5120(%rsp), %rsi
	leaq	11520(%rsp), %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	6016(%rsp), %rsi
	leaq	12544(%rsp), %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	6912(%rsp), %rsi
	leaq	13568(%rsp), %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	baskingspot_fastpq_mlkem1024_decaps_avx512.tail.36(%rip), %rcx
	movl	$1835036, %esi                  # imm = 0x1C001C
	movq	%r12, %rdi
	leaq	15840(%rsp), %r14
	movq	%r14, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2624(%r15), %rdx
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r12, %rdi
	leaq	2600(%rsp), %rsi
	leaq	1056(%rbx), %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	4392(%rsp), %rcx
	movl	$4, %r9d
	leaq	18368(%rsp), %rdi
	leaq	20032(%rsp), %rsi
	leaq	10496(%rsp), %r13
	movq	%r13, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress11_avx512@PLT
	leaq	18720(%rsp), %rdi
	leaq	22336(%rsp), %rsi
	leaq	5288(%rsp), %rcx
	movl	$4, %r9d
	movq	%r13, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress11_avx512@PLT
	leaq	19072(%rsp), %rdi
	leaq	24640(%rsp), %rsi
	leaq	6184(%rsp), %rcx
	movl	$4, %r9d
	movq	%r13, %rdx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress11_avx512@PLT
	leaq	baskingspot_fastpq_mlkem1024_decaps_avx512.tail.37(%rip), %rcx
	movl	$3145776, %esi                  # imm = 0x300030
	movq	%r12, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	baskingspot_fastpq_mlkem1024_decaps_avx512.tail.38(%rip), %rcx
	movl	$201326604, %esi                # imm = 0xC00000C
	movq	%r12, %rdi
	leaq	3072(%r15), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2768(%rsp), %rsi
	leaq	2760(%r15), %rdx
	leaq	1192(%rbx), %rcx
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r12, %rdi
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	26944(%rsp), %r14
	leaq	7808(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB30_26
# %bb.25:
	leaq	384(%rsp), %rdx
	movl	$6, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_26:
	leaq	27520(%rsp), %r14
	leaq	8704(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB30_28
# %bb.27:
	leaq	384(%rsp), %rdx
	movl	$7, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_28:
	leaq	19776(%rsp), %rdi
	leaq	6352(%rsp), %rcx
	leaq	10496(%rsp), %rdx
	movl	$4, %r9d
	leaq	29248(%rsp), %rsi
	leaq	15744(%rsp), %r8
	callq	baskingspot_fastpq_kem_compress5_avx512@PLT
	leaq	2936(%rsp), %rsi
	leaq	2896(%r15), %rdx
	leaq	1328(%rbx), %rcx
	leaq	384(%rsp), %r14
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r14, %rdi
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	3104(%rsp), %rsi
	leaq	224(%rsp), %rdx
	leaq	64(%rsp), %rcx
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r14, %rdi
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	vmovaps	3104(%rsp), %ymm0
	vmovaps	%ymm0, 20000(%rsp)
	leaq	18312(%rsp), %r14
	leaq	4000(%rsp), %rsi
	movl	$32, %edx
	movq	%r14, %rdi
	vzeroupper
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	28672(%rsp), %r12
	leaq	4560(%rsp), %rsi
	movl	$3, %edx
	movq	%r12, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB30_30
# %bb.29:
	leaq	384(%rsp), %rdx
	movl	$2, %ecx
	movq	%r12, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_30:
	addq	$3104, %r15                     # imm = 0xC20
	leaq	28096(%rsp), %r13
	leaq	5456(%rsp), %rsi
	xorl	%r12d, %r12d
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	cmpq	$255, %rax
	ja	.LBB30_32
# %bb.31:
	leaq	384(%rsp), %rdx
	movl	$3, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_32:
	leaq	3328(%rsp), %r13
	leaq	19424(%rsp), %rdi
	leaq	26944(%rsp), %rsi
	leaq	7248(%rsp), %rcx
	leaq	10496(%rsp), %rdx
	movl	$4, %r9d
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress11_avx512@PLT
	movl	$896, %esi                      # imm = 0x380
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	4224(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	5120(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$512, %esi                      # imm = 0x200
	leaq	6016(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$512, %esi                      # imm = 0x200
	leaq	6912(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	vmovdqa	20000(%rsp), %ymm0
	vpxor	(%r15), %ymm0, %ymm0
	vptest	%ymm0, %ymm0
	jne	.LBB30_34
# %bb.33:
	movl	$1568, %r9d                     # imm = 0x620
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	leaq	15808(%rsp), %rsi
	movq	%r14, %rdx
	movq	%rbx, %rcx
	leaq	18368(%rsp), %r8
	vzeroupper
	callq	baskingspot_fastpq_kem_select_avx512@PLT
	movl	$1, %r12d
.LBB30_34:
	leaq	384(%rsp), %rdi
	movl	$2048, %esi                     # imm = 0x800
	vzeroupper
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	leaq	10496(%rsp), %rdi
	movl	$9472, %esi                     # imm = 0x2500
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	%r12d, %eax
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end30:
	.size	baskingspot_fastpq_mlkem1024_decaps_avx512, .Lfunc_end30-baskingspot_fastpq_mlkem1024_decaps_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512 # -- Begin function baskingspot_fastpq_mlkem1024_decaps_prepared_avx512
	.globl	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512
	.p2align	4
	.type	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512,@function
baskingspot_fastpq_mlkem1024_decaps_prepared_avx512: # @baskingspot_fastpq_mlkem1024_decaps_prepared_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$3520, %rsp                     # imm = 0xDC0
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r12
	movq	%rsi, %rbx
	movq	%rdi, 24(%rsp)                  # 8-byte Spill
	leaq	11584(%rdx), %rsi
	vmovups	32(%rdx), %ymm0
	vmovaps	%ymm0, 5472(%rsp)
	leaq	7872(%rsp), %r15
	movl	$32, %edx
	movq	%r15, %rdi
	vzeroupper
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	96(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 8000(%rsp)
	vmovups	(%rbx), %ymm0
	vmovups	32(%rbx), %ymm1
	vmovups	64(%rbx), %ymm2
	vmovaps	%ymm2, 7968(%rsp)
	vmovups	%ymm1, 7936(%rsp)
	vmovaps	%ymm0, 7904(%rsp)
	vmovups	1464(%rbx), %ymm0
	vmovups	1496(%rbx), %ymm1
	vmovups	1528(%rbx), %ymm2
	vmovaps	%ymm0, 32(%rsp)
	vmovaps	%ymm1, 64(%rsp)
	vmovaps	%ymm2, 96(%rsp)
	vmovq	1560(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 128(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 136(%rsp)
	movb	$31, 136(%rsp)
	movb	$-128, 167(%rsp)
	leaq	5568(%rsp), %r13
	leaq	4288(%rsp), %r14
	movq	%r13, %rdi
	movq	%rbx, %rsi
	movq	%r14, %rdx
	vzeroupper
	callq	baskingspot_fastpq_kem_expand_ntt11_avx512@PLT
	leaq	6144(%rsp), %rdi
	leaq	352(%rbx), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_expand_ntt11_avx512@PLT
	leaq	6720(%rsp), %rdi
	leaq	704(%rbx), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_expand_ntt11_avx512@PLT
	leaq	7296(%rsp), %rdi
	leaq	1056(%rbx), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_expand_ntt11_avx512@PLT
	leaq	5440(%rsp), %r14
	leaq	11648(%r12), %rdx
	leaq	1408(%rbx), %rcx
	movl	$4, %r9d
	movq	%r14, %rdi
	movq	%r13, %rsi
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_recover5_avx512@PLT
	leaq	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512.tail(%rip), %rcx
	leaq	9664(%rsp), %r13
	movl	$514, %esi                      # imm = 0x202
	movq	%r13, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r13, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	11712(%rsp), %r14
	leaq	zeros(%rip), %rcx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r14, %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	5504(%rsp), %rdi
	leaq	12608(%rsp), %r15
	movl	$64, %edx
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	5536(%rsp), %rdx
	leaq	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512.tail.39(%rip), %rcx
	movl	$917518, %esi                   # imm = 0xE000E
	movq	%r13, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	104(%rbx), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r14, %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	192(%rsp), %rdi
	movq	%r15, %rsi
	leaq	4288(%rsp), %r15
	movq	%r15, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	1216(%rsp), %rdi
	leaq	13504(%rsp), %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	2240(%rsp), %rdi
	leaq	14400(%rsp), %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512.tail.40(%rip), %rcx
	movl	$917518, %esi                   # imm = 0xE000E
	movq	%r13, %rdi
	leaq	5536(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	240(%rbx), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r14, %rsi
	movq	%r14, %r15
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	3264(%rsp), %rdi
	leaq	12608(%rsp), %r13
	movq	%r13, %rsi
	leaq	4288(%rsp), %rdx
	callq	baskingspot_fastpq_kem_noise_prepare2_avx512@PLT
	leaq	64(%r12), %rsi
	movl	$4, %r9d
	leaq	8064(%rsp), %rdi
	leaq	192(%rsp), %r14
	movq	%r14, %rdx
	leaq	13504(%rsp), %rcx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress11_avx512@PLT
	leaq	8416(%rsp), %rdi
	leaq	2368(%r12), %rsi
	movl	$4, %r9d
	movq	%r14, %rdx
	leaq	14400(%rsp), %rcx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress11_avx512@PLT
	leaq	376(%rbx), %rdx
	movl	$8, %ecx
	leaq	9664(%rsp), %r14
	movq	%r14, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	leaq	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512.tail.41(%rip), %rcx
	movl	$917518, %esi                   # imm = 0xE000E
	movq	%r14, %rdi
	leaq	5536(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	32(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r15, %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	8008(%rsp), %rdi
	movl	$32, %edx
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	8768(%rsp), %rdi
	leaq	4672(%r12), %rsi
	movl	$4, %r9d
	leaq	192(%rsp), %r14
	movq	%r14, %rdx
	movq	%r13, %rcx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress11_avx512@PLT
	leaq	9120(%rsp), %rdi
	leaq	6976(%r12), %rsi
	movl	$4, %r9d
	movq	%r14, %rdx
	leaq	13504(%rsp), %r13
	movq	%r13, %rcx
	xorl	%r8d, %r8d
	callq	baskingspot_fastpq_kem_compress11_avx512@PLT
	leaq	9472(%rsp), %rdi
	addq	$9280, %r12                     # imm = 0x2440
	movl	$4, %r9d
	movq	%r12, %rsi
	movq	%r14, %rdx
	leaq	14400(%rsp), %r12
	movq	%r12, %rcx
	leaq	5440(%rsp), %r8
	callq	baskingspot_fastpq_kem_compress5_avx512@PLT
	movl	$192, %esi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	leaq	12608(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$192, %esi
	movq	%r12, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$1568, %r9d                     # imm = 0x620
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	leaq	5504(%rsp), %rsi
	leaq	8008(%rsp), %rdx
	movq	%rbx, %rcx
	leaq	8064(%rsp), %r8
	callq	baskingspot_fastpq_kem_select_avx512@PLT
	movl	$2048, %esi                     # imm = 0x800
	leaq	9664(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$9472, %esi                     # imm = 0x2500
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end31:
	.size	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512, .Lfunc_end31-baskingspot_fastpq_mlkem1024_decaps_prepared_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa_mu_avx512 # -- Begin function baskingspot_fastpq_mldsa_mu_avx512
	.globl	baskingspot_fastpq_mldsa_mu_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa_mu_avx512,@function
baskingspot_fastpq_mldsa_mu_avx512:     # @baskingspot_fastpq_mldsa_mu_avx512
	.cfi_startproc
# %bb.0:
	cmpq	$256, %r8                       # imm = 0x100
	setae	%r10b
	cmpl	$2, %edx
	setae	%r11b
	xorl	%eax, %eax
	orb	%r10b, %r11b
	jne	.LBB32_2
# %bb.1:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r14
	pushq	%rbx
	andq	$-64, %rsp
	subq	$320, %rsp                      # imm = 0x140
	.cfi_offset %rbx, -32
	.cfi_offset %r14, -24
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, (%rsp)
	leaq	64(%rsp), %rbx
	movq	%rdi, %r14
	movq	%rbx, %rdi
	callq	message_state
	leaq	nothing(%rip), %rsi
	movl	$1, %edx
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_keccak_one136_avx512@PLT
	movl	$64, %edx
	movq	%r14, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$1, %eax
	leaq	-16(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	.cfi_restore %rbx
	.cfi_restore %r14
	.cfi_restore %rbp
.LBB32_2:
	retq
.Lfunc_end32:
	.size	baskingspot_fastpq_mldsa_mu_avx512, .Lfunc_end32-baskingspot_fastpq_mldsa_mu_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function message_state
	.type	message_state,@function
message_state:                          # @message_state
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	subq	$584, %rsp                      # imm = 0x248
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%r8, %r14
	movq	%rdi, %rbx
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %r12
	leal	201(%r8), %eax
	movzwl	%ax, %edi
	imull	$61681, %edi, %edi              # imm = 0xF0F1
	shrl	$23, %edi
	movl	%edi, %r8d
	shll	$7, %edi
	leal	(%rdi,%r8,8), %edi
	subl	%eax, %edi
	addl	$135, %edi
	testq	%r12, %r12
	leaq	-624(%rbp), %r15
	cmovneq	%r9, %r15
	movzwl	%di, %r13d
	vmovups	(%rsi), %ymm0
	vmovups	32(%rsi), %ymm1
	vmovups	%ymm1, -592(%rbp)
	vmovups	%ymm0, -624(%rbp)
	movb	%dl, -560(%rbp)
	movb	%r14b, -559(%rbp)
	testq	%r14, %r14
	je	.LBB33_2
# %bb.1:
	leaq	-558(%rbp), %rdi
	movq	%rcx, %rsi
	movq	%r14, %rdx
	vzeroupper
	callq	baskingspot_fastpq_memcpy@PLT
.LBB33_2:
	addq	$66, %r14
	cmpq	%r13, %r12
	cmovbq	%r12, %r13
	testq	%r13, %r13
	je	.LBB33_4
# %bb.3:
	leaq	(%r14,%rbp), %rdi
	addq	$-624, %rdi                     # imm = 0xFD90
	movq	%r15, %rsi
	movq	%r13, %rdx
	vzeroupper
	callq	baskingspot_fastpq_memcpy@PLT
.LBB33_4:
	addq	%r13, %r14
	cmpq	$135, %r14
	ja	.LBB33_6
# %bb.5:
	leaq	-208(%rbp), %rdi
	leaq	-624(%rbp), %rsi
	movq	%r14, %rdx
	vzeroupper
	callq	baskingspot_fastpq_memcpy@PLT
	leaq	(%r14,%rbp), %rdi
	addq	$-208, %rdi
	movl	$136, %edx
	subq	%r14, %rdx
	xorl	%esi, %esi
	callq	baskingspot_fastpq_memset@PLT
	movb	$31, -208(%rbp,%r14)
	vpinsrb	$0, -73(%rbp), %xmm15, %xmm15
	vmovd	%xmm15, %r11d
	orb	$-128, %r11b
	movb	%r11b, -73(%rbp)
	vmovups	-208(%rbp), %ymm0
	vmovups	-176(%rbp), %ymm1
	vmovups	%ymm0, (%rbx)
	vmovups	%ymm1, 32(%rbx)
	vmovups	-144(%rbp), %ymm0
	vmovups	-112(%rbp), %ymm1
	vmovups	%ymm0, 64(%rbx)
	vmovups	%ymm1, 96(%rbx)
	vmovsd	-80(%rbp), %xmm0                # xmm0 = mem[0],zero
	vmovups	%ymm0, 128(%rbx)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 160(%rbx)
	movq	$0, 192(%rbx)
	jmp	.LBB33_13
.LBB33_6:
	movq	%r15, -64(%rbp)                 # 8-byte Spill
	subq	%r13, %r12
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 160(%rbx)
	vmovups	%ymm0, 128(%rbx)
	vmovups	%ymm0, 96(%rbx)
	vmovups	%ymm0, 64(%rbx)
	vmovups	%ymm0, 32(%rbx)
	vmovups	%ymm0, (%rbx)
	movq	$0, 192(%rbx)
	imull	$61681, %r14d, %edx             # imm = 0xF0F1
	shrl	$23, %edx
	movl	%edx, %eax
	shll	$7, %eax
	leal	(%rax,%rdx,8), %eax
	movl	%r14d, %ecx
	subl	%eax, %ecx
	movl	%ecx, -44(%rbp)                 # 4-byte Spill
	leaq	-624(%rbp), %rsi
	movq	%rbx, %rdi
	vzeroupper
	callq	baskingspot_fastpq_keccak_one136_avx512@PLT
	movq	%r12, -56(%rbp)                 # 8-byte Spill
	cmpq	$136, %r12
	jb	.LBB33_9
# %bb.7:
	movabsq	$-1085102592571150095, %rax     # imm = 0xF0F0F0F0F0F0F0F1
	vmovq	-56(%rbp), %xmm15
	vmovq	%xmm15, %rdx
	mulxq	%rax, %r12, %r12
	shrq	$7, %r12
	vmovq	-64(%rbp), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %r13
	.p2align	4
.LBB33_8:                               # =>This Inner Loop Header: Depth=1
	cmpq	$12, %r12
	movl	$12, %r15d
	cmovbq	%r12, %r15
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_one136_avx512@PLT
	movl	%r15d, %eax
	shll	$7, %eax
	leal	(%rax,%r15,8), %eax
	addq	%rax, %r13
	subq	%r15, %r12
	jne	.LBB33_8
.LBB33_9:
	vmovd	-44(%rbp), %xmm15
	vmovd	%xmm15, %eax
	testw	%ax, %ax
	je	.LBB33_11
# %bb.10:
	movzwl	%ax, %r15d
	leaq	(%r14,%rbp), %rsi
	addq	$-624, %rsi                     # imm = 0xFD90
	jmp	.LBB33_12
.LBB33_11:
	vmovq	-64(%rbp), %xmm15
	vmovq	%xmm15, %rsi
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rsi
	movabsq	$-1085102592571150095, %rax     # imm = 0xF0F0F0F0F0F0F0F1
	vmovq	-56(%rbp), %xmm15
	vmovq	%xmm15, %r15
	movq	%r15, %rdx
	mulxq	%rax, %rax, %rax
	movq	%rax, %rcx
	shrq	$7, %rcx
	andq	$-128, %rax
	leaq	(%rax,%rcx,8), %rax
	subq	%rax, %r15
.LBB33_12:
	subq	%r15, %rsi
	leaq	-208(%rbp), %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_memcpy@PLT
	leaq	(%r15,%rbp), %rdi
	addq	$-208, %rdi
	movl	$136, %edx
	subq	%r15, %rdx
	xorl	%esi, %esi
	callq	baskingspot_fastpq_memset@PLT
	movb	$31, -208(%rbp,%r15)
	vpinsrb	$0, -73(%rbp), %xmm15, %xmm15
	vmovd	%xmm15, %r11d
	orb	$-128, %r11b
	movb	%r11b, -73(%rbp)
	vmovups	(%rbx), %ymm0
	vmovups	32(%rbx), %ymm1
	vmovups	64(%rbx), %ymm2
	vxorps	-208(%rbp), %ymm0, %ymm0
	vmovups	96(%rbx), %ymm3
	vmovups	%ymm0, (%rbx)
	vxorps	-176(%rbp), %ymm1, %ymm0
	vmovups	%ymm0, 32(%rbx)
	vxorps	-144(%rbp), %ymm2, %ymm0
	vmovups	%ymm0, 64(%rbx)
	vxorps	-112(%rbp), %ymm3, %ymm0
	vmovups	%ymm0, 96(%rbx)
	vmovq	-80(%rbp), %xmm15
	vmovq	%xmm15, %rax
	vmovq	128(%rbx), %xmm15
	vmovq	%xmm15, %r11
	xorq	%rax, %r11
	movq	%r11, 128(%rbx)
.LBB33_13:
	addq	$584, %rsp                      # imm = 0x248
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	vzeroupper
	retq
.Lfunc_end33:
	.size	message_state, .Lfunc_end33-message_state
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa44_keygen_avx512 # -- Begin function baskingspot_fastpq_mldsa44_keygen_avx512
	.globl	baskingspot_fastpq_mldsa44_keygen_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa44_keygen_avx512,@function
baskingspot_fastpq_mldsa44_keygen_avx512: # @baskingspot_fastpq_mldsa44_keygen_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$320, %rsp                      # imm = 0x140
	movq	%rsp, %rcx
	xorl	%r8d, %r8d
	callq	generate44
	movq	%rbp, %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end34:
	.size	baskingspot_fastpq_mldsa44_keygen_avx512, .Lfunc_end34-baskingspot_fastpq_mldsa44_keygen_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function generate44
	.type	generate44,@function
generate44:                             # @generate44
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4032, %rsp                     # imm = 0xFC0
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movl	%r8d, 60(%rsp)                  # 4-byte Spill
	movq	%rcx, 64(%rsp)                  # 8-byte Spill
	movq	%rsi, %r15
	movq	%rdi, %r13
	movq	%rdi, 88(%rsp)                  # 8-byte Spill
	leaq	generate44.tail(%rip), %rcx
	leaq	256(%rsp), %rbx
	movl	$65537, %esi                    # imm = 0x10001
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2304(%rsp), %r14
	leaq	zeros(%rip), %rcx
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r14, %rsi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run1_avx512@PLT
	leaq	20160(%rsp), %r12
	movl	$128, %edx
	movq	%r12, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovaps	20160(%rsp), %ymm0
	vmovups	%ymm0, (%r13)
	vmovaps	20160(%rsp), %ymm0
	movq	%r15, %r13
	vmovups	%ymm0, (%r15)
	leaq	32(%r15), %rdi
	leaq	20256(%rsp), %rsi
	movl	$32, %edx
	vzeroupper
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	generate44.tail.61(%rip), %rcx
	movl	$4160749816, %esi               # imm = 0xF80000F8
	movq	%rbx, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	20192(%rsp), %rdx
	leaq	generate44.tail.62(%rip), %rcx
	movl	$458759, %esi                   # imm = 0x70007
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	movl	$770, %r8d                      # imm = 0x302
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r14, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	2472(%rsp), %rax
	movq	%rax, (%rsp)
	leaq	10368(%rsp), %r15
	movq	%r15, %rdi
	movq	%r13, %rsi
	xorl	%edx, %edx
	movq	%rbx, %rcx
	xorl	%r8d, %r8d
	movq	%r14, %r9
	callq	small44
	movl	%eax, %r12d
	leaq	3200(%rsp), %r9
	leaq	3368(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$1, %edx
	movq	%r15, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rcx
	movq	%rbx, %r14
	movl	$1, %r8d
	callq	small44
	movl	%eax, %r15d
	andl	%r12d, %r15d
	leaq	4096(%rsp), %r9
	leaq	4264(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$2, %edx
	leaq	10368(%rsp), %rdi
	movq	%r13, %rsi
	movq	%r13, %rbx
	movq	%r13, 80(%rsp)                  # 8-byte Spill
	movq	%r14, %rcx
	movl	$2, %r8d
	callq	small44
	movl	%eax, %r12d
	leaq	generate44.tail.63(%rip), %rcx
	movl	$458759, %esi                   # imm = 0x70007
	movq	%r14, %rdi
	leaq	20192(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	leaq	2640(%rsp), %rsi
	movl	$770, %r8d                      # imm = 0x302
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r14, %r13
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	2808(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$3, %edx
	leaq	10368(%rsp), %r14
	movq	%r14, %rdi
	movq	%rbx, %rsi
	movq	%r13, %rcx
	xorl	%r8d, %r8d
	leaq	2640(%rsp), %r9
	callq	small44
	movl	%eax, %r13d
	andl	%r12d, %r13d
	andl	%r15d, %r13d
	leaq	3536(%rsp), %r9
	leaq	3704(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$4, %edx
	movq	%r14, %rdi
	movq	%r14, %r12
	movq	%rbx, %rsi
	leaq	256(%rsp), %rcx
	movq	%rcx, %r14
	movl	$1, %r8d
	callq	small44
	movl	%eax, %r15d
	leaq	4432(%rsp), %r9
	leaq	4600(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$5, %edx
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movq	%r14, %rcx
	movl	$2, %r8d
	callq	small44
	movl	%eax, %r12d
	andl	%r15d, %r12d
	leaq	generate44.tail.64(%rip), %rcx
	movl	$117440519, %esi                # imm = 0x7000007
	movq	%r14, %rdi
	leaq	20160(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2976(%rsp), %rsi
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r14, %r15
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$5, %ecx
	movl	$3, %r9d
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %r14
	movq	%r14, %rdi
	vmovd	60(%rsp), %xmm15
	vmovd	%xmm15, %ebx
	movl	%ebx, %esi
	xorl	%edx, %edx
	movq	%r15, %r8
	callq	entries44
	andl	%r12d, %eax
	andl	%r13d, %eax
	movl	%eax, 76(%rsp)                  # 4-byte Spill
	vmovq	88(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	32(%r13), %rdi
	vmovq	80(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	896(%r15), %rsi
	leaq	14464(%rsp), %r8
	leaq	16064(%rsp), %r9
	movq	%r14, %rdx
	movq	%r14, %r12
	leaq	10368(%rsp), %rcx
	callq	baskingspot_fastpq_dsa_key_row44_avx512@PLT
	leaq	generate44.tail.65(%rip), %rcx
	movl	$4160749816, %esi               # imm = 0xF80000F8
	leaq	256(%rsp), %r14
	movq	%r14, %rdi
	leaq	20160(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$772, %r8d                      # imm = 0x304
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	2304(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$4, (%rsp)
	movl	$5, %edx
	movl	$3, %ecx
	movq	%r12, %rdi
	movl	%ebx, %r14d
	movl	%ebx, %esi
	leaq	256(%rsp), %r8
	xorl	%r9d, %r9d
	callq	entries44
	movl	%eax, 72(%rsp)                  # 4-byte Spill
	leaq	352(%r13), %rdi
	leaq	1312(%r15), %rsi
	leaq	4160(%r12), %rdx
	leaq	14784(%rsp), %r8
	leaq	10368(%rsp), %rcx
	leaq	16064(%rsp), %r9
	callq	baskingspot_fastpq_dsa_key_row44_avx512@PLT
	leaq	generate44.tail.66(%rip), %rcx
	movl	$393222, %esi                   # imm = 0x60006
	leaq	256(%rsp), %r15
	movq	%r15, %rdi
	leaq	20192(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r15, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r15, %rdi
	leaq	2976(%rsp), %rsi
	movq	%r13, %rdx
	leaq	zeros(%rip), %rbx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$8, %edx
	movl	$5, %ecx
	movl	$3, %r9d
	movq	%r12, %rdi
	movl	%r14d, %esi
	movq	%r15, %r8
	callq	entries44
	movl	%eax, %r12d
	vmovd	72(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %r12d
	leaq	136(%r13), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r15, %rdi
	leaq	2304(%rsp), %rsi
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	3872(%rsp), %r9
	leaq	3200(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$6, %edx
	leaq	10368(%rsp), %rbx
	movq	%rbx, %rdi
	vmovq	80(%rsp), %xmm15
	vmovq	%xmm15, %r13
	movq	%r13, %rsi
	movq	%r15, %rcx
	movl	$1, %r8d
	callq	small44
	movl	%eax, %r14d
	andl	%r12d, %r14d
	leaq	4768(%rsp), %r9
	leaq	4096(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$7, %edx
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movq	%r13, %rbx
	movq	%r15, %rcx
	movl	$2, %r8d
	callq	small44
	movl	%eax, %r13d
	andl	%r14d, %r13d
	vmovd	76(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %r13d
	vmovq	88(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	672(%r12), %rdi
	leaq	1728(%rbx), %rsi
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %rax
	leaq	8320(%rax), %rdx
	leaq	15104(%rsp), %r8
	leaq	10368(%rsp), %rcx
	leaq	16064(%rsp), %r9
	callq	baskingspot_fastpq_dsa_key_row44_avx512@PLT
	leaq	generate44.tail.67(%rip), %rcx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%r15, %rdi
	leaq	20160(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	272(%r12), %rdx
	movl	$517, %r8d                      # imm = 0x205
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%rbx, %r15
	leaq	2304(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	movq	$0, (%rsp)
	movl	$13, %edx
	movl	$3, %ecx
	movl	$1, %r9d
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	movq	%rbx, %rdi
	vmovd	60(%rsp), %xmm15
	vmovd	%xmm15, %r14d
	movl	%r14d, %esi
	leaq	256(%rsp), %r8
	callq	entries44
	andl	%r13d, %eax
	movl	%eax, %r13d
	leaq	992(%r12), %rdi
	leaq	2144(%r15), %rsi
	leaq	12480(%rbx), %rdx
	testl	%r14d, %r14d
	cmoveq	%rbx, %rdx
	leaq	15424(%rsp), %r8
	leaq	10368(%rsp), %rcx
	leaq	16064(%rsp), %r9
	callq	baskingspot_fastpq_dsa_key_row44_avx512@PLT
	movq	%r12, %rdx
	vmovups	1224(%r12), %ymm0
	vmovups	1256(%r12), %ymm1
	vmovups	1280(%r12), %ymm2
	vmovups	%ymm2, 152(%rsp)
	vmovaps	%ymm1, 128(%rsp)
	vmovaps	%ymm0, 96(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 184(%rsp)
	vmovups	%ymm0, 200(%rsp)
	movb	$31, 184(%rsp)
	movb	$-128, 231(%rsp)
	addq	$952, %rdx                      # imm = 0x3B8
	movl	$2, %ecx
	leaq	256(%rsp), %r14
	movq	%r14, %rdi
	leaq	2304(%rsp), %r12
	movq	%r12, %rsi
	vzeroupper
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	leaq	96(%rsp), %rdx
	movl	$1, %ecx
	movq	%r14, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	vmovaps	2304(%rsp), %ymm0
	vmovaps	2336(%rsp), %ymm1
	vmovups	%ymm1, 96(%r15)
	movq	%r15, %rbx
	vmovups	%ymm0, 64(%r15)
	movl	$704, %esi                      # imm = 0x2C0
	movq	%r12, %rdi
	vzeroupper
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$896, %esi                      # imm = 0x380
	leaq	3200(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$896, %esi                      # imm = 0x380
	leaq	4096(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$2048, %esi                     # imm = 0x800
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$9920, %esi                     # imm = 0x26C0
	leaq	10368(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	testl	%r13d, %r13d
	jne	.LBB35_2
# %bb.1:
	movl	$2560, %edx                     # imm = 0xA00
	movq	%rbx, %rdi
	xorl	%esi, %esi
	callq	baskingspot_fastpq_memset@PLT
	#APP
	#NO_APP
.LBB35_2:
	movl	%r13d, %eax
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end35:
	.size	generate44, .Lfunc_end35-generate44
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa44_keygen_prepared_avx512 # -- Begin function baskingspot_fastpq_mldsa44_keygen_prepared_avx512
	.globl	baskingspot_fastpq_mldsa44_keygen_prepared_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa44_keygen_prepared_avx512,@function
baskingspot_fastpq_mldsa44_keygen_prepared_avx512: # @baskingspot_fastpq_mldsa44_keygen_prepared_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$2688, %rsp                     # imm = 0xA80
	.cfi_offset %rbx, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %rbx
	leaq	128(%rsi), %rcx
	movq	%rsp, %rsi
	movl	$1, %r8d
	callq	generate44
	testl	%eax, %eax
	je	.LBB36_1
# %bb.2:
	leaq	16768(%rbx), %rdi
	movq	%rsp, %rsi
	leaq	2560(%rsp), %r15
	movq	%r15, %rdx
	callq	open44
	movl	%eax, %r14d
	leaq	23424(%rbx), %rdi
	leaq	896(%rsp), %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	25024(%rbx), %rdi
	leaq	1312(%rsp), %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	26624(%rbx), %rdi
	leaq	1728(%rsp), %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	28224(%rbx), %rdi
	leaq	2144(%rsp), %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	32(%rbx), %rdi
	leaq	32(%rsp), %rsi
	movl	$32, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovaps	64(%rsp), %ymm0
	vmovaps	96(%rsp), %ymm1
	vmovaps	%ymm1, 96(%rbx)
	vmovaps	%ymm0, 64(%rbx)
	movl	$4096, %esi                     # imm = 0x1000
	movq	%r15, %rdi
	vzeroupper
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	jmp	.LBB36_3
.LBB36_1:
	xorl	%r14d, %r14d
.LBB36_3:
	movq	%rsp, %rdi
	movl	$2560, %esi                     # imm = 0xA00
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	%r14d, %eax
	leaq	-24(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end36:
	.size	baskingspot_fastpq_mldsa44_keygen_prepared_avx512, .Lfunc_end36-baskingspot_fastpq_mldsa44_keygen_prepared_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa44_prepare_sk_avx512 # -- Begin function baskingspot_fastpq_mldsa44_prepare_sk_avx512
	.globl	baskingspot_fastpq_mldsa44_prepare_sk_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa44_prepare_sk_avx512,@function
baskingspot_fastpq_mldsa44_prepare_sk_avx512: # @baskingspot_fastpq_mldsa44_prepare_sk_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$128, %rsp
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %r15
	movq	%rdi, %r14
	addq	$128, %rdi
	callq	expand44
	movl	%eax, %ebx
	leaq	16768(%r14), %rdi
	movq	%rsp, %r12
	movq	%r15, %rsi
	movq	%r12, %rdx
	callq	open44
	movl	%eax, %r13d
	leaq	23424(%r14), %rdi
	leaq	896(%r15), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	25024(%r14), %rdi
	leaq	1312(%r15), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	26624(%r14), %rdi
	leaq	1728(%r15), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	28224(%r14), %rdi
	leaq	2144(%r15), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	32(%r14), %rdi
	leaq	32(%r15), %rsi
	movl	$32, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovups	64(%r15), %ymm0
	vmovups	96(%r15), %ymm1
	vmovups	%ymm1, 96(%r14)
	vmovups	%ymm0, 64(%r14)
	movl	$4096, %esi                     # imm = 0x1000
	movq	%r12, %rdi
	vzeroupper
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	andl	%ebx, %r13d
	movl	%r13d, %eax
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end37:
	.size	baskingspot_fastpq_mldsa44_prepare_sk_avx512, .Lfunc_end37-baskingspot_fastpq_mldsa44_prepare_sk_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function expand44
	.type	expand44,@function
expand44:                               # @expand44
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$2112, %rsp                     # imm = 0x840
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %r15
	movq	%rdi, %rbx
	leaq	expand44.tail(%rip), %rcx
	leaq	64(%rsp), %r14
	movl	$4278190335, %esi               # imm = 0xFF0000FF
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2112(%rsp), %rsi
	leaq	zeros(%rip), %r13
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r13, %rdx
	movq	%r13, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$8, %ecx
	movq	%rbx, %rdi
	movl	$1, %esi
	xorl	%edx, %edx
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries44
	movl	%eax, %r12d
	leaq	expand44.tail.68(%rip), %rcx
	movl	$4278190335, %esi               # imm = 0xFF0000FF
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	2112(%rsp), %rsi
	movq	%r13, %rdx
	movq	%r13, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$8, %edx
	movl	$8, %ecx
	movq	%rbx, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries44
	andl	%r12d, %eax
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end38:
	.size	expand44, .Lfunc_end38-expand44
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa44_sign_avx512 # -- Begin function baskingspot_fastpq_mldsa44_sign_avx512
	.globl	baskingspot_fastpq_mldsa44_sign_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa44_sign_avx512,@function
baskingspot_fastpq_mldsa44_sign_avx512: # @baskingspot_fastpq_mldsa44_sign_avx512
	.cfi_startproc
# %bb.0:
	cmpq	$255, %r9
	ja	.LBB39_2
# %bb.1:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %r11
	pushq	%r11
	pushq	$0
	callq	sign44
	addq	$16, %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.LBB39_2:
	.cfi_restore %rbp
	xorl	%eax, %eax
	retq
.Lfunc_end39:
	.size	baskingspot_fastpq_mldsa44_sign_avx512, .Lfunc_end39-baskingspot_fastpq_mldsa44_sign_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function sign44
	.type	sign44,@function
sign44:                                 # @sign44
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$64, %rsp
	movq	$0, (%rsp)
	movq	%rsp, %r11
	subq	$77824, %r11                    # imm = 0x13000
.LBB40_1:                               # =>This Inner Loop Header: Depth=1
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LBB40_1
# %bb.2:
	subq	$3328, %rsp                     # imm = 0xD00
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%r9, 48(%rsp)                   # 8-byte Spill
	movq	%r8, 80(%rsp)                   # 8-byte Spill
	movq	%rcx, 72(%rsp)                  # 8-byte Spill
	movq	%rdx, 88(%rsp)                  # 8-byte Spill
	movq	%rsi, %r13
	movq	%rdi, 104(%rsp)                 # 8-byte Spill
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %rbx
	vmovq	24(%rbp), %xmm15
	vmovq	%xmm15, %r14
	leaq	47360(%rsp), %rdx
	leaq	57856(%rsp), %rdi
	callq	open44
	movl	%eax, 60(%rsp)                  # 4-byte Spill
	leaq	32(%r13), %rsi
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%xmm0, 57736(%rsp)
	movq	$0, 57752(%rsp)
	movq	$5, 57768(%rsp)
	movq	$1, 57776(%rsp)
	movq	$1, 57784(%rsp)
	leaq	54848(%rsp), %rdi
	movl	$32, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	54880(%rsp), %rdi
	movl	$32, %edx
	movq	%r14, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movabsq	$-9223372036854775777, %rax     # imm = 0x800000000000001F
	movq	%rax, 54976(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 57376(%rsp)
	vmovaps	%ymm0, 57408(%rsp)
	vmovaps	%ymm0, 57440(%rsp)
	movq	$0, 57472(%rsp)
	movb	$31, 57376(%rsp)
	movb	$-128, 57479(%rsp)
	leaq	64(%r13), %rax
	movq	%rax, 64(%rsp)                  # 8-byte Spill
	movl	$4160749816, %eax               # imm = 0xF80000F8
	leaq	117440519(%rax), %rsi
	leaq	sign44.tail(%rip), %rcx
	leaq	320(%rsp), %r15
	movq	%r15, %rdi
	movq	%r13, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2368(%rsp), %r14
	leaq	zeros(%rip), %r12
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%r14, %rsi
	movq	%r12, %rdx
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	leaq	64512(%rsp), %rdi
	movl	$8, %ecx
	movl	$1, %esi
	xorl	%edx, %edx
	movq	%r15, %r8
	xorl	%r9d, %r9d
	callq	entries44
	movl	%eax, 56(%rsp)                  # 4-byte Spill
	leaq	sign44.tail.69(%rip), %rcx
	movl	$117440519, %esi                # imm = 0x7000007
	movq	%r15, %rdi
	movq	%r13, %rdx
	movq	%r13, 96(%rsp)                  # 8-byte Spill
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	vmovq	72(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, (%rsp)
	leaq	112(%rsp), %rdi
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	xorl	%edx, %edx
	vmovq	80(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %r8
	vmovq	88(%rsp), %xmm15
	vmovq	%xmm15, %r9
	callq	message_state
	vmovq	112(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovq	120(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rax, 344(%rsp)
	movq	%rcx, 408(%rsp)
	vmovq	128(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 472(%rsp)
	vmovq	136(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 536(%rsp)
	vmovq	144(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 600(%rsp)
	vmovq	152(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 664(%rsp)
	vmovq	160(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 728(%rsp)
	vmovq	168(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 792(%rsp)
	vmovq	176(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 856(%rsp)
	vmovq	184(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 920(%rsp)
	vmovq	192(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovq	200(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rax, 984(%rsp)
	movq	%rcx, 1048(%rsp)
	vmovq	208(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1112(%rsp)
	vmovq	216(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1176(%rsp)
	vmovq	224(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1240(%rsp)
	vmovq	232(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1304(%rsp)
	vmovq	240(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1368(%rsp)
	vmovq	248(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1432(%rsp)
	vmovq	256(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1496(%rsp)
	vmovq	264(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovq	272(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rax, 1560(%rsp)
	movq	%rcx, 1624(%rsp)
	vmovq	280(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1688(%rsp)
	vmovq	288(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1752(%rsp)
	vmovq	296(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1816(%rsp)
	vmovq	304(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1880(%rsp)
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%r14, %rsi
	movq	%r12, %rdx
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	testq	%rbx, %rbx
	leaq	5056(%rsp), %rax
	cmoveq	%rax, %rbx
	vmovups	(%rbx), %ymm0
	vmovups	32(%rbx), %ymm1
	vmovaps	%ymm1, 54944(%rsp)
	vmovaps	%ymm0, 54912(%rsp)
	leaq	sign44.tail.71(%rip), %rcx
	movl	$4160749816, %esi               # imm = 0xF80000F8
	movq	%r15, %rdi
	movq	%r13, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2536(%rsp), %rsi
	movl	$772, %r8d                      # imm = 0x304
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%r12, %r13
	movq	%r12, %rdx
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$8, %edx
	movl	$3, %ecx
	leaq	64512(%rsp), %rbx
	movq	%rbx, %rdi
	movl	$1, %esi
	movq	%r15, %r8
	xorl	%r9d, %r9d
	callq	entries44
	movl	%eax, 48(%rsp)                  # 4-byte Spill
	leaq	nothing(%rip), %rcx
	movl	$1, %r12d
	movl	$1, %esi
	movq	%r15, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%r14, %rsi
	leaq	54848(%rsp), %rdx
	movq	%r13, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$1, (%rsp)
	movl	$11, %edx
	movl	$5, %ecx
	movl	$3, %r9d
	movq	%rbx, %rdi
	movl	$1, %esi
	movq	%r15, %r8
	callq	entries44
	movl	%eax, %ebx
	leaq	55040(%rsp), %r13
	movl	$64, %edx
	movq	%r13, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	57776(%rsp), %xmm15
	vmovq	%xmm15, %rax
	leaq	-7(%rax), %rcx
	cmpq	$-8, %rcx
	cmovaeq	%rax, %r12
	vmovq	57744(%rsp), %xmm15
	vmovq	%xmm15, %rax
	imulq	$3584, %r12, %rcx               # imm = 0xE00
	addq	%rsp, %rcx
	addq	$10432, %rcx                    # imm = 0x28C0
	movq	%rcx, 57792(%rsp)
	addq	$1, %r12
	movq	%r12, 57776(%rsp)
	vmovq	57784(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	cmpq	%rdx, %r12
	cmovbeq	%rdx, %r12
	movq	%r12, 57784(%rsp)
	movq	%rcx, 57608(%rsp,%rax,8)
	movl	$896, %ecx                      # imm = 0x380
	vmovq	57792(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 57616(%rsp,%rax,8)
	movl	$1792, %ecx                     # imm = 0x700
	vmovq	57792(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 57624(%rsp,%rax,8)
	movl	$2688, %ecx                     # imm = 0xA80
	vmovq	57792(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 57632(%rsp,%rax,8)
	addq	$4, %rax
	movq	%rax, 57744(%rsp)
	movq	$4, 57752(%rsp)
	leaq	sign44.tail.72(%rip), %rcx
	movl	$983055, %esi                   # imm = 0xF000F
	movq	%r15, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%r14, %r15
	movq	%r14, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	vmovq	57792(%rsp), %xmm15
	vmovq	%xmm15, %r14
	movl	$136, %edx
	movq	%r14, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	136(%r14), %rdi
	movl	$136, %edx
	leaq	2536(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	272(%r14), %rdi
	leaq	2704(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	408(%r14), %rdi
	leaq	2872(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$544, %r14                      # imm = 0x220
	leaq	3040(%rsp), %rsi
	movl	$136, %edx
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	57792(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	896(%r12), %rdi
	leaq	3264(%rsp), %r14
	movl	$136, %edx
	movq	%r14, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1032(%r12), %rdi
	leaq	3432(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1168(%r12), %rdi
	leaq	3600(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1304(%r12), %rdi
	leaq	3768(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$1440, %r12                     # imm = 0x5A0
	leaq	3936(%rsp), %rsi
	movl	$136, %edx
	movq	%r12, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	57792(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	1792(%r13), %rdi
	leaq	4160(%rsp), %r12
	movl	$136, %edx
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1928(%r13), %rdi
	leaq	4328(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2064(%r13), %rdi
	leaq	4496(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2200(%r13), %rdi
	leaq	4664(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$2336, %r13                     # imm = 0x920
	leaq	4832(%rsp), %rsi
	movl	$136, %edx
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	57792(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	2688(%r13), %rdi
	movl	$136, %edx
	leaq	5056(%rsp), %r15
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2824(%r13), %rdi
	leaq	5224(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2960(%r13), %rdi
	leaq	5392(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3096(%r13), %rdi
	leaq	5560(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$3232, %r13                     # imm = 0xCA0
	leaq	5728(%rsp), %rsi
	movl	$136, %edx
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovd	56(%rsp), %xmm15
	vmovd	%xmm15, %eax
	vmovd	60(%rsp), %xmm15
	vmovd	%xmm15, %r10d
	andl	%r10d, %eax
	vmovd	48(%rsp), %xmm15
	vmovd	%xmm15, %r10d
	andl	%r10d, %ebx
	andl	%eax, %ebx
	movl	$896, %esi                      # imm = 0x380
	leaq	2368(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$896, %esi                      # imm = 0x380
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$896, %esi                      # imm = 0x380
	movq	%r12, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$896, %esi                      # imm = 0x380
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$2048, %esi                     # imm = 0x800
	leaq	320(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	vmovaps	54912(%rsp), %ymm0
	vmovaps	54944(%rsp), %ymm1
	vmovaps	%ymm0, 53824(%rsp)
	vmovaps	%ymm1, 53856(%rsp)
	leaq	45760(%rsp), %r9
	vmovq	96(%rsp), %xmm15
	vmovq	%xmm15, %rax
	addq	$896, %rax                      # imm = 0x380
	movq	%rax, (%rsp)
	leaq	10432(%rsp), %rsi
	vmovq	104(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	movl	%ebx, %edx
	leaq	64512(%rsp), %rcx
	leaq	57856(%rsp), %r14
	movq	%r14, %r8
	vzeroupper
	callq	finish44
	movl	%eax, %ebx
	movl	$6656, %esi                     # imm = 0x1A00
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	%ebx, %eax
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end40:
	.size	sign44, .Lfunc_end40-sign44
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa44_sign_mu_avx512 # -- Begin function baskingspot_fastpq_mldsa44_sign_mu_avx512
	.globl	baskingspot_fastpq_mldsa44_sign_mu_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa44_sign_mu_avx512,@function
baskingspot_fastpq_mldsa44_sign_mu_avx512: # @baskingspot_fastpq_mldsa44_sign_mu_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	movq	%rcx, %rax
	movq	%rdx, %r10
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	pushq	%rax
	pushq	%r10
	callq	sign44
	addq	$16, %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end41:
	.size	baskingspot_fastpq_mldsa44_sign_mu_avx512, .Lfunc_end41-baskingspot_fastpq_mldsa44_sign_mu_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa44_sign_prepared_mu_avx512 # -- Begin function baskingspot_fastpq_mldsa44_sign_prepared_mu_avx512
	.globl	baskingspot_fastpq_mldsa44_sign_prepared_mu_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa44_sign_prepared_mu_avx512,@function
baskingspot_fastpq_mldsa44_sign_prepared_mu_avx512: # @baskingspot_fastpq_mldsa44_sign_prepared_mu_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$64, %rsp
	movq	$0, (%rsp)
	movq	%rsp, %r11
	subq	$45056, %r11                    # imm = 0xB000
.LBB42_1:                               # =>This Inner Loop Header: Depth=1
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LBB42_1
# %bb.2:
	subq	$2432, %rsp                     # imm = 0x980
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rcx, %r13
	movq	%rdx, %r12
	movq	%rsi, %rbx
	movq	%rdi, %r14
	addq	$32, %rsi
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%xmm0, 47368(%rsp)
	movq	$0, 47384(%rsp)
	movq	$5, 47400(%rsp)
	movq	$1, 47408(%rsp)
	movq	$1, 47416(%rsp)
	leaq	44480(%rsp), %r15
	movl	$32, %edx
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	44512(%rsp), %rdi
	movl	$32, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movabsq	$-9223372036854775777, %rax     # imm = 0x800000000000001F
	movq	%rax, 44608(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 47008(%rsp)
	vmovaps	%ymm0, 47040(%rsp)
	vmovaps	%ymm0, 47072(%rsp)
	movq	$0, 47104(%rsp)
	movb	$31, 47008(%rsp)
	movb	$-128, 47111(%rsp)
	vmovups	(%r12), %ymm0
	vmovups	32(%r12), %ymm1
	vmovaps	%ymm0, 44544(%rsp)
	vmovaps	%ymm1, 44576(%rsp)
	vmovups	(%r12), %ymm0
	vmovups	32(%r12), %ymm1
	vmovaps	%ymm0, 43456(%rsp)
	vmovaps	%ymm1, 43488(%rsp)
	leaq	25152(%rsp), %r12
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r12, %rdi
	movq	%rcx, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	64(%rsp), %r13
	movl	$1, %ecx
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	leaq	44672(%rsp), %rdi
	movl	$64, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	128(%rbx), %rcx
	leaq	16768(%rbx), %r8
	addq	$23424, %rbx                    # imm = 0x5B80
	movq	$0, (%rsp)
	movq	%r14, %rdi
	movq	%r13, %rsi
	movl	$1, %edx
	movq	%rbx, %r9
	callq	finish44
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end42:
	.size	baskingspot_fastpq_mldsa44_sign_prepared_mu_avx512, .Lfunc_end42-baskingspot_fastpq_mldsa44_sign_prepared_mu_avx512
	.cfi_endproc
                                        # -- End function
	.section	.rodata.cst32,"aM",@progbits,32
	.p2align	5, 0x0                          # -- Begin function finish44
.LCPI43_0:
	.quad	2                               # 0x2
	.quad	3                               # 0x3
	.zero	8
	.zero	8
.LCPI43_2:
	.quad	4                               # 0x4
	.quad	5                               # 0x5
	.quad	6                               # 0x6
	.quad	7                               # 0x7
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0
.LCPI43_1:
	.quad	2031616                         # 0x1f0000
	.section	.rodata.cst16,"aM",@progbits,16
	.p2align	4, 0x0
.LCPI43_3:
	.quad	4                               # 0x4
	.quad	-4                              # 0xfffffffffffffffc
	.text
	.p2align	4
	.type	finish44,@function
finish44:                               # @finish44
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$320, %rsp                      # imm = 0x140
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%r8, 144(%rsp)                  # 8-byte Spill
	movq	%rsi, %rbx
	testl	%edx, %edx
	je	.LBB43_1
# %bb.2:
	movq	%r9, 104(%rsp)                  # 8-byte Spill
	movq	%rdi, 72(%rsp)                  # 8-byte Spill
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %rax
	leaq	25088(%rbx), %r14
	vpbroadcastq	.LCPI43_1(%rip), %ymm0  # ymm0 = [2031616,2031616,2031616,2031616]
	vmovdqa	%ymm0, 160(%rsp)                # 32-byte Spill
	leaq	4160(%rcx), %rdx
	movq	%rdx, 128(%rsp)                 # 8-byte Spill
	leaq	8320(%rcx), %rdx
	movq	%rdx, 120(%rsp)                 # 8-byte Spill
	movq	%rcx, 136(%rsp)                 # 8-byte Spill
	addq	$12480, %rcx                    # imm = 0x30C0
	movq	%rcx, 112(%rsp)                 # 8-byte Spill
	leaq	416(%rax), %rcx
	movq	%rcx, 96(%rsp)                  # 8-byte Spill
	leaq	832(%rax), %rcx
	movq	%rcx, 88(%rsp)                  # 8-byte Spill
	addq	$1248, %rax                     # imm = 0x4E0
	movq	%rax, 80(%rsp)                  # 8-byte Spill
	vmovq	47320(%rbx), %xmm15
	vmovq	%xmm15, %r15
	xorl	%r13d, %r13d
	jmp	.LBB43_3
	.p2align	4
.LBB43_26:                              #   in Loop: Header=BB43_3 Depth=1
	addq	$1, %r13
	cmpq	$1024, %r13                     # imm = 0x400
	je	.LBB43_28
.LBB43_3:                               # =>This Loop Header: Depth=1
                                        #     Child Loop BB43_7 Depth 2
	movq	%r13, 152(%rsp)                 # 8-byte Spill
	cmpq	$3, %r15
	leaq	192(%rsp), %r12
	ja	.LBB43_8
# %bb.4:                                #   in Loop: Header=BB43_3 Depth=1
	vmovq	47336(%rbx), %xmm15
	vmovq	%xmm15, %rax
	cmpq	$5, %rax
	jae	.LBB43_5
# %bb.6:                                #   in Loop: Header=BB43_3 Depth=1
	movq	%rax, %rdx
	shlq	$7, %rdx
	leaq	(%rdx,%rax,8), %rsi
	vmovq	47360(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rsi
	movl	$773, %r8d                      # imm = 0x305
	subq	%rax, %r8
	movl	$136, %r9d
	movq	%r14, %rdi
	leaq	zeros(%rip), %r13
	movq	%r13, %rdx
	movq	%r13, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	vmovq	47312(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 47320(%rbx)
	movq	$5, 47336(%rbx)
	cmpq	$3, %rax
	leaq	44608(%rbx), %r15
	vpxor	%xmm3, %xmm3, %xmm3
	vmovdqa	160(%rsp), %ymm4                # 32-byte Reload
	vmovdqa	.LCPI43_2(%rip), %ymm5          # ymm5 = [4,5,6,7]
	jbe	.LBB43_7
	jmp	.LBB43_8
	.p2align	4
.LBB43_5:                               #   in Loop: Header=BB43_3 Depth=1
	vmovq	47312(%rbx), %xmm15
	vmovq	%xmm15, %rax
	leaq	44608(%rbx), %r15
	vpxor	%xmm3, %xmm3, %xmm3
	vmovdqa	160(%rsp), %ymm4                # 32-byte Reload
	vmovdqa	.LCPI43_2(%rip), %ymm5          # ymm5 = [4,5,6,7]
	leaq	zeros(%rip), %r13
	.p2align	4
.LBB43_7:                               #   Parent Loop BB43_3 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	vmovq	47304(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rax
	leal	1(%rax), %esi
	vmovd	%esi, %xmm0
	vmovq	%rax, %xmm1
	vpbroadcastq	%xmm1, %ymm1
	vpunpcklqdq	%xmm0, %xmm1, %xmm0     # xmm0 = xmm1[0],xmm0[0]
	vpaddq	.LCPI43_0(%rip), %xmm1, %xmm2
	vinserti128	$1, %xmm2, %ymm0, %ymm0
	vpblendw	$17, %ymm0, %ymm3, %ymm0        # ymm0 = ymm0[0],ymm3[1,2,3],ymm0[4],ymm3[5,6,7],ymm0[8],ymm3[9,10,11],ymm0[12],ymm3[13,14,15]
	vpor	%ymm4, %ymm0, %ymm0
	vmovdqa	%ymm0, 192(%rsp)
	vpaddq	%ymm5, %ymm1, %ymm0
	vpblendw	$17, %ymm0, %ymm3, %ymm0        # ymm0 = ymm0[0],ymm3[1,2,3],ymm0[4],ymm3[5,6,7],ymm0[8],ymm3[9,10,11],ymm0[12],ymm3[13,14,15]
	vpor	%ymm4, %ymm0, %ymm0
	vmovdqa	%ymm0, 224(%rsp)
	movl	$983055, %esi                   # imm = 0xF000F
	movq	%r14, %rdi
	movq	%r15, %rdx
	movq	%r12, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	vmovq	47312(%rbx), %xmm15
	vmovq	%xmm15, %rax
	vmovq	47344(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	leaq	-7(%rcx), %rdx
	cmpq	$-8, %rdx
	movl	$1, %edx
	cmovbq	%rdx, %rcx
	imulq	$3584, %rcx, %rdx               # imm = 0xE00
	addq	%rbx, %rdx
	movq	%rdx, 47360(%rbx)
	addq	$1, %rcx
	movq	%rcx, 47344(%rbx)
	vmovq	47352(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	cmpq	%rsi, %rcx
	cmovbeq	%rsi, %rcx
	movq	%rcx, 47352(%rbx)
	movq	%rdx, 47176(%rbx,%rax,8)
	vmovq	47360(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$896, %edx                      # imm = 0x380
	addq	%rdx, %rcx
	movq	%rcx, 47184(%rbx,%rax,8)
	vmovq	47360(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$1792, %edx                     # imm = 0x700
	addq	%rdx, %rcx
	movq	%rcx, 47192(%rbx,%rax,8)
	vmovq	47360(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$2688, %edx                     # imm = 0xA80
	addq	%rdx, %rcx
	movq	%rcx, 47200(%rbx,%rax,8)
	addq	$4, %rax
	movq	%rax, 47312(%rbx)
	vmovq	47360(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$773, %r8d                      # imm = 0x305
	movl	$136, %r9d
	movq	%r14, %rdi
	movq	%r13, %rdx
	movq	%r13, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	vmovdqa	.LCPI43_2(%rip), %ymm5          # ymm5 = [4,5,6,7]
	vmovdqa	160(%rsp), %ymm4                # 32-byte Reload
	vpxor	%xmm3, %xmm3, %xmm3
	vmovq	47312(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 47320(%rbx)
	cmpq	$4, %rax
	jb	.LBB43_7
.LBB43_8:                               #   in Loop: Header=BB43_3 Depth=1
	vmovq	47176(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	27136(%rbx), %r13
	movq	%r13, %rdi
	leaq	36928(%rbx), %r15
	movq	%r15, %rdx
	vzeroupper
	callq	baskingspot_fastpq_dsa_mask_ntt17_avx512@PLT
	vmovq	47184(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	28160(%rbx), %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt17_avx512@PLT
	vmovq	47192(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	29184(%rbx), %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt17_avx512@PLT
	vmovq	47200(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	30208(%rbx), %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt17_avx512@PLT
	leaq	43456(%rbx), %rdi
	leaq	31232(%rbx), %rsi
	vmovq	136(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r13, %rcx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_commit_row44_avx512@PLT
	leaq	43648(%rbx), %rdi
	leaq	32256(%rbx), %rsi
	vmovq	128(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r13, %rcx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_commit_row44_avx512@PLT
	leaq	43840(%rbx), %rdi
	leaq	33280(%rbx), %rsi
	vmovq	120(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r13, %rcx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_commit_row44_avx512@PLT
	leaq	44032(%rbx), %rdi
	leaq	34304(%rbx), %rsi
	vmovq	112(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r13, %rcx
	movq	%r15, %r12
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_commit_row44_avx512@PLT
	leaq	44225(%rbx), %rax
	vpxor	%xmm0, %xmm0, %xmm0
	vmovdqu	%ymm0, 86(%rax)
	vmovdqu	%ymm0, 64(%rax)
	vmovdqu	%ymm0, 32(%rax)
	vmovdqu	%ymm0, (%rax)
	movb	$31, 44224(%rbx)
	movb	$-128, 44343(%rbx)
	movl	$1, %esi
	movq	%r14, %rdi
	leaq	nothing(%rip), %r15
	movq	%r15, %rdx
	movq	%r15, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$7, %edx
	movq	%rbx, %rdi
	leaq	43392(%rbx), %rsi
	callq	ride44
	movl	$32, %edx
	leaq	46912(%rbx), %r13
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$1, %esi
	movq	%r14, %rdi
	movq	%r15, %rdx
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$1, %edx
	movq	%rbx, %rdi
	movq	%r13, %rsi
	callq	ride44
	movl	$0, 52(%rsp)                    # 4-byte Folded Spill
	movl	$39, %r8d
	leaq	47048(%rbx), %r13
	movq	%r13, %rdi
	movq	%rax, %rsi
	movq	%r14, %rdx
	xorl	%ecx, %ecx
	callq	challenge
	testl	%eax, %eax
	je	.LBB43_28
# %bb.9:                                #   in Loop: Header=BB43_3 Depth=1
	leaq	46400(%rbx), %r15
	movq	%r15, %rdi
	movq	%r13, %rsi
	vmovq	144(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	callq	baskingspot_fastpq_dsa_aim44_avx512@PLT
	leaq	47176(%rbx), %rax
	vmovq	(%rax), %xmm15
	vmovq	%xmm15, %rsi
	leaq	41024(%rbx), %rdi
	movq	%r15, %rdx
	xorl	%ecx, %ecx
	movq	%r12, %r8
	callq	baskingspot_fastpq_dsa_z_44_avx512@PLT
	testq	%rax, %rax
	jne	.LBB43_24
# %bb.10:                               #   in Loop: Header=BB43_3 Depth=1
	vmovq	47184(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$832, %ecx                      # imm = 0x340
	leaq	41600(%rbx), %rdi
	movq	%r15, %rdx
	movq	%r12, %r8
	callq	baskingspot_fastpq_dsa_z_44_avx512@PLT
	testq	%rax, %rax
	jne	.LBB43_24
# %bb.11:                               #   in Loop: Header=BB43_3 Depth=1
	vmovq	47192(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$1664, %ecx                     # imm = 0x680
	leaq	42176(%rbx), %rdi
	movq	%r15, %rdx
	movq	%r12, %r8
	callq	baskingspot_fastpq_dsa_z_44_avx512@PLT
	testq	%rax, %rax
	jne	.LBB43_24
# %bb.12:                               #   in Loop: Header=BB43_3 Depth=1
	vmovq	47200(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$2496, %ecx                     # imm = 0x9C0
	leaq	42752(%rbx), %rdi
	movq	%r15, %rdx
	movq	%r12, %r8
	callq	baskingspot_fastpq_dsa_z_44_avx512@PLT
	testq	%rax, %rax
	jne	.LBB43_24
# %bb.13:                               #   in Loop: Header=BB43_3 Depth=1
	movl	$3328, %edx                     # imm = 0xD00
	leaq	31232(%rbx), %rdi
	movq	%r15, %rsi
	movq	%r12, %rcx
	callq	baskingspot_fastpq_dsa_r0_44_avx512@PLT
	testq	%rax, %rax
	jne	.LBB43_24
# %bb.14:                               #   in Loop: Header=BB43_3 Depth=1
	movl	$4160, %edx                     # imm = 0x1040
	leaq	32256(%rbx), %rdi
	movq	%r15, %rsi
	movq	%r12, %rcx
	callq	baskingspot_fastpq_dsa_r0_44_avx512@PLT
	testq	%rax, %rax
	jne	.LBB43_24
# %bb.15:                               #   in Loop: Header=BB43_3 Depth=1
	movl	$4992, %edx                     # imm = 0x1380
	leaq	33280(%rbx), %rdi
	movq	%r15, %rsi
	movq	%r12, %rcx
	callq	baskingspot_fastpq_dsa_r0_44_avx512@PLT
	testq	%rax, %rax
	jne	.LBB43_24
# %bb.16:                               #   in Loop: Header=BB43_3 Depth=1
	movl	$5824, %edx                     # imm = 0x16C0
	leaq	34304(%rbx), %rdi
	movq	%r15, %rsi
	movq	%r12, %rcx
	callq	baskingspot_fastpq_dsa_r0_44_avx512@PLT
	testq	%rax, %rax
	jne	.LBB43_24
# %bb.17:                               #   in Loop: Header=BB43_3 Depth=1
	leaq	44800(%rbx), %rdi
	movq	%rdi, 64(%rsp)                  # 8-byte Spill
	movq	%r13, %rsi
	vmovq	104(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r12, %r13
	movq	%r12, %rcx
	callq	baskingspot_fastpq_dsa_hint_c44_avx512@PLT
	movq	$0, 47328(%rbx)
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %r15
	testq	%r15, %r15
	je	.LBB43_19
# %bb.18:                               #   in Loop: Header=BB43_3 Depth=1
	movq	%r13, 56(%rsp)                  # 8-byte Spill
	leaq	35328(%rbx), %r13
	movq	%r13, %rdi
	movq	%r15, %rsi
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	44672(%rbx), %rdi
	leaq	31232(%rbx), %rsi
	leaq	43456(%rbx), %rdx
	xorl	%ecx, %ecx
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %r12
	movq	%r12, %r8
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %r9
	callq	baskingspot_fastpq_dsa_hint44_avx512@PLT
	vmovq	47328(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 47328(%rbx)
	movq	%r13, %rdi
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %r13
	vmovq	96(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	xorl	%ecx, %ecx
	jmp	.LBB43_20
.LBB43_19:                              #   in Loop: Header=BB43_3 Depth=1
	leaq	44672(%rbx), %rdi
	leaq	31232(%rbx), %rsi
	leaq	43456(%rbx), %rdx
	xorl	%ecx, %ecx
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %r12
	movq	%r12, %r8
	movq	%r13, %r9
	callq	baskingspot_fastpq_dsa_hint44_avx512@PLT
	vmovq	47328(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 47328(%rbx)
	movl	$1600, %ecx                     # imm = 0x640
.LBB43_20:                              #   in Loop: Header=BB43_3 Depth=1
	leaq	44704(%rbx), %rdi
	leaq	32256(%rbx), %rsi
	leaq	43648(%rbx), %rdx
	movq	%r12, %r8
	movq	%r13, %r9
	callq	baskingspot_fastpq_dsa_hint44_avx512@PLT
	vmovq	47328(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 47328(%rbx)
	testq	%r15, %r15
	je	.LBB43_22
# %bb.21:                               #   in Loop: Header=BB43_3 Depth=1
	leaq	35328(%rbx), %r15
	movq	%r15, %rdi
	vmovq	88(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	44736(%rbx), %rdi
	leaq	33280(%rbx), %rsi
	leaq	43840(%rbx), %rdx
	xorl	%ecx, %ecx
	movq	%r12, %r8
	movq	%r13, %r9
	callq	baskingspot_fastpq_dsa_hint44_avx512@PLT
	vmovq	47328(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 47328(%rbx)
	movq	%r15, %rdi
	vmovq	80(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	xorl	%ecx, %ecx
	jmp	.LBB43_23
.LBB43_22:                              #   in Loop: Header=BB43_3 Depth=1
	movl	$3200, %ecx                     # imm = 0xC80
	leaq	44736(%rbx), %rdi
	leaq	33280(%rbx), %rsi
	leaq	43840(%rbx), %rdx
	movq	%r12, %r8
	movq	%r13, %r9
	callq	baskingspot_fastpq_dsa_hint44_avx512@PLT
	vmovq	47328(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 47328(%rbx)
	movl	$4800, %ecx                     # imm = 0x12C0
.LBB43_23:                              #   in Loop: Header=BB43_3 Depth=1
	leaq	44768(%rbx), %rdi
	leaq	34304(%rbx), %rsi
	leaq	44032(%rbx), %rdx
	movq	%r12, %r8
	movq	%r13, %r9
	callq	baskingspot_fastpq_dsa_hint44_avx512@PLT
	vmovq	47328(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rax
	movq	%rax, 47328(%rbx)
	cmpq	$81, %rax
	jb	.LBB43_27
	.p2align	4
.LBB43_24:                              #   in Loop: Header=BB43_3 Depth=1
	vmovq	47312(%rbx), %xmm15
	vmovq	%xmm15, %rax
	vmovdqa	.LCPI43_3(%rip), %xmm0          # xmm0 = [4,18446744073709551612]
	vpaddq	47304(%rbx), %xmm0, %xmm0
	vmovdqu	%xmm0, 47304(%rbx)
	vmovq	47320(%rbx), %xmm15
	vmovq	%xmm15, %r15
	addq	$-4, %r15
	movq	%r15, 47320(%rbx)
	cmpq	$4, %rax
	vmovq	152(%rsp), %xmm15
	vmovq	%xmm15, %r13
	je	.LBB43_26
# %bb.25:                               #   in Loop: Header=BB43_3 Depth=1
	leaq	-32(,%rax,8), %rdx
	leaq	47176(%rbx), %rdi
	leaq	47208(%rbx), %rsi
	callq	baskingspot_fastpq_memmove@PLT
	jmp	.LBB43_26
.LBB43_1:
	movl	$0, 52(%rsp)                    # 4-byte Folded Spill
.LBB43_28:
	vmovq	47352(%rbx), %xmm15
	vmovq	%xmm15, %r11
	imulq	$3584, %r11, %rsi
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	addq	$25088, %rbx                    # imm = 0x6200
	movl	$22336, %esi                    # imm = 0x5740
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	vmovd	52(%rsp), %xmm15
	vmovd	%xmm15, %eax
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.LBB43_27:
	.cfi_def_cfa %rbp, 16
	leaq	46912(%rbx), %rax
	vmovups	(%rax), %ymm0
	vmovq	72(%rsp), %xmm15
	vmovq	%xmm15, %r14
	vmovups	%ymm0, (%r14)
	leaq	32(%r14), %rdi
	movl	$2304, %edx                     # imm = 0x900
	leaq	41024(%rbx), %rsi
	vzeroupper
	callq	baskingspot_fastpq_memcpy@PLT
	addq	$2336, %r14                     # imm = 0x920
	movl	$4, %edx
	movl	$80, %ecx
	movq	%r14, %rdi
	leaq	44672(%rbx), %rsi
	callq	pack_hints
	movl	$1, 52(%rsp)                    # 4-byte Folded Spill
	jmp	.LBB43_28
.Lfunc_end43:
	.size	finish44, .Lfunc_end43-finish44
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa44_sign_prepared_avx512 # -- Begin function baskingspot_fastpq_mldsa44_sign_prepared_avx512
	.globl	baskingspot_fastpq_mldsa44_sign_prepared_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa44_sign_prepared_avx512,@function
baskingspot_fastpq_mldsa44_sign_prepared_avx512: # @baskingspot_fastpq_mldsa44_sign_prepared_avx512
	.cfi_startproc
# %bb.0:
	cmpq	$256, %r9                       # imm = 0x100
	jb	.LBB44_2
# %bb.1:
	xorl	%eax, %eax
	retq
.LBB44_2:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$64, %rsp
	movq	$0, (%rsp)
	movq	%rsp, %r11
	subq	$45056, %r11                    # imm = 0xB000
.LBB44_3:                               # =>This Inner Loop Header: Depth=1
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LBB44_3
# %bb.4:
	subq	$2496, %rsp                     # imm = 0x9C0
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %rax
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %r12
	leaq	64(%rsi), %rdx
	movq	%rcx, (%rsp)
	leaq	128(%rsp), %r13
	movq	%rdi, %r14
	movq	%r13, %rdi
	movq	%rsi, %rbx
	movq	%rdx, %rsi
	xorl	%edx, %edx
	movq	%r8, %rcx
	movq	%r9, %r8
	movq	%rax, %r9
	callq	message_state
	leaq	nothing(%rip), %r15
	movl	$1, %edx
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_keccak_one136_avx512@PLT
	leaq	64(%rsp), %rdi
	movl	$64, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	32(%rbx), %rsi
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%xmm0, 47432(%rsp)
	movq	$0, 47448(%rsp)
	movq	$5, 47464(%rsp)
	movq	$1, 47472(%rsp)
	movq	$1, 47480(%rsp)
	leaq	44544(%rsp), %r13
	movl	$32, %edx
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	44576(%rsp), %rdi
	movl	$32, %edx
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movabsq	$-9223372036854775777, %rax     # imm = 0x800000000000001F
	movq	%rax, 44672(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 47072(%rsp)
	vmovaps	%ymm0, 47104(%rsp)
	vmovaps	%ymm0, 47136(%rsp)
	movq	$0, 47168(%rsp)
	movb	$31, 47072(%rsp)
	movb	$-128, 47175(%rsp)
	vmovups	64(%rsp), %ymm0
	vmovups	96(%rsp), %ymm1
	vmovaps	%ymm0, 44608(%rsp)
	vmovaps	%ymm1, 44640(%rsp)
	vmovaps	%ymm0, 43520(%rsp)
	vmovaps	%ymm1, 43552(%rsp)
	leaq	25216(%rsp), %r12
	movl	$1, %esi
	movq	%r12, %rdi
	movq	%r15, %rdx
	movq	%r15, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	128(%rsp), %r15
	movl	$1, %ecx
	movq	%r12, %rdi
	movq	%r15, %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	leaq	44736(%rsp), %rdi
	movl	$64, %edx
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	128(%rbx), %rcx
	leaq	16768(%rbx), %r8
	addq	$23424, %rbx                    # imm = 0x5B80
	movq	$0, (%rsp)
	movq	%r14, %rdi
	movq	%r15, %rsi
	movl	$1, %edx
	movq	%rbx, %r9
	callq	finish44
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	.cfi_restore %rbx
	.cfi_restore %r12
	.cfi_restore %r13
	.cfi_restore %r14
	.cfi_restore %r15
	.cfi_restore %rbp
	retq
.Lfunc_end44:
	.size	baskingspot_fastpq_mldsa44_sign_prepared_avx512, .Lfunc_end44-baskingspot_fastpq_mldsa44_sign_prepared_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa44_verify_avx512 # -- Begin function baskingspot_fastpq_mldsa44_verify_avx512
	.globl	baskingspot_fastpq_mldsa44_verify_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa44_verify_avx512,@function
baskingspot_fastpq_mldsa44_verify_avx512: # @baskingspot_fastpq_mldsa44_verify_avx512
	.cfi_startproc
# %bb.0:
	cmpq	$255, %r9
	ja	.LBB45_2
# %bb.1:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	subq	$16, %rsp
	movq	$0, (%rsp)
	callq	verify44
	addq	$16, %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.LBB45_2:
	.cfi_restore %rbp
	xorl	%eax, %eax
	retq
.Lfunc_end45:
	.size	baskingspot_fastpq_mldsa44_verify_avx512, .Lfunc_end45-baskingspot_fastpq_mldsa44_verify_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function verify44
	.type	verify44,@function
verify44:                               # @verify44
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$64, %rsp
	movq	$0, (%rsp)
	movq	%rsp, %r11
	subq	$32768, %r11                    # imm = 0x8000
.LBB46_1:                               # =>This Inner Loop Header: Depth=1
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LBB46_1
# %bb.2:
	subq	$3520, %rsp                     # imm = 0xDC0
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%r9, %rbx
	movq	%r8, 72(%rsp)                   # 8-byte Spill
	movq	%rcx, 64(%rsp)                  # 8-byte Spill
	movq	%rdx, %r15
	movq	%rsi, %r12
	movq	%rdi, %r13
	leaq	10624(%rsp), %rdi
	callq	read44
	xorl	%r14d, %r14d
	testl	%eax, %eax
	je	.LBB46_9
# %bb.3:
	movq	%r15, 48(%rsp)                  # 8-byte Spill
	movq	%rbx, 56(%rsp)                  # 8-byte Spill
	vmovdqu	1224(%r13), %ymm0
	vmovups	1256(%r13), %ymm1
	vmovups	1280(%r13), %ymm2
	vmovups	%ymm2, 344(%rsp)
	vmovaps	%ymm1, 320(%rsp)
	vmovdqa	%ymm0, 288(%rsp)
	vpxor	%xmm0, %xmm0, %xmm0
	vmovdqu	%ymm0, 376(%rsp)
	vmovdqu	%ymm0, 392(%rsp)
	movb	$31, 376(%rsp)
	movb	$-128, 423(%rsp)
	leaq	verify44.tail(%rip), %rcx
	leaq	512(%rsp), %rbx
	movl	$4227858684, %esi               # imm = 0xFC0000FC
	movq	%rbx, %rdi
	movq	%r13, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movq	23424(%rsp), %rax
	movq	23432(%rsp), %rcx
	movq	%rax, 520(%rsp)
	movq	%rcx, 584(%rsp)
	movq	23440(%rsp), %rax
	movq	%rax, 648(%rsp)
	movq	23448(%rsp), %rax
	movq	%rax, 712(%rsp)
	movq	23456(%rsp), %rax
	movq	%rax, 776(%rsp)
	movq	23464(%rsp), %rax
	movq	%rax, 840(%rsp)
	movq	23472(%rsp), %rax
	movq	%rax, 904(%rsp)
	movq	23480(%rsp), %rax
	movq	%rax, 968(%rsp)
	movq	23488(%rsp), %rax
	movq	%rax, 1032(%rsp)
	movq	23496(%rsp), %rax
	movq	%rax, 1096(%rsp)
	movq	23504(%rsp), %rax
	movq	23512(%rsp), %rcx
	movq	%rax, 1160(%rsp)
	movq	%rcx, 1224(%rsp)
	movq	23520(%rsp), %rax
	movq	%rax, 1288(%rsp)
	movq	23528(%rsp), %rax
	movq	%rax, 1352(%rsp)
	movq	23536(%rsp), %rax
	movq	%rax, 1416(%rsp)
	movq	23544(%rsp), %rax
	movq	%rax, 1480(%rsp)
	movq	23552(%rsp), %rax
	movq	%rax, 1544(%rsp)
	movq	23560(%rsp), %rax
	movq	%rax, 1608(%rsp)
	movq	23568(%rsp), %rax
	movq	%rax, 1672(%rsp)
	movq	23576(%rsp), %rax
	movq	23584(%rsp), %rcx
	movq	%rax, 1736(%rsp)
	movq	%rcx, 1800(%rsp)
	movq	23592(%rsp), %rax
	movq	%rax, 1864(%rsp)
	movq	23600(%rsp), %rax
	movq	%rax, 1928(%rsp)
	movq	23608(%rsp), %rax
	movq	%rax, 1992(%rsp)
	movq	23616(%rsp), %rax
	movq	%rax, 2056(%rsp)
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%rbx, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2560(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	23624(%rsp), %r15
	leaq	3456(%rsp), %rsi
	movl	$39, %r8d
	movq	%r15, %rdi
	movq	%rbx, %rdx
	movl	$1, %ecx
	callq	challenge
	testl	%eax, %eax
	je	.LBB46_9
# %bb.4:
	movq	%r12, 40(%rsp)                  # 8-byte Spill
	leaq	16320(%rsp), %rdx
	leaq	23168(%rsp), %r8
	vpxor	%xmm0, %xmm0, %xmm0
	vmovdqa	%ymm0, 23392(%rsp)
	vmovdqa	%ymm0, 23360(%rsp)
	vmovdqa	%ymm0, 23328(%rsp)
	vmovdqa	%ymm0, 23296(%rsp)
	vmovdqa	%ymm0, 23264(%rsp)
	vmovdqa	%ymm0, 23232(%rsp)
	vmovdqa	%ymm0, 23200(%rsp)
	vmovdqa	%ymm0, 23168(%rsp)
	movl	$6501, %eax                     # imm = 0x1965
	.p2align	4
.LBB46_5:                               # =>This Inner Loop Header: Depth=1
	movzwl	10622(%rsp,%rax,2), %ecx
	cmpl	$257, %ecx                      # imm = 0x101
	movl	$0, %esi
	adcb	$-1, %sil
	orb	$1, %sil
	negl	%ecx
	movzbl	%cl, %ecx
	movb	%sil, 23168(%rsp,%rcx)
	cmpq	$6539, %rax                     # imm = 0x198B
	je	.LBB46_7
# %bb.6:                                #   in Loop: Header=BB46_5 Depth=1
	movzwl	10624(%rsp,%rax,2), %ecx
	cmpl	$257, %ecx                      # imm = 0x101
	movl	$0, %esi
	adcb	$-1, %sil
	orb	$1, %sil
	negl	%ecx
	movzbl	%cl, %ecx
	movb	%sil, 23168(%rsp,%rcx)
	addq	$2, %rax
	jmp	.LBB46_5
.LBB46_7:
	leaq	14720(%rsp), %rdi
	leaq	17920(%rsp), %rcx
	movq	%r15, %rsi
	vzeroupper
	callq	baskingspot_fastpq_dsa_verify_c44_avx512@PLT
	leaq	verify44.tail.74(%rip), %rcx
	leaq	512(%rsp), %r15
	movl	$33554434, %esi                 # imm = 0x2000002
	movq	%r15, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2728(%rsp), %rsi
	leaq	136(%r13), %rdx
	leaq	zeros(%rip), %r12
	movl	$516, %r8d                      # imm = 0x204
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	leaq	23808(%rsp), %r14
	movl	$6, %ecx
	movl	$2, %r9d
	movq	%r14, %rdi
	xorl	%esi, %esi
	xorl	%edx, %edx
	movq	%r15, %r8
	callq	entries44
	movl	%eax, 28(%rsp)                  # 4-byte Spill
	leaq	10624(%rsp), %rdi
	xorl	%esi, %esi
	movq	%r14, %rdx
	leaq	32(%r13), %rcx
	movq	%rcx, 32(%rsp)                  # 8-byte Spill
	callq	row_of_w144
	leaq	verify44.tail.75(%rip), %rcx
	movl	$4227858684, %esi               # imm = 0xFC0000FC
	movq	%r15, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	680(%r13), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r15, %rdi
	leaq	2560(%rsp), %rsi
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$1, (%rsp)
	movl	$6, %edx
	movl	$1, %ecx
	movl	$1, %r9d
	movq	%r14, %rdi
	xorl	%esi, %esi
	movq	%r15, %r8
	callq	entries44
	movl	%eax, %ebx
	leaq	verify44.tail.76(%rip), %rcx
	movl	$33554434, %esi                 # imm = 0x2000002
	movq	%r15, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	816(%r13), %rdx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%r15, %rdi
	leaq	2728(%rsp), %rsi
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	3232(%rsp), %rsi
	leaq	288(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$7, %edx
	movl	$6, %ecx
	movl	$2, %r9d
	movq	%r14, %rdi
	xorl	%esi, %esi
	movq	%r15, %r8
	callq	entries44
	movl	%eax, 24(%rsp)                  # 4-byte Spill
	vmovaps	3232(%rsp), %ymm0
	vmovaps	3264(%rsp), %ymm1
	vmovaps	%ymm0, 448(%rsp)
	vmovaps	%ymm1, 480(%rsp)
	leaq	27968(%rsp), %rdx
	movl	$1, %esi
	leaq	10624(%rsp), %r14
	movq	%r14, %rdi
	movq	32(%rsp), %r12                  # 8-byte Reload
	movq	%r12, %rcx
	vzeroupper
	callq	row_of_w144
	leaq	32128(%rsp), %rdx
	movl	$2, %esi
	movq	%r14, %rdi
	xorl	%r14d, %r14d
	movq	%r12, %rcx
	callq	row_of_w144
	leaq	verify44.tail.77(%rip), %rcx
	movl	$201326604, %esi                # imm = 0xC00000C
	movq	%r15, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movq	64(%rsp), %rax                  # 8-byte Reload
	movq	%rax, (%rsp)
	leaq	80(%rsp), %rdi
	leaq	448(%rsp), %rsi
	xorl	%edx, %edx
	movq	72(%rsp), %rcx                  # 8-byte Reload
	movq	56(%rsp), %r8                   # 8-byte Reload
	movq	48(%rsp), %r9                   # 8-byte Reload
	callq	message_state
	movq	80(%rsp), %rax
	movq	88(%rsp), %rcx
	movq	%rax, 512(%rsp)
	movq	%rcx, 576(%rsp)
	movq	96(%rsp), %rax
	movq	%rax, 640(%rsp)
	movq	104(%rsp), %rax
	movq	%rax, 704(%rsp)
	movq	112(%rsp), %rax
	movq	%rax, 768(%rsp)
	movq	120(%rsp), %rax
	movq	%rax, 832(%rsp)
	movq	128(%rsp), %rax
	movq	%rax, 896(%rsp)
	movq	136(%rsp), %rax
	movq	%rax, 960(%rsp)
	movq	144(%rsp), %rax
	movq	%rax, 1024(%rsp)
	movq	152(%rsp), %rax
	movq	%rax, 1088(%rsp)
	movq	160(%rsp), %rax
	movq	168(%rsp), %rcx
	movq	%rax, 1152(%rsp)
	movq	%rcx, 1216(%rsp)
	movq	176(%rsp), %rax
	movq	%rax, 1280(%rsp)
	movq	184(%rsp), %rax
	movq	%rax, 1344(%rsp)
	movq	192(%rsp), %rax
	movq	%rax, 1408(%rsp)
	movq	200(%rsp), %rax
	movq	%rax, 1472(%rsp)
	movq	208(%rsp), %rax
	movq	%rax, 1536(%rsp)
	movq	216(%rsp), %rax
	movq	%rax, 1600(%rsp)
	movq	224(%rsp), %rax
	movq	%rax, 1664(%rsp)
	movq	232(%rsp), %rax
	movq	240(%rsp), %rcx
	movq	%rax, 1728(%rsp)
	movq	%rcx, 1792(%rsp)
	movq	248(%rsp), %rax
	movq	%rax, 1856(%rsp)
	movq	256(%rsp), %rax
	movq	%rax, 1920(%rsp)
	movq	264(%rsp), %rax
	movq	%rax, 1984(%rsp)
	movq	272(%rsp), %rax
	movq	%rax, 2048(%rsp)
	andl	28(%rsp), %ebx                  # 4-byte Folded Reload
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r15, %rdi
	leaq	2560(%rsp), %r12
	movq	%r12, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	movq	16(%rbp), %rax
	testq	%rax, %rax
	cmoveq	%r12, %rax
	vmovdqu	(%rax), %ymm0
	vmovups	32(%rax), %ymm1
	vmovaps	%ymm1, 22048(%rsp)
	vmovdqa	%ymm0, 22016(%rsp)
	movq	$1, (%rsp)
	movl	$13, %edx
	movl	$1, %ecx
	movl	$1, %r9d
	leaq	23808(%rsp), %r12
	movq	%r12, %rdi
	xorl	%esi, %esi
	movq	%r15, %r8
	vzeroupper
	callq	entries44
	movl	%eax, %r13d
	andl	24(%rsp), %r13d                 # 4-byte Folded Reload
	andl	%ebx, %r13d
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r15, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$516, %r8d                      # imm = 0x204
	movl	$168, %r9d
	movq	%r15, %rdi
	leaq	2728(%rsp), %rsi
	leaq	22016(%rsp), %rdx
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	movq	$0, (%rsp)
	movl	$14, %edx
	movl	$2, %ecx
	movl	$2, %r9d
	movq	%r12, %rdi
	xorl	%esi, %esi
	movq	%r15, %r8
	callq	entries44
	movl	%eax, %ebx
	movl	$3, %esi
	leaq	10624(%rsp), %rdi
	movq	%r12, %rdx
	movq	32(%rsp), %rcx                  # 8-byte Reload
	callq	row_of_w144
	leaq	22560(%rsp), %rdx
	movl	$3, %ecx
	movq	%r15, %rdi
	leaq	2560(%rsp), %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	testl	%ebx, %r13d
	movq	40(%rsp), %rax                  # 8-byte Reload
	je	.LBB46_9
# %bb.8:
	vmovdqa	2560(%rsp), %ymm0
	vpxor	(%rax), %ymm0, %ymm0
	xorl	%r14d, %r14d
	vptest	%ymm0, %ymm0
	sete	%r14b
.LBB46_9:
	movl	%r14d, %eax
	leaq	-40(%rbp), %rsp
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	.cfi_def_cfa %rsp, 8
	vzeroupper
	retq
.Lfunc_end46:
	.size	verify44, .Lfunc_end46-verify44
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa44_verify_mu_avx512 # -- Begin function baskingspot_fastpq_mldsa44_verify_mu_avx512
	.globl	baskingspot_fastpq_mldsa44_verify_mu_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa44_verify_mu_avx512,@function
baskingspot_fastpq_mldsa44_verify_mu_avx512: # @baskingspot_fastpq_mldsa44_verify_mu_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	subq	$16, %rsp
	movq	%rdx, (%rsp)
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	verify44
	addq	$16, %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end47:
	.size	baskingspot_fastpq_mldsa44_verify_mu_avx512, .Lfunc_end47-baskingspot_fastpq_mldsa44_verify_mu_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa44_verify_prepared_avx512 # -- Begin function baskingspot_fastpq_mldsa44_verify_prepared_avx512
	.globl	baskingspot_fastpq_mldsa44_verify_prepared_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa44_verify_prepared_avx512,@function
baskingspot_fastpq_mldsa44_verify_prepared_avx512: # @baskingspot_fastpq_mldsa44_verify_prepared_avx512
	.cfi_startproc
# %bb.0:
	cmpq	$255, %r9
	ja	.LBB48_2
# %bb.1:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	subq	$16, %rsp
	movq	$0, (%rsp)
	callq	verify_kept44
	addq	$16, %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.LBB48_2:
	.cfi_restore %rbp
	xorl	%eax, %eax
	retq
.Lfunc_end48:
	.size	baskingspot_fastpq_mldsa44_verify_prepared_avx512, .Lfunc_end48-baskingspot_fastpq_mldsa44_verify_prepared_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function verify_kept44
	.type	verify_kept44,@function
verify_kept44:                          # @verify_kept44
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$3200, %rsp                     # imm = 0xC80
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%r9, %r15
	movq	%r8, %rbx
	movq	%rcx, %r12
	movq	%rdx, %r13
	movq	%rdi, %r14
	leaq	10368(%rsp), %rdi
	movq	%rsi, 40(%rsp)                  # 8-byte Spill
	callq	read44
	testl	%eax, %eax
	je	.LBB49_1
# %bb.2:
	movq	23168(%rsp), %rax
	movq	23176(%rsp), %rcx
	movq	%rax, 256(%rsp)
	movq	%rcx, 320(%rsp)
	movq	23184(%rsp), %rax
	movq	%rax, 384(%rsp)
	movq	23192(%rsp), %rax
	movq	%rax, 448(%rsp)
	movq	23200(%rsp), %rax
	movq	%rax, 512(%rsp)
	movq	23208(%rsp), %rax
	movq	%rax, 576(%rsp)
	movq	23216(%rsp), %rax
	movq	%rax, 640(%rsp)
	movq	23224(%rsp), %rax
	movq	%rax, 704(%rsp)
	movq	23232(%rsp), %rax
	movq	%rax, 768(%rsp)
	movq	23240(%rsp), %rax
	movq	%rax, 832(%rsp)
	movq	23248(%rsp), %rax
	movq	23256(%rsp), %rcx
	movq	%rax, 896(%rsp)
	movq	%rcx, 960(%rsp)
	movq	23264(%rsp), %rax
	movq	%rax, 1024(%rsp)
	movq	23272(%rsp), %rax
	movq	%rax, 1088(%rsp)
	movq	23280(%rsp), %rax
	movq	%rax, 1152(%rsp)
	movq	23288(%rsp), %rax
	movq	%rax, 1216(%rsp)
	movq	23296(%rsp), %rax
	movq	%rax, 1280(%rsp)
	movq	23304(%rsp), %rax
	movq	%rax, 1344(%rsp)
	movq	23312(%rsp), %rax
	movq	%rax, 1408(%rsp)
	movq	23320(%rsp), %rax
	movq	23328(%rsp), %rcx
	movq	%rax, 1472(%rsp)
	movq	%rcx, 1536(%rsp)
	movq	23336(%rsp), %rax
	movq	%rax, 1600(%rsp)
	movq	23344(%rsp), %rax
	movq	%rax, 1664(%rsp)
	movq	23352(%rsp), %rax
	movq	%rax, 1728(%rsp)
	movq	23360(%rsp), %rax
	movq	%rax, 1792(%rsp)
	leaq	64(%r14), %rsi
	movq	%r12, (%rsp)
	leaq	48(%rsp), %rdi
	xorl	%r12d, %r12d
	xorl	%edx, %edx
	movq	%rbx, %rcx
	movq	%r15, %r8
	movq	%r13, %r9
	callq	message_state
	movq	48(%rsp), %rax
	movq	56(%rsp), %rcx
	movq	%rax, 264(%rsp)
	movq	%rcx, 328(%rsp)
	movq	64(%rsp), %rax
	movq	%rax, 392(%rsp)
	movq	72(%rsp), %rax
	movq	%rax, 456(%rsp)
	movq	80(%rsp), %rax
	movq	%rax, 520(%rsp)
	movq	88(%rsp), %rax
	movq	%rax, 584(%rsp)
	movq	96(%rsp), %rax
	movq	%rax, 648(%rsp)
	movq	104(%rsp), %rax
	movq	%rax, 712(%rsp)
	movq	112(%rsp), %rax
	movq	%rax, 776(%rsp)
	movq	120(%rsp), %rax
	movq	%rax, 840(%rsp)
	movq	128(%rsp), %rax
	movq	136(%rsp), %rcx
	movq	%rax, 904(%rsp)
	movq	%rcx, 968(%rsp)
	movq	144(%rsp), %rax
	movq	%rax, 1032(%rsp)
	movq	152(%rsp), %rax
	movq	%rax, 1096(%rsp)
	movq	160(%rsp), %rax
	movq	%rax, 1160(%rsp)
	movq	168(%rsp), %rax
	movq	%rax, 1224(%rsp)
	movq	176(%rsp), %rax
	movq	%rax, 1288(%rsp)
	movq	184(%rsp), %rax
	movq	%rax, 1352(%rsp)
	movq	192(%rsp), %rax
	movq	%rax, 1416(%rsp)
	movq	200(%rsp), %rax
	movq	208(%rsp), %rcx
	movq	%rax, 1480(%rsp)
	movq	%rcx, 1544(%rsp)
	movq	216(%rsp), %rax
	movq	%rax, 1608(%rsp)
	movq	224(%rsp), %rax
	movq	%rax, 1672(%rsp)
	movq	232(%rsp), %rax
	movq	%rax, 1736(%rsp)
	movq	240(%rsp), %rax
	movq	%rax, 1800(%rsp)
	leaq	2304(%rsp), %r15
	leaq	zeros(%rip), %rcx
	leaq	256(%rsp), %rbx
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r15, %rsi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	23368(%rsp), %r13
	movl	$39, %r8d
	movq	%r13, %rdi
	movq	%r15, %rsi
	movq	%rbx, %rdx
	xorl	%ecx, %ecx
	callq	challenge
	testl	%eax, %eax
	je	.LBB49_7
# %bb.3:
	movq	16(%rbp), %r12
	leaq	16768(%r14), %rdx
	leaq	22912(%rsp), %r8
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 23136(%rsp)
	vmovaps	%ymm0, 23104(%rsp)
	vmovaps	%ymm0, 23072(%rsp)
	vmovaps	%ymm0, 23040(%rsp)
	vmovaps	%ymm0, 23008(%rsp)
	vmovaps	%ymm0, 22976(%rsp)
	vmovaps	%ymm0, 22944(%rsp)
	vmovaps	%ymm0, 22912(%rsp)
	movl	$6501, %eax                     # imm = 0x1965
	.p2align	4
.LBB49_4:                               # =>This Inner Loop Header: Depth=1
	movzwl	10366(%rsp,%rax,2), %ecx
	cmpl	$257, %ecx                      # imm = 0x101
	movl	$0, %esi
	adcb	$-1, %sil
	orb	$1, %sil
	negl	%ecx
	movzbl	%cl, %ecx
	movb	%sil, 22912(%rsp,%rcx)
	cmpq	$6539, %rax                     # imm = 0x198B
	je	.LBB49_6
# %bb.5:                                #   in Loop: Header=BB49_4 Depth=1
	movzwl	10368(%rsp,%rax,2), %ecx
	cmpl	$257, %ecx                      # imm = 0x101
	movl	$0, %esi
	adcb	$-1, %sil
	orb	$1, %sil
	negl	%ecx
	movzbl	%cl, %ecx
	movb	%sil, 22912(%rsp,%rcx)
	addq	$2, %rax
	jmp	.LBB49_4
.LBB49_6:
	leaq	14464(%rsp), %rdi
	leaq	17664(%rsp), %rcx
	movq	%r13, %rsi
	vzeroupper
	callq	baskingspot_fastpq_dsa_verify_c44_avx512@PLT
	leaq	21760(%rsp), %rbx
	testq	%r12, %r12
	leaq	3200(%rsp), %rax
	cmovneq	%r12, %rax
	vmovups	(%rax), %ymm0
	vmovups	32(%rax), %ymm1
	vmovaps	%ymm1, 21792(%rsp)
	vmovaps	%ymm0, 21760(%rsp)
	leaq	10368(%rsp), %r13
	movq	%r13, %rdi
	xorl	%esi, %esi
	leaq	128(%r14), %rdx
	xorl	%ecx, %ecx
	vzeroupper
	callq	row_of_w144
	leaq	4288(%r14), %rdx
	movl	$1, %esi
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	row_of_w144
	leaq	8448(%r14), %rdx
	movl	$2, %esi
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	row_of_w144
	addq	$12608, %r14                    # imm = 0x3140
	movl	$3, %esi
	movq	%r13, %rdi
	movq	%r14, %rdx
	xorl	%ecx, %ecx
	callq	row_of_w144
	leaq	nothing(%rip), %rcx
	leaq	256(%rsp), %r14
	movl	$1, %esi
	movq	%r14, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$7, %ecx
	movq	%r14, %rdi
	movq	%r15, %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	vmovdqa	2304(%rsp), %ymm0
	movq	40(%rsp), %rax                  # 8-byte Reload
	vpxor	(%rax), %ymm0, %ymm0
	xorl	%r12d, %r12d
	vptest	%ymm0, %ymm0
	sete	%r12b
	jmp	.LBB49_7
.LBB49_1:
	xorl	%r12d, %r12d
.LBB49_7:
	movl	%r12d, %eax
	leaq	-40(%rbp), %rsp
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	.cfi_def_cfa %rsp, 8
	vzeroupper
	retq
.Lfunc_end49:
	.size	verify_kept44, .Lfunc_end49-verify_kept44
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa44_verify_prepared_mu_avx512 # -- Begin function baskingspot_fastpq_mldsa44_verify_prepared_mu_avx512
	.globl	baskingspot_fastpq_mldsa44_verify_prepared_mu_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa44_verify_prepared_mu_avx512,@function
baskingspot_fastpq_mldsa44_verify_prepared_mu_avx512: # @baskingspot_fastpq_mldsa44_verify_prepared_mu_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	subq	$16, %rsp
	movq	%rdx, (%rsp)
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	verify_kept44
	addq	$16, %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end50:
	.size	baskingspot_fastpq_mldsa44_verify_prepared_mu_avx512, .Lfunc_end50-baskingspot_fastpq_mldsa44_verify_prepared_mu_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa44_prepare_pk_avx512 # -- Begin function baskingspot_fastpq_mldsa44_prepare_pk_avx512
	.globl	baskingspot_fastpq_mldsa44_prepare_pk_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa44_prepare_pk_avx512,@function
baskingspot_fastpq_mldsa44_prepare_pk_avx512: # @baskingspot_fastpq_mldsa44_prepare_pk_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$576, %rsp                      # imm = 0x240
	.cfi_offset %rbx, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %rbx
	movq	%rdi, %r14
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 352(%rsp)
	vmovaps	%ymm0, 320(%rsp)
	vmovaps	%ymm0, 288(%rsp)
	vmovaps	%ymm0, 256(%rsp)
	vmovaps	%ymm0, 224(%rsp)
	vmovaps	%ymm0, 192(%rsp)
	movq	$0, 384(%rsp)
	vmovups	1224(%rsi), %ymm1
	vmovups	1256(%rsi), %ymm2
	vmovups	1280(%rsi), %ymm3
	vmovups	%ymm3, 88(%rsp)
	vmovaps	%ymm2, 64(%rsp)
	vmovaps	%ymm1, 32(%rsp)
	vmovups	%ymm0, 120(%rsp)
	vmovups	%ymm0, 136(%rsp)
	movb	$31, 120(%rsp)
	movb	$-128, 167(%rsp)
	leaq	192(%rsp), %r15
	movl	$9, %edx
	movq	%r15, %rdi
	vzeroupper
	callq	baskingspot_fastpq_keccak_one136_avx512@PLT
	leaq	32(%rsp), %rsi
	movl	$1, %edx
	movq	%r15, %rdi
	callq	baskingspot_fastpq_keccak_one136_avx512@PLT
	leaq	64(%r14), %rdi
	movl	$64, %edx
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	16768(%r14), %rdi
	leaq	32(%rbx), %rsi
	leaq	448(%rsp), %r15
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512@PLT
	leaq	18368(%r14), %rdi
	leaq	352(%rbx), %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512@PLT
	leaq	19968(%r14), %rdi
	leaq	672(%rbx), %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512@PLT
	leaq	21568(%r14), %rdi
	leaq	992(%rbx), %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512@PLT
	subq	$-128, %r14
	movq	%r14, %rdi
	movq	%rbx, %rsi
	callq	expand44
	leaq	-24(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end51:
	.size	baskingspot_fastpq_mldsa44_prepare_pk_avx512, .Lfunc_end51-baskingspot_fastpq_mldsa44_prepare_pk_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa65_keygen_avx512 # -- Begin function baskingspot_fastpq_mldsa65_keygen_avx512
	.globl	baskingspot_fastpq_mldsa65_keygen_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa65_keygen_avx512,@function
baskingspot_fastpq_mldsa65_keygen_avx512: # @baskingspot_fastpq_mldsa65_keygen_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$3392, %rsp                     # imm = 0xD40
	movq	%rsp, %rcx
	xorl	%r8d, %r8d
	callq	generate65
	movq	%rbp, %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end52:
	.size	baskingspot_fastpq_mldsa65_keygen_avx512, .Lfunc_end52-baskingspot_fastpq_mldsa65_keygen_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function generate65
	.type	generate65,@function
generate65:                             # @generate65
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$1600, %rsp                     # imm = 0x640
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rcx, %r13
	movq	%rsi, 32(%rsp)                  # 8-byte Spill
	movq	%rdi, %r14
	movq	%rdi, 64(%rsp)                  # 8-byte Spill
	leaq	5184(%rcx), %rdi
	movq	%rdi, 48(%rsp)                  # 8-byte Spill
	leaq	10368(%rcx), %rsi
	movq	%rsi, 56(%rsp)                  # 8-byte Spill
	leaq	25920(%rcx), %rax
	movl	%r8d, 24(%rsp)                  # 4-byte Spill
	testl	%r8d, %r8d
	cmoveq	%rsi, %rax
	movq	%rax, 88(%rsp)                  # 8-byte Spill
	leaq	20736(%rcx), %rax
	testl	%r8d, %r8d
	cmoveq	%rdi, %rax
	movq	%rax, 80(%rsp)                  # 8-byte Spill
	leaq	15552(%rcx), %rsi
	testl	%r8d, %r8d
	leaq	generate65.tail(%rip), %rcx
	leaq	2304(%rsp), %r15
	cmoveq	%r13, %rsi
	movq	%rsi, 72(%rsp)                  # 8-byte Spill
	movq	%r13, 40(%rsp)                  # 8-byte Spill
	leaq	21824(%rsp), %r12
	leaq	256(%rsp), %rbx
	movl	$65537, %esi                    # imm = 0x10001
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r15, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run1_avx512@PLT
	movl	$128, %edx
	movq	%r12, %rdi
	movq	%r12, %rbx
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovaps	21824(%rsp), %ymm0
	vmovups	%ymm0, (%r14)
	vmovaps	21824(%rsp), %ymm0
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %r14
	vmovups	%ymm0, (%r14)
	leaq	21920(%rsp), %rsi
	leaq	generate65.tail.80(%rip), %r15
	leaq	32(%r14), %rdi
	movl	$32, %edx
	vzeroupper
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$4278190335, %esi               # imm = 0xFF0000FF
	leaq	256(%rsp), %r12
	movq	%r12, %rdi
	movq	%rbx, %rdx
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r12, %r15
	leaq	2304(%rsp), %r12
	movq	%r12, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	leaq	21856(%rsp), %rbx
	movl	$8, %ecx
	movq	%r13, %rdi
	vmovd	24(%rsp), %xmm15
	vmovd	%xmm15, %esi
	xorl	%edx, %edx
	movq	%r15, %r8
	movq	%r15, %r13
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, 28(%rsp)                  # 4-byte Spill
	movl	$16711935, %esi                 # imm = 0xFF00FF
	movq	%r15, %rdi
	movq	%rbx, %rdx
	leaq	generate65.tail.81(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	movl	$770, %r8d                      # imm = 0x302
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%r12, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	2472(%rsp), %rax
	movq	%rax, (%rsp)
	leaq	3368(%rsp), %rbx
	leaq	10368(%rsp), %r15
	movq	%r15, %rdi
	movq	%r14, %rsi
	xorl	%edx, %edx
	movq	%r13, %rcx
	xorl	%r8d, %r8d
	movq	%r12, %r9
	callq	small65
	movl	%eax, %r12d
	vmovd	28(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %r12d
	movq	%rbx, (%rsp)
	leaq	4264(%rsp), %rbx
	movl	$1, %edx
	movq	%r15, %rdi
	movq	%r14, %rsi
	movq	%r13, %rcx
	movl	$1, %r8d
	leaq	3200(%rsp), %r9
	callq	small65
	movl	%eax, %r15d
	movq	%rbx, (%rsp)
	movl	$2, %edx
	leaq	10368(%rsp), %rdi
	movq	%r14, %rsi
	movq	%r13, %rcx
	movq	%r13, %rbx
	movl	$2, %r8d
	leaq	4096(%rsp), %r9
	callq	small65
	movl	%eax, %r13d
	andl	%r15d, %r13d
	andl	%r12d, %r13d
	leaq	5160(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$3, %edx
	leaq	10368(%rsp), %r12
	movq	%r12, %rdi
	movq	%r14, %rsi
	movq	%rbx, %rcx
	movl	$3, %r8d
	leaq	4992(%rsp), %r9
	callq	small65
	movl	%eax, %r15d
	leaq	6056(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$4, %edx
	movq	%r12, %rdi
	movq	%r14, %rsi
	movq	%rbx, %rcx
	movl	$4, %r8d
	leaq	5888(%rsp), %r9
	callq	small65
	movl	%eax, %r12d
	andl	%r15d, %r12d
	leaq	6952(%rsp), %rax
	movq	%rax, (%rsp)
	leaq	7848(%rsp), %r15
	movl	$5, %edx
	leaq	10368(%rsp), %rdi
	movq	%r14, %rsi
	movq	%rbx, %rcx
	movl	$5, %r8d
	leaq	6784(%rsp), %r9
	callq	small65
	andl	%r12d, %eax
	andl	%r13d, %eax
	movl	%eax, 28(%rsp)                  # 4-byte Spill
	movq	%r15, (%rsp)
	movl	$6, %edx
	leaq	10368(%rsp), %r12
	movq	%r12, %rdi
	movq	%r14, %rsi
	movq	%rbx, %r15
	movq	%rbx, %rcx
	movl	$6, %r8d
	leaq	7680(%rsp), %r9
	callq	small65
	movl	%eax, %r13d
	leaq	8744(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$7, %edx
	movq	%r12, %rdi
	movq	%r12, %rbx
	movq	%r14, %rsi
	movq	%r15, %rcx
	movl	$7, %r8d
	leaq	8576(%rsp), %r9
	callq	small65
	movl	%eax, %r12d
	andl	%r13d, %r12d
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	32(%r15), %rdi
	leaq	1536(%r14), %rsi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r14
	movq	%r14, %rdx
	movq	%rbx, %rcx
	leaq	15488(%rsp), %r8
	leaq	17728(%rsp), %r9
	callq	baskingspot_fastpq_dsa_key_row65_avx512@PLT
	movl	$4278190335, %esi               # imm = 0xFF0000FF
	leaq	256(%rsp), %r13
	movq	%r13, %rdi
	leaq	21824(%rsp), %rdx
	leaq	generate65.tail.82(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r13, %rdi
	leaq	2304(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$8, %edx
	movl	$8, %ecx
	movq	%r14, %rdi
	vmovd	24(%rsp), %xmm15
	vmovd	%xmm15, %esi
	movq	%r13, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, %r13d
	andl	%r12d, %r13d
	movq	%r15, %r14
	leaq	352(%r15), %rdi
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	1952(%rbx), %rsi
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	leaq	10368(%rsp), %r12
	movq	%r12, %rcx
	leaq	15808(%rsp), %r8
	leaq	17728(%rsp), %r15
	movq	%r15, %r9
	callq	baskingspot_fastpq_dsa_key_row65_avx512@PLT
	leaq	672(%r14), %rdi
	leaq	2368(%rbx), %rsi
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r12, %rcx
	leaq	16128(%rsp), %r8
	movq	%r15, %r9
	callq	baskingspot_fastpq_dsa_key_row65_avx512@PLT
	movl	$4278190335, %eax               # imm = 0xFF0000FF
	leaq	-16777217(%rax), %rsi
	leaq	256(%rsp), %r14
	movq	%r14, %rdi
	leaq	21824(%rsp), %rdx
	leaq	generate65.tail.83(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$65537, %esi                    # imm = 0x10001
	movq	%r14, %rdi
	leaq	21856(%rsp), %rdx
	leaq	generate65.tail.84(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	movl	$770, %r8d                      # imm = 0x302
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	2304(%rsp), %r14
	movq	%r14, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	2472(%rsp), %rax
	movq	%rax, (%rsp)
	leaq	nothing(%rip), %r12
	movl	$8, %edx
	leaq	10368(%rsp), %rdi
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %r15
	movq	%r15, %rsi
	leaq	256(%rsp), %rbx
	movq	%rbx, %rcx
	xorl	%r8d, %r8d
	movq	%r14, %r9
	callq	small65
	andl	%r13d, %eax
	vmovd	28(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %eax
	movl	%eax, 56(%rsp)                  # 4-byte Spill
	movl	$1, %esi
	movq	%rbx, %rdi
	movq	%r12, %rdx
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	2640(%rsp), %rsi
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %r13
	movq	%r13, %rdx
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$16, %edx
	movl	$7, %ecx
	movl	$1, %r9d
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	vmovd	24(%rsp), %xmm15
	vmovd	%xmm15, %esi
	movq	%rbx, %r8
	callq	entries65
	movl	%eax, 48(%rsp)                  # 4-byte Spill
	leaq	992(%r13), %rdi
	movq	%r15, %r14
	leaq	2784(%r15), %rsi
	leaq	16448(%rsp), %r8
	vmovq	72(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	leaq	10368(%rsp), %rcx
	leaq	17728(%rsp), %r9
	callq	baskingspot_fastpq_dsa_key_row65_avx512@PLT
	leaq	408(%r13), %rdx
	movl	$1, %ecx
	movq	%rbx, %rdi
	leaq	2304(%rsp), %r12
	movq	%r12, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	movl	$4278190335, %esi               # imm = 0xFF0000FF
	addq	$-117440519, %rsi               # imm = 0xF8FFFFF9
	movq	%rbx, %rdi
	leaq	21824(%rsp), %rdx
	leaq	generate65.tail.85(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$393222, %esi                   # imm = 0x60006
	movq	%rbx, %rdi
	leaq	21856(%rsp), %rdx
	leaq	generate65.tail.86(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	leaq	544(%r13), %rdx
	movl	$514, %r8d                      # imm = 0x202
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r12, %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	3368(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$9, %edx
	leaq	10368(%rsp), %r15
	movq	%r15, %rdi
	movq	%r14, %rsi
	movq	%rbx, %rcx
	movl	$1, %r8d
	leaq	3200(%rsp), %r9
	callq	small65
	movl	%eax, %r12d
	vmovd	48(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %r12d
	leaq	4264(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$10, %edx
	movq	%r15, %rdi
	movq	%r14, %rsi
	movq	%rbx, %rcx
	movl	$2, %r8d
	leaq	4096(%rsp), %r9
	callq	small65
	movl	%eax, %r15d
	andl	%r12d, %r15d
	movl	$100663302, %esi                # imm = 0x6000006
	movq	%rbx, %rdi
	leaq	21824(%rsp), %rdx
	leaq	generate65.tail.87(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movq	%r13, %r14
	leaq	816(%r13), %rdx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	2640(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$23, %edx
	movl	$5, %ecx
	movl	$3, %r9d
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	vmovd	24(%rsp), %xmm15
	vmovd	%xmm15, %r13d
	movl	%r13d, %esi
	movq	%rbx, %r8
	callq	entries65
	movl	%eax, %r12d
	andl	%r15d, %r12d
	leaq	1312(%r14), %rdi
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %rax
	leaq	3200(%rax), %rsi
	leaq	16768(%rsp), %r8
	vmovq	80(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	leaq	10368(%rsp), %rcx
	leaq	17728(%rsp), %rbx
	movq	%rbx, %r9
	callq	baskingspot_fastpq_dsa_key_row65_avx512@PLT
	leaq	1224(%r14), %rdx
	movl	$514, %r8d                      # imm = 0x202
	movl	$168, %r9d
	leaq	256(%rsp), %r15
	movq	%r15, %rdi
	leaq	2304(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	movq	$2, (%rsp)
	movl	$28, %edx
	movl	$2, %ecx
	movl	$1, %r9d
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	movl	%r13d, %esi
	movq	%r15, %r8
	movq	%r15, %r13
	callq	entries65
	movl	%eax, %r15d
	andl	%r12d, %r15d
	vmovd	56(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %r15d
	leaq	1632(%r14), %rdi
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	3616(%r12), %rsi
	leaq	17088(%rsp), %r8
	vmovq	88(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	leaq	10368(%rsp), %rcx
	movq	%rbx, %r9
	callq	baskingspot_fastpq_dsa_key_row65_avx512@PLT
	movq	%r14, %rdx
	movq	%r12, %r14
	vmovups	1904(%rdx), %ymm0
	vmovups	1920(%rdx), %ymm1
	vmovups	%ymm1, 112(%rsp)
	vmovaps	%ymm0, 96(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 144(%rsp)
	vmovups	%ymm0, 200(%rsp)
	vmovups	%ymm0, 176(%rsp)
	movb	$31, 144(%rsp)
	movb	$-128, 231(%rsp)
	addq	$1496, %rdx                     # imm = 0x5D8
	movl	$3, %ecx
	movq	%r13, %rdi
	leaq	2304(%rsp), %r12
	movq	%r12, %rsi
	vzeroupper
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	leaq	96(%rsp), %rdx
	movl	$1, %ecx
	movq	%r13, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	vmovaps	2304(%rsp), %ymm0
	vmovaps	2336(%rsp), %ymm1
	vmovups	%ymm1, 96(%r14)
	vmovups	%ymm0, 64(%r14)
	movl	$384, %esi                      # imm = 0x180
	movq	%r12, %rdi
	vzeroupper
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	3200(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	4096(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	4992(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	5888(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	6784(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	7680(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	8576(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$2048, %esi                     # imm = 0x800
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$11584, %esi                    # imm = 0x2D40
	leaq	10368(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	testl	%r15d, %r15d
	jne	.LBB53_2
# %bb.1:
	movl	$4032, %edx                     # imm = 0xFC0
	movq	%r14, %rdi
	xorl	%esi, %esi
	callq	baskingspot_fastpq_memset@PLT
	#APP
	#NO_APP
.LBB53_2:
	movl	%r15d, %eax
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end53:
	.size	generate65, .Lfunc_end53-generate65
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa65_keygen_prepared_avx512 # -- Begin function baskingspot_fastpq_mldsa65_keygen_prepared_avx512
	.globl	baskingspot_fastpq_mldsa65_keygen_prepared_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa65_keygen_prepared_avx512,@function
baskingspot_fastpq_mldsa65_keygen_prepared_avx512: # @baskingspot_fastpq_mldsa65_keygen_prepared_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$64, %rsp
	.cfi_offset %rbx, -24
	movq	%rsi, %rbx
	leaq	128(%rsi), %rcx
	movq	%rsp, %rsi
	movl	$1, %r8d
	callq	generate65
	testl	%eax, %eax
	je	.LBB54_1
# %bb.2:
	movq	%rsp, %rsi
	movq	%rbx, %rdi
	callq	keep65
	movl	%eax, %ebx
	jmp	.LBB54_3
.LBB54_1:
	xorl	%ebx, %ebx
.LBB54_3:
	movq	%rsp, %rdi
	movl	$4032, %esi                     # imm = 0xFC0
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	%ebx, %eax
	leaq	-8(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end54:
	.size	baskingspot_fastpq_mldsa65_keygen_prepared_avx512, .Lfunc_end54-baskingspot_fastpq_mldsa65_keygen_prepared_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function keep65
	.type	keep65,@function
keep65:                                 # @keep65
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$128, %rsp
	.cfi_offset %rbx, -48
	.cfi_offset %r12, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %r15
	movq	%rdi, %r14
	addq	$31232, %rdi                    # imm = 0x7A00
	movq	%rsp, %rbx
	movq	%rbx, %rdx
	callq	open65
	movl	%eax, %r12d
	leaq	40384(%r14), %rdi
	leaq	1536(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	41984(%r14), %rdi
	leaq	1952(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	43584(%r14), %rdi
	leaq	2368(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	45184(%r14), %rdi
	leaq	2784(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	46784(%r14), %rdi
	leaq	3200(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	48384(%r14), %rdi
	leaq	3616(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	32(%r14), %rdi
	leaq	32(%r15), %rsi
	movl	$32, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovups	64(%r15), %ymm0
	vmovups	96(%r15), %ymm1
	vmovups	%ymm1, 96(%r14)
	vmovups	%ymm0, 64(%r14)
	movl	$4096, %esi                     # imm = 0x1000
	movq	%rbx, %rdi
	vzeroupper
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	%r12d, %eax
	leaq	-32(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end55:
	.size	keep65, .Lfunc_end55-keep65
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa65_prepare_sk_avx512 # -- Begin function baskingspot_fastpq_mldsa65_prepare_sk_avx512
	.globl	baskingspot_fastpq_mldsa65_prepare_sk_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa65_prepare_sk_avx512,@function
baskingspot_fastpq_mldsa65_prepare_sk_avx512: # @baskingspot_fastpq_mldsa65_prepare_sk_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%rbx
	pushq	%rax
	.cfi_offset %rbx, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %rbx
	movq	%rdi, %r14
	addq	$128, %rdi
	callq	expand65
	movl	%eax, %r15d
	movq	%r14, %rdi
	movq	%rbx, %rsi
	callq	keep65
	andl	%r15d, %eax
	addq	$8, %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end56:
	.size	baskingspot_fastpq_mldsa65_prepare_sk_avx512, .Lfunc_end56-baskingspot_fastpq_mldsa65_prepare_sk_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function expand65
	.type	expand65,@function
expand65:                               # @expand65
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$2112, %rsp                     # imm = 0x840
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %r15
	movq	%rdi, %r13
	leaq	expand65.tail(%rip), %rcx
	leaq	64(%rsp), %r14
	movl	$4278190335, %esi               # imm = 0xFF0000FF
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2112(%rsp), %rsi
	leaq	zeros(%rip), %r12
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r12, %rdx
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$8, %ecx
	movq	%r13, %rdi
	movl	$1, %esi
	xorl	%edx, %edx
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, %ebx
	leaq	expand65.tail.88(%rip), %rcx
	movl	$4278190335, %esi               # imm = 0xFF0000FF
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	2112(%rsp), %rsi
	movq	%r12, %rdx
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$8, %edx
	movl	$8, %ecx
	movq	%r13, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, %r12d
	andl	%ebx, %r12d
	leaq	expand65.tail.89(%rip), %rcx
	movl	$4278190335, %esi               # imm = 0xFF0000FF
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	2112(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$16, %edx
	movl	$8, %ecx
	movq	%r13, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, %ebx
	leaq	expand65.tail.90(%rip), %rcx
	movl	$1056964671, %esi               # imm = 0x3F00003F
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	2112(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$24, %edx
	movl	$6, %ecx
	movq	%r13, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries65
	andl	%ebx, %eax
	andl	%r12d, %eax
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end57:
	.size	expand65, .Lfunc_end57-expand65
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa65_sign_avx512 # -- Begin function baskingspot_fastpq_mldsa65_sign_avx512
	.globl	baskingspot_fastpq_mldsa65_sign_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa65_sign_avx512,@function
baskingspot_fastpq_mldsa65_sign_avx512: # @baskingspot_fastpq_mldsa65_sign_avx512
	.cfi_startproc
# %bb.0:
	cmpq	$255, %r9
	ja	.LBB58_2
# %bb.1:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %r11
	pushq	%r11
	pushq	$0
	callq	sign65
	addq	$16, %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.LBB58_2:
	.cfi_restore %rbp
	xorl	%eax, %eax
	retq
.Lfunc_end58:
	.size	baskingspot_fastpq_mldsa65_sign_avx512, .Lfunc_end58-baskingspot_fastpq_mldsa65_sign_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function sign65
	.type	sign65,@function
sign65:                                 # @sign65
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$64, %rsp
	movq	$0, (%rsp)
	movq	%rsp, %r11
	subq	$102400, %r11                   # imm = 0x19000
.LBB59_1:                               # =>This Inner Loop Header: Depth=1
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LBB59_1
# %bb.2:
	subq	$3328, %rsp                     # imm = 0xD00
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%r9, 40(%rsp)                   # 8-byte Spill
	movq	%r8, 80(%rsp)                   # 8-byte Spill
	movq	%rcx, 72(%rsp)                  # 8-byte Spill
	movq	%rdx, 88(%rsp)                  # 8-byte Spill
	movq	%rsi, %r13
	movq	%rdi, 104(%rsp)                 # 8-byte Spill
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %rbx
	vmovq	24(%rbp), %xmm15
	vmovq	%xmm15, %r14
	leaq	54016(%rsp), %rdx
	leaq	65472(%rsp), %rdi
	callq	open65
	movl	%eax, 60(%rsp)                  # 4-byte Spill
	leaq	32(%r13), %rsi
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%xmm0, 65376(%rsp)
	movq	$0, 65392(%rsp)
	movq	$5, 65408(%rsp)
	movq	$1, 65416(%rsp)
	movq	$1, 65424(%rsp)
	leaq	62400(%rsp), %rdi
	movl	$32, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	62432(%rsp), %rdi
	movl	$32, %edx
	movq	%r14, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movabsq	$-9223372036854775777, %rax     # imm = 0x800000000000001F
	movq	%rax, 62528(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 65008(%rsp)
	vmovups	%ymm0, 65064(%rsp)
	vmovups	%ymm0, 65040(%rsp)
	movb	$31, 65008(%rsp)
	movb	$-128, 65095(%rsp)
	leaq	64(%r13), %rax
	movq	%rax, 64(%rsp)                  # 8-byte Spill
	leaq	sign65.tail(%rip), %rcx
	leaq	320(%rsp), %r12
	movl	$4278190335, %r14d              # imm = 0xFF0000FF
	movl	$4278190335, %esi               # imm = 0xFF0000FF
	movq	%r12, %rdi
	movq	%r13, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2368(%rsp), %rsi
	leaq	zeros(%rip), %r15
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r15, %rdx
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	leaq	74624(%rsp), %rdi
	movl	$8, %ecx
	movl	$1, %esi
	xorl	%edx, %edx
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, 56(%rsp)                  # 4-byte Spill
	leaq	sign65.tail.91(%rip), %rcx
	movl	$4278190335, %esi               # imm = 0xFF0000FF
	movq	%r12, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	leaq	2368(%rsp), %rsi
	movq	%r15, %rdx
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$8, %edx
	movl	$8, %ecx
	leaq	74624(%rsp), %rdi
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, 52(%rsp)                  # 4-byte Spill
	addq	$-16777217, %r14                # imm = 0xFEFFFFFF
	leaq	sign65.tail.92(%rip), %rcx
	movq	%r12, %rdi
	movq	%r12, %r15
	movq	%r14, %rsi
	movq	%r13, %rdx
	movq	%r13, %r14
	movq	%r13, 96(%rsp)                  # 8-byte Spill
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	vmovq	72(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, (%rsp)
	leaq	112(%rsp), %rdi
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	xorl	%edx, %edx
	vmovq	80(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r8
	vmovq	88(%rsp), %xmm15
	vmovq	%xmm15, %r9
	callq	message_state
	vmovq	112(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovq	120(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rax, 320(%rsp)
	movq	%rcx, 384(%rsp)
	vmovq	128(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 448(%rsp)
	vmovq	136(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 512(%rsp)
	vmovq	144(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 576(%rsp)
	vmovq	152(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 640(%rsp)
	vmovq	160(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 704(%rsp)
	vmovq	168(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 768(%rsp)
	vmovq	176(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 832(%rsp)
	vmovq	184(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 896(%rsp)
	vmovq	192(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovq	200(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rax, 960(%rsp)
	movq	%rcx, 1024(%rsp)
	vmovq	208(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1088(%rsp)
	vmovq	216(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1152(%rsp)
	vmovq	224(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1216(%rsp)
	vmovq	232(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1280(%rsp)
	vmovq	240(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1344(%rsp)
	vmovq	248(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1408(%rsp)
	vmovq	256(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1472(%rsp)
	vmovq	264(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovq	272(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rax, 1536(%rsp)
	movq	%rcx, 1600(%rsp)
	vmovq	280(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1664(%rsp)
	vmovq	288(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1728(%rsp)
	vmovq	296(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1792(%rsp)
	vmovq	304(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1856(%rsp)
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r12, %rdi
	leaq	2368(%rsp), %r12
	movq	%r12, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	movq	%rcx, %r13
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	testq	%rbx, %rbx
	cmoveq	%r12, %rbx
	vmovups	(%rbx), %ymm0
	vmovups	32(%rbx), %ymm1
	vmovaps	%ymm1, 62496(%rsp)
	vmovaps	%ymm0, 62464(%rsp)
	leaq	nothing(%rip), %rcx
	movl	$1, %ebx
	movl	$1, %esi
	movq	%r15, %rdi
	movq	%rcx, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2536(%rsp), %r12
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%r12, %rsi
	leaq	62400(%rsp), %rdx
	movq	%r13, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	62592(%rsp), %rdi
	movl	$64, %edx
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	65384(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovq	65416(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	leaq	-7(%rcx), %rdx
	cmpq	$-9, %rdx
	cmovaeq	%rcx, %rbx
	imulq	$3584, %rbx, %rcx               # imm = 0xE00
	addq	%rsp, %rcx
	addq	$10432, %rcx                    # imm = 0x28C0
	movq	%rcx, 65432(%rsp)
	addq	$2, %rbx
	movq	%rbx, 65416(%rsp)
	vmovq	65424(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	cmpq	%rdx, %rbx
	cmovbeq	%rdx, %rbx
	movq	%rbx, 65424(%rsp)
	movq	%rcx, 65224(%rsp,%rax,8)
	movl	$896, %ecx                      # imm = 0x380
	vmovq	65432(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 65232(%rsp,%rax,8)
	movl	$1792, %ecx                     # imm = 0x700
	vmovq	65432(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 65240(%rsp,%rax,8)
	movl	$2688, %ecx                     # imm = 0xA80
	vmovq	65432(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 65248(%rsp,%rax,8)
	movl	$3584, %ecx                     # imm = 0xE00
	vmovq	65432(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 65256(%rsp,%rax,8)
	addq	$5, %rax
	movq	%rax, 65384(%rsp)
	movq	$5, 65392(%rsp)
	leaq	2704(%rsp), %rsi
	movl	$771, %r8d                      # imm = 0x303
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%r13, %rdx
	movq	%r13, %rcx
	movq	%r13, %r12
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$16, %edx
	movl	$7, %ecx
	movl	$1, %r9d
	leaq	74624(%rsp), %r13
	movq	%r13, %rdi
	movl	$1, %esi
	movq	%r15, %r8
	callq	entries65
	movl	%eax, %ebx
	leaq	sign65.tail.94(%rip), %rcx
	movl	$2130706559, %esi               # imm = 0x7F00007F
	movq	%r15, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	sign65.tail.95(%rip), %rcx
	movl	$8388736, %esi                  # imm = 0x800080
	movq	%r15, %rdi
	leaq	62592(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r15, %rdi
	leaq	2368(%rsp), %rsi
	movq	%r12, %rdx
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	vmovq	65432(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8640(%rsp), %rsi
	movl	$136, %edx
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	136(%r14), %rdi
	leaq	8808(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	272(%r14), %rdi
	leaq	8976(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	408(%r14), %rdi
	leaq	9144(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$544, %r14                      # imm = 0x220
	leaq	9312(%rsp), %rsi
	movl	$136, %edx
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	$0, (%rsp)
	movl	$23, %edx
	movl	$7, %ecx
	movq	%r13, %rdi
	movl	$1, %esi
	movq	%r15, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, 40(%rsp)                  # 4-byte Spill
	leaq	sign65.tail.96(%rip), %rcx
	movl	$983055, %esi                   # imm = 0xF000F
	movq	%r15, %rdi
	leaq	62592(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r15, %rdi
	leaq	2368(%rsp), %r13
	movq	%r13, %rsi
	movq	%r12, %rdx
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	vmovq	65432(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	896(%r14), %rdi
	movl	$136, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1032(%r14), %rdi
	movl	$136, %edx
	leaq	2536(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1168(%r14), %rdi
	movl	$136, %edx
	leaq	2704(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1304(%r14), %rdi
	leaq	2872(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$1440, %r14                     # imm = 0x5A0
	leaq	3040(%rsp), %rsi
	movl	$136, %edx
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	65432(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	1792(%r14), %rdi
	leaq	3264(%rsp), %r12
	movl	$136, %edx
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1928(%r14), %rdi
	leaq	3432(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2064(%r14), %rdi
	leaq	3600(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2200(%r14), %rdi
	leaq	3768(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$2336, %r14                     # imm = 0x920
	leaq	3936(%rsp), %rsi
	movl	$136, %edx
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	65432(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	2688(%r14), %rdi
	leaq	4160(%rsp), %r15
	movl	$136, %edx
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2824(%r14), %rdi
	leaq	4328(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2960(%r14), %rdi
	leaq	4496(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3096(%r14), %rdi
	leaq	4664(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$3232, %r14                     # imm = 0xCA0
	leaq	4832(%rsp), %rsi
	movl	$136, %edx
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	65432(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	3584(%r13), %rdi
	leaq	5056(%rsp), %r14
	movl	$136, %edx
	movq	%r14, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3720(%r13), %rdi
	leaq	5224(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3856(%r13), %rdi
	leaq	5392(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3992(%r13), %rdi
	leaq	5560(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$4128, %r13                     # imm = 0x1020
	leaq	5728(%rsp), %rsi
	movl	$136, %edx
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovd	56(%rsp), %xmm15
	vmovd	%xmm15, %eax
	vmovd	60(%rsp), %xmm15
	vmovd	%xmm15, %r10d
	andl	%r10d, %eax
	vmovd	52(%rsp), %xmm15
	vmovd	%xmm15, %r10d
	andl	%r10d, %ebx
	andl	%eax, %ebx
	vmovd	40(%rsp), %xmm15
	vmovd	%xmm15, %r10d
	andl	%r10d, %ebx
	movl	$896, %esi                      # imm = 0x380
	leaq	2368(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$896, %esi                      # imm = 0x380
	movq	%r12, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$896, %esi                      # imm = 0x380
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$896, %esi                      # imm = 0x380
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$896, %esi                      # imm = 0x380
	leaq	8640(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$2048, %esi                     # imm = 0x800
	leaq	320(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	vmovaps	62464(%rsp), %ymm0
	vmovaps	62496(%rsp), %ymm1
	vmovaps	%ymm0, 61376(%rsp)
	vmovaps	%ymm1, 61408(%rsp)
	leaq	52416(%rsp), %r9
	vmovq	96(%rsp), %xmm15
	vmovq	%xmm15, %rax
	addq	$1536, %rax                     # imm = 0x600
	movq	%rax, (%rsp)
	leaq	10432(%rsp), %rsi
	vmovq	104(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	movl	%ebx, %edx
	leaq	74624(%rsp), %rcx
	leaq	65472(%rsp), %r14
	movq	%r14, %r8
	vzeroupper
	callq	finish65
	movl	%eax, %ebx
	movl	$9152, %esi                     # imm = 0x23C0
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	%ebx, %eax
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end59:
	.size	sign65, .Lfunc_end59-sign65
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa65_sign_mu_avx512 # -- Begin function baskingspot_fastpq_mldsa65_sign_mu_avx512
	.globl	baskingspot_fastpq_mldsa65_sign_mu_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa65_sign_mu_avx512,@function
baskingspot_fastpq_mldsa65_sign_mu_avx512: # @baskingspot_fastpq_mldsa65_sign_mu_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	movq	%rcx, %rax
	movq	%rdx, %r10
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	pushq	%rax
	pushq	%r10
	callq	sign65
	addq	$16, %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end60:
	.size	baskingspot_fastpq_mldsa65_sign_mu_avx512, .Lfunc_end60-baskingspot_fastpq_mldsa65_sign_mu_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa65_sign_prepared_mu_avx512 # -- Begin function baskingspot_fastpq_mldsa65_sign_prepared_mu_avx512
	.globl	baskingspot_fastpq_mldsa65_sign_prepared_mu_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa65_sign_prepared_mu_avx512,@function
baskingspot_fastpq_mldsa65_sign_prepared_mu_avx512: # @baskingspot_fastpq_mldsa65_sign_prepared_mu_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$64, %rsp
	movq	$0, (%rsp)
	movq	%rsp, %r11
	subq	$53248, %r11                    # imm = 0xD000
.LBB61_1:                               # =>This Inner Loop Header: Depth=1
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LBB61_1
# %bb.2:
	subq	$1856, %rsp                     # imm = 0x740
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rcx, %r13
	movq	%rdx, %r12
	movq	%rsi, %rbx
	movq	%rdi, %r14
	addq	$32, %rsi
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%xmm0, 55008(%rsp)
	movq	$0, 55024(%rsp)
	movq	$5, 55040(%rsp)
	movq	$1, 55048(%rsp)
	movq	$1, 55056(%rsp)
	leaq	52032(%rsp), %r15
	movl	$32, %edx
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	52064(%rsp), %rdi
	movl	$32, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movabsq	$-9223372036854775777, %rax     # imm = 0x800000000000001F
	movq	%rax, 52160(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 54640(%rsp)
	vmovups	%ymm0, 54696(%rsp)
	vmovups	%ymm0, 54672(%rsp)
	movb	$31, 54640(%rsp)
	movb	$-128, 54727(%rsp)
	vmovups	(%r12), %ymm0
	vmovups	32(%r12), %ymm1
	vmovaps	%ymm0, 52096(%rsp)
	vmovaps	%ymm1, 52128(%rsp)
	vmovups	(%r12), %ymm0
	vmovups	32(%r12), %ymm1
	vmovaps	%ymm0, 51008(%rsp)
	vmovaps	%ymm1, 51040(%rsp)
	leaq	28736(%rsp), %r12
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r12, %rdi
	movq	%rcx, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	64(%rsp), %r13
	movl	$1, %ecx
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	leaq	52224(%rsp), %rdi
	movl	$64, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	128(%rbx), %rcx
	leaq	31232(%rbx), %r8
	addq	$40384, %rbx                    # imm = 0x9DC0
	movq	$0, (%rsp)
	movq	%r14, %rdi
	movq	%r13, %rsi
	movl	$1, %edx
	movq	%rbx, %r9
	callq	finish65
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end61:
	.size	baskingspot_fastpq_mldsa65_sign_prepared_mu_avx512, .Lfunc_end61-baskingspot_fastpq_mldsa65_sign_prepared_mu_avx512
	.cfi_endproc
                                        # -- End function
	.section	.rodata.cst32,"aM",@progbits,32
	.p2align	5, 0x0                          # -- Begin function finish65
.LCPI62_0:
	.quad	2                               # 0x2
	.quad	3                               # 0x3
	.zero	8
	.zero	8
.LCPI62_2:
	.quad	4                               # 0x4
	.quad	5                               # 0x5
	.quad	6                               # 0x6
	.quad	7                               # 0x7
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0
.LCPI62_1:
	.quad	2031616                         # 0x1f0000
	.section	.rodata.cst16,"aM",@progbits,16
	.p2align	4, 0x0
.LCPI62_3:
	.quad	5                               # 0x5
	.quad	-5                              # 0xfffffffffffffffb
	.text
	.p2align	4
	.type	finish65,@function
finish65:                               # @finish65
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$320, %rsp                      # imm = 0x140
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%r8, 144(%rsp)                  # 8-byte Spill
	movq	%rsi, %rbx
	testl	%edx, %edx
	je	.LBB62_1
# %bb.2:
	movq	%r9, 88(%rsp)                   # 8-byte Spill
	movq	%rdi, 40(%rsp)                  # 8-byte Spill
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %rax
	leaq	28672(%rbx), %r12
	vpbroadcastq	.LCPI62_1(%rip), %ymm0  # ymm0 = [2031616,2031616,2031616,2031616]
	vmovdqa	%ymm0, 160(%rsp)                # 32-byte Spill
	leaq	5184(%rcx), %rdx
	movq	%rdx, 128(%rsp)                 # 8-byte Spill
	leaq	10368(%rcx), %rdx
	movq	%rdx, 120(%rsp)                 # 8-byte Spill
	leaq	15552(%rcx), %rdx
	movq	%rdx, 112(%rsp)                 # 8-byte Spill
	leaq	20736(%rcx), %rdx
	movq	%rdx, 104(%rsp)                 # 8-byte Spill
	movq	%rcx, 136(%rsp)                 # 8-byte Spill
	leaq	25920(%rcx), %rcx
	movq	%rcx, 96(%rsp)                  # 8-byte Spill
	leaq	416(%rax), %rcx
	movq	%rcx, 80(%rsp)                  # 8-byte Spill
	leaq	832(%rax), %rcx
	movq	%rcx, 72(%rsp)                  # 8-byte Spill
	leaq	1248(%rax), %rcx
	movq	%rcx, 64(%rsp)                  # 8-byte Spill
	leaq	1664(%rax), %rcx
	movq	%rcx, 56(%rsp)                  # 8-byte Spill
	addq	$2080, %rax                     # imm = 0x820
	movq	%rax, 48(%rsp)                  # 8-byte Spill
	vmovq	54960(%rbx), %xmm15
	vmovq	%xmm15, %r13
	xorl	%r15d, %r15d
	leaq	zeros(%rip), %r14
	jmp	.LBB62_3
	.p2align	4
.LBB62_34:                              #   in Loop: Header=BB62_3 Depth=1
	addq	$1, %r15
	cmpq	$1024, %r15                     # imm = 0x400
	je	.LBB62_36
.LBB62_3:                               # =>This Loop Header: Depth=1
                                        #     Child Loop BB62_6 Depth 2
	movq	%r15, 152(%rsp)                 # 8-byte Spill
	cmpq	$4, %r13
	leaq	192(%rsp), %r15
	ja	.LBB62_10
# %bb.4:                                #   in Loop: Header=BB62_3 Depth=1
	vmovq	54976(%rbx), %xmm15
	vmovq	%xmm15, %rax
	cmpq	$4, %rax
	ja	.LBB62_6
# %bb.5:                                #   in Loop: Header=BB62_3 Depth=1
	movq	%rax, %rcx
	shlq	$7, %rcx
	leaq	(%rcx,%rax,8), %rsi
	vmovq	55000(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rsi
	movl	$773, %r8d                      # imm = 0x305
	subq	%rax, %r8
	movl	$136, %r9d
	movq	%r12, %rdi
	movq	%r14, %rdx
	movq	%r14, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	vmovq	54952(%rbx), %xmm15
	vmovq	%xmm15, %r13
	movq	%r13, 54960(%rbx)
	movq	$5, 54976(%rbx)
	cmpq	$4, %r13
	jbe	.LBB62_6
	.p2align	4
.LBB62_10:                              #   in Loop: Header=BB62_3 Depth=1
	vmovq	54792(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	30720(%rbx), %r15
	movq	%r15, %rdi
	leaq	43584(%rbx), %r13
	movq	%r13, %rdx
	vzeroupper
	callq	baskingspot_fastpq_dsa_mask_ntt19_avx512@PLT
	vmovq	54800(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	31744(%rbx), %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt19_avx512@PLT
	vmovq	54808(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	32768(%rbx), %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt19_avx512@PLT
	vmovq	54816(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	33792(%rbx), %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt19_avx512@PLT
	vmovq	54824(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	34816(%rbx), %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt19_avx512@PLT
	leaq	51008(%rbx), %rdi
	leaq	35840(%rbx), %rsi
	vmovq	136(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r15, %rcx
	movq	%r13, %r8
	callq	baskingspot_fastpq_dsa_commit_row65_avx512@PLT
	leaq	51136(%rbx), %rdi
	leaq	36864(%rbx), %rsi
	vmovq	128(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r15, %rcx
	movq	%r13, %r8
	callq	baskingspot_fastpq_dsa_commit_row65_avx512@PLT
	leaq	51264(%rbx), %rdi
	leaq	37888(%rbx), %rsi
	vmovq	120(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r15, %rcx
	movq	%r13, %r8
	callq	baskingspot_fastpq_dsa_commit_row65_avx512@PLT
	leaq	51392(%rbx), %rdi
	leaq	38912(%rbx), %rsi
	vmovq	112(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r15, %rcx
	movq	%r13, %r8
	callq	baskingspot_fastpq_dsa_commit_row65_avx512@PLT
	leaq	51520(%rbx), %rdi
	leaq	39936(%rbx), %rsi
	vmovq	104(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r15, %rcx
	movq	%r13, %r8
	callq	baskingspot_fastpq_dsa_commit_row65_avx512@PLT
	leaq	51648(%rbx), %rdi
	leaq	40960(%rbx), %rsi
	vmovq	96(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r15, %rcx
	movq	%r13, 8(%rsp)                   # 8-byte Spill
	movq	%r13, %r8
	callq	baskingspot_fastpq_dsa_commit_row65_avx512@PLT
	vpxor	%xmm0, %xmm0, %xmm0
	leaq	51777(%rbx), %rax
	vmovdqu	%ymm0, 86(%rax)
	vmovdqu	%ymm0, 64(%rax)
	vmovdqu	%ymm0, 32(%rax)
	vmovdqu	%ymm0, (%rax)
	movb	$31, 51776(%rbx)
	movb	$-128, 51895(%rbx)
	movl	$1, %esi
	movq	%r12, %rdi
	leaq	nothing(%rip), %r13
	movq	%r13, %rdx
	movq	%r13, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$7, %edx
	movq	%rbx, %rdi
	leaq	50944(%rbx), %rsi
	callq	ride65
	movl	$48, %edx
	leaq	54528(%rbx), %r15
	movq	%r15, %rdi
	movq	%rax, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$1, %esi
	movq	%r12, %rdi
	movq	%r13, %rdx
	movq	%r13, %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$1, %edx
	movq	%rbx, %rdi
	movq	%r15, %rsi
	callq	ride65
	movl	$0, 28(%rsp)                    # 4-byte Folded Spill
	movl	$49, %r8d
	leaq	54664(%rbx), %r15
	movq	%r15, %rdi
	movq	%rax, %rsi
	movq	%r12, %rdx
	xorl	%ecx, %ecx
	callq	challenge
	testl	%eax, %eax
	je	.LBB62_36
# %bb.11:                               #   in Loop: Header=BB62_3 Depth=1
	leaq	54016(%rbx), %r13
	movq	%r13, %rdi
	movq	%r15, %rsi
	vmovq	144(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	callq	baskingspot_fastpq_dsa_aim65_avx512@PLT
	leaq	54792(%rbx), %rax
	vmovq	(%rax), %xmm15
	vmovq	%xmm15, %rsi
	leaq	47680(%rbx), %rdi
	movq	%r13, %rdx
	xorl	%ecx, %ecx
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r8
	callq	baskingspot_fastpq_dsa_z_65_avx512@PLT
	testq	%rax, %rax
	jne	.LBB62_32
# %bb.12:                               #   in Loop: Header=BB62_3 Depth=1
	vmovq	54800(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$832, %ecx                      # imm = 0x340
	leaq	48320(%rbx), %rdi
	movq	%r13, %rdx
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r8
	callq	baskingspot_fastpq_dsa_z_65_avx512@PLT
	testq	%rax, %rax
	jne	.LBB62_32
# %bb.13:                               #   in Loop: Header=BB62_3 Depth=1
	vmovq	54808(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$1664, %ecx                     # imm = 0x680
	leaq	48960(%rbx), %rdi
	movq	%r13, %rdx
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r8
	callq	baskingspot_fastpq_dsa_z_65_avx512@PLT
	testq	%rax, %rax
	jne	.LBB62_32
# %bb.14:                               #   in Loop: Header=BB62_3 Depth=1
	vmovq	54816(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$2496, %ecx                     # imm = 0x9C0
	leaq	49600(%rbx), %rdi
	movq	%r13, %rdx
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r8
	callq	baskingspot_fastpq_dsa_z_65_avx512@PLT
	testq	%rax, %rax
	jne	.LBB62_32
# %bb.15:                               #   in Loop: Header=BB62_3 Depth=1
	vmovq	54824(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$3328, %ecx                     # imm = 0xD00
	leaq	50240(%rbx), %rdi
	movq	%r13, %rdx
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r8
	callq	baskingspot_fastpq_dsa_z_65_avx512@PLT
	testq	%rax, %rax
	jne	.LBB62_32
# %bb.16:                               #   in Loop: Header=BB62_3 Depth=1
	movl	$4160, %edx                     # imm = 0x1040
	leaq	35840(%rbx), %rdi
	movq	%r13, %rsi
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	callq	baskingspot_fastpq_dsa_r0_65_avx512@PLT
	testq	%rax, %rax
	jne	.LBB62_32
# %bb.17:                               #   in Loop: Header=BB62_3 Depth=1
	movl	$4992, %edx                     # imm = 0x1380
	leaq	36864(%rbx), %rdi
	movq	%r13, %rsi
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	callq	baskingspot_fastpq_dsa_r0_65_avx512@PLT
	testq	%rax, %rax
	jne	.LBB62_32
# %bb.18:                               #   in Loop: Header=BB62_3 Depth=1
	movl	$5824, %edx                     # imm = 0x16C0
	leaq	37888(%rbx), %rdi
	movq	%r13, %rsi
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	callq	baskingspot_fastpq_dsa_r0_65_avx512@PLT
	testq	%rax, %rax
	jne	.LBB62_32
# %bb.19:                               #   in Loop: Header=BB62_3 Depth=1
	movl	$6656, %edx                     # imm = 0x1A00
	leaq	38912(%rbx), %rdi
	movq	%r13, %rsi
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	callq	baskingspot_fastpq_dsa_r0_65_avx512@PLT
	testq	%rax, %rax
	jne	.LBB62_32
# %bb.20:                               #   in Loop: Header=BB62_3 Depth=1
	movl	$7488, %edx                     # imm = 0x1D40
	leaq	39936(%rbx), %rdi
	movq	%r13, %rsi
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	callq	baskingspot_fastpq_dsa_r0_65_avx512@PLT
	testq	%rax, %rax
	jne	.LBB62_32
# %bb.21:                               #   in Loop: Header=BB62_3 Depth=1
	movl	$8320, %edx                     # imm = 0x2080
	leaq	40960(%rbx), %rdi
	movq	%r13, %rsi
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	callq	baskingspot_fastpq_dsa_r0_65_avx512@PLT
	testq	%rax, %rax
	jne	.LBB62_32
# %bb.22:                               #   in Loop: Header=BB62_3 Depth=1
	leaq	52416(%rbx), %rdi
	movq	%rdi, 16(%rsp)                  # 8-byte Spill
	movq	%r15, %rsi
	vmovq	88(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r15
	movq	%r15, %rcx
	callq	baskingspot_fastpq_dsa_hint_c65_avx512@PLT
	movq	$0, 54968(%rbx)
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %r13
	testq	%r13, %r13
	je	.LBB62_24
# %bb.23:                               #   in Loop: Header=BB62_3 Depth=1
	leaq	41984(%rbx), %r15
	movq	%r15, %rdi
	movq	%r13, %rsi
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	52224(%rbx), %rdi
	leaq	35840(%rbx), %rsi
	leaq	51008(%rbx), %rdx
	xorl	%ecx, %ecx
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %r8
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r9
	callq	baskingspot_fastpq_dsa_hint65_avx512@PLT
	vmovq	54968(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 54968(%rbx)
	movq	%r15, %rdi
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r15
	vmovq	80(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	xorl	%ecx, %ecx
	jmp	.LBB62_25
	.p2align	4
.LBB62_8:                               #   in Loop: Header=BB62_6 Depth=2
	vmovq	54952(%rbx), %xmm15
	vmovq	%xmm15, %rax
	vmovq	54944(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rax
	leal	1(%rax), %ecx
	vmovd	%ecx, %xmm0
	vmovq	%rax, %xmm1
	vpbroadcastq	%xmm1, %ymm1
	vpunpcklqdq	%xmm0, %xmm1, %xmm0     # xmm0 = xmm1[0],xmm0[0]
	vpaddq	.LCPI62_0(%rip), %xmm1, %xmm2
	vinserti128	$1, %xmm2, %ymm0, %ymm0
	vpxor	%xmm2, %xmm2, %xmm2
	vpblendw	$17, %ymm0, %ymm2, %ymm0        # ymm0 = ymm0[0],ymm2[1,2,3],ymm0[4],ymm2[5,6,7],ymm0[8],ymm2[9,10,11],ymm0[12],ymm2[13,14,15]
	vmovdqa	160(%rsp), %ymm3                # 32-byte Reload
	vpor	%ymm3, %ymm0, %ymm0
	vmovdqa	%ymm0, 192(%rsp)
	vpaddq	.LCPI62_2(%rip), %ymm1, %ymm0
	vpblendw	$17, %ymm0, %ymm2, %ymm0        # ymm0 = ymm0[0],ymm2[1,2,3],ymm0[4],ymm2[5,6,7],ymm0[8],ymm2[9,10,11],ymm0[12],ymm2[13,14,15]
	vpor	%ymm3, %ymm0, %ymm0
	vmovdqa	%ymm0, 224(%rsp)
	movl	$983055, %esi                   # imm = 0xF000F
	movq	%r12, %rdi
	leaq	52160(%rbx), %rdx
	movq	%r15, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	vmovq	54952(%rbx), %xmm15
	vmovq	%xmm15, %rax
	vmovq	54984(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	leaq	-8(%rcx), %rdx
	cmpq	$-9, %rdx
	movl	$1, %edx
	cmovbq	%rdx, %rcx
	imulq	$3584, %rcx, %rdx               # imm = 0xE00
	addq	%rbx, %rdx
	movq	%rdx, 55000(%rbx)
	addq	$1, %rcx
	movq	%rcx, 54984(%rbx)
	vmovq	54992(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	cmpq	%rsi, %rcx
	cmovbeq	%rsi, %rcx
	movq	%rcx, 54992(%rbx)
	movq	%rdx, 54792(%rbx,%rax,8)
	vmovq	55000(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$896, %edx                      # imm = 0x380
	addq	%rdx, %rcx
	movq	%rcx, 54800(%rbx,%rax,8)
	vmovq	55000(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$1792, %edx                     # imm = 0x700
	addq	%rdx, %rcx
	movq	%rcx, 54808(%rbx,%rax,8)
	vmovq	55000(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$2688, %edx                     # imm = 0xA80
	addq	%rdx, %rcx
	movq	%rcx, 54816(%rbx,%rax,8)
	addq	$4, %rax
	movq	%rax, 54952(%rbx)
	vmovq	55000(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$773, %r8d                      # imm = 0x305
	movl	$136, %r9d
	movq	%r12, %rdi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
.LBB62_9:                               #   in Loop: Header=BB62_6 Depth=2
	vmovq	54952(%rbx), %xmm15
	vmovq	%xmm15, %r13
	movq	%r13, 54960(%rbx)
	cmpq	$5, %r13
	jae	.LBB62_10
.LBB62_6:                               #   Parent Loop BB62_3 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	testq	%r13, %r13
	jne	.LBB62_8
# %bb.7:                                #   in Loop: Header=BB62_6 Depth=2
	vmovq	54952(%rbx), %xmm15
	vmovq	%xmm15, %rax
	vmovq	54944(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rax
	leal	1(%rax), %ecx
	vmovd	%ecx, %xmm0
	vmovq	%rax, %xmm1
	vpbroadcastq	%xmm1, %ymm1
	vpunpcklqdq	%xmm0, %xmm1, %xmm0     # xmm0 = xmm1[0],xmm0[0]
	vpaddq	.LCPI62_0(%rip), %xmm1, %xmm2
	vinserti128	$1, %xmm2, %ymm0, %ymm0
	vpxor	%xmm2, %xmm2, %xmm2
	vpblendw	$17, %ymm0, %ymm2, %ymm0        # ymm0 = ymm0[0],ymm2[1,2,3],ymm0[4],ymm2[5,6,7],ymm0[8],ymm2[9,10,11],ymm0[12],ymm2[13,14,15]
	vmovdqa	160(%rsp), %ymm3                # 32-byte Reload
	vpor	%ymm3, %ymm0, %ymm0
	vmovdqa	%ymm0, 192(%rsp)
	vpaddq	.LCPI62_2(%rip), %ymm1, %ymm0
	vpblendw	$17, %ymm0, %ymm2, %ymm0        # ymm0 = ymm0[0],ymm2[1,2,3],ymm0[4],ymm2[5,6,7],ymm0[8],ymm2[9,10,11],ymm0[12],ymm2[13,14,15]
	vpor	%ymm3, %ymm0, %ymm0
	vmovdqa	%ymm0, 224(%rsp)
	movl	$16711935, %esi                 # imm = 0xFF00FF
	movq	%r12, %rdi
	leaq	52160(%rbx), %rdx
	movq	%r15, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	vmovq	54952(%rbx), %xmm15
	vmovq	%xmm15, %rax
	vmovq	54984(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	leaq	-7(%rcx), %rdx
	cmpq	$-9, %rdx
	movl	$1, %edx
	cmovbq	%rdx, %rcx
	imulq	$3584, %rcx, %rdx               # imm = 0xE00
	addq	%rbx, %rdx
	movq	%rdx, 55000(%rbx)
	addq	$2, %rcx
	movq	%rcx, 54984(%rbx)
	vmovq	54992(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	cmpq	%rsi, %rcx
	cmovbeq	%rsi, %rcx
	movq	%rcx, 54992(%rbx)
	movq	%rdx, 54792(%rbx,%rax,8)
	vmovq	55000(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$896, %edx                      # imm = 0x380
	addq	%rdx, %rcx
	movq	%rcx, 54800(%rbx,%rax,8)
	vmovq	55000(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$1792, %edx                     # imm = 0x700
	addq	%rdx, %rcx
	movq	%rcx, 54808(%rbx,%rax,8)
	vmovq	55000(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$2688, %edx                     # imm = 0xA80
	addq	%rdx, %rcx
	movq	%rcx, 54816(%rbx,%rax,8)
	vmovq	55000(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$3584, %edx                     # imm = 0xE00
	addq	%rdx, %rcx
	movq	%rcx, 54824(%rbx,%rax,8)
	vmovq	55000(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$4480, %edx                     # imm = 0x1180
	addq	%rdx, %rcx
	movq	%rcx, 54832(%rbx,%rax,8)
	vmovq	55000(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$5376, %edx                     # imm = 0x1500
	addq	%rdx, %rcx
	movq	%rcx, 54840(%rbx,%rax,8)
	vmovq	55000(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$6272, %edx                     # imm = 0x1880
	addq	%rdx, %rcx
	movq	%rcx, 54848(%rbx,%rax,8)
	addq	$8, %rax
	movq	%rax, 54952(%rbx)
	vmovq	55000(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$773, %r8d                      # imm = 0x305
	movl	$136, %r9d
	movq	%r12, %rdi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	jmp	.LBB62_9
.LBB62_24:                              #   in Loop: Header=BB62_3 Depth=1
	leaq	52224(%rbx), %rdi
	leaq	35840(%rbx), %rsi
	leaq	51008(%rbx), %rdx
	xorl	%ecx, %ecx
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %r8
	movq	%r15, %r9
	callq	baskingspot_fastpq_dsa_hint65_avx512@PLT
	vmovq	54968(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 54968(%rbx)
	movl	$1600, %ecx                     # imm = 0x640
.LBB62_25:                              #   in Loop: Header=BB62_3 Depth=1
	leaq	52256(%rbx), %rdi
	leaq	36864(%rbx), %rsi
	leaq	51136(%rbx), %rdx
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %r8
	movq	%r15, %r9
	callq	baskingspot_fastpq_dsa_hint65_avx512@PLT
	vmovq	54968(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 54968(%rbx)
	testq	%r13, %r13
	je	.LBB62_27
# %bb.26:                               #   in Loop: Header=BB62_3 Depth=1
	leaq	41984(%rbx), %r15
	movq	%r15, %rdi
	vmovq	72(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	52288(%rbx), %rdi
	leaq	37888(%rbx), %rsi
	leaq	51264(%rbx), %rdx
	xorl	%ecx, %ecx
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %r8
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r9
	callq	baskingspot_fastpq_dsa_hint65_avx512@PLT
	vmovq	54968(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 54968(%rbx)
	movq	%r15, %rdi
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r15
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	xorl	%ecx, %ecx
	jmp	.LBB62_28
.LBB62_27:                              #   in Loop: Header=BB62_3 Depth=1
	movl	$3200, %ecx                     # imm = 0xC80
	leaq	52288(%rbx), %rdi
	leaq	37888(%rbx), %rsi
	leaq	51264(%rbx), %rdx
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %r8
	movq	%r15, %r9
	callq	baskingspot_fastpq_dsa_hint65_avx512@PLT
	vmovq	54968(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 54968(%rbx)
	movl	$4800, %ecx                     # imm = 0x12C0
.LBB62_28:                              #   in Loop: Header=BB62_3 Depth=1
	leaq	52320(%rbx), %rdi
	leaq	38912(%rbx), %rsi
	leaq	51392(%rbx), %rdx
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %r8
	movq	%r15, %r9
	callq	baskingspot_fastpq_dsa_hint65_avx512@PLT
	vmovq	54968(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 54968(%rbx)
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %r11
	cmpq	$0, %r11
	je	.LBB62_30
# %bb.29:                               #   in Loop: Header=BB62_3 Depth=1
	leaq	41984(%rbx), %rdi
	movq	%rdi, 32(%rsp)                  # 8-byte Spill
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r13
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	52352(%rbx), %rdi
	leaq	39936(%rbx), %rsi
	leaq	51520(%rbx), %rdx
	xorl	%ecx, %ecx
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %r15
	movq	%r15, %r8
	movq	%r13, %r9
	callq	baskingspot_fastpq_dsa_hint65_avx512@PLT
	vmovq	54968(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 54968(%rbx)
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	xorl	%ecx, %ecx
	jmp	.LBB62_31
.LBB62_30:                              #   in Loop: Header=BB62_3 Depth=1
	movl	$6400, %ecx                     # imm = 0x1900
	leaq	52352(%rbx), %rdi
	leaq	39936(%rbx), %rsi
	leaq	51520(%rbx), %rdx
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %r15
	movq	%r15, %r8
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r13
	movq	%r13, %r9
	callq	baskingspot_fastpq_dsa_hint65_avx512@PLT
	vmovq	54968(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 54968(%rbx)
	movl	$8000, %ecx                     # imm = 0x1F40
.LBB62_31:                              #   in Loop: Header=BB62_3 Depth=1
	leaq	52384(%rbx), %rdi
	leaq	40960(%rbx), %rsi
	leaq	51648(%rbx), %rdx
	movq	%r15, %r8
	movq	%r13, %r9
	callq	baskingspot_fastpq_dsa_hint65_avx512@PLT
	vmovq	54968(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rax
	movq	%rax, 54968(%rbx)
	cmpq	$56, %rax
	jb	.LBB62_35
	.p2align	4
.LBB62_32:                              #   in Loop: Header=BB62_3 Depth=1
	vmovq	54952(%rbx), %xmm15
	vmovq	%xmm15, %rax
	vmovdqa	.LCPI62_3(%rip), %xmm0          # xmm0 = [5,18446744073709551611]
	vpaddq	54944(%rbx), %xmm0, %xmm0
	vmovdqa	%xmm0, 54944(%rbx)
	vmovq	54960(%rbx), %xmm15
	vmovq	%xmm15, %r13
	addq	$-5, %r13
	movq	%r13, 54960(%rbx)
	cmpq	$5, %rax
	vmovq	152(%rsp), %xmm15
	vmovq	%xmm15, %r15
	je	.LBB62_34
# %bb.33:                               #   in Loop: Header=BB62_3 Depth=1
	leaq	-40(,%rax,8), %rdx
	leaq	54792(%rbx), %rdi
	leaq	54832(%rbx), %rsi
	callq	baskingspot_fastpq_memmove@PLT
	jmp	.LBB62_34
.LBB62_1:
	movl	$0, 28(%rsp)                    # 4-byte Folded Spill
.LBB62_36:
	vmovq	54992(%rbx), %xmm15
	vmovq	%xmm15, %r11
	imulq	$3584, %r11, %rsi
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	addq	$28672, %rbx                    # imm = 0x7000
	movl	$26368, %esi                    # imm = 0x6700
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	vmovd	28(%rsp), %xmm15
	vmovd	%xmm15, %eax
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.LBB62_35:
	.cfi_def_cfa %rbp, 16
	leaq	54528(%rbx), %rax
	vmovups	(%rax), %ymm0
	vmovups	16(%rax), %ymm1
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r14
	vmovups	%ymm1, 16(%r14)
	vmovups	%ymm0, (%r14)
	leaq	48(%r14), %rdi
	movl	$3200, %edx                     # imm = 0xC80
	leaq	47680(%rbx), %rsi
	vzeroupper
	callq	baskingspot_fastpq_memcpy@PLT
	addq	$3248, %r14                     # imm = 0xCB0
	movl	$6, %edx
	movl	$55, %ecx
	movq	%r14, %rdi
	leaq	52224(%rbx), %rsi
	callq	pack_hints
	movl	$1, 28(%rsp)                    # 4-byte Folded Spill
	jmp	.LBB62_36
.Lfunc_end62:
	.size	finish65, .Lfunc_end62-finish65
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa65_sign_prepared_avx512 # -- Begin function baskingspot_fastpq_mldsa65_sign_prepared_avx512
	.globl	baskingspot_fastpq_mldsa65_sign_prepared_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa65_sign_prepared_avx512,@function
baskingspot_fastpq_mldsa65_sign_prepared_avx512: # @baskingspot_fastpq_mldsa65_sign_prepared_avx512
	.cfi_startproc
# %bb.0:
	cmpq	$256, %r9                       # imm = 0x100
	jb	.LBB63_2
# %bb.1:
	xorl	%eax, %eax
	retq
.LBB63_2:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$64, %rsp
	movq	$0, (%rsp)
	movq	%rsp, %r11
	subq	$53248, %r11                    # imm = 0xD000
.LBB63_3:                               # =>This Inner Loop Header: Depth=1
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LBB63_3
# %bb.4:
	subq	$1920, %rsp                     # imm = 0x780
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %rax
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %r12
	leaq	64(%rsi), %rdx
	movq	%rcx, (%rsp)
	leaq	128(%rsp), %r13
	movq	%rdi, %r14
	movq	%r13, %rdi
	movq	%rsi, %rbx
	movq	%rdx, %rsi
	xorl	%edx, %edx
	movq	%r8, %rcx
	movq	%r9, %r8
	movq	%rax, %r9
	callq	message_state
	leaq	nothing(%rip), %r15
	movl	$1, %edx
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_keccak_one136_avx512@PLT
	leaq	64(%rsp), %rdi
	movl	$64, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	32(%rbx), %rsi
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%xmm0, 55072(%rsp)
	movq	$0, 55088(%rsp)
	movq	$5, 55104(%rsp)
	movq	$1, 55112(%rsp)
	movq	$1, 55120(%rsp)
	leaq	52096(%rsp), %r13
	movl	$32, %edx
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	52128(%rsp), %rdi
	movl	$32, %edx
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movabsq	$-9223372036854775777, %rax     # imm = 0x800000000000001F
	movq	%rax, 52224(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 54704(%rsp)
	vmovups	%ymm0, 54760(%rsp)
	vmovups	%ymm0, 54736(%rsp)
	movb	$31, 54704(%rsp)
	movb	$-128, 54791(%rsp)
	vmovups	64(%rsp), %ymm0
	vmovups	96(%rsp), %ymm1
	vmovaps	%ymm0, 52160(%rsp)
	vmovaps	%ymm1, 52192(%rsp)
	vmovaps	%ymm0, 51072(%rsp)
	vmovaps	%ymm1, 51104(%rsp)
	leaq	28800(%rsp), %r12
	movl	$1, %esi
	movq	%r12, %rdi
	movq	%r15, %rdx
	movq	%r15, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	128(%rsp), %r15
	movl	$1, %ecx
	movq	%r12, %rdi
	movq	%r15, %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	leaq	52288(%rsp), %rdi
	movl	$64, %edx
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	128(%rbx), %rcx
	leaq	31232(%rbx), %r8
	addq	$40384, %rbx                    # imm = 0x9DC0
	movq	$0, (%rsp)
	movq	%r14, %rdi
	movq	%r15, %rsi
	movl	$1, %edx
	movq	%rbx, %r9
	callq	finish65
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	.cfi_restore %rbx
	.cfi_restore %r12
	.cfi_restore %r13
	.cfi_restore %r14
	.cfi_restore %r15
	.cfi_restore %rbp
	retq
.Lfunc_end63:
	.size	baskingspot_fastpq_mldsa65_sign_prepared_avx512, .Lfunc_end63-baskingspot_fastpq_mldsa65_sign_prepared_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa65_verify_avx512 # -- Begin function baskingspot_fastpq_mldsa65_verify_avx512
	.globl	baskingspot_fastpq_mldsa65_verify_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa65_verify_avx512,@function
baskingspot_fastpq_mldsa65_verify_avx512: # @baskingspot_fastpq_mldsa65_verify_avx512
	.cfi_startproc
# %bb.0:
	cmpq	$255, %r9
	ja	.LBB64_2
# %bb.1:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	subq	$16, %rsp
	movq	$0, (%rsp)
	callq	verify65
	addq	$16, %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.LBB64_2:
	.cfi_restore %rbp
	xorl	%eax, %eax
	retq
.Lfunc_end64:
	.size	baskingspot_fastpq_mldsa65_verify_avx512, .Lfunc_end64-baskingspot_fastpq_mldsa65_verify_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function verify65
	.type	verify65,@function
verify65:                               # @verify65
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$64, %rsp
	movq	$0, (%rsp)
	movq	%rsp, %r11
	subq	$36864, %r11                    # imm = 0x9000
.LBB65_1:                               # =>This Inner Loop Header: Depth=1
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LBB65_1
# %bb.2:
	subq	$3584, %rsp                     # imm = 0xE00
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%r9, %rbx
	movq	%r8, %r13
	movq	%rcx, 72(%rsp)                  # 8-byte Spill
	movq	%rdx, %r14
	movq	%rsi, %r12
	movq	%rdi, %r15
	leaq	10624(%rsp), %rdi
	callq	read65
	testl	%eax, %eax
	je	.LBB65_3
# %bb.4:
	movq	%r13, 48(%rsp)                  # 8-byte Spill
	movq	%r14, 56(%rsp)                  # 8-byte Spill
	movq	%rbx, 64(%rsp)                  # 8-byte Spill
	vmovdqu	1904(%r15), %ymm0
	vmovdqu	1920(%r15), %ymm1
	vmovdqu	%ymm1, 304(%rsp)
	vmovdqa	%ymm0, 288(%rsp)
	vpxor	%xmm0, %xmm0, %xmm0
	vmovdqu	%ymm0, 336(%rsp)
	vmovdqu	%ymm0, 392(%rsp)
	vmovdqu	%ymm0, 368(%rsp)
	movb	$31, 336(%rsp)
	movb	$-128, 423(%rsp)
	leaq	verify65.tail(%rip), %rcx
	leaq	512(%rsp), %rbx
	movl	$4261413118, %esi               # imm = 0xFE0000FE
	movq	%rbx, %rdi
	movq	%r15, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movq	24512(%rsp), %rax
	movq	24520(%rsp), %rcx
	movq	%rax, 512(%rsp)
	movq	%rcx, 576(%rsp)
	movq	24528(%rsp), %rax
	movq	%rax, 640(%rsp)
	movq	24536(%rsp), %rax
	movq	%rax, 704(%rsp)
	movq	24544(%rsp), %rax
	movq	%rax, 768(%rsp)
	movq	24552(%rsp), %rax
	movq	%rax, 832(%rsp)
	movq	24560(%rsp), %rax
	movq	%rax, 896(%rsp)
	movq	24568(%rsp), %rax
	movq	%rax, 960(%rsp)
	movq	24576(%rsp), %rax
	movq	%rax, 1024(%rsp)
	movq	24584(%rsp), %rax
	movq	%rax, 1088(%rsp)
	movq	24592(%rsp), %rax
	movq	24600(%rsp), %rcx
	movq	%rax, 1152(%rsp)
	movq	%rcx, 1216(%rsp)
	movq	24608(%rsp), %rax
	movq	%rax, 1280(%rsp)
	movq	24616(%rsp), %rax
	movq	%rax, 1344(%rsp)
	movq	24624(%rsp), %rax
	movq	%rax, 1408(%rsp)
	movq	24632(%rsp), %rax
	movq	%rax, 1472(%rsp)
	movq	24640(%rsp), %rax
	movq	%rax, 1536(%rsp)
	movq	24648(%rsp), %rax
	movq	%rax, 1600(%rsp)
	movq	24656(%rsp), %rax
	movq	%rax, 1664(%rsp)
	movq	24664(%rsp), %rax
	movq	24672(%rsp), %rcx
	movq	%rax, 1728(%rsp)
	movq	%rcx, 1792(%rsp)
	movq	24680(%rsp), %rax
	movq	%rax, 1856(%rsp)
	movq	24688(%rsp), %rax
	movq	%rax, 1920(%rsp)
	movq	24696(%rsp), %rax
	movq	%rax, 1984(%rsp)
	movq	24704(%rsp), %rax
	movq	%rax, 2048(%rsp)
	leaq	2560(%rsp), %r13
	leaq	zeros(%rip), %rcx
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	24712(%rsp), %r14
	movl	$49, %r8d
	movq	%r14, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rdx
	xorl	%ecx, %ecx
	callq	challenge
	xorl	%ecx, %ecx
	testl	%eax, %eax
	je	.LBB65_10
# %bb.5:
	movq	%r12, 40(%rsp)                  # 8-byte Spill
	leaq	17344(%rsp), %rdx
	leaq	32(%r15), %r13
	leaq	24256(%rsp), %r8
	vpxor	%xmm0, %xmm0, %xmm0
	vmovdqa	%ymm0, 24480(%rsp)
	vmovdqa	%ymm0, 24448(%rsp)
	vmovdqa	%ymm0, 24416(%rsp)
	vmovdqa	%ymm0, 24384(%rsp)
	vmovdqa	%ymm0, 24352(%rsp)
	vmovdqa	%ymm0, 24320(%rsp)
	vmovdqa	%ymm0, 24288(%rsp)
	vmovdqa	%ymm0, 24256(%rsp)
	movl	$7045, %eax                     # imm = 0x1B85
	.p2align	4
.LBB65_6:                               # =>This Inner Loop Header: Depth=1
	movzwl	10622(%rsp,%rax,2), %ecx
	cmpl	$257, %ecx                      # imm = 0x101
	movl	$0, %esi
	adcb	$-1, %sil
	orb	$1, %sil
	negl	%ecx
	movzbl	%cl, %ecx
	movb	%sil, 24256(%rsp,%rcx)
	cmpq	$7093, %rax                     # imm = 0x1BB5
	je	.LBB65_8
# %bb.7:                                #   in Loop: Header=BB65_6 Depth=1
	movzwl	10624(%rsp,%rax,2), %ecx
	cmpl	$257, %ecx                      # imm = 0x101
	movl	$0, %esi
	adcb	$-1, %sil
	orb	$1, %sil
	negl	%ecx
	movzbl	%cl, %ecx
	movb	%sil, 24256(%rsp,%rcx)
	addq	$2, %rax
	jmp	.LBB65_6
.LBB65_8:
	leaq	15744(%rsp), %rdi
	leaq	18944(%rsp), %rcx
	movq	%r14, %rsi
	vzeroupper
	callq	baskingspot_fastpq_dsa_verify_c65_avx512@PLT
	leaq	nothing(%rip), %rcx
	leaq	512(%rsp), %rbx
	movl	$1, %esi
	movq	%rbx, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2728(%rsp), %rsi
	leaq	zeros(%rip), %r12
	movl	$516, %r8d                      # imm = 0x204
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r15, %rdx
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	leaq	24896(%rsp), %r14
	movl	$7, %ecx
	movl	$1, %r9d
	movq	%r14, %rdi
	xorl	%esi, %esi
	xorl	%edx, %edx
	movq	%rbx, %r8
	callq	entries65
	movl	%eax, 28(%rsp)                  # 4-byte Spill
	leaq	10624(%rsp), %rdi
	xorl	%esi, %esi
	movq	%r14, %rdx
	movq	%r13, %rcx
	callq	row_of_w165
	leaq	verify65.tail.98(%rip), %rcx
	movl	$4261413118, %esi               # imm = 0xFE0000FE
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	544(%r15), %rdx
	movl	$517, %r8d                      # imm = 0x205
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	2560(%rsp), %rsi
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$7, %edx
	movl	$7, %ecx
	movl	$1, %r9d
	movq	%r14, %rdi
	movq	%r14, %r12
	xorl	%esi, %esi
	movq	%rbx, %r8
	callq	entries65
	movl	%eax, 24(%rsp)                  # 4-byte Spill
	leaq	30080(%rsp), %rdx
	movl	$1, %esi
	leaq	10624(%rsp), %r14
	movq	%r14, %rdi
	movq	%r13, %rcx
	movq	%r13, 32(%rsp)                  # 8-byte Spill
	callq	row_of_w165
	leaq	verify65.tail.99(%rip), %rcx
	movl	$4261413118, %esi               # imm = 0xFE0000FE
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	1224(%r15), %rdx
	movl	$517, %r8d                      # imm = 0x205
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	2560(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$14, %edx
	movl	$7, %ecx
	movl	$1, %r9d
	movq	%r12, %rdi
	xorl	%esi, %esi
	movq	%rbx, %r8
	callq	entries65
	movl	%eax, 20(%rsp)                  # 4-byte Spill
	leaq	35264(%rsp), %rdx
	movl	$2, %esi
	movq	%r14, %rdi
	movq	%r13, %rcx
	callq	row_of_w165
	movl	$3, %esi
	movq	%r14, %rdi
	movq	%r12, %rdx
	movq	%r13, %rcx
	callq	row_of_w165
	leaq	verify65.tail.100(%rip), %rcx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	288(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	2560(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	2560(%rsp), %r12
	vmovups	(%r12), %ymm0
	vmovups	32(%r12), %ymm1
	vmovaps	%ymm1, 480(%rsp)
	vmovaps	%ymm0, 448(%rsp)
	movl	$771, %r8d                      # imm = 0x303
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	2728(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	movq	%rcx, %r12
	vzeroupper
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	movl	$4261413118, %esi               # imm = 0xFE0000FE
	addq	$-234881038, %rsi               # imm = 0xF1FFFFF2
	leaq	verify65.tail.101(%rip), %rcx
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movq	72(%rsp), %rax                  # 8-byte Reload
	movq	%rax, (%rsp)
	leaq	80(%rsp), %rdi
	leaq	448(%rsp), %rsi
	xorl	%edx, %edx
	movq	48(%rsp), %rcx                  # 8-byte Reload
	movq	64(%rsp), %r8                   # 8-byte Reload
	movq	56(%rsp), %r9                   # 8-byte Reload
	callq	message_state
	movq	80(%rsp), %rax
	movq	88(%rsp), %rcx
	movq	%rax, 512(%rsp)
	movq	%rcx, 576(%rsp)
	movq	96(%rsp), %rax
	movq	%rax, 640(%rsp)
	movq	104(%rsp), %rax
	movq	%rax, 704(%rsp)
	movq	112(%rsp), %rax
	movq	%rax, 768(%rsp)
	movq	120(%rsp), %rax
	movq	%rax, 832(%rsp)
	movq	128(%rsp), %rax
	movq	%rax, 896(%rsp)
	movq	136(%rsp), %rax
	movq	%rax, 960(%rsp)
	movq	144(%rsp), %rax
	movq	%rax, 1024(%rsp)
	movq	152(%rsp), %rax
	movq	%rax, 1088(%rsp)
	movq	160(%rsp), %rax
	movq	168(%rsp), %rcx
	movq	%rax, 1152(%rsp)
	movq	%rcx, 1216(%rsp)
	movq	176(%rsp), %rax
	movq	%rax, 1280(%rsp)
	movq	184(%rsp), %rax
	movq	%rax, 1344(%rsp)
	movq	192(%rsp), %rax
	movq	%rax, 1408(%rsp)
	movq	200(%rsp), %rax
	movq	%rax, 1472(%rsp)
	movq	208(%rsp), %rax
	movq	%rax, 1536(%rsp)
	movq	216(%rsp), %rax
	movq	%rax, 1600(%rsp)
	movq	224(%rsp), %rax
	movq	%rax, 1664(%rsp)
	movq	232(%rsp), %rax
	movq	240(%rsp), %rcx
	movq	%rax, 1728(%rsp)
	movq	%rcx, 1792(%rsp)
	movq	248(%rsp), %rax
	movq	%rax, 1856(%rsp)
	movq	256(%rsp), %rax
	movq	%rax, 1920(%rsp)
	movq	264(%rsp), %rax
	movq	%rax, 1984(%rsp)
	movq	272(%rsp), %rax
	movq	%rax, 2048(%rsp)
	movl	24(%rsp), %r14d                 # 4-byte Reload
	andl	28(%rsp), %r14d                 # 4-byte Folded Reload
	leaq	3232(%rsp), %r13
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movq	%r12, %rcx
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	16(%rbp), %rax
	testq	%rax, %rax
	cmoveq	%r13, %rax
	vmovdqu	(%rax), %ymm0
	vmovdqu	32(%rax), %ymm1
	vmovdqa	%ymm1, 23072(%rsp)
	vmovdqa	%ymm0, 23040(%rsp)
	movq	$0, (%rsp)
	movl	$21, %edx
	movl	$3, %ecx
	movl	$1, %r9d
	leaq	24896(%rsp), %r13
	movq	%r13, %rdi
	xorl	%esi, %esi
	movq	%rbx, %r8
	vzeroupper
	callq	entries65
	movl	%eax, %r12d
	andl	20(%rsp), %r12d                 # 4-byte Folded Reload
	andl	%r14d, %r12d
	leaq	verify65.tail.103(%rip), %rcx
	movl	$100663302, %esi                # imm = 0x6000006
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$1, %esi
	movq	%rbx, %rdi
	leaq	nothing(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$516, %r8d                      # imm = 0x204
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	2560(%rsp), %rsi
	leaq	23040(%rsp), %rdx
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$4, (%rsp)
	movl	$24, %edx
	movl	$4, %ecx
	movl	$4, %r9d
	movq	%r13, %rdi
	movq	%r13, %r15
	xorl	%esi, %esi
	movq	%rbx, %r8
	callq	entries65
	movl	%eax, %r14d
	andl	%r12d, %r14d
	movl	$4, %esi
	leaq	10624(%rsp), %r12
	movq	%r12, %rdi
	leaq	30080(%rsp), %rdx
	movq	32(%rsp), %r13                  # 8-byte Reload
	movq	%r13, %rcx
	callq	row_of_w165
	leaq	23584(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	3232(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	movq	$0, (%rsp)
	movl	$28, %edx
	movl	$2, %ecx
	movl	$1, %r9d
	movq	%r15, %rdi
	xorl	%esi, %esi
	movq	%rbx, %r8
	callq	entries65
	movl	%eax, %r15d
	movl	$5, %esi
	movq	%r12, %rdi
	leaq	35264(%rsp), %rdx
	movq	%r13, %rcx
	callq	row_of_w165
	leaq	23720(%rsp), %rdx
	movl	$2, %ecx
	movq	%rbx, %rdi
	leaq	2560(%rsp), %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	xorl	%ecx, %ecx
	testl	%r15d, %r14d
	movq	40(%rsp), %rax                  # 8-byte Reload
	je	.LBB65_10
# %bb.9:
	vmovdqa	2560(%rsp), %ymm0
	vmovdqa	2592(%rsp), %xmm1
	vmovdqu	32(%rax), %xmm2
	vpxor	(%rax), %ymm0, %ymm0
	vpxor	%ymm2, %ymm1, %ymm1
	vpor	%ymm1, %ymm0, %ymm0
	xorl	%ecx, %ecx
	vptest	%ymm0, %ymm0
	sete	%cl
	jmp	.LBB65_10
.LBB65_3:
	xorl	%ecx, %ecx
.LBB65_10:
	movl	%ecx, %eax
	leaq	-40(%rbp), %rsp
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	.cfi_def_cfa %rsp, 8
	vzeroupper
	retq
.Lfunc_end65:
	.size	verify65, .Lfunc_end65-verify65
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa65_verify_mu_avx512 # -- Begin function baskingspot_fastpq_mldsa65_verify_mu_avx512
	.globl	baskingspot_fastpq_mldsa65_verify_mu_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa65_verify_mu_avx512,@function
baskingspot_fastpq_mldsa65_verify_mu_avx512: # @baskingspot_fastpq_mldsa65_verify_mu_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	subq	$16, %rsp
	movq	%rdx, (%rsp)
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	verify65
	addq	$16, %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end66:
	.size	baskingspot_fastpq_mldsa65_verify_mu_avx512, .Lfunc_end66-baskingspot_fastpq_mldsa65_verify_mu_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa65_verify_prepared_avx512 # -- Begin function baskingspot_fastpq_mldsa65_verify_prepared_avx512
	.globl	baskingspot_fastpq_mldsa65_verify_prepared_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa65_verify_prepared_avx512,@function
baskingspot_fastpq_mldsa65_verify_prepared_avx512: # @baskingspot_fastpq_mldsa65_verify_prepared_avx512
	.cfi_startproc
# %bb.0:
	cmpq	$255, %r9
	ja	.LBB67_2
# %bb.1:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	subq	$16, %rsp
	movq	$0, (%rsp)
	callq	verify_kept65
	addq	$16, %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.LBB67_2:
	.cfi_restore %rbp
	xorl	%eax, %eax
	retq
.Lfunc_end67:
	.size	baskingspot_fastpq_mldsa65_verify_prepared_avx512, .Lfunc_end67-baskingspot_fastpq_mldsa65_verify_prepared_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function verify_kept65
	.type	verify_kept65,@function
verify_kept65:                          # @verify_kept65
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$192, %rsp
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%r9, %r15
	movq	%r8, %rbx
	movq	%rcx, %r12
	movq	%rdx, %r13
	movq	%rdi, %r14
	leaq	10368(%rsp), %rdi
	movq	%rsi, 40(%rsp)                  # 8-byte Spill
	callq	read65
	testl	%eax, %eax
	je	.LBB68_1
# %bb.2:
	movq	24256(%rsp), %rax
	movq	24264(%rsp), %rcx
	movq	%rax, 256(%rsp)
	movq	%rcx, 320(%rsp)
	movq	24272(%rsp), %rax
	movq	%rax, 384(%rsp)
	movq	24280(%rsp), %rax
	movq	%rax, 448(%rsp)
	movq	24288(%rsp), %rax
	movq	%rax, 512(%rsp)
	movq	24296(%rsp), %rax
	movq	%rax, 576(%rsp)
	movq	24304(%rsp), %rax
	movq	%rax, 640(%rsp)
	movq	24312(%rsp), %rax
	movq	%rax, 704(%rsp)
	movq	24320(%rsp), %rax
	movq	%rax, 768(%rsp)
	movq	24328(%rsp), %rax
	movq	%rax, 832(%rsp)
	movq	24336(%rsp), %rax
	movq	24344(%rsp), %rcx
	movq	%rax, 896(%rsp)
	movq	%rcx, 960(%rsp)
	movq	24352(%rsp), %rax
	movq	%rax, 1024(%rsp)
	movq	24360(%rsp), %rax
	movq	%rax, 1088(%rsp)
	movq	24368(%rsp), %rax
	movq	%rax, 1152(%rsp)
	movq	24376(%rsp), %rax
	movq	%rax, 1216(%rsp)
	movq	24384(%rsp), %rax
	movq	%rax, 1280(%rsp)
	movq	24392(%rsp), %rax
	movq	%rax, 1344(%rsp)
	movq	24400(%rsp), %rax
	movq	%rax, 1408(%rsp)
	movq	24408(%rsp), %rax
	movq	24416(%rsp), %rcx
	movq	%rax, 1472(%rsp)
	movq	%rcx, 1536(%rsp)
	movq	24424(%rsp), %rax
	movq	%rax, 1600(%rsp)
	movq	24432(%rsp), %rax
	movq	%rax, 1664(%rsp)
	movq	24440(%rsp), %rax
	movq	%rax, 1728(%rsp)
	movq	24448(%rsp), %rax
	movq	%rax, 1792(%rsp)
	leaq	64(%r14), %rsi
	movq	%r12, (%rsp)
	leaq	48(%rsp), %rdi
	xorl	%r12d, %r12d
	xorl	%edx, %edx
	movq	%rbx, %rcx
	movq	%r15, %r8
	movq	%r13, %r9
	callq	message_state
	movq	48(%rsp), %rax
	movq	56(%rsp), %rcx
	movq	%rax, 264(%rsp)
	movq	%rcx, 328(%rsp)
	movq	64(%rsp), %rax
	movq	%rax, 392(%rsp)
	movq	72(%rsp), %rax
	movq	%rax, 456(%rsp)
	movq	80(%rsp), %rax
	movq	%rax, 520(%rsp)
	movq	88(%rsp), %rax
	movq	%rax, 584(%rsp)
	movq	96(%rsp), %rax
	movq	%rax, 648(%rsp)
	movq	104(%rsp), %rax
	movq	%rax, 712(%rsp)
	movq	112(%rsp), %rax
	movq	%rax, 776(%rsp)
	movq	120(%rsp), %rax
	movq	%rax, 840(%rsp)
	movq	128(%rsp), %rax
	movq	136(%rsp), %rcx
	movq	%rax, 904(%rsp)
	movq	%rcx, 968(%rsp)
	movq	144(%rsp), %rax
	movq	%rax, 1032(%rsp)
	movq	152(%rsp), %rax
	movq	%rax, 1096(%rsp)
	movq	160(%rsp), %rax
	movq	%rax, 1160(%rsp)
	movq	168(%rsp), %rax
	movq	%rax, 1224(%rsp)
	movq	176(%rsp), %rax
	movq	%rax, 1288(%rsp)
	movq	184(%rsp), %rax
	movq	%rax, 1352(%rsp)
	movq	192(%rsp), %rax
	movq	%rax, 1416(%rsp)
	movq	200(%rsp), %rax
	movq	208(%rsp), %rcx
	movq	%rax, 1480(%rsp)
	movq	%rcx, 1544(%rsp)
	movq	216(%rsp), %rax
	movq	%rax, 1608(%rsp)
	movq	224(%rsp), %rax
	movq	%rax, 1672(%rsp)
	movq	232(%rsp), %rax
	movq	%rax, 1736(%rsp)
	movq	240(%rsp), %rax
	movq	%rax, 1800(%rsp)
	leaq	2304(%rsp), %r15
	leaq	zeros(%rip), %rcx
	leaq	256(%rsp), %rbx
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r15, %rsi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	24456(%rsp), %r13
	movl	$49, %r8d
	movq	%r13, %rdi
	movq	%r15, %rsi
	movq	%rbx, %rdx
	xorl	%ecx, %ecx
	callq	challenge
	testl	%eax, %eax
	je	.LBB68_7
# %bb.3:
	movq	16(%rbp), %rbx
	leaq	128(%r14), %r12
	leaq	31232(%r14), %rdx
	leaq	24000(%rsp), %r8
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 24224(%rsp)
	vmovaps	%ymm0, 24192(%rsp)
	vmovaps	%ymm0, 24160(%rsp)
	vmovaps	%ymm0, 24128(%rsp)
	vmovaps	%ymm0, 24096(%rsp)
	vmovaps	%ymm0, 24064(%rsp)
	vmovaps	%ymm0, 24032(%rsp)
	vmovaps	%ymm0, 24000(%rsp)
	movl	$7045, %eax                     # imm = 0x1B85
	.p2align	4
.LBB68_4:                               # =>This Inner Loop Header: Depth=1
	movzwl	10366(%rsp,%rax,2), %ecx
	cmpl	$257, %ecx                      # imm = 0x101
	movl	$0, %esi
	adcb	$-1, %sil
	orb	$1, %sil
	negl	%ecx
	movzbl	%cl, %ecx
	movb	%sil, 24000(%rsp,%rcx)
	cmpq	$7093, %rax                     # imm = 0x1BB5
	je	.LBB68_6
# %bb.5:                                #   in Loop: Header=BB68_4 Depth=1
	movzwl	10368(%rsp,%rax,2), %ecx
	cmpl	$257, %ecx                      # imm = 0x101
	movl	$0, %esi
	adcb	$-1, %sil
	orb	$1, %sil
	negl	%ecx
	movzbl	%cl, %ecx
	movb	%sil, 24000(%rsp,%rcx)
	addq	$2, %rax
	jmp	.LBB68_4
.LBB68_6:
	leaq	15488(%rsp), %rdi
	leaq	18688(%rsp), %rcx
	movq	%r13, %rsi
	vzeroupper
	callq	baskingspot_fastpq_dsa_verify_c65_avx512@PLT
	leaq	22784(%rsp), %r13
	testq	%rbx, %rbx
	leaq	3200(%rsp), %rax
	cmovneq	%rbx, %rax
	vmovups	(%rax), %ymm0
	vmovups	32(%rax), %ymm1
	vmovaps	%ymm1, 22816(%rsp)
	vmovaps	%ymm0, 22784(%rsp)
	leaq	10368(%rsp), %rbx
	movq	%rbx, %rdi
	xorl	%esi, %esi
	movq	%r12, %rdx
	xorl	%ecx, %ecx
	vzeroupper
	callq	row_of_w165
	leaq	5312(%r14), %rdx
	movl	$1, %esi
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	row_of_w165
	leaq	10496(%r14), %rdx
	movl	$2, %esi
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	row_of_w165
	leaq	15680(%r14), %rdx
	movl	$3, %esi
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	row_of_w165
	leaq	20864(%r14), %rdx
	movl	$4, %esi
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	row_of_w165
	addq	$26048, %r14                    # imm = 0x65C0
	movl	$5, %esi
	movq	%rbx, %rdi
	movq	%r14, %rdx
	xorl	%ecx, %ecx
	callq	row_of_w165
	leaq	nothing(%rip), %rcx
	leaq	256(%rsp), %rbx
	movl	$1, %esi
	movq	%rbx, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$7, %ecx
	movq	%rbx, %rdi
	movq	%r15, %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	vmovdqa	2304(%rsp), %ymm0
	vmovdqa	2336(%rsp), %xmm1
	movq	40(%rsp), %rax                  # 8-byte Reload
	vmovdqu	32(%rax), %xmm2
	vpxor	(%rax), %ymm0, %ymm0
	vpxor	%ymm2, %ymm1, %ymm1
	vpor	%ymm1, %ymm0, %ymm0
	xorl	%r12d, %r12d
	vptest	%ymm0, %ymm0
	sete	%r12b
	jmp	.LBB68_7
.LBB68_1:
	xorl	%r12d, %r12d
.LBB68_7:
	movl	%r12d, %eax
	leaq	-40(%rbp), %rsp
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	.cfi_def_cfa %rsp, 8
	vzeroupper
	retq
.Lfunc_end68:
	.size	verify_kept65, .Lfunc_end68-verify_kept65
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa65_verify_prepared_mu_avx512 # -- Begin function baskingspot_fastpq_mldsa65_verify_prepared_mu_avx512
	.globl	baskingspot_fastpq_mldsa65_verify_prepared_mu_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa65_verify_prepared_mu_avx512,@function
baskingspot_fastpq_mldsa65_verify_prepared_mu_avx512: # @baskingspot_fastpq_mldsa65_verify_prepared_mu_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	subq	$16, %rsp
	movq	%rdx, (%rsp)
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	verify_kept65
	addq	$16, %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end69:
	.size	baskingspot_fastpq_mldsa65_verify_prepared_mu_avx512, .Lfunc_end69-baskingspot_fastpq_mldsa65_verify_prepared_mu_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa65_prepare_pk_avx512 # -- Begin function baskingspot_fastpq_mldsa65_prepare_pk_avx512
	.globl	baskingspot_fastpq_mldsa65_prepare_pk_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa65_prepare_pk_avx512,@function
baskingspot_fastpq_mldsa65_prepare_pk_avx512: # @baskingspot_fastpq_mldsa65_prepare_pk_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$576, %rsp                      # imm = 0x240
	.cfi_offset %rbx, -48
	.cfi_offset %r12, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %rbx
	movq	%rdi, %r14
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 352(%rsp)
	vmovaps	%ymm0, 320(%rsp)
	vmovaps	%ymm0, 288(%rsp)
	vmovaps	%ymm0, 256(%rsp)
	vmovaps	%ymm0, 224(%rsp)
	vmovaps	%ymm0, 192(%rsp)
	movq	$0, 384(%rsp)
	vmovups	1904(%rsi), %ymm1
	vmovups	1920(%rsi), %ymm2
	vmovups	%ymm2, 48(%rsp)
	vmovaps	%ymm1, 32(%rsp)
	vmovups	%ymm0, 80(%rsp)
	vmovups	%ymm0, 136(%rsp)
	vmovups	%ymm0, 112(%rsp)
	movb	$31, 80(%rsp)
	movb	$-128, 167(%rsp)
	leaq	192(%rsp), %r12
	movl	$12, %edx
	movq	%r12, %rdi
	vzeroupper
	callq	baskingspot_fastpq_keccak_one136_avx512@PLT
	leaq	1632(%rbx), %r15
	movl	$2, %edx
	movq	%r12, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_keccak_one136_avx512@PLT
	leaq	32(%rsp), %rsi
	movl	$1, %edx
	movq	%r12, %rdi
	callq	baskingspot_fastpq_keccak_one136_avx512@PLT
	leaq	64(%r14), %rdi
	movl	$64, %edx
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	31232(%r14), %rdi
	leaq	32(%rbx), %rsi
	leaq	448(%rsp), %r12
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512@PLT
	leaq	32832(%r14), %rdi
	leaq	352(%rbx), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512@PLT
	leaq	34432(%r14), %rdi
	leaq	672(%rbx), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512@PLT
	leaq	36032(%r14), %rdi
	leaq	992(%rbx), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512@PLT
	leaq	37632(%r14), %rdi
	leaq	1312(%rbx), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512@PLT
	leaq	39232(%r14), %rdi
	movq	%r15, %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512@PLT
	subq	$-128, %r14
	movq	%r14, %rdi
	movq	%rbx, %rsi
	callq	expand65
	leaq	-32(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end70:
	.size	baskingspot_fastpq_mldsa65_prepare_pk_avx512, .Lfunc_end70-baskingspot_fastpq_mldsa65_prepare_pk_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa87_keygen_avx512 # -- Begin function baskingspot_fastpq_mldsa87_keygen_avx512
	.globl	baskingspot_fastpq_mldsa87_keygen_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa87_keygen_avx512,@function
baskingspot_fastpq_mldsa87_keygen_avx512: # @baskingspot_fastpq_mldsa87_keygen_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$1344, %rsp                     # imm = 0x540
	movq	%rsp, %rcx
	xorl	%r8d, %r8d
	callq	generate87
	movq	%rbp, %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end71:
	.size	baskingspot_fastpq_mldsa87_keygen_avx512, .Lfunc_end71-baskingspot_fastpq_mldsa87_keygen_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function generate87
	.type	generate87,@function
generate87:                             # @generate87
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$192, %rsp
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, 40(%rsp)                  # 8-byte Spill
	movq	%rdi, %rbx
	movq	%rdi, 32(%rsp)                  # 8-byte Spill
	leaq	7232(%rcx), %rdi
	leaq	50624(%rcx), %rax
	movl	%r8d, 16(%rsp)                  # 4-byte Spill
	testl	%r8d, %r8d
	cmoveq	%rdi, %rax
	movq	%rdi, 80(%rsp)                  # 8-byte Spill
	movq	%rax, 104(%rsp)                 # 8-byte Spill
	leaq	43392(%rcx), %rax
	testl	%r8d, %r8d
	cmoveq	%rcx, %rax
	movq	%rax, 64(%rsp)                  # 8-byte Spill
	leaq	14464(%rcx), %rsi
	movq	%rsi, 48(%rsp)                  # 8-byte Spill
	leaq	36160(%rcx), %rax
	testl	%r8d, %r8d
	cmoveq	%rsi, %rax
	movq	%rax, 96(%rsp)                  # 8-byte Spill
	leaq	28928(%rcx), %rax
	testl	%r8d, %r8d
	cmoveq	%rdi, %rax
	movq	%rax, 88(%rsp)                  # 8-byte Spill
	leaq	21696(%rcx), %rax
	movq	%rcx, 24(%rsp)                  # 8-byte Spill
	testl	%r8d, %r8d
	cmoveq	%rcx, %rax
	movq	%rax, 56(%rsp)                  # 8-byte Spill
	leaq	generate87.tail(%rip), %rcx
	leaq	2304(%rsp), %r13
	leaq	24512(%rsp), %r14
	leaq	256(%rsp), %r15
	movl	$65537, %esi                    # imm = 0x10001
	movq	%r15, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%r13, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run1_avx512@PLT
	movl	$128, %edx
	movq	%r14, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovaps	24512(%rsp), %ymm0
	vmovups	%ymm0, (%rbx)
	vmovaps	24512(%rsp), %ymm0
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovups	%ymm0, (%rax)
	leaq	24608(%rsp), %rsi
	leaq	generate87.tail.105(%rip), %rbx
	leaq	32(%rax), %rdi
	movl	$32, %edx
	vzeroupper
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$4261413118, %eax               # imm = 0xFE0000FE
	leaq	16777217(%rax), %rsi
	movq	%rsi, 72(%rsp)                  # 8-byte Spill
	movq	%r15, %rdi
	movq	%r14, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%r13, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	movq	%rcx, %r13
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	leaq	24544(%rsp), %rbx
	leaq	7848(%rsp), %r12
	movl	$8, %ecx
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	vmovd	16(%rsp), %xmm15
	vmovd	%xmm15, %esi
	xorl	%edx, %edx
	movq	%r15, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 20(%rsp)                  # 4-byte Spill
	movl	$1056964671, %esi               # imm = 0x3F00003F
	movq	%r15, %rdi
	movq	%r14, %rdx
	leaq	generate87.tail.106(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$12583104, %esi                 # imm = 0xC000C0
	movq	%r15, %rdi
	movq	%rbx, %rdx
	leaq	generate87.tail.107(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	movl	$770, %r8d                      # imm = 0x302
	movl	$168, %r9d
	movq	%r15, %rdi
	leaq	2304(%rsp), %rsi
	movq	%r13, %rcx
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	%r12, (%rsp)
	leaq	8744(%rsp), %r12
	leaq	10368(%rsp), %rbx
	movq	%rbx, %rdi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r14
	movq	%r14, %rsi
	xorl	%edx, %edx
	movq	%r15, %rcx
	movl	$6, %r8d
	leaq	7680(%rsp), %r9
	callq	small87
	movl	%eax, %r13d
	vmovd	20(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %r13d
	movq	%r12, (%rsp)
	movl	$1, %edx
	movq	%rbx, %rdi
	movq	%r14, %rsi
	movq	%r14, %r12
	movq	%r15, %rcx
	movl	$7, %r8d
	leaq	8576(%rsp), %r9
	callq	small87
	movl	%eax, 20(%rsp)                  # 4-byte Spill
	movl	$12583104, %esi                 # imm = 0xC000C0
	movq	%r15, %rdi
	leaq	24544(%rsp), %rdx
	leaq	generate87.tail.108(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	movl	$770, %r8d                      # imm = 0x302
	movl	$168, %r9d
	movq	%r15, %rdi
	leaq	2640(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	8184(%rsp), %rax
	movq	%rax, (%rsp)
	leaq	9080(%rsp), %r14
	movl	$2, %edx
	movq	%rbx, %rdi
	movq	%r12, %rsi
	movq	%r15, %rcx
	movq	%r15, %rbx
	movl	$6, %r8d
	leaq	8016(%rsp), %r9
	callq	small87
	movl	%eax, %r15d
	vmovd	20(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %r15d
	andl	%r13d, %r15d
	movq	%r14, (%rsp)
	movl	$3, %edx
	leaq	10368(%rsp), %rdi
	movq	%r12, %rsi
	movq	%r12, %r14
	movq	%rbx, %rcx
	movl	$7, %r8d
	leaq	8912(%rsp), %r9
	callq	small87
	movl	%eax, %r13d
	movl	$12583104, %esi                 # imm = 0xC000C0
	movq	%rbx, %rdi
	leaq	24544(%rsp), %rdx
	leaq	generate87.tail.109(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	2976(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$8, %edx
	movl	$6, %ecx
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	vmovd	16(%rsp), %xmm15
	vmovd	%xmm15, %esi
	movq	%rbx, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %r12d
	andl	%r13d, %r12d
	movl	$1056964671, %esi               # imm = 0x3F00003F
	movq	%rbx, %rdi
	leaq	24512(%rsp), %rdx
	leaq	generate87.tail.110(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	2304(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	7680(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$4, %edx
	leaq	10368(%rsp), %rdi
	movq	%r14, %rsi
	movq	%rbx, %rcx
	movl	$6, %r8d
	leaq	8352(%rsp), %r9
	callq	small87
	movl	%eax, %r13d
	andl	%r12d, %r13d
	andl	%r15d, %r13d
	leaq	8576(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$5, %edx
	leaq	10368(%rsp), %r12
	movq	%r12, %rdi
	movq	%r14, %rsi
	movq	%r14, %r15
	movq	%rbx, %rcx
	movl	$7, %r8d
	leaq	9248(%rsp), %r9
	callq	small87
	movl	%eax, %r14d
	movl	$12583104, %esi                 # imm = 0xC000C0
	movq	%rbx, %rdi
	leaq	24544(%rsp), %rdx
	leaq	generate87.tail.111(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	movl	$770, %r8d                      # imm = 0x302
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	2472(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	8016(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$6, %edx
	movq	%r12, %rdi
	movq	%r15, %rsi
	movq	%rbx, %rcx
	movl	$6, %r8d
	leaq	7848(%rsp), %r9
	callq	small87
	movl	%eax, %ebx
	andl	%r14d, %ebx
	leaq	8912(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$7, %edx
	movq	%r12, %rdi
	movq	%r12, %r14
	movq	%r15, %rsi
	leaq	256(%rsp), %rcx
	movl	$7, %r8d
	leaq	8744(%rsp), %r9
	callq	small87
	movl	%eax, %r12d
	andl	%ebx, %r12d
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %rax
	leaq	32(%rax), %rdi
	movq	%r15, %rbx
	leaq	1568(%r15), %rsi
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r14, %rcx
	movq	%r14, %r15
	leaq	17536(%rsp), %r8
	leaq	20416(%rsp), %r9
	callq	baskingspot_fastpq_dsa_key_row87_avx512@PLT
	movl	$12583104, %esi                 # imm = 0xC000C0
	leaq	256(%rsp), %r14
	movq	%r14, %rdi
	leaq	24544(%rsp), %rdx
	leaq	generate87.tail.112(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	movl	$770, %r8d                      # imm = 0x302
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	2808(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	8352(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$8, %edx
	movq	%r15, %rdi
	movq	%rbx, %rsi
	movq	%r14, %rcx
	movl	$6, %r8d
	leaq	8184(%rsp), %r9
	callq	small87
	andl	%r12d, %eax
	andl	%r13d, %eax
	movl	%eax, 20(%rsp)                  # 4-byte Spill
	leaq	9248(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$9, %edx
	movq	%r15, %rdi
	movq	%rbx, %rsi
	movq	%r14, %rcx
	movq	%r14, %r12
	movl	$7, %r8d
	leaq	9080(%rsp), %r9
	callq	small87
	movl	%eax, %r15d
	movq	$0, (%rsp)
	movl	$14, %edx
	movl	$6, %ecx
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %r14
	movq	%r14, %rdi
	vmovd	16(%rsp), %xmm15
	vmovd	%xmm15, %r13d
	movl	%r13d, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %r12d
	andl	%r15d, %r12d
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %rax
	leaq	352(%rax), %rdi
	leaq	1984(%rbx), %rsi
	vmovq	80(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	leaq	10368(%rsp), %rcx
	leaq	17856(%rsp), %r8
	leaq	20416(%rsp), %r9
	callq	baskingspot_fastpq_dsa_key_row87_avx512@PLT
	leaq	256(%rsp), %rdi
	vmovq	72(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	leaq	24512(%rsp), %rdx
	leaq	generate87.tail.113(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	leaq	256(%rsp), %rdi
	leaq	2304(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$20, %edx
	movl	$8, %ecx
	movq	%r14, %rdi
	movl	%r13d, %esi
	leaq	256(%rsp), %r14
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %r13d
	andl	%r12d, %r13d
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	672(%r15), %rdi
	leaq	2400(%rbx), %rsi
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	leaq	10368(%rsp), %rcx
	leaq	18176(%rsp), %r8
	leaq	20416(%rsp), %r9
	callq	baskingspot_fastpq_dsa_key_row87_avx512@PLT
	movl	$4261413118, %esi               # imm = 0xFE0000FE
	movq	%r14, %rdi
	leaq	24512(%rsp), %rdx
	leaq	generate87.tail.114(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$65537, %esi                    # imm = 0x10001
	movq	%r14, %rdi
	movq	%r14, %r12
	leaq	24544(%rsp), %rdx
	leaq	generate87.tail.115(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	movl	$770, %r8d                      # imm = 0x302
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	2304(%rsp), %rbx
	movq	%rbx, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	2472(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$10, %edx
	leaq	10368(%rsp), %rdi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r14
	movq	%r14, %rsi
	movq	%r12, %rcx
	xorl	%r8d, %r8d
	movq	%rbx, %r9
	callq	small87
	movl	%eax, %r12d
	andl	%r13d, %r12d
	leaq	992(%r15), %rdi
	leaq	2816(%r14), %rsi
	movq	%r14, %r13
	leaq	18496(%rsp), %r8
	leaq	generate87.tail.116(%rip), %r14
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	leaq	10368(%rsp), %rcx
	leaq	20416(%rsp), %r9
	callq	baskingspot_fastpq_dsa_key_row87_avx512@PLT
	movl	$65537, %esi                    # imm = 0x10001
	leaq	256(%rsp), %r15
	movq	%r15, %rdi
	leaq	24544(%rsp), %rbx
	movq	%rbx, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	movl	$770, %r8d                      # imm = 0x302
	movl	$168, %r9d
	movq	%r15, %rdi
	leaq	2640(%rsp), %r14
	movq	%r14, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	2808(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$11, %edx
	leaq	10368(%rsp), %rdi
	movq	%r13, %rsi
	movq	%r15, %rcx
	xorl	%r8d, %r8d
	movq	%r14, %r9
	callq	small87
	andl	%r12d, %eax
	vmovd	20(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %eax
	movl	%eax, 56(%rsp)                  # 4-byte Spill
	movl	$65537, %esi                    # imm = 0x10001
	movq	%r15, %rdi
	movq	%rbx, %rdx
	leaq	generate87.tail.117(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r15, %rdi
	leaq	2976(%rsp), %r12
	movq	%r12, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$28, %edx
	movl	$7, %ecx
	movl	$1, %r9d
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	vmovd	16(%rsp), %xmm15
	vmovd	%xmm15, %esi
	movq	%r15, %r8
	callq	entries87
	movl	%eax, 48(%rsp)                  # 4-byte Spill
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %rax
	leaq	1312(%rax), %rdi
	leaq	3232(%r13), %rsi
	leaq	18816(%rsp), %r8
	leaq	generate87.tail.118(%rip), %rbx
	vmovq	88(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	leaq	10368(%rsp), %r14
	movq	%r14, %rcx
	leaq	20416(%rsp), %r9
	callq	baskingspot_fastpq_dsa_key_row87_avx512@PLT
	movl	$4261413118, %esi               # imm = 0xFE0000FE
	movq	%r15, %rdi
	leaq	24512(%rsp), %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r15, %rdi
	leaq	2304(%rsp), %rbx
	movq	%rbx, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	%rbx, (%rsp)
	leaq	nothing(%rip), %rbx
	movl	$12, %edx
	movq	%r14, %rdi
	movq	%r13, %rsi
	movq	%r15, %rcx
	xorl	%r8d, %r8d
	movq	%r12, %r9
	callq	small87
	movl	%eax, %r12d
	vmovd	48(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %r12d
	movl	$1, %esi
	movq	%r15, %rdi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$516, %r8d                      # imm = 0x204
	movl	$168, %r9d
	movq	%r15, %rdi
	leaq	2472(%rsp), %rsi
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %r13
	movq	%r13, %rdx
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$35, %edx
	movl	$7, %ecx
	movl	$1, %r9d
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	movq	%rbx, %rdi
	vmovd	16(%rsp), %xmm15
	vmovd	%xmm15, %r14d
	movl	%r14d, %esi
	movq	%r15, %r8
	callq	entries87
	movl	%eax, %r15d
	andl	%r12d, %r15d
	leaq	1632(%r13), %rdi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %rax
	leaq	3648(%rax), %rsi
	leaq	19136(%rsp), %r8
	vmovq	96(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	leaq	10368(%rsp), %rcx
	leaq	20416(%rsp), %r9
	callq	baskingspot_fastpq_dsa_key_row87_avx512@PLT
	movl	$4261413118, %esi               # imm = 0xFE0000FE
	leaq	256(%rsp), %r12
	movq	%r12, %rdi
	leaq	24512(%rsp), %rdx
	leaq	generate87.tail.119(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	544(%r13), %rdx
	movl	$517, %r8d                      # imm = 0x205
	movl	$168, %r9d
	movq	%r12, %rdi
	leaq	2304(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$42, %edx
	movl	$7, %ecx
	movl	$1, %r9d
	movq	%rbx, %rdi
	movl	%r14d, %esi
	movq	%r12, %r8
	movq	%r12, %rbx
	callq	entries87
	movl	%eax, %r12d
	andl	%r15d, %r12d
	movl	$4261413118, %esi               # imm = 0xFE0000FE
	addq	$-100663302, %rsi               # imm = 0xF9FFFFFA
	movq	%rbx, %rdi
	leaq	24512(%rsp), %rdx
	leaq	generate87.tail.120(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$393222, %esi                   # imm = 0x60006
	movq	%rbx, %rdi
	leaq	24544(%rsp), %rdx
	leaq	generate87.tail.121(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	leaq	1224(%r13), %rdx
	movl	$514, %r8d                      # imm = 0x202
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%rbx, %r13
	leaq	2304(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	3368(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$13, %edx
	leaq	10368(%rsp), %r15
	movq	%r15, %rdi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r14
	movq	%r14, %rsi
	movq	%rbx, %rcx
	movl	$1, %r8d
	leaq	3200(%rsp), %r9
	callq	small87
	movl	%eax, %ebx
	andl	%r12d, %ebx
	leaq	4264(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$14, %edx
	movq	%r15, %rdi
	movq	%r14, %rsi
	movq	%r13, %rcx
	movl	$2, %r8d
	leaq	4096(%rsp), %r9
	callq	small87
	movl	%eax, %r15d
	andl	%ebx, %r15d
	vmovd	56(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %r15d
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	1952(%r12), %rdi
	leaq	4064(%r14), %rsi
	leaq	19456(%rsp), %r8
	leaq	generate87.tail.122(%rip), %rbx
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	leaq	10368(%rsp), %rcx
	leaq	20416(%rsp), %r9
	callq	baskingspot_fastpq_dsa_key_row87_avx512@PLT
	movl	$100663302, %esi                # imm = 0x6000006
	movq	%r13, %rdi
	leaq	24512(%rsp), %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	1496(%r12), %rdx
	movq	%r12, %rbx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r13, %r14
	leaq	2640(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$49, %edx
	movl	$5, %ecx
	movl	$3, %r9d
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %r13
	movq	%r13, %rdi
	vmovd	16(%rsp), %xmm15
	vmovd	%xmm15, %r12d
	movl	%r12d, %esi
	movq	%r14, %r8
	callq	entries87
	movl	%eax, 64(%rsp)                  # 4-byte Spill
	leaq	1904(%rbx), %rdx
	movl	$514, %r8d                      # imm = 0x202
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	2304(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	movq	$2, (%rsp)
	movl	$54, %edx
	movl	$2, %ecx
	movl	$1, %r9d
	movq	%r13, %rdi
	movl	%r12d, %esi
	movq	%r14, %r8
	movq	%r14, %r13
	callq	entries87
	movl	%eax, %r12d
	vmovd	64(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %r12d
	andl	%r15d, %r12d
	leaq	2272(%rbx), %rdi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	4480(%r14), %rsi
	leaq	19776(%rsp), %r8
	vmovq	104(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	leaq	10368(%rsp), %rcx
	leaq	20416(%rsp), %r9
	callq	baskingspot_fastpq_dsa_key_row87_avx512@PLT
	vmovq	2584(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 112(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 120(%rsp)
	vmovups	%ymm0, 216(%rsp)
	vmovups	%ymm0, 152(%rsp)
	vmovups	%ymm0, 184(%rsp)
	movb	$31, 120(%rsp)
	movb	$-128, 247(%rsp)
	addq	$2176, %rbx                     # imm = 0x880
	movq	%rbx, %rdx
	movl	$3, %ecx
	movq	%r13, %rdi
	leaq	2304(%rsp), %r15
	movq	%r15, %rsi
	vzeroupper
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	leaq	112(%rsp), %rdx
	movl	$1, %ecx
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	vmovaps	2304(%rsp), %ymm0
	vmovaps	2336(%rsp), %ymm1
	vmovups	%ymm1, 96(%r14)
	movq	%r14, %rbx
	vmovups	%ymm0, 64(%r14)
	movl	$896, %esi                      # imm = 0x380
	movq	%r15, %rdi
	vzeroupper
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	3200(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	4096(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$896, %esi                      # imm = 0x380
	leaq	7680(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$896, %esi                      # imm = 0x380
	leaq	8576(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$2048, %esi                     # imm = 0x800
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$14272, %esi                    # imm = 0x37C0
	leaq	10368(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	testl	%r12d, %r12d
	jne	.LBB72_2
# %bb.1:
	movl	$4896, %edx                     # imm = 0x1320
	movq	%rbx, %rdi
	xorl	%esi, %esi
	callq	baskingspot_fastpq_memset@PLT
	#APP
	#NO_APP
.LBB72_2:
	movl	%r12d, %eax
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end72:
	.size	generate87, .Lfunc_end72-generate87
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa87_keygen_prepared_avx512 # -- Begin function baskingspot_fastpq_mldsa87_keygen_prepared_avx512
	.globl	baskingspot_fastpq_mldsa87_keygen_prepared_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa87_keygen_prepared_avx512,@function
baskingspot_fastpq_mldsa87_keygen_prepared_avx512: # @baskingspot_fastpq_mldsa87_keygen_prepared_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$960, %rsp                      # imm = 0x3C0
	.cfi_offset %rbx, -24
	movq	%rsi, %rbx
	leaq	128(%rsi), %rcx
	movq	%rsp, %rsi
	movl	$1, %r8d
	callq	generate87
	testl	%eax, %eax
	je	.LBB73_1
# %bb.2:
	movq	%rsp, %rsi
	movq	%rbx, %rdi
	callq	keep87
	movl	%eax, %ebx
	jmp	.LBB73_3
.LBB73_1:
	xorl	%ebx, %ebx
.LBB73_3:
	movq	%rsp, %rdi
	movl	$4928, %esi                     # imm = 0x1340
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	%ebx, %eax
	leaq	-8(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end73:
	.size	baskingspot_fastpq_mldsa87_keygen_prepared_avx512, .Lfunc_end73-baskingspot_fastpq_mldsa87_keygen_prepared_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function keep87
	.type	keep87,@function
keep87:                                 # @keep87
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$128, %rsp
	.cfi_offset %rbx, -48
	.cfi_offset %r12, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %r15
	movq	%rdi, %r14
	addq	$57984, %rdi                    # imm = 0xE280
	movq	%rsp, %rbx
	movq	%rbx, %rdx
	callq	open87
	movl	%eax, %r12d
	leaq	70464(%r14), %rdi
	leaq	1568(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	72064(%r14), %rdi
	leaq	1984(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	73664(%r14), %rdi
	leaq	2400(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	75264(%r14), %rdi
	leaq	2816(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	76864(%r14), %rdi
	leaq	3232(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	78464(%r14), %rdi
	leaq	3648(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	80064(%r14), %rdi
	leaq	4064(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	81664(%r14), %rdi
	leaq	4480(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	leaq	32(%r14), %rdi
	leaq	32(%r15), %rsi
	movl	$32, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovups	64(%r15), %ymm0
	vmovups	96(%r15), %ymm1
	vmovups	%ymm1, 96(%r14)
	vmovups	%ymm0, 64(%r14)
	movl	$4096, %esi                     # imm = 0x1000
	movq	%rbx, %rdi
	vzeroupper
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	%r12d, %eax
	leaq	-32(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end74:
	.size	keep87, .Lfunc_end74-keep87
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa87_prepare_sk_avx512 # -- Begin function baskingspot_fastpq_mldsa87_prepare_sk_avx512
	.globl	baskingspot_fastpq_mldsa87_prepare_sk_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa87_prepare_sk_avx512,@function
baskingspot_fastpq_mldsa87_prepare_sk_avx512: # @baskingspot_fastpq_mldsa87_prepare_sk_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%rbx
	pushq	%rax
	.cfi_offset %rbx, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %rbx
	movq	%rdi, %r14
	addq	$128, %rdi
	callq	expand87
	movl	%eax, %r15d
	movq	%r14, %rdi
	movq	%rbx, %rsi
	callq	keep87
	andl	%r15d, %eax
	addq	$8, %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end75:
	.size	baskingspot_fastpq_mldsa87_prepare_sk_avx512, .Lfunc_end75-baskingspot_fastpq_mldsa87_prepare_sk_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function expand87
	.type	expand87,@function
expand87:                               # @expand87
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$2112, %rsp                     # imm = 0x840
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %r15
	movq	%rdi, %rbx
	leaq	expand87.tail(%rip), %rcx
	leaq	64(%rsp), %r14
	movl	$4278190335, %esi               # imm = 0xFF0000FF
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2112(%rsp), %rsi
	leaq	zeros(%rip), %r13
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r13, %rdx
	movq	%r13, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$8, %ecx
	movq	%rbx, %rdi
	movl	$1, %esi
	xorl	%edx, %edx
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %r12d
	leaq	expand87.tail.123(%rip), %rcx
	movl	$4278190335, %esi               # imm = 0xFF0000FF
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	2112(%rsp), %rsi
	movq	%r13, %rdx
	movq	%r13, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$8, %edx
	movl	$8, %ecx
	movq	%rbx, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %r13d
	andl	%r12d, %r13d
	leaq	expand87.tail.124(%rip), %rcx
	movl	$4278190335, %esi               # imm = 0xFF0000FF
	movq	%r14, %rdi
	movq	%r15, %rdx
	movq	%r15, %r12
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	2112(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$16, %edx
	movl	$8, %ecx
	movq	%rbx, %rdi
	movq	%rbx, %r15
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 60(%rsp)                  # 4-byte Spill
	leaq	expand87.tail.125(%rip), %rcx
	movl	$4278190335, %esi               # imm = 0xFF0000FF
	movq	%r14, %rdi
	movq	%r12, %rbx
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	2112(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$24, %edx
	movl	$8, %ecx
	movq	%r15, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %r12d
	vmovd	60(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %r12d
	andl	%r13d, %r12d
	leaq	expand87.tail.126(%rip), %rcx
	movl	$4278190335, %esi               # imm = 0xFF0000FF
	movq	%r14, %rdi
	movq	%rbx, %rdx
	movq	%rbx, %r13
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	2112(%rsp), %rsi
	movq	%rsi, %rbx
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$32, %edx
	movl	$8, %ecx
	movq	%r15, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 60(%rsp)                  # 4-byte Spill
	leaq	expand87.tail.127(%rip), %rcx
	movl	$4278190335, %esi               # imm = 0xFF0000FF
	movq	%r14, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%rbx, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$40, %edx
	movl	$8, %ecx
	movq	%r15, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %ebx
	vmovd	60(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %ebx
	leaq	expand87.tail.128(%rip), %rcx
	movl	$4278190335, %esi               # imm = 0xFF0000FF
	movq	%r14, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	2112(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$48, %edx
	movl	$8, %ecx
	movq	%r15, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	andl	%ebx, %eax
	andl	%r12d, %eax
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end76:
	.size	expand87, .Lfunc_end76-expand87
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa87_sign_avx512 # -- Begin function baskingspot_fastpq_mldsa87_sign_avx512
	.globl	baskingspot_fastpq_mldsa87_sign_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa87_sign_avx512,@function
baskingspot_fastpq_mldsa87_sign_avx512: # @baskingspot_fastpq_mldsa87_sign_avx512
	.cfi_startproc
# %bb.0:
	cmpq	$255, %r9
	ja	.LBB77_2
# %bb.1:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %r11
	pushq	%r11
	pushq	$0
	callq	sign87
	addq	$16, %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.LBB77_2:
	.cfi_restore %rbp
	xorl	%eax, %eax
	retq
.Lfunc_end77:
	.size	baskingspot_fastpq_mldsa87_sign_avx512, .Lfunc_end77-baskingspot_fastpq_mldsa87_sign_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function sign87
	.type	sign87,@function
sign87:                                 # @sign87
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$64, %rsp
	movq	$0, (%rsp)
	movq	%rsp, %r11
	subq	$143360, %r11                   # imm = 0x23000
.LBB78_1:                               # =>This Inner Loop Header: Depth=1
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LBB78_1
# %bb.2:
	subq	$1856, %rsp                     # imm = 0x740
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%r9, 24(%rsp)                   # 8-byte Spill
	movq	%r8, 88(%rsp)                   # 8-byte Spill
	movq	%rcx, 80(%rsp)                  # 8-byte Spill
	movq	%rdx, 96(%rsp)                  # 8-byte Spill
	movq	%rsi, %r13
	movq	%rdi, 104(%rsp)                 # 8-byte Spill
	vmovq	24(%rbp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	61696(%rsp), %rdx
	leaq	74880(%rsp), %rdi
	callq	open87
	movl	%eax, 60(%rsp)                  # 4-byte Spill
	leaq	32(%r13), %rsi
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%xmm0, 74768(%rsp)
	movq	$0, 74784(%rsp)
	movq	$5, 74800(%rsp)
	movq	$1, 74808(%rsp)
	movq	$1, 74816(%rsp)
	leaq	71680(%rsp), %rdi
	movl	$32, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	71712(%rsp), %rdi
	movl	$32, %edx
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movabsq	$-9223372036854775777, %rax     # imm = 0x800000000000001F
	movq	%rax, 71808(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 74368(%rsp)
	vmovaps	%ymm0, 74400(%rsp)
	movq	$0, 74432(%rsp)
	movb	$31, 74368(%rsp)
	movb	$-128, 74439(%rsp)
	leaq	64(%r13), %rax
	movq	%rax, 72(%rsp)                  # 8-byte Spill
	leaq	sign87.tail(%rip), %rcx
	leaq	320(%rsp), %r12
	movl	$4278190335, %esi               # imm = 0xFF0000FF
	movq	%r12, %rdi
	movq	%r13, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2368(%rsp), %r14
	leaq	zeros(%rip), %rbx
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r14, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	leaq	87360(%rsp), %r15
	movl	$8, %ecx
	movq	%r15, %rdi
	movl	$1, %esi
	xorl	%edx, %edx
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 56(%rsp)                  # 4-byte Spill
	leaq	sign87.tail.129(%rip), %rcx
	movl	$4278190335, %esi               # imm = 0xFF0000FF
	movq	%r12, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r14, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$8, %edx
	movl	$8, %ecx
	movq	%r15, %rdi
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 52(%rsp)                  # 4-byte Spill
	leaq	sign87.tail.130(%rip), %rcx
	movl	$4278190335, %esi               # imm = 0xFF0000FF
	movq	%r12, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r14, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$16, %edx
	movl	$8, %ecx
	movq	%r15, %rdi
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 48(%rsp)                  # 4-byte Spill
	leaq	sign87.tail.131(%rip), %rcx
	movl	$4278190335, %esi               # imm = 0xFF0000FF
	movq	%r12, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r14, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$24, %edx
	movl	$8, %ecx
	movq	%r15, %rdi
	movq	%r15, %r14
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 44(%rsp)                  # 4-byte Spill
	leaq	sign87.tail.132(%rip), %rcx
	movl	$4278190335, %esi               # imm = 0xFF0000FF
	movq	%r12, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	leaq	2368(%rsp), %r15
	movq	%r15, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$32, %edx
	movl	$8, %ecx
	movq	%r14, %rdi
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 40(%rsp)                  # 4-byte Spill
	leaq	sign87.tail.133(%rip), %rcx
	movl	$4278190335, %esi               # imm = 0xFF0000FF
	movq	%r12, %rdi
	movq	%r13, %rdx
	movq	%r13, 64(%rsp)                  # 8-byte Spill
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r15, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$40, %edx
	movl	$8, %ecx
	movq	%r14, %rdi
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 36(%rsp)                  # 4-byte Spill
	movl	$4278190335, %esi               # imm = 0xFF0000FF
	addq	$-16777217, %rsi                # imm = 0xFEFFFFFF
	leaq	sign87.tail.134(%rip), %rcx
	movq	%r12, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	vmovq	80(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, (%rsp)
	leaq	112(%rsp), %rdi
	vmovq	72(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	xorl	%edx, %edx
	vmovq	88(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %r8
	vmovq	96(%rsp), %xmm15
	vmovq	%xmm15, %r9
	callq	message_state
	vmovq	112(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovq	120(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rax, 320(%rsp)
	movq	%rcx, 384(%rsp)
	vmovq	128(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 448(%rsp)
	vmovq	136(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 512(%rsp)
	vmovq	144(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 576(%rsp)
	vmovq	152(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 640(%rsp)
	vmovq	160(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 704(%rsp)
	vmovq	168(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 768(%rsp)
	vmovq	176(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 832(%rsp)
	vmovq	184(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 896(%rsp)
	vmovq	192(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovq	200(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rax, 960(%rsp)
	movq	%rcx, 1024(%rsp)
	vmovq	208(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1088(%rsp)
	vmovq	216(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1152(%rsp)
	vmovq	224(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1216(%rsp)
	vmovq	232(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1280(%rsp)
	vmovq	240(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1344(%rsp)
	vmovq	248(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1408(%rsp)
	vmovq	256(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1472(%rsp)
	vmovq	264(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovq	272(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rax, 1536(%rsp)
	movq	%rcx, 1600(%rsp)
	vmovq	280(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1664(%rsp)
	vmovq	288(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1728(%rsp)
	vmovq	296(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1792(%rsp)
	vmovq	304(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1856(%rsp)
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r15, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %rax
	testq	%rax, %rax
	cmoveq	%r15, %rax
	vmovups	(%rax), %ymm0
	vmovups	32(%rax), %ymm1
	vmovaps	%ymm1, 71776(%rsp)
	vmovaps	%ymm0, 71744(%rsp)
	leaq	nothing(%rip), %rcx
	movl	$1, %r14d
	movl	$1, %esi
	movq	%r12, %rdi
	movq	%rcx, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2536(%rsp), %r13
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r13, %rsi
	leaq	71680(%rsp), %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	71872(%rsp), %rdi
	movl	$64, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	74776(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovq	74808(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	leaq	-8(%rcx), %rdx
	cmpq	$-10, %rdx
	cmovaeq	%rcx, %r14
	imulq	$3584, %r14, %rcx               # imm = 0xE00
	addq	%rsp, %rcx
	addq	$10432, %rcx                    # imm = 0x28C0
	movq	%rcx, 74824(%rsp)
	addq	$2, %r14
	movq	%r14, 74808(%rsp)
	vmovq	74816(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	cmpq	%rdx, %r14
	cmovbeq	%rdx, %r14
	movq	%r14, 74816(%rsp)
	movq	%rcx, 74568(%rsp,%rax,8)
	movl	$896, %ecx                      # imm = 0x380
	vmovq	74824(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 74576(%rsp,%rax,8)
	movl	$1792, %ecx                     # imm = 0x700
	vmovq	74824(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 74584(%rsp,%rax,8)
	movl	$2688, %ecx                     # imm = 0xA80
	vmovq	74824(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 74592(%rsp,%rax,8)
	movl	$3584, %ecx                     # imm = 0xE00
	vmovq	74824(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 74600(%rsp,%rax,8)
	movl	$4480, %ecx                     # imm = 0x1180
	vmovq	74824(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 74608(%rsp,%rax,8)
	movl	$5376, %ecx                     # imm = 0x1500
	vmovq	74824(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 74616(%rsp,%rax,8)
	addq	$7, %rax
	movq	%rax, 74776(%rsp)
	movq	$7, 74784(%rsp)
	leaq	2704(%rsp), %rsi
	movl	$771, %r8d                      # imm = 0x303
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$48, %edx
	movl	$7, %ecx
	movl	$1, %r9d
	leaq	87360(%rsp), %rdi
	movl	$1, %esi
	movq	%r12, %r8
	callq	entries87
	movl	%eax, 24(%rsp)                  # 4-byte Spill
	leaq	sign87.tail.136(%rip), %rcx
	movl	$16777217, %esi                 # imm = 0x1000001
	movq	%r12, %rdi
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %r13
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	sign87.tail.137(%rip), %rcx
	movl	$16646398, %esi                 # imm = 0xFE00FE
	movq	%r12, %rdi
	leaq	71872(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r15, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	vmovq	74824(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	3264(%rsp), %rsi
	movl	$136, %edx
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	136(%rbx), %rdi
	leaq	3432(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	272(%rbx), %rdi
	leaq	3600(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	408(%rbx), %rdi
	leaq	3768(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$544, %rbx                      # imm = 0x220
	leaq	3936(%rsp), %rsi
	movl	$136, %edx
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	74824(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	896(%rbx), %rdi
	leaq	4160(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1032(%rbx), %rdi
	leaq	4328(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1168(%rbx), %rdi
	leaq	4496(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1304(%rbx), %rdi
	leaq	4664(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$1440, %rbx                     # imm = 0x5A0
	leaq	4832(%rsp), %rsi
	movl	$136, %edx
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	74824(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	1792(%rbx), %rdi
	leaq	5056(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1928(%rbx), %rdi
	leaq	5224(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2064(%rbx), %rdi
	leaq	5392(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2200(%rbx), %rdi
	leaq	5560(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$2336, %rbx                     # imm = 0x920
	leaq	5728(%rsp), %rsi
	movl	$136, %edx
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	74824(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	2688(%rbx), %rdi
	leaq	5952(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2824(%rbx), %rdi
	leaq	6120(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2960(%rbx), %rdi
	leaq	6288(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3096(%rbx), %rdi
	leaq	6456(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$3232, %rbx                     # imm = 0xCA0
	leaq	6624(%rsp), %rsi
	movl	$136, %edx
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	74824(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	3584(%rbx), %rdi
	leaq	6848(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3720(%rbx), %rdi
	leaq	7016(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3856(%rbx), %rdi
	leaq	7184(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3992(%rbx), %rdi
	leaq	7352(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$4128, %rbx                     # imm = 0x1020
	leaq	7520(%rsp), %rsi
	movl	$136, %edx
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	74824(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	4480(%rbx), %rdi
	leaq	7744(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	4616(%rbx), %rdi
	leaq	7912(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	4752(%rbx), %rdi
	leaq	8080(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	4888(%rbx), %rdi
	leaq	8248(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$5024, %rbx                     # imm = 0x13A0
	leaq	8416(%rsp), %rsi
	movl	$136, %edx
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	74824(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	5376(%r14), %rdi
	leaq	8640(%rsp), %rbx
	movl	$136, %edx
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	5512(%r14), %rdi
	leaq	8808(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	5648(%r14), %rdi
	leaq	8976(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	5784(%r14), %rdi
	leaq	9144(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$5920, %r14                     # imm = 0x1720
	leaq	9312(%rsp), %rsi
	movl	$136, %edx
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovd	56(%rsp), %xmm15
	vmovd	%xmm15, %eax
	vmovd	60(%rsp), %xmm15
	vmovd	%xmm15, %r10d
	andl	%r10d, %eax
	vmovd	48(%rsp), %xmm15
	vmovd	%xmm15, %ecx
	vmovd	52(%rsp), %xmm15
	vmovd	%xmm15, %r10d
	andl	%r10d, %ecx
	andl	%eax, %ecx
	vmovd	40(%rsp), %xmm15
	vmovd	%xmm15, %r15d
	vmovd	44(%rsp), %xmm15
	vmovd	%xmm15, %r10d
	andl	%r10d, %r15d
	vmovd	36(%rsp), %xmm15
	vmovd	%xmm15, %r10d
	andl	%r10d, %r15d
	andl	%ecx, %r15d
	movq	$0, (%rsp)
	movl	$55, %edx
	movl	$1, %ecx
	leaq	87360(%rsp), %r14
	movq	%r14, %rdi
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries87
	vmovd	24(%rsp), %xmm15
	vmovd	%xmm15, %ecx
	andl	%eax, %ecx
	andl	%r15d, %ecx
	movl	%ecx, %r15d
	movl	$896, %esi                      # imm = 0x380
	leaq	2368(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$896, %esi                      # imm = 0x380
	leaq	3264(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$896, %esi                      # imm = 0x380
	leaq	4160(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$896, %esi                      # imm = 0x380
	leaq	5056(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$896, %esi                      # imm = 0x380
	leaq	5952(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$896, %esi                      # imm = 0x380
	leaq	6848(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$896, %esi                      # imm = 0x380
	leaq	7744(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$896, %esi                      # imm = 0x380
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$2048, %esi                     # imm = 0x800
	movq	%r12, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	vmovaps	71744(%rsp), %ymm0
	vmovaps	71776(%rsp), %ymm1
	vmovaps	%ymm0, 70336(%rsp)
	vmovaps	%ymm1, 70368(%rsp)
	leaq	60096(%rsp), %r9
	addq	$1568, %r13                     # imm = 0x620
	movq	%r13, (%rsp)
	leaq	10432(%rsp), %rsi
	vmovq	104(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	movl	%r15d, %edx
	movq	%r14, %rcx
	leaq	74880(%rsp), %r14
	movq	%r14, %r8
	vzeroupper
	callq	finish87
	movl	%eax, %ebx
	movl	$12480, %esi                    # imm = 0x30C0
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	%ebx, %eax
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end78:
	.size	sign87, .Lfunc_end78-sign87
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa87_sign_mu_avx512 # -- Begin function baskingspot_fastpq_mldsa87_sign_mu_avx512
	.globl	baskingspot_fastpq_mldsa87_sign_mu_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa87_sign_mu_avx512,@function
baskingspot_fastpq_mldsa87_sign_mu_avx512: # @baskingspot_fastpq_mldsa87_sign_mu_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	movq	%rcx, %rax
	movq	%rdx, %r10
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	pushq	%rax
	pushq	%r10
	callq	sign87
	addq	$16, %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end79:
	.size	baskingspot_fastpq_mldsa87_sign_mu_avx512, .Lfunc_end79-baskingspot_fastpq_mldsa87_sign_mu_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa87_sign_prepared_mu_avx512 # -- Begin function baskingspot_fastpq_mldsa87_sign_prepared_mu_avx512
	.globl	baskingspot_fastpq_mldsa87_sign_prepared_mu_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa87_sign_prepared_mu_avx512,@function
baskingspot_fastpq_mldsa87_sign_prepared_mu_avx512: # @baskingspot_fastpq_mldsa87_sign_prepared_mu_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$64, %rsp
	movq	$0, (%rsp)
	movq	%rsp, %r11
	subq	$61440, %r11                    # imm = 0xF000
.LBB80_1:                               # =>This Inner Loop Header: Depth=1
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LBB80_1
# %bb.2:
	subq	$3072, %rsp                     # imm = 0xC00
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rcx, %r13
	movq	%rdx, %r12
	movq	%rsi, %rbx
	movq	%rdi, %r14
	addq	$32, %rsi
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%xmm0, 64400(%rsp)
	movq	$0, 64416(%rsp)
	movq	$5, 64432(%rsp)
	movq	$1, 64440(%rsp)
	movq	$1, 64448(%rsp)
	leaq	61312(%rsp), %r15
	movl	$32, %edx
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	61344(%rsp), %rdi
	movl	$32, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movabsq	$-9223372036854775777, %rax     # imm = 0x800000000000001F
	movq	%rax, 61440(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 64000(%rsp)
	vmovaps	%ymm0, 64032(%rsp)
	movq	$0, 64064(%rsp)
	movb	$31, 64000(%rsp)
	movb	$-128, 64071(%rsp)
	vmovups	(%r12), %ymm0
	vmovups	32(%r12), %ymm1
	vmovaps	%ymm0, 61376(%rsp)
	vmovaps	%ymm1, 61408(%rsp)
	vmovups	(%r12), %ymm0
	vmovups	32(%r12), %ymm1
	vmovaps	%ymm0, 59968(%rsp)
	vmovaps	%ymm1, 60000(%rsp)
	leaq	32320(%rsp), %r12
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r12, %rdi
	movq	%rcx, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	64(%rsp), %r13
	movl	$1, %ecx
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	leaq	61504(%rsp), %rdi
	movl	$64, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	128(%rbx), %rcx
	leaq	57984(%rbx), %r8
	addq	$70464, %rbx                    # imm = 0x11340
	movq	$0, (%rsp)
	movq	%r14, %rdi
	movq	%r13, %rsi
	movl	$1, %edx
	movq	%rbx, %r9
	callq	finish87
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end80:
	.size	baskingspot_fastpq_mldsa87_sign_prepared_mu_avx512, .Lfunc_end80-baskingspot_fastpq_mldsa87_sign_prepared_mu_avx512
	.cfi_endproc
                                        # -- End function
	.section	.rodata.cst32,"aM",@progbits,32
	.p2align	5, 0x0                          # -- Begin function finish87
.LCPI81_0:
	.quad	2                               # 0x2
	.quad	3                               # 0x3
	.zero	8
	.zero	8
.LCPI81_2:
	.quad	4                               # 0x4
	.quad	5                               # 0x5
	.quad	6                               # 0x6
	.quad	7                               # 0x7
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0
.LCPI81_1:
	.quad	2031616                         # 0x1f0000
	.section	.rodata.cst16,"aM",@progbits,16
	.p2align	4, 0x0
.LCPI81_3:
	.quad	7                               # 0x7
	.quad	-7                              # 0xfffffffffffffff9
	.text
	.p2align	4
	.type	finish87,@function
finish87:                               # @finish87
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$384, %rsp                      # imm = 0x180
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%r8, 176(%rsp)                  # 8-byte Spill
	movq	%rsi, %rbx
	testl	%edx, %edx
	je	.LBB81_1
# %bb.2:
	movq	%r9, 104(%rsp)                  # 8-byte Spill
	movq	%rdi, 96(%rsp)                  # 8-byte Spill
	leaq	32256(%rbx), %r13
	vpbroadcastq	.LCPI81_1(%rip), %ymm0  # ymm0 = [2031616,2031616,2031616,2031616]
	vmovdqa	%ymm0, 288(%rsp)                # 32-byte Spill
	leaq	7232(%rcx), %rax
	movq	%rax, 160(%rsp)                 # 8-byte Spill
	leaq	14464(%rcx), %rax
	movq	%rax, 152(%rsp)                 # 8-byte Spill
	leaq	21696(%rcx), %rax
	movq	%rax, 144(%rsp)                 # 8-byte Spill
	leaq	28928(%rcx), %rax
	movq	%rax, 136(%rsp)                 # 8-byte Spill
	leaq	36160(%rcx), %rax
	movq	%rax, 128(%rsp)                 # 8-byte Spill
	leaq	43392(%rcx), %rax
	movq	%rax, 120(%rsp)                 # 8-byte Spill
	movq	%rcx, 168(%rsp)                 # 8-byte Spill
	leaq	50624(%rcx), %rax
	movq	%rax, 112(%rsp)                 # 8-byte Spill
	vmovq	64352(%rbx), %xmm15
	vmovq	%xmm15, %r12
	xorl	%r15d, %r15d
	leaq	zeros(%rip), %r14
	jmp	.LBB81_3
	.p2align	4
.LBB81_33:                              #   in Loop: Header=BB81_3 Depth=1
	addq	$1, %r15
	cmpq	$1024, %r15                     # imm = 0x400
	je	.LBB81_35
.LBB81_3:                               # =>This Loop Header: Depth=1
                                        #     Child Loop BB81_6 Depth 2
                                        #     Child Loop BB81_27 Depth 2
	movq	%r15, 184(%rsp)                 # 8-byte Spill
	cmpq	$6, %r12
	leaq	51264(%rbx), %r15
	ja	.LBB81_10
# %bb.4:                                #   in Loop: Header=BB81_3 Depth=1
	vmovq	64368(%rbx), %xmm15
	vmovq	%xmm15, %rax
	cmpq	$4, %rax
	ja	.LBB81_6
# %bb.5:                                #   in Loop: Header=BB81_3 Depth=1
	movq	%rax, %rcx
	shlq	$7, %rcx
	leaq	(%rcx,%rax,8), %rsi
	vmovq	64392(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rsi
	movl	$773, %r8d                      # imm = 0x305
	subq	%rax, %r8
	movl	$136, %r9d
	movq	%r13, %rdi
	movq	%r14, %rdx
	movq	%r14, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	vmovq	64344(%rbx), %xmm15
	vmovq	%xmm15, %r12
	movq	%r12, 64352(%rbx)
	movq	$5, 64368(%rbx)
	cmpq	$6, %r12
	jbe	.LBB81_6
	.p2align	4
.LBB81_10:                              #   in Loop: Header=BB81_3 Depth=1
	vmovq	64136(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	34304(%rbx), %r12
	movq	%r12, %rdi
	movq	%r15, %rdx
	vzeroupper
	callq	baskingspot_fastpq_dsa_mask_ntt19_avx512@PLT
	vmovq	64144(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	35328(%rbx), %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt19_avx512@PLT
	vmovq	64152(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	36352(%rbx), %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt19_avx512@PLT
	vmovq	64160(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	37376(%rbx), %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt19_avx512@PLT
	vmovq	64168(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	38400(%rbx), %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt19_avx512@PLT
	vmovq	64176(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	39424(%rbx), %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt19_avx512@PLT
	vmovq	64184(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	40448(%rbx), %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt19_avx512@PLT
	leaq	59968(%rbx), %rdi
	leaq	41472(%rbx), %rsi
	vmovq	168(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r12, %rcx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_commit_row87_avx512@PLT
	leaq	60096(%rbx), %rdi
	leaq	42496(%rbx), %rsi
	vmovq	160(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r12, %rcx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_commit_row87_avx512@PLT
	leaq	60224(%rbx), %rdi
	leaq	43520(%rbx), %rsi
	vmovq	152(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r12, %rcx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_commit_row87_avx512@PLT
	leaq	60352(%rbx), %rdi
	leaq	44544(%rbx), %rsi
	vmovq	144(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r12, %rcx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_commit_row87_avx512@PLT
	leaq	60480(%rbx), %rdi
	leaq	45568(%rbx), %rsi
	vmovq	136(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r12, %rcx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_commit_row87_avx512@PLT
	leaq	60608(%rbx), %rdi
	leaq	46592(%rbx), %rsi
	vmovq	128(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r12, %rcx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_commit_row87_avx512@PLT
	leaq	60736(%rbx), %rdi
	leaq	47616(%rbx), %rsi
	vmovq	120(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r12, %rcx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_commit_row87_avx512@PLT
	leaq	60864(%rbx), %rdi
	leaq	48640(%rbx), %rsi
	vmovq	112(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r12, %rcx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_commit_row87_avx512@PLT
	vpxor	%xmm0, %xmm0, %xmm0
	leaq	60993(%rbx), %rax
	vmovdqu	%ymm0, 96(%rax)
	vmovdqu	%ymm0, 64(%rax)
	vmovdqu	%ymm0, 32(%rax)
	vmovdqu	%ymm0, (%rax)
	movq	$0, 126(%rax)
	movb	$31, 60992(%rbx)
	movb	$-128, 61127(%rbx)
	movl	$1, %esi
	movq	%r13, %rdi
	movq	%r15, %r14
	leaq	nothing(%rip), %r15
	movq	%r15, %rdx
	movq	%r15, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$9, %edx
	movq	%rbx, %rdi
	leaq	59904(%rbx), %rsi
	callq	ride87
	movl	$64, %edx
	leaq	63872(%rbx), %r12
	movq	%r12, %rdi
	movq	%rax, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$1, %esi
	movq	%r13, %rdi
	movq	%r15, %rdx
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$1, %edx
	movq	%rbx, %rdi
	movq	%r12, %rsi
	callq	ride87
	movl	$0, 60(%rsp)                    # 4-byte Folded Spill
	movl	$60, %r8d
	leaq	64008(%rbx), %r12
	movq	%r12, %rdi
	movq	%rax, %rsi
	movq	%r13, %rdx
	xorl	%ecx, %ecx
	callq	challenge
	testl	%eax, %eax
	je	.LBB81_35
# %bb.11:                               #   in Loop: Header=BB81_3 Depth=1
	leaq	63360(%rbx), %rdi
	movq	%r12, %rsi
	movq	%rdi, %r12
	vmovq	176(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	callq	baskingspot_fastpq_dsa_aim87_avx512@PLT
	leaq	64136(%rbx), %rax
	vmovq	(%rax), %xmm15
	vmovq	%xmm15, %rsi
	leaq	55360(%rbx), %rdi
	movq	%r12, %rdx
	xorl	%ecx, %ecx
	movq	%r14, %r8
	callq	baskingspot_fastpq_dsa_z_87_avx512@PLT
	testq	%rax, %rax
	jne	.LBB81_31
# %bb.12:                               #   in Loop: Header=BB81_3 Depth=1
	movq	%r14, %r15
	vmovq	64144(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$832, %ecx                      # imm = 0x340
	leaq	56000(%rbx), %rdi
	movq	%r12, %rdx
	movq	%r14, %r8
	callq	baskingspot_fastpq_dsa_z_87_avx512@PLT
	testq	%rax, %rax
	jne	.LBB81_31
# %bb.13:                               #   in Loop: Header=BB81_3 Depth=1
	vmovq	64152(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$1664, %ecx                     # imm = 0x680
	leaq	56640(%rbx), %rdi
	movq	%r12, %rdx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_z_87_avx512@PLT
	testq	%rax, %rax
	jne	.LBB81_31
# %bb.14:                               #   in Loop: Header=BB81_3 Depth=1
	vmovq	64160(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$2496, %ecx                     # imm = 0x9C0
	leaq	57280(%rbx), %rdi
	movq	%r12, %rdx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_z_87_avx512@PLT
	testq	%rax, %rax
	jne	.LBB81_31
# %bb.15:                               #   in Loop: Header=BB81_3 Depth=1
	vmovq	64168(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$3328, %ecx                     # imm = 0xD00
	leaq	57920(%rbx), %rdi
	movq	%r12, %rdx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_z_87_avx512@PLT
	testq	%rax, %rax
	jne	.LBB81_31
# %bb.16:                               #   in Loop: Header=BB81_3 Depth=1
	vmovq	64176(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$4160, %ecx                     # imm = 0x1040
	leaq	58560(%rbx), %rdi
	movq	%r12, %rdx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_z_87_avx512@PLT
	testq	%rax, %rax
	jne	.LBB81_31
# %bb.17:                               #   in Loop: Header=BB81_3 Depth=1
	vmovq	64184(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$4992, %ecx                     # imm = 0x1380
	leaq	59200(%rbx), %rdi
	movq	%r12, %rdx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_z_87_avx512@PLT
	testq	%rax, %rax
	jne	.LBB81_31
# %bb.18:                               #   in Loop: Header=BB81_3 Depth=1
	movl	$5824, %edx                     # imm = 0x16C0
	leaq	41472(%rbx), %rdi
	movq	%r12, %rsi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_dsa_r0_87_avx512@PLT
	testq	%rax, %rax
	jne	.LBB81_31
# %bb.19:                               #   in Loop: Header=BB81_3 Depth=1
	movl	$6656, %edx                     # imm = 0x1A00
	leaq	42496(%rbx), %rdi
	movq	%r12, %rsi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_dsa_r0_87_avx512@PLT
	testq	%rax, %rax
	jne	.LBB81_31
# %bb.20:                               #   in Loop: Header=BB81_3 Depth=1
	movl	$7488, %edx                     # imm = 0x1D40
	leaq	43520(%rbx), %rdi
	movq	%r12, %rsi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_dsa_r0_87_avx512@PLT
	testq	%rax, %rax
	jne	.LBB81_31
# %bb.21:                               #   in Loop: Header=BB81_3 Depth=1
	movl	$8320, %edx                     # imm = 0x2080
	leaq	44544(%rbx), %rdi
	movq	%r12, %rsi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_dsa_r0_87_avx512@PLT
	testq	%rax, %rax
	jne	.LBB81_31
# %bb.22:                               #   in Loop: Header=BB81_3 Depth=1
	movl	$9152, %edx                     # imm = 0x23C0
	leaq	45568(%rbx), %rdi
	movq	%r12, %rsi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_dsa_r0_87_avx512@PLT
	testq	%rax, %rax
	jne	.LBB81_31
# %bb.23:                               #   in Loop: Header=BB81_3 Depth=1
	movl	$9984, %edx                     # imm = 0x2700
	leaq	46592(%rbx), %rdi
	movq	%r12, %rsi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_dsa_r0_87_avx512@PLT
	testq	%rax, %rax
	jne	.LBB81_31
# %bb.24:                               #   in Loop: Header=BB81_3 Depth=1
	movl	$10816, %edx                    # imm = 0x2A40
	leaq	47616(%rbx), %rdi
	movq	%r12, %rsi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_dsa_r0_87_avx512@PLT
	testq	%rax, %rax
	jne	.LBB81_31
# %bb.25:                               #   in Loop: Header=BB81_3 Depth=1
	movl	$11648, %edx                    # imm = 0x2D80
	leaq	48640(%rbx), %rdi
	movq	%r12, %rsi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_dsa_r0_87_avx512@PLT
	testq	%rax, %rax
	jne	.LBB81_31
# %bb.26:                               #   in Loop: Header=BB81_3 Depth=1
	leaq	61760(%rbx), %rdi
	leaq	64008(%rbx), %rsi
	vmovq	104(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r15, %rcx
	callq	baskingspot_fastpq_dsa_hint_c87_avx512@PLT
	movq	$0, 64360(%rbx)
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %r14
	movq	%r14, 64(%rsp)                  # 8-byte Spill
	leaq	61504(%rbx), %rsi
	leaq	41472(%rbx), %r14
	leaq	59968(%rbx), %r13
	xorl	%r12d, %r12d
	jmp	.LBB81_27
	.p2align	4
.LBB81_8:                               #   in Loop: Header=BB81_6 Depth=2
	vmovq	64344(%rbx), %xmm15
	vmovq	%xmm15, %rax
	vmovq	64336(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rax
	leal	1(%rax), %ecx
	vmovd	%ecx, %xmm0
	vmovq	%rax, %xmm1
	vpbroadcastq	%xmm1, %ymm1
	vpunpcklqdq	%xmm0, %xmm1, %xmm0     # xmm0 = xmm1[0],xmm0[0]
	vpaddq	.LCPI81_0(%rip), %xmm1, %xmm2
	vinserti128	$1, %xmm2, %ymm0, %ymm0
	vpxor	%xmm2, %xmm2, %xmm2
	vpblendw	$17, %ymm0, %ymm2, %ymm0        # ymm0 = ymm0[0],ymm2[1,2,3],ymm0[4],ymm2[5,6,7],ymm0[8],ymm2[9,10,11],ymm0[12],ymm2[13,14,15]
	vmovdqa	288(%rsp), %ymm3                # 32-byte Reload
	vpor	%ymm3, %ymm0, %ymm0
	vmovdqa	%ymm0, 192(%rsp)
	vpaddq	.LCPI81_2(%rip), %ymm1, %ymm0
	vpblendw	$17, %ymm0, %ymm2, %ymm0        # ymm0 = ymm0[0],ymm2[1,2,3],ymm0[4],ymm2[5,6,7],ymm0[8],ymm2[9,10,11],ymm0[12],ymm2[13,14,15]
	vpor	%ymm3, %ymm0, %ymm0
	vmovdqa	%ymm0, 224(%rsp)
	movl	$983055, %esi                   # imm = 0xF000F
	movq	%r13, %rdi
	leaq	61440(%rbx), %rdx
	leaq	192(%rsp), %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	vmovq	64344(%rbx), %xmm15
	vmovq	%xmm15, %rax
	vmovq	64376(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	leaq	-9(%rcx), %rdx
	cmpq	$-10, %rdx
	movl	$1, %edx
	cmovbq	%rdx, %rcx
	imulq	$3584, %rcx, %rdx               # imm = 0xE00
	addq	%rbx, %rdx
	movq	%rdx, 64392(%rbx)
	addq	$1, %rcx
	movq	%rcx, 64376(%rbx)
	vmovq	64384(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	cmpq	%rsi, %rcx
	cmovbeq	%rsi, %rcx
	movq	%rcx, 64384(%rbx)
	movq	%rdx, 64136(%rbx,%rax,8)
	vmovq	64392(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$896, %edx                      # imm = 0x380
	addq	%rdx, %rcx
	movq	%rcx, 64144(%rbx,%rax,8)
	vmovq	64392(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$1792, %edx                     # imm = 0x700
	addq	%rdx, %rcx
	movq	%rcx, 64152(%rbx,%rax,8)
	vmovq	64392(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$2688, %edx                     # imm = 0xA80
	addq	%rdx, %rcx
	movq	%rcx, 64160(%rbx,%rax,8)
	addq	$4, %rax
	movq	%rax, 64344(%rbx)
	vmovq	64392(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$773, %r8d                      # imm = 0x305
	movl	$136, %r9d
	movq	%r13, %rdi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
.LBB81_9:                               #   in Loop: Header=BB81_6 Depth=2
	vmovq	64344(%rbx), %xmm15
	vmovq	%xmm15, %r12
	movq	%r12, 64352(%rbx)
	cmpq	$7, %r12
	jae	.LBB81_10
.LBB81_6:                               #   Parent Loop BB81_3 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	cmpq	$2, %r12
	ja	.LBB81_8
# %bb.7:                                #   in Loop: Header=BB81_6 Depth=2
	vmovq	64344(%rbx), %xmm15
	vmovq	%xmm15, %rax
	vmovq	64336(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rax
	leal	1(%rax), %ecx
	vmovd	%ecx, %xmm0
	vmovq	%rax, %xmm1
	vpbroadcastq	%xmm1, %ymm1
	vpunpcklqdq	%xmm0, %xmm1, %xmm0     # xmm0 = xmm1[0],xmm0[0]
	vpaddq	.LCPI81_0(%rip), %xmm1, %xmm2
	vinserti128	$1, %xmm2, %ymm0, %ymm0
	vpxor	%xmm2, %xmm2, %xmm2
	vpblendw	$17, %ymm0, %ymm2, %ymm0        # ymm0 = ymm0[0],ymm2[1,2,3],ymm0[4],ymm2[5,6,7],ymm0[8],ymm2[9,10,11],ymm0[12],ymm2[13,14,15]
	vmovdqa	288(%rsp), %ymm3                # 32-byte Reload
	vpor	%ymm3, %ymm0, %ymm0
	vmovdqa	%ymm0, 192(%rsp)
	vpaddq	.LCPI81_2(%rip), %ymm1, %ymm0
	vpblendw	$17, %ymm0, %ymm2, %ymm0        # ymm0 = ymm0[0],ymm2[1,2,3],ymm0[4],ymm2[5,6,7],ymm0[8],ymm2[9,10,11],ymm0[12],ymm2[13,14,15]
	vpor	%ymm3, %ymm0, %ymm0
	vmovdqa	%ymm0, 224(%rsp)
	movl	$16711935, %esi                 # imm = 0xFF00FF
	movq	%r13, %rdi
	leaq	61440(%rbx), %rdx
	leaq	192(%rsp), %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	vmovq	64344(%rbx), %xmm15
	vmovq	%xmm15, %rax
	vmovq	64376(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	leaq	-8(%rcx), %rdx
	cmpq	$-10, %rdx
	movl	$1, %edx
	cmovbq	%rdx, %rcx
	imulq	$3584, %rcx, %rdx               # imm = 0xE00
	addq	%rbx, %rdx
	movq	%rdx, 64392(%rbx)
	addq	$2, %rcx
	movq	%rcx, 64376(%rbx)
	vmovq	64384(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	cmpq	%rsi, %rcx
	cmovbeq	%rsi, %rcx
	movq	%rcx, 64384(%rbx)
	movq	%rdx, 64136(%rbx,%rax,8)
	vmovq	64392(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$896, %edx                      # imm = 0x380
	addq	%rdx, %rcx
	movq	%rcx, 64144(%rbx,%rax,8)
	vmovq	64392(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$1792, %edx                     # imm = 0x700
	addq	%rdx, %rcx
	movq	%rcx, 64152(%rbx,%rax,8)
	vmovq	64392(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$2688, %edx                     # imm = 0xA80
	addq	%rdx, %rcx
	movq	%rcx, 64160(%rbx,%rax,8)
	vmovq	64392(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$3584, %edx                     # imm = 0xE00
	addq	%rdx, %rcx
	movq	%rcx, 64168(%rbx,%rax,8)
	vmovq	64392(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$4480, %edx                     # imm = 0x1180
	addq	%rdx, %rcx
	movq	%rcx, 64176(%rbx,%rax,8)
	vmovq	64392(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$5376, %edx                     # imm = 0x1500
	addq	%rdx, %rcx
	movq	%rcx, 64184(%rbx,%rax,8)
	vmovq	64392(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$6272, %edx                     # imm = 0x1880
	addq	%rdx, %rcx
	movq	%rcx, 64192(%rbx,%rax,8)
	addq	$8, %rax
	movq	%rax, 64344(%rbx)
	vmovq	64392(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$773, %r8d                      # imm = 0x305
	movl	$136, %r9d
	movq	%r13, %rdi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	jmp	.LBB81_9
.LBB81_29:                              #   in Loop: Header=BB81_27 Depth=2
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %rax
	testq	%rax, %rax
	movl	$0, %ecx
	cmoveq	%r12, %rcx
	movq	%r14, %rdi
	movq	%r14, 72(%rsp)                  # 8-byte Spill
	vmovq	88(%rsp), %xmm15
	vmovq	%xmm15, %r14
	movq	%r14, %rsi
	vmovq	80(%rsp), %xmm15
	vmovq	%xmm15, %r13
	movq	%r13, %rdx
	leaq	61760(%rbx), %r8
	movq	%r15, %r9
	callq	baskingspot_fastpq_dsa_hint87_avx512@PLT
	vmovq	64360(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rax
	movq	%rax, 64360(%rbx)
	addq	$1600, %r12                     # imm = 0x640
	subq	$-128, %r13
	addq	$1024, %r14                     # imm = 0x400
	vmovq	72(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	addq	$32, %rsi
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %r11
	addq	$416, %r11
	movq	%r11, 64(%rsp)
                                        # imm = 0x1A0
	cmpq	$12800, %r12                    # imm = 0x3200
	je	.LBB81_30
.LBB81_27:                              #   Parent Loop BB81_3 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	movq	%r13, 80(%rsp)                  # 8-byte Spill
	movq	%r14, 88(%rsp)                  # 8-byte Spill
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %r11
	cmpq	$0, %r11
	movq	%rsi, %r14
	je	.LBB81_29
# %bb.28:                               #   in Loop: Header=BB81_27 Depth=2
	leaq	49664(%rbx), %rdi
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512@PLT
	jmp	.LBB81_29
.LBB81_30:                              #   in Loop: Header=BB81_3 Depth=1
	cmpq	$76, %rax
	jb	.LBB81_34
	.p2align	4
.LBB81_31:                              #   in Loop: Header=BB81_3 Depth=1
	vmovq	64344(%rbx), %xmm15
	vmovq	%xmm15, %rax
	vmovdqa	.LCPI81_3(%rip), %xmm0          # xmm0 = [7,18446744073709551609]
	vpaddq	64336(%rbx), %xmm0, %xmm0
	vmovdqa	%xmm0, 64336(%rbx)
	vmovq	64352(%rbx), %xmm15
	vmovq	%xmm15, %r12
	addq	$-7, %r12
	movq	%r12, 64352(%rbx)
	cmpq	$7, %rax
	vmovq	184(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	32256(%rbx), %r13
	leaq	zeros(%rip), %r14
	je	.LBB81_33
# %bb.32:                               #   in Loop: Header=BB81_3 Depth=1
	leaq	-56(,%rax,8), %rdx
	leaq	64136(%rbx), %rdi
	leaq	64192(%rbx), %rsi
	callq	baskingspot_fastpq_memmove@PLT
	jmp	.LBB81_33
.LBB81_1:
	movl	$0, 60(%rsp)                    # 4-byte Folded Spill
.LBB81_35:
	vmovq	64384(%rbx), %xmm15
	vmovq	%xmm15, %r11
	imulq	$3584, %r11, %rsi
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	addq	$32256, %rbx                    # imm = 0x7E00
	movl	$32192, %esi                    # imm = 0x7DC0
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	vmovd	60(%rsp), %xmm15
	vmovd	%xmm15, %eax
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.LBB81_34:
	.cfi_def_cfa %rbp, 16
	leaq	63872(%rbx), %rax
	vmovups	(%rax), %ymm0
	vmovups	32(%rax), %ymm1
	vmovq	96(%rsp), %xmm15
	vmovq	%xmm15, %r14
	vmovups	%ymm1, 32(%r14)
	vmovups	%ymm0, (%r14)
	leaq	64(%r14), %rdi
	movl	$4480, %edx                     # imm = 0x1180
	leaq	55360(%rbx), %rsi
	vzeroupper
	callq	baskingspot_fastpq_memcpy@PLT
	addq	$4544, %r14                     # imm = 0x11C0
	movl	$8, %edx
	movl	$75, %ecx
	movq	%r14, %rdi
	leaq	61504(%rbx), %rsi
	callq	pack_hints
	movl	$1, 60(%rsp)                    # 4-byte Folded Spill
	jmp	.LBB81_35
.Lfunc_end81:
	.size	finish87, .Lfunc_end81-finish87
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa87_sign_prepared_avx512 # -- Begin function baskingspot_fastpq_mldsa87_sign_prepared_avx512
	.globl	baskingspot_fastpq_mldsa87_sign_prepared_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa87_sign_prepared_avx512,@function
baskingspot_fastpq_mldsa87_sign_prepared_avx512: # @baskingspot_fastpq_mldsa87_sign_prepared_avx512
	.cfi_startproc
# %bb.0:
	cmpq	$256, %r9                       # imm = 0x100
	jb	.LBB82_2
# %bb.1:
	xorl	%eax, %eax
	retq
.LBB82_2:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$64, %rsp
	movq	$0, (%rsp)
	movq	%rsp, %r11
	subq	$61440, %r11                    # imm = 0xF000
.LBB82_3:                               # =>This Inner Loop Header: Depth=1
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LBB82_3
# %bb.4:
	subq	$3136, %rsp                     # imm = 0xC40
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %rax
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %r12
	leaq	64(%rsi), %rdx
	movq	%rcx, (%rsp)
	leaq	128(%rsp), %r13
	movq	%rdi, %r14
	movq	%r13, %rdi
	movq	%rsi, %rbx
	movq	%rdx, %rsi
	xorl	%edx, %edx
	movq	%r8, %rcx
	movq	%r9, %r8
	movq	%rax, %r9
	callq	message_state
	leaq	nothing(%rip), %r15
	movl	$1, %edx
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_keccak_one136_avx512@PLT
	leaq	64(%rsp), %rdi
	movl	$64, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	32(%rbx), %rsi
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%xmm0, 64464(%rsp)
	movq	$0, 64480(%rsp)
	movq	$5, 64496(%rsp)
	movq	$1, 64504(%rsp)
	movq	$1, 64512(%rsp)
	leaq	61376(%rsp), %r13
	movl	$32, %edx
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	61408(%rsp), %rdi
	movl	$32, %edx
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movabsq	$-9223372036854775777, %rax     # imm = 0x800000000000001F
	movq	%rax, 61504(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 64064(%rsp)
	vmovaps	%ymm0, 64096(%rsp)
	movq	$0, 64128(%rsp)
	movb	$31, 64064(%rsp)
	movb	$-128, 64135(%rsp)
	vmovups	64(%rsp), %ymm0
	vmovups	96(%rsp), %ymm1
	vmovaps	%ymm0, 61440(%rsp)
	vmovaps	%ymm1, 61472(%rsp)
	vmovaps	%ymm0, 60032(%rsp)
	vmovaps	%ymm1, 60064(%rsp)
	leaq	32384(%rsp), %r12
	movl	$1, %esi
	movq	%r12, %rdi
	movq	%r15, %rdx
	movq	%r15, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	128(%rsp), %r15
	movl	$1, %ecx
	movq	%r12, %rdi
	movq	%r15, %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	leaq	61568(%rsp), %rdi
	movl	$64, %edx
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	128(%rbx), %rcx
	leaq	57984(%rbx), %r8
	addq	$70464, %rbx                    # imm = 0x11340
	movq	$0, (%rsp)
	movq	%r14, %rdi
	movq	%r15, %rsi
	movl	$1, %edx
	movq	%rbx, %r9
	callq	finish87
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	.cfi_restore %rbx
	.cfi_restore %r12
	.cfi_restore %r13
	.cfi_restore %r14
	.cfi_restore %r15
	.cfi_restore %rbp
	retq
.Lfunc_end82:
	.size	baskingspot_fastpq_mldsa87_sign_prepared_avx512, .Lfunc_end82-baskingspot_fastpq_mldsa87_sign_prepared_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa87_verify_avx512 # -- Begin function baskingspot_fastpq_mldsa87_verify_avx512
	.globl	baskingspot_fastpq_mldsa87_verify_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa87_verify_avx512,@function
baskingspot_fastpq_mldsa87_verify_avx512: # @baskingspot_fastpq_mldsa87_verify_avx512
	.cfi_startproc
# %bb.0:
	cmpq	$255, %r9
	ja	.LBB83_2
# %bb.1:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	subq	$16, %rsp
	movq	$0, (%rsp)
	callq	verify87
	addq	$16, %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.LBB83_2:
	.cfi_restore %rbp
	xorl	%eax, %eax
	retq
.Lfunc_end83:
	.size	baskingspot_fastpq_mldsa87_verify_avx512, .Lfunc_end83-baskingspot_fastpq_mldsa87_verify_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function verify87
	.type	verify87,@function
verify87:                               # @verify87
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$64, %rsp
	movq	$0, (%rsp)
	movq	%rsp, %r11
	subq	$45056, %r11                    # imm = 0xB000
.LBB84_1:                               # =>This Inner Loop Header: Depth=1
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LBB84_1
# %bb.2:
	subq	$3968, %rsp                     # imm = 0xF80
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%r9, %rbx
	movq	%r8, %r12
	movq	%rcx, 88(%rsp)                  # 8-byte Spill
	movq	%rdx, %r14
	movq	%rsi, %r13
	movq	%rdi, %r15
	leaq	10624(%rsp), %rdi
	callq	read87
	testl	%eax, %eax
	je	.LBB84_3
# %bb.4:
	movq	%r13, 80(%rsp)                  # 8-byte Spill
	movq	%r12, 56(%rsp)                  # 8-byte Spill
	movq	%r14, 64(%rsp)                  # 8-byte Spill
	movq	%rbx, 72(%rsp)                  # 8-byte Spill
	movq	2584(%r15), %rax
	movq	%rax, 304(%rsp)
	vpxor	%xmm0, %xmm0, %xmm0
	vmovdqu	%ymm0, 312(%rsp)
	vmovdqu	%ymm0, 408(%rsp)
	vmovdqu	%ymm0, 344(%rsp)
	vmovdqu	%ymm0, 376(%rsp)
	movb	$31, 312(%rsp)
	movb	$-128, 439(%rsp)
	leaq	verify87.tail(%rip), %rcx
	leaq	512(%rsp), %rbx
	movl	$4261413118, %esi               # imm = 0xFE0000FE
	movq	%rbx, %rdi
	movq	%r15, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%rbx, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2560(%rsp), %r13
	leaq	zeros(%rip), %r14
	movl	$517, %r8d                      # imm = 0x205
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movq	%r15, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	leaq	27328(%rsp), %r12
	movl	$7, %ecx
	movl	$1, %r9d
	movq	%r12, %rdi
	xorl	%esi, %esi
	xorl	%edx, %edx
	movq	%rbx, %r8
	callq	entries87
	movl	%eax, 52(%rsp)                  # 4-byte Spill
	leaq	verify87.tail.138(%rip), %rcx
	movl	$4261413118, %esi               # imm = 0xFE0000FE
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	680(%r15), %rdx
	movl	$517, %r8d                      # imm = 0x205
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$7, %edx
	movl	$7, %ecx
	movl	$1, %r9d
	movq	%r12, %rdi
	xorl	%esi, %esi
	movq	%rbx, %r8
	callq	entries87
	movl	%eax, 48(%rsp)                  # 4-byte Spill
	leaq	verify87.tail.139(%rip), %rcx
	movl	$2113929342, %esi               # imm = 0x7E00007E
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movq	26944(%rsp), %rax
	movq	26952(%rsp), %rcx
	movq	%rax, 568(%rsp)
	movq	%rcx, 632(%rsp)
	movq	26960(%rsp), %rax
	movq	%rax, 696(%rsp)
	movq	26968(%rsp), %rax
	movq	%rax, 760(%rsp)
	movq	26976(%rsp), %rax
	movq	%rax, 824(%rsp)
	movq	26984(%rsp), %rax
	movq	%rax, 888(%rsp)
	movq	26992(%rsp), %rax
	movq	%rax, 952(%rsp)
	movq	27000(%rsp), %rax
	movq	%rax, 1016(%rsp)
	movq	27008(%rsp), %rax
	movq	%rax, 1080(%rsp)
	movq	27016(%rsp), %rax
	movq	%rax, 1144(%rsp)
	movq	27024(%rsp), %rax
	movq	27032(%rsp), %rcx
	movq	%rax, 1208(%rsp)
	movq	%rcx, 1272(%rsp)
	movq	27040(%rsp), %rax
	movq	%rax, 1336(%rsp)
	movq	27048(%rsp), %rax
	movq	%rax, 1400(%rsp)
	movq	27056(%rsp), %rax
	movq	%rax, 1464(%rsp)
	movq	27064(%rsp), %rax
	movq	%rax, 1528(%rsp)
	movq	27072(%rsp), %rax
	movq	%rax, 1592(%rsp)
	movq	27080(%rsp), %rax
	movq	%rax, 1656(%rsp)
	movq	27088(%rsp), %rax
	movq	%rax, 1720(%rsp)
	movq	27096(%rsp), %rax
	movq	27104(%rsp), %rcx
	movq	%rax, 1784(%rsp)
	movq	%rcx, 1848(%rsp)
	movq	27112(%rsp), %rax
	movq	%rax, 1912(%rsp)
	movq	27120(%rsp), %rax
	movq	%rax, 1976(%rsp)
	movq	27128(%rsp), %rax
	movq	%rax, 2040(%rsp)
	movq	27136(%rsp), %rax
	movq	%rax, 2104(%rsp)
	leaq	1360(%r15), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	27144(%rsp), %r14
	leaq	8832(%rsp), %rsi
	movl	$60, %r8d
	movq	%r14, %rdi
	movq	%rbx, %rdx
	movl	$7, %ecx
	callq	challenge
	xorl	%ecx, %ecx
	testl	%eax, %eax
	je	.LBB84_9
# %bb.5:
	leaq	19392(%rsp), %rdx
	leaq	32(%r15), %r13
	leaq	26688(%rsp), %r8
	vpxor	%xmm0, %xmm0, %xmm0
	vmovdqa	%ymm0, 26912(%rsp)
	vmovdqa	%ymm0, 26880(%rsp)
	vmovdqa	%ymm0, 26848(%rsp)
	vmovdqa	%ymm0, 26816(%rsp)
	vmovdqa	%ymm0, 26784(%rsp)
	vmovdqa	%ymm0, 26752(%rsp)
	vmovdqa	%ymm0, 26720(%rsp)
	vmovdqa	%ymm0, 26688(%rsp)
	movl	$8261, %eax                     # imm = 0x2045
	.p2align	4
.LBB84_6:                               # =>This Inner Loop Header: Depth=1
	movzwl	10622(%rsp,%rax,2), %ecx
	cmpl	$257, %ecx                      # imm = 0x101
	movl	$0, %esi
	adcb	$-1, %sil
	orb	$1, %sil
	negl	%ecx
	movzbl	%cl, %ecx
	movb	%sil, 26688(%rsp,%rcx)
	movzwl	10624(%rsp,%rax,2), %ecx
	cmpl	$257, %ecx                      # imm = 0x101
	movl	$0, %esi
	adcb	$-1, %sil
	orb	$1, %sil
	negl	%ecx
	movzbl	%cl, %ecx
	movb	%sil, 26688(%rsp,%rcx)
	addq	$2, %rax
	cmpq	$8321, %rax                     # imm = 0x2081
	jne	.LBB84_6
# %bb.7:
	leaq	17792(%rsp), %rdi
	leaq	20992(%rsp), %rcx
	movq	%r14, %rsi
	vzeroupper
	callq	baskingspot_fastpq_dsa_verify_c87_avx512@PLT
	leaq	10624(%rsp), %rbx
	leaq	27328(%rsp), %r12
	movq	%rbx, %rdi
	xorl	%esi, %esi
	movq	%r12, %rdx
	movq	%r13, %rcx
	callq	row_of_w187
	leaq	34560(%rsp), %rdx
	movl	$1, %esi
	movq	%rbx, %rdi
	movq	%r13, %rcx
	callq	row_of_w187
	leaq	2728(%rsp), %rsi
	leaq	1496(%r15), %rdx
	leaq	zeros(%rip), %r13
	leaq	512(%rsp), %r14
	movl	$516, %r8d                      # imm = 0x204
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r13, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$14, %edx
	movl	$6, %ecx
	movl	$1, %r9d
	movq	%r12, %rdi
	xorl	%esi, %esi
	movq	%r14, %r8
	callq	entries87
	movl	%eax, 44(%rsp)                  # 4-byte Spill
	leaq	verify87.tail.141(%rip), %rcx
	movl	$4261413118, %esi               # imm = 0xFE0000FE
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	2040(%r15), %rdx
	movl	$516, %r8d                      # imm = 0x204
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	2560(%rsp), %rsi
	movq	%r13, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	3232(%rsp), %rsi
	leaq	304(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r13, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$20, %edx
	movl	$7, %ecx
	movl	$1, %r9d
	movq	%r12, %rdi
	movq	%r12, %r13
	xorl	%esi, %esi
	movq	%r14, %r8
	callq	entries87
	movl	%eax, 40(%rsp)                  # 4-byte Spill
	vmovaps	3232(%rsp), %ymm0
	vmovaps	3264(%rsp), %ymm1
	vmovaps	%ymm0, 448(%rsp)
	vmovaps	%ymm1, 480(%rsp)
	leaq	41792(%rsp), %rdx
	movl	$2, %esi
	movq	%rbx, %rdi
	leaq	32(%r15), %rcx
	vzeroupper
	callq	row_of_w187
	movl	$4261413118, %eax               # imm = 0xFE0000FE
	leaq	16777217(%rax), %r12
	leaq	verify87.tail.142(%rip), %rcx
	movq	%r14, %rdi
	movq	%r12, %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	2560(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$27, %edx
	movl	$8, %ecx
	movq	%r13, %rdi
	xorl	%esi, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	leaq	32(%r15), %rcx
	movl	%eax, 32(%rsp)                  # 4-byte Spill
	movl	$3, %esi
	movq	%rbx, %rdi
	movq	%r13, %rdx
	movq	%rcx, %r13
	callq	row_of_w187
	movl	$4, %esi
	movq	%rbx, %rdi
	leaq	34560(%rsp), %rdx
	movq	%r13, %rcx
	callq	row_of_w187
	leaq	verify87.tail.143(%rip), %rcx
	movq	%r14, %rdi
	movq	%r12, %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	2560(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	movq	%rcx, %r12
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$35, %edx
	movl	$8, %ecx
	leaq	27328(%rsp), %rdi
	xorl	%esi, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 36(%rsp)                  # 4-byte Spill
	movl	$5, %esi
	movq	%rbx, %rdi
	leaq	41792(%rsp), %rdx
	movq	%r13, %rcx
	callq	row_of_w187
	leaq	verify87.tail.144(%rip), %rcx
	movl	$4261413118, %esi               # imm = 0xFE0000FE
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movq	88(%rsp), %rax                  # 8-byte Reload
	movq	%rax, (%rsp)
	leaq	96(%rsp), %rdi
	leaq	448(%rsp), %rsi
	xorl	%edx, %edx
	movq	56(%rsp), %rcx                  # 8-byte Reload
	movq	72(%rsp), %r8                   # 8-byte Reload
	movq	64(%rsp), %r9                   # 8-byte Reload
	callq	message_state
	movq	96(%rsp), %rax
	movq	104(%rsp), %rcx
	movq	%rax, 512(%rsp)
	movq	%rcx, 576(%rsp)
	movq	112(%rsp), %rax
	movq	%rax, 640(%rsp)
	movq	120(%rsp), %rax
	movq	%rax, 704(%rsp)
	movq	128(%rsp), %rax
	movq	%rax, 768(%rsp)
	movq	136(%rsp), %rax
	movq	%rax, 832(%rsp)
	movq	144(%rsp), %rax
	movq	%rax, 896(%rsp)
	movq	152(%rsp), %rax
	movq	%rax, 960(%rsp)
	movq	160(%rsp), %rax
	movq	%rax, 1024(%rsp)
	movq	168(%rsp), %rax
	movq	%rax, 1088(%rsp)
	movq	176(%rsp), %rax
	movq	184(%rsp), %rcx
	movq	%rax, 1152(%rsp)
	movq	%rcx, 1216(%rsp)
	movq	192(%rsp), %rax
	movq	%rax, 1280(%rsp)
	movq	200(%rsp), %rax
	movq	%rax, 1344(%rsp)
	movq	208(%rsp), %rax
	movq	%rax, 1408(%rsp)
	movq	216(%rsp), %rax
	movq	%rax, 1472(%rsp)
	movq	224(%rsp), %rax
	movq	%rax, 1536(%rsp)
	movq	232(%rsp), %rax
	movq	%rax, 1600(%rsp)
	movq	240(%rsp), %rax
	movq	%rax, 1664(%rsp)
	movq	248(%rsp), %rax
	movq	256(%rsp), %rcx
	movq	%rax, 1728(%rsp)
	movq	%rcx, 1792(%rsp)
	movq	264(%rsp), %rax
	movq	%rax, 1856(%rsp)
	movq	272(%rsp), %rax
	movq	%rax, 1920(%rsp)
	movq	280(%rsp), %rax
	movq	%rax, 1984(%rsp)
	movq	288(%rsp), %rax
	movq	%rax, 2048(%rsp)
	movl	48(%rsp), %eax                  # 4-byte Reload
	andl	52(%rsp), %eax                  # 4-byte Folded Reload
	andl	44(%rsp), %eax                  # 4-byte Folded Reload
	movl	32(%rsp), %r13d                 # 4-byte Reload
	andl	40(%rsp), %r13d                 # 4-byte Folded Reload
	andl	%eax, %r13d
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	2560(%rsp), %rbx
	movq	%rbx, %rsi
	movq	%r12, %rdx
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	16(%rbp), %rax
	testq	%rax, %rax
	cmoveq	%rbx, %rax
	vmovdqu	(%rax), %ymm0
	vmovdqu	32(%rax), %ymm1
	vmovdqa	%ymm1, 25120(%rsp)
	vmovdqa	%ymm0, 25088(%rsp)
	movl	$770, %r8d                      # imm = 0x302
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	2728(%rsp), %rsi
	movq	%r12, %rdx
	movq	%r12, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r14, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	3064(%rsp), %rsi
	movl	$514, %r8d                      # imm = 0x202
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	25088(%rsp), %rdx
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$43, %edx
	movl	$7, %ecx
	movl	$1, %r9d
	leaq	27328(%rsp), %rbx
	movq	%rbx, %rdi
	xorl	%esi, %esi
	movq	%r14, %r8
	callq	entries87
	movl	%eax, %r12d
	andl	36(%rsp), %r12d                 # 4-byte Folded Reload
	andl	%r13d, %r12d
	movl	$6, %esi
	leaq	10624(%rsp), %rdi
	movq	%rbx, %rdx
	leaq	32(%r15), %r13
	movq	%r13, %rcx
	callq	row_of_w187
	leaq	verify87.tail.146(%rip), %rcx
	movl	$2113929342, %esi               # imm = 0x7E00007E
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	leaq	25360(%rsp), %rdx
	movl	$517, %r8d                      # imm = 0x205
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	2560(%rsp), %r15
	movq	%r15, %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run8_avx512@PLT
	movq	$0, (%rsp)
	movl	$50, %edx
	movl	$6, %ecx
	movl	$1, %r9d
	movq	%rbx, %rdi
	xorl	%esi, %esi
	movq	%r14, %r8
	callq	entries87
	movl	%eax, %ebx
	movl	$7, %esi
	leaq	10624(%rsp), %rdi
	leaq	34560(%rsp), %rdx
	movq	%r13, %rcx
	callq	row_of_w187
	leaq	26040(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	xorl	%ecx, %ecx
	testl	%ebx, %r12d
	movq	80(%rsp), %rax                  # 8-byte Reload
	je	.LBB84_9
# %bb.8:
	vmovdqa	2592(%rsp), %ymm0
	vpxor	32(%rax), %ymm0, %ymm0
	vmovdqa	2560(%rsp), %ymm1
	vpxor	(%rax), %ymm1, %ymm1
	vpor	%ymm0, %ymm1, %ymm0
	xorl	%ecx, %ecx
	vptest	%ymm0, %ymm0
	sete	%cl
	jmp	.LBB84_9
.LBB84_3:
	xorl	%ecx, %ecx
.LBB84_9:
	movl	%ecx, %eax
	leaq	-40(%rbp), %rsp
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	.cfi_def_cfa %rsp, 8
	vzeroupper
	retq
.Lfunc_end84:
	.size	verify87, .Lfunc_end84-verify87
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa87_verify_mu_avx512 # -- Begin function baskingspot_fastpq_mldsa87_verify_mu_avx512
	.globl	baskingspot_fastpq_mldsa87_verify_mu_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa87_verify_mu_avx512,@function
baskingspot_fastpq_mldsa87_verify_mu_avx512: # @baskingspot_fastpq_mldsa87_verify_mu_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	subq	$16, %rsp
	movq	%rdx, (%rsp)
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	verify87
	addq	$16, %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end85:
	.size	baskingspot_fastpq_mldsa87_verify_mu_avx512, .Lfunc_end85-baskingspot_fastpq_mldsa87_verify_mu_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa87_verify_prepared_avx512 # -- Begin function baskingspot_fastpq_mldsa87_verify_prepared_avx512
	.globl	baskingspot_fastpq_mldsa87_verify_prepared_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa87_verify_prepared_avx512,@function
baskingspot_fastpq_mldsa87_verify_prepared_avx512: # @baskingspot_fastpq_mldsa87_verify_prepared_avx512
	.cfi_startproc
# %bb.0:
	cmpq	$255, %r9
	ja	.LBB86_2
# %bb.1:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	subq	$16, %rsp
	movq	$0, (%rsp)
	callq	verify_kept87
	addq	$16, %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.LBB86_2:
	.cfi_restore %rbp
	xorl	%eax, %eax
	retq
.Lfunc_end86:
	.size	baskingspot_fastpq_mldsa87_verify_prepared_avx512, .Lfunc_end86-baskingspot_fastpq_mldsa87_verify_prepared_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function verify_kept87
	.type	verify_kept87,@function
verify_kept87:                          # @verify_kept87
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	subq	$2624, %rsp                     # imm = 0xA40
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%r9, %r15
	movq	%r8, %rbx
	movq	%rcx, %r12
	movq	%rdx, %r13
	movq	%rdi, %r14
	leaq	10368(%rsp), %rdi
	movq	%rsi, 40(%rsp)                  # 8-byte Spill
	callq	read87
	testl	%eax, %eax
	je	.LBB87_1
# %bb.2:
	movq	26688(%rsp), %rax
	movq	26696(%rsp), %rcx
	movq	%rax, 256(%rsp)
	movq	%rcx, 320(%rsp)
	movq	26704(%rsp), %rax
	movq	%rax, 384(%rsp)
	movq	26712(%rsp), %rax
	movq	%rax, 448(%rsp)
	movq	26720(%rsp), %rax
	movq	%rax, 512(%rsp)
	movq	26728(%rsp), %rax
	movq	%rax, 576(%rsp)
	movq	26736(%rsp), %rax
	movq	%rax, 640(%rsp)
	movq	26744(%rsp), %rax
	movq	%rax, 704(%rsp)
	movq	26752(%rsp), %rax
	movq	%rax, 768(%rsp)
	movq	26760(%rsp), %rax
	movq	%rax, 832(%rsp)
	movq	26768(%rsp), %rax
	movq	26776(%rsp), %rcx
	movq	%rax, 896(%rsp)
	movq	%rcx, 960(%rsp)
	movq	26784(%rsp), %rax
	movq	%rax, 1024(%rsp)
	movq	26792(%rsp), %rax
	movq	%rax, 1088(%rsp)
	movq	26800(%rsp), %rax
	movq	%rax, 1152(%rsp)
	movq	26808(%rsp), %rax
	movq	%rax, 1216(%rsp)
	movq	26816(%rsp), %rax
	movq	%rax, 1280(%rsp)
	movq	26824(%rsp), %rax
	movq	%rax, 1344(%rsp)
	movq	26832(%rsp), %rax
	movq	%rax, 1408(%rsp)
	movq	26840(%rsp), %rax
	movq	26848(%rsp), %rcx
	movq	%rax, 1472(%rsp)
	movq	%rcx, 1536(%rsp)
	movq	26856(%rsp), %rax
	movq	%rax, 1600(%rsp)
	movq	26864(%rsp), %rax
	movq	%rax, 1664(%rsp)
	movq	26872(%rsp), %rax
	movq	%rax, 1728(%rsp)
	movq	26880(%rsp), %rax
	movq	%rax, 1792(%rsp)
	leaq	64(%r14), %rsi
	movq	%r12, (%rsp)
	leaq	48(%rsp), %rdi
	xorl	%r12d, %r12d
	xorl	%edx, %edx
	movq	%rbx, %rcx
	movq	%r15, %r8
	movq	%r13, %r9
	callq	message_state
	movq	48(%rsp), %rax
	movq	56(%rsp), %rcx
	movq	%rax, 264(%rsp)
	movq	%rcx, 328(%rsp)
	movq	64(%rsp), %rax
	movq	%rax, 392(%rsp)
	movq	72(%rsp), %rax
	movq	%rax, 456(%rsp)
	movq	80(%rsp), %rax
	movq	%rax, 520(%rsp)
	movq	88(%rsp), %rax
	movq	%rax, 584(%rsp)
	movq	96(%rsp), %rax
	movq	%rax, 648(%rsp)
	movq	104(%rsp), %rax
	movq	%rax, 712(%rsp)
	movq	112(%rsp), %rax
	movq	%rax, 776(%rsp)
	movq	120(%rsp), %rax
	movq	%rax, 840(%rsp)
	movq	128(%rsp), %rax
	movq	136(%rsp), %rcx
	movq	%rax, 904(%rsp)
	movq	%rcx, 968(%rsp)
	movq	144(%rsp), %rax
	movq	%rax, 1032(%rsp)
	movq	152(%rsp), %rax
	movq	%rax, 1096(%rsp)
	movq	160(%rsp), %rax
	movq	%rax, 1160(%rsp)
	movq	168(%rsp), %rax
	movq	%rax, 1224(%rsp)
	movq	176(%rsp), %rax
	movq	%rax, 1288(%rsp)
	movq	184(%rsp), %rax
	movq	%rax, 1352(%rsp)
	movq	192(%rsp), %rax
	movq	%rax, 1416(%rsp)
	movq	200(%rsp), %rax
	movq	208(%rsp), %rcx
	movq	%rax, 1480(%rsp)
	movq	%rcx, 1544(%rsp)
	movq	216(%rsp), %rax
	movq	%rax, 1608(%rsp)
	movq	224(%rsp), %rax
	movq	%rax, 1672(%rsp)
	movq	232(%rsp), %rax
	movq	%rax, 1736(%rsp)
	movq	240(%rsp), %rax
	movq	%rax, 1800(%rsp)
	leaq	2304(%rsp), %r15
	leaq	zeros(%rip), %rcx
	leaq	256(%rsp), %r13
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r15, %rsi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	leaq	26888(%rsp), %rbx
	movl	$60, %r8d
	movq	%rbx, %rdi
	movq	%r15, %rsi
	movq	%r13, %rdx
	xorl	%ecx, %ecx
	callq	challenge
	testl	%eax, %eax
	je	.LBB87_6
# %bb.3:
	movq	16(%rbp), %r12
	leaq	128(%r14), %r13
	leaq	57984(%r14), %rdx
	leaq	26432(%rsp), %r8
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 26656(%rsp)
	vmovaps	%ymm0, 26624(%rsp)
	vmovaps	%ymm0, 26592(%rsp)
	vmovaps	%ymm0, 26560(%rsp)
	vmovaps	%ymm0, 26528(%rsp)
	vmovaps	%ymm0, 26496(%rsp)
	vmovaps	%ymm0, 26464(%rsp)
	vmovaps	%ymm0, 26432(%rsp)
	movl	$8261, %eax                     # imm = 0x2045
	.p2align	4
.LBB87_4:                               # =>This Inner Loop Header: Depth=1
	movzwl	10366(%rsp,%rax,2), %ecx
	cmpl	$257, %ecx                      # imm = 0x101
	movl	$0, %esi
	adcb	$-1, %sil
	orb	$1, %sil
	negl	%ecx
	movzbl	%cl, %ecx
	movb	%sil, 26432(%rsp,%rcx)
	movzwl	10368(%rsp,%rax,2), %ecx
	cmpl	$257, %ecx                      # imm = 0x101
	movl	$0, %esi
	adcb	$-1, %sil
	orb	$1, %sil
	negl	%ecx
	movzbl	%cl, %ecx
	movb	%sil, 26432(%rsp,%rcx)
	addq	$2, %rax
	cmpq	$8321, %rax                     # imm = 0x2081
	jne	.LBB87_4
# %bb.5:
	leaq	17536(%rsp), %rdi
	leaq	20736(%rsp), %rcx
	movq	%rbx, %rsi
	vzeroupper
	callq	baskingspot_fastpq_dsa_verify_c87_avx512@PLT
	testq	%r12, %r12
	leaq	3200(%rsp), %rax
	cmovneq	%r12, %rax
	vmovups	(%rax), %ymm0
	vmovups	32(%rax), %ymm1
	vmovaps	%ymm1, 24864(%rsp)
	vmovaps	%ymm0, 24832(%rsp)
	leaq	10368(%rsp), %rbx
	movq	%rbx, %rdi
	xorl	%esi, %esi
	movq	%r13, %rdx
	xorl	%ecx, %ecx
	vzeroupper
	callq	row_of_w187
	leaq	7360(%r14), %rdx
	movl	$1, %esi
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	row_of_w187
	leaq	14592(%r14), %rdx
	movl	$2, %esi
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	row_of_w187
	leaq	21824(%r14), %rdx
	movl	$3, %esi
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	row_of_w187
	leaq	29056(%r14), %rdx
	movl	$4, %esi
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	row_of_w187
	leaq	36288(%r14), %rdx
	movl	$5, %esi
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	row_of_w187
	leaq	43520(%r14), %rdx
	movl	$6, %esi
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	row_of_w187
	addq	$50752, %r14                    # imm = 0xC640
	movl	$7, %esi
	movq	%rbx, %rdi
	movq	%r14, %rdx
	xorl	%ecx, %ecx
	callq	row_of_w187
	leaq	nothing(%rip), %rcx
	leaq	256(%rsp), %rbx
	movl	$1, %esi
	movq	%rbx, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512@PLT
	movl	$9, %ecx
	movq	%rbx, %rdi
	movq	%r15, %rsi
	leaq	24832(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
	vmovdqa	2336(%rsp), %ymm0
	movq	40(%rsp), %rax                  # 8-byte Reload
	vpxor	32(%rax), %ymm0, %ymm0
	vmovdqa	2304(%rsp), %ymm1
	vpxor	(%rax), %ymm1, %ymm1
	vpor	%ymm0, %ymm1, %ymm0
	xorl	%r12d, %r12d
	vptest	%ymm0, %ymm0
	sete	%r12b
	jmp	.LBB87_6
.LBB87_1:
	xorl	%r12d, %r12d
.LBB87_6:
	movl	%r12d, %eax
	leaq	-40(%rbp), %rsp
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	.cfi_def_cfa %rsp, 8
	vzeroupper
	retq
.Lfunc_end87:
	.size	verify_kept87, .Lfunc_end87-verify_kept87
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa87_verify_prepared_mu_avx512 # -- Begin function baskingspot_fastpq_mldsa87_verify_prepared_mu_avx512
	.globl	baskingspot_fastpq_mldsa87_verify_prepared_mu_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa87_verify_prepared_mu_avx512,@function
baskingspot_fastpq_mldsa87_verify_prepared_mu_avx512: # @baskingspot_fastpq_mldsa87_verify_prepared_mu_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	subq	$16, %rsp
	movq	%rdx, (%rsp)
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	verify_kept87
	addq	$16, %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end88:
	.size	baskingspot_fastpq_mldsa87_verify_prepared_mu_avx512, .Lfunc_end88-baskingspot_fastpq_mldsa87_verify_prepared_mu_avx512
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa87_prepare_pk_avx512 # -- Begin function baskingspot_fastpq_mldsa87_prepare_pk_avx512
	.globl	baskingspot_fastpq_mldsa87_prepare_pk_avx512
	.p2align	4
	.type	baskingspot_fastpq_mldsa87_prepare_pk_avx512,@function
baskingspot_fastpq_mldsa87_prepare_pk_avx512: # @baskingspot_fastpq_mldsa87_prepare_pk_avx512
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$4032, %rsp                     # imm = 0xFC0
	movq	$0, (%rsp)
	subq	$576, %rsp                      # imm = 0x240
	.cfi_offset %rbx, -48
	.cfi_offset %r12, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %rbx
	movq	%rdi, %r14
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 352(%rsp)
	vmovaps	%ymm0, 320(%rsp)
	vmovaps	%ymm0, 288(%rsp)
	vmovaps	%ymm0, 256(%rsp)
	vmovaps	%ymm0, 224(%rsp)
	vmovaps	%ymm0, 192(%rsp)
	movq	$0, 384(%rsp)
	vmovq	2584(%rsi), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 48(%rsp)
	vmovups	%ymm0, 56(%rsp)
	vmovups	%ymm0, 152(%rsp)
	vmovups	%ymm0, 88(%rsp)
	vmovups	%ymm0, 120(%rsp)
	movb	$31, 56(%rsp)
	movb	$-128, 183(%rsp)
	leaq	192(%rsp), %r12
	movl	$12, %edx
	movq	%r12, %rdi
	vzeroupper
	callq	baskingspot_fastpq_keccak_one136_avx512@PLT
	leaq	1632(%rbx), %r15
	movl	$7, %edx
	movq	%r12, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_keccak_one136_avx512@PLT
	leaq	48(%rsp), %rsi
	movl	$1, %edx
	movq	%r12, %rdi
	callq	baskingspot_fastpq_keccak_one136_avx512@PLT
	leaq	64(%r14), %rdi
	movl	$64, %edx
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	57984(%r14), %rdi
	leaq	32(%rbx), %rsi
	leaq	448(%rsp), %r12
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512@PLT
	leaq	59584(%r14), %rdi
	leaq	352(%rbx), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512@PLT
	leaq	61184(%r14), %rdi
	leaq	672(%rbx), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512@PLT
	leaq	62784(%r14), %rdi
	leaq	992(%rbx), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512@PLT
	leaq	64384(%r14), %rdi
	leaq	1312(%rbx), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512@PLT
	leaq	65984(%r14), %rdi
	movq	%r15, %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512@PLT
	leaq	67584(%r14), %rdi
	leaq	1952(%rbx), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512@PLT
	leaq	69184(%r14), %rdi
	leaq	2272(%rbx), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512@PLT
	subq	$-128, %r14
	movq	%r14, %rdi
	movq	%rbx, %rsi
	callq	expand87
	leaq	-32(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end89:
	.size	baskingspot_fastpq_mldsa87_prepare_pk_avx512, .Lfunc_end89-baskingspot_fastpq_mldsa87_prepare_pk_avx512
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function kem_more
	.type	kem_more,@function
kem_more:                               # @kem_more
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$512, %rsp                      # imm = 0x200
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %r14
	movq	%rdi, %rbx
	movq	%rsp, %r15
	movq	%r15, %rdi
	movq	%rdx, %rsi
	movl	%ecx, %edx
	callq	slot_out
	leaq	nothing(%rip), %r12
	leaq	224(%rsp), %r13
	.p2align	4
.LBB90_1:                               # =>This Inner Loop Header: Depth=1
	movl	$1, %edx
	movq	%r15, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_keccak_one136_avx512@PLT
	movl	$168, %edx
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$1, %edx
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movq	%r14, %rcx
	callq	baskingspot_fastpq_kem_sample_avx512@PLT
	movq	%rax, %r14
	cmpq	$256, %rax                      # imm = 0x100
	jb	.LBB90_1
# %bb.2:
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end90:
	.size	kem_more, .Lfunc_end90-kem_more
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function slot_out
	.type	slot_out,@function
slot_out:                               # @slot_out
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	movslq	%edx, %rax
	cmpl	$2147483456, %edx               # imm = 0x7FFFFF40
	jge	.LBB91_1
# %bb.3:
	leaq	200(%rdi), %rcx
	leaq	(%rsi,%rax,8), %rdx
	leaq	(%rsi,%rax,8), %r8
	addq	$1544, %r8                      # imm = 0x608
	cmpq	%r8, %rdi
	setb	%r8b
	cmpq	%rcx, %rdx
	setb	%cl
	testb	%cl, %r8b
	je	.LBB91_4
.LBB91_1:
	vmovq	(%rsi,%rax,8), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rcx, (%rdi)
	addl	$8, %eax
	movl	$2, %ecx
	.p2align	4
.LBB91_2:                               # =>This Inner Loop Header: Depth=1
	cltq
	vmovq	(%rsi,%rax,8), %xmm15
	vmovq	%xmm15, %rdx
	movq	%rdx, -8(%rdi,%rcx,8)
	leal	8(%rax), %edx
	movslq	%edx, %rdx
	vmovq	(%rsi,%rdx,8), %xmm15
	vmovq	%xmm15, %rdx
	movq	%rdx, (%rdi,%rcx,8)
	addq	$2, %rcx
	addl	$16, %eax
	cmpq	$26, %rcx
	jne	.LBB91_2
# %bb.5:
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.LBB91_4:
	.cfi_def_cfa %rbp, 16
	leal	8(%rax), %ecx
	leal	16(%rax), %edx
	leal	24(%rax), %r8d
	movslq	%ecx, %rcx
	movslq	%edx, %rdx
	movslq	%r8d, %r8
	vmovsd	(%rsi,%rax,8), %xmm0            # xmm0 = mem[0],zero
	vmovsd	(%rsi,%rcx,8), %xmm1            # xmm1 = mem[0],zero
	vmovlhps	%xmm1, %xmm0, %xmm0             # xmm0 = xmm0[0],xmm1[0]
	vmovsd	(%rsi,%r8,8), %xmm1             # xmm1 = mem[0],zero
	vmovsd	(%rsi,%rdx,8), %xmm2            # xmm2 = mem[0],zero
	vmovlhps	%xmm1, %xmm2, %xmm1             # xmm1 = xmm2[0],xmm1[0]
	vmovups	%xmm1, 16(%rdi)
	vmovups	%xmm0, (%rdi)
	leal	32(%rax), %ecx
	leal	40(%rax), %edx
	leal	48(%rax), %r8d
	leal	56(%rax), %r9d
	movslq	%ecx, %rcx
	movslq	%edx, %rdx
	movslq	%r8d, %r8
	movslq	%r9d, %r9
	vmovsd	(%rsi,%rdx,8), %xmm0            # xmm0 = mem[0],zero
	vmovsd	(%rsi,%rcx,8), %xmm1            # xmm1 = mem[0],zero
	vmovlhps	%xmm0, %xmm1, %xmm0             # xmm0 = xmm1[0],xmm0[0]
	vmovsd	(%rsi,%r9,8), %xmm1             # xmm1 = mem[0],zero
	vmovsd	(%rsi,%r8,8), %xmm2             # xmm2 = mem[0],zero
	vmovlhps	%xmm1, %xmm2, %xmm1             # xmm1 = xmm2[0],xmm1[0]
	vmovups	%xmm1, 48(%rdi)
	vmovups	%xmm0, 32(%rdi)
	leal	64(%rax), %ecx
	leal	72(%rax), %edx
	leal	80(%rax), %r8d
	leal	88(%rax), %r9d
	movslq	%ecx, %rcx
	movslq	%edx, %rdx
	movslq	%r8d, %r8
	movslq	%r9d, %r9
	vmovsd	(%rsi,%rdx,8), %xmm0            # xmm0 = mem[0],zero
	vmovsd	(%rsi,%rcx,8), %xmm1            # xmm1 = mem[0],zero
	vmovlhps	%xmm0, %xmm1, %xmm0             # xmm0 = xmm1[0],xmm0[0]
	vmovsd	(%rsi,%r9,8), %xmm1             # xmm1 = mem[0],zero
	vmovsd	(%rsi,%r8,8), %xmm2             # xmm2 = mem[0],zero
	vmovlhps	%xmm1, %xmm2, %xmm1             # xmm1 = xmm2[0],xmm1[0]
	vmovups	%xmm1, 80(%rdi)
	vmovups	%xmm0, 64(%rdi)
	leal	96(%rax), %ecx
	leal	104(%rax), %edx
	leal	112(%rax), %r8d
	leal	120(%rax), %r9d
	movslq	%ecx, %rcx
	movslq	%edx, %rdx
	movslq	%r8d, %r8
	movslq	%r9d, %r9
	vmovsd	(%rsi,%rdx,8), %xmm0            # xmm0 = mem[0],zero
	vmovsd	(%rsi,%rcx,8), %xmm1            # xmm1 = mem[0],zero
	vmovlhps	%xmm0, %xmm1, %xmm0             # xmm0 = xmm1[0],xmm0[0]
	vmovsd	(%rsi,%r9,8), %xmm1             # xmm1 = mem[0],zero
	vmovsd	(%rsi,%r8,8), %xmm2             # xmm2 = mem[0],zero
	vmovlhps	%xmm1, %xmm2, %xmm1             # xmm1 = xmm2[0],xmm1[0]
	vmovups	%xmm1, 112(%rdi)
	vmovups	%xmm0, 96(%rdi)
	leal	128(%rax), %ecx
	leal	136(%rax), %edx
	leal	144(%rax), %r8d
	leal	152(%rax), %r9d
	movslq	%ecx, %rcx
	movslq	%edx, %rdx
	movslq	%r8d, %r8
	movslq	%r9d, %r9
	vmovsd	(%rsi,%rdx,8), %xmm0            # xmm0 = mem[0],zero
	vmovsd	(%rsi,%rcx,8), %xmm1            # xmm1 = mem[0],zero
	vmovlhps	%xmm0, %xmm1, %xmm0             # xmm0 = xmm1[0],xmm0[0]
	vmovsd	(%rsi,%r9,8), %xmm1             # xmm1 = mem[0],zero
	vmovsd	(%rsi,%r8,8), %xmm2             # xmm2 = mem[0],zero
	vmovlhps	%xmm1, %xmm2, %xmm1             # xmm1 = xmm2[0],xmm1[0]
	vmovups	%xmm1, 144(%rdi)
	vmovups	%xmm0, 128(%rdi)
	leal	160(%rax), %ecx
	leal	168(%rax), %edx
	leal	176(%rax), %r8d
	leal	184(%rax), %r9d
	movslq	%ecx, %rcx
	movslq	%edx, %rdx
	movslq	%r8d, %r8
	movslq	%r9d, %r9
	vmovsd	(%rsi,%rdx,8), %xmm0            # xmm0 = mem[0],zero
	vmovsd	(%rsi,%rcx,8), %xmm1            # xmm1 = mem[0],zero
	vmovlhps	%xmm0, %xmm1, %xmm0             # xmm0 = xmm1[0],xmm0[0]
	vmovsd	(%rsi,%r9,8), %xmm1             # xmm1 = mem[0],zero
	vmovsd	(%rsi,%r8,8), %xmm2             # xmm2 = mem[0],zero
	vmovlhps	%xmm1, %xmm2, %xmm1             # xmm1 = xmm2[0],xmm1[0]
	vmovups	%xmm1, 176(%rdi)
	vmovups	%xmm0, 160(%rdi)
	addl	$192, %eax
	cltq
	vmovq	(%rsi,%rax,8), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 192(%rdi)
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end91:
	.size	slot_out, .Lfunc_end91-slot_out
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function small44
	.type	small44,@function
small44:                                # @small44
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$640, %rsp                      # imm = 0x280
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movl	%r8d, %r14d
	movq	%rcx, %rbx
	movq	%rdx, %r12
	movq	%rsi, 56(%rsp)                  # 8-byte Spill
	movq	%rdx, %rax
	subq	$4, %rax
	movl	$4, %ecx
	cmovaeq	%rax, %rcx
	leaq	(%rcx,%rcx,4), %rax
	shlq	$6, %rax
	movq	%rdi, 48(%rsp)                  # 8-byte Spill
	leaq	(%rdi,%rax), %r15
	addq	$4096, %r15                     # imm = 0x1000
	movq	%r15, %rdi
	movq	%r9, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_dsa_eta2_avx512@PLT
	movq	%rax, %r13
	cmpq	$255, %rax
	ja	.LBB92_6
# %bb.1:
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %rsi
	movq	%r15, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_eta2_avx512@PLT
	movq	%rax, %r13
	cmpq	$255, %rax
	ja	.LBB92_6
# %bb.2:
	movq	%r12, 40(%rsp)                  # 8-byte Spill
	leaq	64(%rsp), %r12
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movl	%r14d, %edx
	callq	slot_out
	movl	$2, %ebx
	leaq	320(%rsp), %r14
	.p2align	4
.LBB92_3:                               # =>This Inner Loop Header: Depth=1
	movl	$1, %edx
	movq	%r12, %rdi
	leaq	nothing(%rip), %rsi
	callq	baskingspot_fastpq_keccak_one136_avx512@PLT
	movl	$168, %edx
	movq	%r14, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	%r15, %rdi
	movq	%r14, %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_eta2_avx512@PLT
	movq	%rax, %r13
	cmpl	$2, %ebx
	ja	.LBB92_5
# %bb.4:                                #   in Loop: Header=BB92_3 Depth=1
	addl	$1, %ebx
	cmpq	$256, %r13                      # imm = 0x100
	jb	.LBB92_3
.LBB92_5:
	leaq	64(%rsp), %rdi
	movl	$512, %esi                      # imm = 0x200
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r12
.LBB92_6:
	leaq	(%r12,%r12,2), %rax
	shlq	$5, %rax
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	leaq	(%rcx,%rax), %rdi
	addq	$128, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_dsa_pack_eta2_avx512@PLT
	cmpq	$3, %r12
	ja	.LBB92_8
# %bb.7:
	shlq	$10, %r12
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	addq	%rdx, %r12
	addq	$5696, %rdx                     # imm = 0x1640
	movq	%r12, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_dsa_ntt_small_avx512@PLT
.LBB92_8:
	xorl	%eax, %eax
	cmpq	$256, %r13                      # imm = 0x100
	sete	%al
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end92:
	.size	small44, .Lfunc_end92-small44
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function entries44
	.type	entries44,@function
entries44:                              # @entries44
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$640, %rsp                      # imm = 0x280
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r13
	movl	%esi, 20(%rsp)                  # 4-byte Spill
	movq	%rdi, 48(%rsp)                  # 8-byte Spill
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %rax
	addq	%rdx, %rcx
	movq	%rcx, 56(%rsp)                  # 8-byte Spill
	imulq	$168, %rax, %rcx
	movq	%rcx, 40(%rsp)                  # 8-byte Spill
	movl	$5, %ecx
	subq	%rax, %rcx
	movq	%rcx, 32(%rsp)                  # 8-byte Spill
	imulq	$896, %r9, %rax                 # imm = 0x380
	movq	%r8, 24(%rsp)                   # 8-byte Spill
	leaq	(%rax,%r8), %r14
	addq	$2048, %r14                     # imm = 0x800
	movl	$1, %r15d
	jmp	.LBB93_1
	.p2align	4
.LBB93_7:                               #   in Loop: Header=BB93_1 Depth=1
	cmpq	$256, %rbx                      # imm = 0x100
	movl	$0, %eax
	cmovnel	%eax, %r15d
	addq	$1, %r13
	addq	$896, %r14                      # imm = 0x380
	addl	$1, %r9d
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %r11
	cmpq	%r11, %r13
	jae	.LBB93_8
.LBB93_1:                               # =>This Inner Loop Header: Depth=1
	movq	%r9, 8(%rsp)                    # 8-byte Spill
	movq	%r13, %rdx
	shrq	$2, %rdx
	vmovd	20(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	cmpl	$0, %r11d
	jne	.LBB93_3
# %bb.2:                                #   in Loop: Header=BB93_1 Depth=1
	movabsq	$6148914691236517206, %rax      # imm = 0x5555555555555556
	mulxq	%rax, %rax, %rax
	leaq	(%rax,%rax,2), %rax
	subq	%rax, %rdx
.LBB93_3:                               #   in Loop: Header=BB93_1 Depth=1
	imulq	$4160, %rdx, %rax               # imm = 0x1040
	movl	%r13d, %r12d
	andl	$3, %r12d
	shll	$10, %r12d
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %r12
	addq	%rax, %r12
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %rax
	leaq	(%r14,%rax), %rsi
	movq	%r12, %rdi
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_dsa_sample_avx512@PLT
	movq	%rax, %rbx
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %rdx
	testq	%rdx, %rdx
	je	.LBB93_5
# %bb.4:                                #   in Loop: Header=BB93_1 Depth=1
	movq	%r12, %rdi
	movq	%r14, %rsi
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_dsa_sample_avx512@PLT
	movq	%rax, %rbx
.LBB93_5:                               #   in Loop: Header=BB93_1 Depth=1
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r9
	cmpq	$255, %rbx
	ja	.LBB93_7
# %bb.6:                                #   in Loop: Header=BB93_1 Depth=1
	leaq	64(%rsp), %rdi
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	movl	%r9d, %edx
	callq	slot_out
	movl	$1, %edx
	leaq	64(%rsp), %rdi
	leaq	nothing(%rip), %rsi
	callq	baskingspot_fastpq_keccak_one136_avx512@PLT
	movl	$168, %edx
	leaq	320(%rsp), %rdi
	leaq	64(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$1, %edx
	movq	%r12, %rdi
	leaq	320(%rsp), %rsi
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_dsa_sample_avx512@PLT
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r9
	movq	%rax, %rbx
	jmp	.LBB93_7
.LBB93_8:
	movl	%r15d, %eax
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end93:
	.size	entries44, .Lfunc_end93-entries44
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function open44
	.type	open44,@function
open44:                                 # @open44
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	subq	$24, %rsp
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %rbx
	movq	%rsi, %r14
	movq	%rdi, %r15
	addq	$128, %rsi
	callq	baskingspot_fastpq_dsa_windows2_avx512@PLT
	movq	%rax, %r12
	leaq	832(%r15), %rdi
	leaq	224(%r14), %rsi
	movq	%rbx, %rdx
	movq	%rbx, -56(%rbp)                 # 8-byte Spill
	callq	baskingspot_fastpq_dsa_windows2_avx512@PLT
	movq	%rax, %r13
	orq	%r12, %r13
	leaq	1664(%r15), %rdi
	leaq	320(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512@PLT
	movq	%rax, -48(%rbp)                 # 8-byte Spill
	leaq	2496(%r15), %rdi
	leaq	416(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512@PLT
	movq	%rax, %r12
	vmovq	-48(%rbp), %xmm15
	vmovq	%xmm15, %r11
	orq	%r11, %r12
	orq	%r13, %r12
	leaq	3328(%r15), %rdi
	leaq	512(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512@PLT
	movq	%rax, -48(%rbp)                 # 8-byte Spill
	leaq	4160(%r15), %rdi
	leaq	608(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512@PLT
	movq	%rax, %r13
	vmovq	-48(%rbp), %xmm15
	vmovq	%xmm15, %r11
	orq	%r11, %r13
	leaq	4992(%r15), %rdi
	leaq	704(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512@PLT
	movq	%rax, %rbx
	orq	%r13, %rbx
	orq	%r12, %rbx
	addq	$5824, %r15                     # imm = 0x16C0
	addq	$800, %r14                      # imm = 0x320
	movq	%r15, %rdi
	movq	%r14, %rsi
	vmovq	-56(%rbp), %xmm15
	vmovq	%xmm15, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512@PLT
	xorl	%ecx, %ecx
	orq	%rbx, %rax
	sete	%cl
	movl	%ecx, %eax
	addq	$24, %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end94:
	.size	open44, .Lfunc_end94-open44
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function pack_hints
	.type	pack_hints,@function
pack_hints:                             # @pack_hints
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	pushq	%rax
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rcx, %rbx
	movq	%rdx, %r14
	movq	%rsi, %r15
	movq	%rdi, %r12
	xorl	%r13d, %r13d
	xorl	%esi, %esi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_memset@PLT
	addq	%r12, %rbx
	xorl	%eax, %eax
	jmp	.LBB95_1
	.p2align	4
.LBB95_17:                              #   in Loop: Header=BB95_1 Depth=1
	movb	%al, (%rbx,%r13)
	addq	$1, %r13
	cmpq	%r14, %r13
	je	.LBB95_18
.LBB95_1:                               # =>This Loop Header: Depth=1
                                        #     Child Loop BB95_3 Depth 2
                                        #     Child Loop BB95_7 Depth 2
                                        #     Child Loop BB95_11 Depth 2
                                        #     Child Loop BB95_15 Depth 2
	movq	%r13, %rcx
	shlq	$5, %rcx
	vmovq	(%r15,%rcx), %xmm15
	vmovq	%xmm15, %rdx
	testq	%rdx, %rdx
	je	.LBB95_5
# %bb.2:                                #   in Loop: Header=BB95_1 Depth=1
	popcntq	%rdx, %rdi
	leaq	(%rdi,%rax), %rsi
	addq	$1, %rdi
	addq	%r12, %rax
	.p2align	4
.LBB95_3:                               #   Parent Loop BB95_1 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	tzcntq	%rdx, %r8
	movb	%r8b, (%rax)
	blsrq	%rdx, %rdx
	addq	$-1, %rdi
	addq	$1, %rax
	cmpq	$2, %rdi
	jae	.LBB95_3
# %bb.4:                                #   in Loop: Header=BB95_1 Depth=1
	movq	%rsi, %rax
.LBB95_5:                               #   in Loop: Header=BB95_1 Depth=1
	vmovq	8(%r15,%rcx), %xmm15
	vmovq	%xmm15, %rdx
	testq	%rdx, %rdx
	je	.LBB95_9
# %bb.6:                                #   in Loop: Header=BB95_1 Depth=1
	popcntq	%rdx, %rdi
	leaq	(%rdi,%rax), %rsi
	addq	$1, %rdi
	addq	%r12, %rax
	.p2align	4
.LBB95_7:                               #   Parent Loop BB95_1 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	tzcntq	%rdx, %r8
	orb	$64, %r8b
	movb	%r8b, (%rax)
	blsrq	%rdx, %rdx
	addq	$-1, %rdi
	addq	$1, %rax
	cmpq	$1, %rdi
	ja	.LBB95_7
# %bb.8:                                #   in Loop: Header=BB95_1 Depth=1
	movq	%rsi, %rax
.LBB95_9:                               #   in Loop: Header=BB95_1 Depth=1
	vmovq	16(%r15,%rcx), %xmm15
	vmovq	%xmm15, %rdx
	testq	%rdx, %rdx
	je	.LBB95_13
# %bb.10:                               #   in Loop: Header=BB95_1 Depth=1
	popcntq	%rdx, %rdi
	leaq	(%rdi,%rax), %rsi
	addq	$1, %rdi
	addq	%r12, %rax
	.p2align	4
.LBB95_11:                              #   Parent Loop BB95_1 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	tzcntq	%rdx, %r8
	orb	$-128, %r8b
	movb	%r8b, (%rax)
	blsrq	%rdx, %rdx
	addq	$-1, %rdi
	addq	$1, %rax
	cmpq	$1, %rdi
	ja	.LBB95_11
# %bb.12:                               #   in Loop: Header=BB95_1 Depth=1
	movq	%rsi, %rax
.LBB95_13:                              #   in Loop: Header=BB95_1 Depth=1
	vmovq	24(%r15,%rcx), %xmm15
	vmovq	%xmm15, %rcx
	testq	%rcx, %rcx
	je	.LBB95_17
# %bb.14:                               #   in Loop: Header=BB95_1 Depth=1
	popcntq	%rcx, %rsi
	leaq	(%rsi,%rax), %rdx
	addq	$1, %rsi
	addq	%r12, %rax
	.p2align	4
.LBB95_15:                              #   Parent Loop BB95_1 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	tzcntq	%rcx, %rdi
	orb	$-64, %dil
	movb	%dil, (%rax)
	blsrq	%rcx, %rcx
	addq	$-1, %rsi
	addq	$1, %rax
	cmpq	$1, %rsi
	ja	.LBB95_15
# %bb.16:                               #   in Loop: Header=BB95_1 Depth=1
	movq	%rdx, %rax
	jmp	.LBB95_17
.LBB95_18:
	addq	$8, %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end95:
	.size	pack_hints, .Lfunc_end95-pack_hints
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function challenge
	.type	challenge,@function
challenge:                              # @challenge
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$1024, %rsp                     # imm = 0x400
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movl	%ecx, %r13d
	movq	%rdx, %r15
	movq	%rsi, %r12
	movq	%rdi, %r14
	movl	$136, %edx
	movq	%r8, 56(%rsp)                   # 8-byte Spill
	movq	%r8, %rcx
	callq	baskingspot_fastpq_dsa_challenge_avx512y@PLT
	movl	$1, %ebx
	testq	%rax, %rax
	jne	.LBB96_2
# %bb.1:
	leaq	448(%rsp), %rbx
	movq	%rbx, %rdi
	movq	%r15, %rsi
	movl	%r13d, %edx
	callq	slot_out
	vmovq	128(%r12), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 192(%rsp)
	vmovups	(%r12), %ymm0
	vmovups	32(%r12), %ymm1
	vmovups	64(%r12), %ymm2
	vmovups	96(%r12), %ymm3
	vmovaps	%ymm3, 160(%rsp)
	vmovaps	%ymm2, 128(%rsp)
	vmovaps	%ymm1, 96(%rsp)
	vmovaps	%ymm0, 64(%rsp)
	leaq	nothing(%rip), %rsi
	movl	$1, %edx
	movq	%rbx, %r12
	movq	%rbx, %rdi
	vzeroupper
	callq	baskingspot_fastpq_keccak_one136_avx512@PLT
	leaq	704(%rsp), %rdi
	movl	$168, %edx
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	832(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 328(%rsp)
	vmovaps	704(%rsp), %ymm0
	vmovaps	736(%rsp), %ymm1
	vmovaps	768(%rsp), %ymm2
	vmovaps	800(%rsp), %ymm3
	vmovups	%ymm3, 296(%rsp)
	vmovups	%ymm2, 264(%rsp)
	vmovups	%ymm1, 232(%rsp)
	vmovups	%ymm0, 200(%rsp)
	leaq	64(%rsp), %r15
	movl	$272, %edx                      # imm = 0x110
	movq	%r14, %rdi
	movq	%r15, %rsi
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	vzeroupper
	callq	baskingspot_fastpq_dsa_challenge_avx512y@PLT
	movq	%rax, %rbx
	movl	$512, %esi                      # imm = 0x200
	movq	%r12, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	movl	$384, %esi                      # imm = 0x180
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
.LBB96_2:
	movl	%ebx, %eax
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end96:
	.size	challenge, .Lfunc_end96-challenge
	.cfi_endproc
                                        # -- End function
	.section	.rodata.cst32,"aM",@progbits,32
	.p2align	5, 0x0                          # -- Begin function ride44
.LCPI97_0:
	.quad	2                               # 0x2
	.quad	3                               # 0x3
	.zero	8
	.zero	8
.LCPI97_2:
	.quad	4                               # 0x4
	.quad	5                               # 0x5
	.quad	6                               # 0x6
	.quad	7                               # 0x7
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0
.LCPI97_1:
	.quad	2031616                         # 0x1f0000
	.text
	.p2align	4
	.type	ride44,@function
ride44:                                 # @ride44
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$192, %rsp
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r12
	movq	%rsi, %r14
	movq	%rdi, %rbx
	leaq	25088(%rdi), %r15
	vmovq	47336(%rdi), %xmm15
	vmovq	%xmm15, %rax
	vpbroadcastq	.LCPI97_1(%rip), %ymm0  # ymm0 = [2031616,2031616,2031616,2031616]
	vmovdqa	%ymm0, 32(%rsp)                 # 32-byte Spill
	jmp	.LBB97_1
	.p2align	4
.LBB97_9:                               #   in Loop: Header=BB97_1 Depth=1
	movq	%r13, %rcx
	shlq	$7, %rcx
	leaq	(%rcx,%r13,8), %rcx
	addq	%rcx, %r14
	subq	%r13, %r12
	je	.LBB97_10
.LBB97_1:                               # =>This Inner Loop Header: Depth=1
	cmpq	$5, %rax
	jne	.LBB97_7
# %bb.2:                                #   in Loop: Header=BB97_1 Depth=1
	vmovq	47312(%rbx), %xmm15
	vmovq	%xmm15, %rax
	cmpq	$10, %rax
	jae	.LBB97_3
# %bb.6:                                #   in Loop: Header=BB97_1 Depth=1
	vmovq	47304(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	addq	%rcx, %rax
	addq	$65535, %rax                    # imm = 0xFFFF
	leal	1(%rax), %ecx
	vmovd	%ecx, %xmm0
	vmovq	%rax, %xmm1
	vpbroadcastq	%xmm1, %ymm1
	vpunpcklqdq	%xmm0, %xmm1, %xmm0     # xmm0 = xmm1[0],xmm0[0]
	vpaddq	.LCPI97_0(%rip), %xmm1, %xmm2
	vinserti128	$1, %xmm2, %ymm0, %ymm0
	vpxor	%xmm2, %xmm2, %xmm2
	vpblendw	$17, %ymm0, %ymm2, %ymm0        # ymm0 = ymm0[0],ymm2[1,2,3],ymm0[4],ymm2[5,6,7],ymm0[8],ymm2[9,10,11],ymm0[12],ymm2[13,14,15]
	vmovdqa	32(%rsp), %ymm3                 # 32-byte Reload
	vpor	%ymm3, %ymm0, %ymm0
	vmovdqa	%ymm0, 64(%rsp)
	vpaddq	.LCPI97_2(%rip), %ymm1, %ymm0
	vpblendw	$17, %ymm0, %ymm2, %ymm0        # ymm0 = ymm0[0],ymm2[1,2,3],ymm0[4],ymm2[5,6,7],ymm0[8],ymm2[9,10,11],ymm0[12],ymm2[13,14,15]
	vpor	%ymm3, %ymm0, %ymm0
	vmovdqa	%ymm0, 96(%rsp)
	movl	$917518, %esi                   # imm = 0xE000E
	movq	%r15, %rdi
	leaq	44608(%rbx), %rdx
	leaq	64(%rsp), %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	vmovq	47344(%rbx), %xmm15
	vmovq	%xmm15, %rax
	leaq	-7(%rax), %rcx
	cmpq	$-8, %rcx
	movl	$1, %ecx
	cmovbq	%rcx, %rax
	vmovq	47312(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	imulq	$3584, %rax, %rdx               # imm = 0xE00
	leaq	(%rbx,%rdx), %rsi
	movq	%rsi, 47360(%rbx)
	addq	$1, %rax
	movq	%rax, 47344(%rbx)
	vmovq	47352(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	cmpq	%rsi, %rax
	cmovbeq	%rsi, %rax
	movq	%rax, 47352(%rbx)
	leaq	(%rbx,%rdx), %rax
	addq	$896, %rax                      # imm = 0x380
	movq	%rax, 47176(%rbx,%rcx,8)
	vmovq	47360(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movl	$1792, %edx                     # imm = 0x700
	addq	%rdx, %rax
	movq	%rax, 47184(%rbx,%rcx,8)
	vmovq	47360(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movl	$2688, %edx                     # imm = 0xA80
	addq	%rdx, %rax
	movq	%rax, 47192(%rbx,%rcx,8)
	addq	$3, %rcx
	movq	%rcx, 47312(%rbx)
	movq	$0, 47336(%rbx)
	xorl	%eax, %eax
.LBB97_7:                               #   in Loop: Header=BB97_1 Depth=1
	movl	$5, %r13d
	subq	%rax, %r13
	cmpq	%r13, %r12
	cmovbq	%r12, %r13
	movq	%rax, %rcx
	shlq	$7, %rcx
	leaq	(%rcx,%rax,8), %rsi
	vmovq	47360(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rsi
	movq	%r13, %r8
	orq	$512, %r8                       # imm = 0x200
	movl	$136, %r9d
	movq	%r15, %rdi
	movq	%r14, %rdx
	leaq	zeros(%rip), %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	vmovq	47336(%rbx), %xmm15
	vmovq	%xmm15, %rax
	addq	%r13, %rax
	movq	%rax, 47336(%rbx)
	cmpq	$5, %rax
	jne	.LBB97_9
# %bb.8:                                #   in Loop: Header=BB97_1 Depth=1
	vmovq	47312(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rcx, 47320(%rbx)
	jmp	.LBB97_9
.LBB97_10:
	vmovq	47360(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rax, %rdx
	shlq	$7, %rdx
	leaq	(%rdx,%rax,8), %rax
	leaq	(%rcx,%rax), %rbx
	addq	$-136, %rbx
	jmp	.LBB97_11
.LBB97_3:
	cmpq	$1, %r12
	jne	.LBB97_5
# %bb.4:
	leaq	zeros(%rip), %rcx
	movl	$1, %r8d
	movl	$136, %r9d
	movq	%r15, %rdi
	movq	%rbx, %rsi
	movq	%r14, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_run1_avx512@PLT
	jmp	.LBB97_11
.LBB97_5:
	movq	%r15, %rdi
	movq	%rbx, %rsi
	movq	%r14, %rdx
	movq	%r12, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
.LBB97_11:
	movq	%rbx, %rax
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end97:
	.size	ride44, .Lfunc_end97-ride44
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function read44
	.type	read44,@function
read44:                                 # @read44
	.cfi_startproc
# %bb.0:
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 12512(%rdi)
	vmovups	%ymm0, 12480(%rdi)
	vmovups	%ymm0, 12448(%rdi)
	vmovups	%ymm0, 12416(%rdi)
	movzbl	2416(%rsi), %ecx
	xorl	%eax, %eax
	cmpb	$80, %cl
	ja	.LBB98_45
# %bb.1:
	testb	%cl, %cl
	je	.LBB98_2
# %bb.3:
	leaq	12416(%rdi), %rdx
	movzbl	2336(%rsi), %r8d
	movl	%r8d, %ecx
	andb	$7, %cl
	movb	$1, %r9b
	shlb	%cl, %r9b
	shrl	$3, %r8d
	orb	%r9b, (%rdx,%r8)
	movl	$1, %r8d
	cmpb	$2, 2416(%rsi)
	jb	.LBB98_9
# %bb.4:
	movl	$2337, %r9d                     # imm = 0x921
	.p2align	4
.LBB98_5:                               # =>This Inner Loop Header: Depth=1
	movzbl	(%rsi,%r9), %r8d
	cmpb	%r8b, -1(%rsi,%r9)
	jae	.LBB98_6
# %bb.7:                                #   in Loop: Header=BB98_5 Depth=1
	movl	%r8d, %ecx
	andb	$7, %cl
	movb	$1, %r10b
	shlb	%cl, %r10b
	shrl	$3, %r8d
	orb	%r10b, (%rdx,%r8)
	movzbl	2416(%rsi), %ecx
	leaq	1(%r9), %r8
	addq	$-2335, %r9                     # imm = 0xF6E1
	cmpq	%rcx, %r9
	movq	%r8, %r9
	jb	.LBB98_5
# %bb.8:
	addq	$-2336, %r8                     # imm = 0xF6E0
	jmp	.LBB98_9
.LBB98_2:
	xorl	%r8d, %r8d
.LBB98_9:
	movzbl	2417(%rsi), %ecx
	cmpq	$81, %rcx
	setae	%dl
	cmpq	%rcx, %r8
	seta	%r9b
	orb	%dl, %r9b
	je	.LBB98_10
.LBB98_45:
                                        # kill: def $eax killed $eax killed $rax
	vzeroupper
	retq
.LBB98_10:
	cmpq	%rcx, %r8
	jae	.LBB98_11
# %bb.12:
	movzbl	2336(%rsi,%r8), %edx
	movl	%edx, %ecx
	andb	$7, %cl
	movb	$1, %r9b
	shlb	%cl, %r9b
	shrl	$3, %edx
	orb	%r9b, 12448(%rdi,%rdx)
	leaq	1(%r8), %rdx
	movzbl	2417(%rsi), %ecx
	cmpq	%rcx, %rdx
	jae	.LBB98_19
# %bb.13:
	movq	%r8, %r9
	jmp	.LBB98_14
	.p2align	4
.LBB98_15:                              #   in Loop: Header=BB98_14 Depth=1
	movzbl	2337(%rsi,%r9), %ecx
.LBB98_17:                              #   in Loop: Header=BB98_14 Depth=1
	movzbl	%cl, %r10d
	andb	$7, %cl
	movb	$1, %r11b
	shlb	%cl, %r11b
	shrl	$3, %r10d
	orb	%r11b, 12448(%rdi,%r10)
	movzbl	2417(%rsi), %ecx
	addq	$2, %r9
	cmpq	%rcx, %r9
	movq	%rdx, %r9
	jae	.LBB98_18
.LBB98_14:                              # =>This Inner Loop Header: Depth=1
	leaq	1(%r9), %rdx
	cmpq	%r8, %rdx
	jbe	.LBB98_15
# %bb.16:                               #   in Loop: Header=BB98_14 Depth=1
	movzbl	2337(%rsi,%r9), %ecx
	cmpb	%cl, 2336(%rsi,%r9)
	jb	.LBB98_17
	jmp	.LBB98_45
.LBB98_11:
	movq	%r8, %rdx
	jmp	.LBB98_19
.LBB98_6:
	xorl	%eax, %eax
                                        # kill: def $eax killed $eax killed $rax
	vzeroupper
	retq
.LBB98_18:
	addq	$1, %rdx
.LBB98_19:
	movzbl	2418(%rsi), %ecx
	cmpq	$80, %rcx
	ja	.LBB98_45
# %bb.20:
	cmpq	%rcx, %rdx
	ja	.LBB98_45
# %bb.21:
	jae	.LBB98_22
# %bb.23:
	movzbl	2336(%rsi,%rdx), %r8d
	movl	%r8d, %ecx
	andb	$7, %cl
	movb	$1, %r9b
	shlb	%cl, %r9b
	shrl	$3, %r8d
	orb	%r9b, 12480(%rdi,%r8)
	leaq	1(%rdx), %r8
	movzbl	2418(%rsi), %ecx
	cmpq	%rcx, %r8
	jae	.LBB98_30
# %bb.24:
	movq	%rdx, %r9
	jmp	.LBB98_25
	.p2align	4
.LBB98_26:                              #   in Loop: Header=BB98_25 Depth=1
	movzbl	2337(%rsi,%r9), %ecx
.LBB98_28:                              #   in Loop: Header=BB98_25 Depth=1
	movzbl	%cl, %r10d
	andb	$7, %cl
	movb	$1, %r11b
	shlb	%cl, %r11b
	shrl	$3, %r10d
	orb	%r11b, 12480(%rdi,%r10)
	movzbl	2418(%rsi), %ecx
	addq	$2, %r9
	cmpq	%rcx, %r9
	movq	%r8, %r9
	jae	.LBB98_29
.LBB98_25:                              # =>This Inner Loop Header: Depth=1
	leaq	1(%r9), %r8
	cmpq	%rdx, %r8
	jbe	.LBB98_26
# %bb.27:                               #   in Loop: Header=BB98_25 Depth=1
	movzbl	2337(%rsi,%r9), %ecx
	cmpb	%cl, 2336(%rsi,%r9)
	jb	.LBB98_28
	jmp	.LBB98_45
.LBB98_22:
	movq	%rdx, %r8
	jmp	.LBB98_30
.LBB98_29:
	addq	$1, %r8
.LBB98_30:
	movzbl	2419(%rsi), %ecx
	cmpq	$80, %rcx
	ja	.LBB98_45
# %bb.31:
	cmpq	%rcx, %r8
	ja	.LBB98_45
# %bb.32:
	jae	.LBB98_33
# %bb.34:
	movzbl	2336(%rsi,%r8), %edx
	movl	%edx, %ecx
	andb	$7, %cl
	movb	$1, %r9b
	shlb	%cl, %r9b
	shrl	$3, %edx
	orb	%r9b, 12512(%rdi,%rdx)
	leaq	1(%r8), %rdx
	movzbl	2419(%rsi), %ecx
	cmpq	%rcx, %rdx
	jae	.LBB98_41
# %bb.35:
	movq	%r8, %r9
	jmp	.LBB98_36
.LBB98_37:                              #   in Loop: Header=BB98_36 Depth=1
	movzbl	2337(%rsi,%r9), %ecx
.LBB98_39:                              #   in Loop: Header=BB98_36 Depth=1
	movzbl	%cl, %r10d
	andb	$7, %cl
	movb	$1, %r11b
	shlb	%cl, %r11b
	shrl	$3, %r10d
	orb	%r11b, 12512(%rdi,%r10)
	movzbl	2419(%rsi), %ecx
	addq	$2, %r9
	cmpq	%rcx, %r9
	movq	%rdx, %r9
	jae	.LBB98_40
.LBB98_36:                              # =>This Inner Loop Header: Depth=1
	leaq	1(%r9), %rdx
	cmpq	%r8, %rdx
	jbe	.LBB98_37
# %bb.38:                               #   in Loop: Header=BB98_36 Depth=1
	movzbl	2337(%rsi,%r9), %ecx
	cmpb	%cl, 2336(%rsi,%r9)
	jb	.LBB98_39
	jmp	.LBB98_45
.LBB98_33:
	movq	%r8, %rdx
.LBB98_41:
	cmpq	$79, %rdx
	ja	.LBB98_42
	.p2align	4
.LBB98_44:                              # =>This Inner Loop Header: Depth=1
	cmpb	$0, 2336(%rsi,%rdx)
	jne	.LBB98_45
# %bb.43:                               #   in Loop: Header=BB98_44 Depth=1
	addq	$1, %rdx
	cmpq	$80, %rdx
	jne	.LBB98_44
.LBB98_42:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	subq	$152, %rsp
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	leaq	32(%rsi), %rax
	leaq	7296(%rdi), %r13
	movq	%rdi, %rbx
	movq	%rsi, %r14
	movq	%rax, %rsi
	movq	%r13, %rdx
	vzeroupper
	callq	baskingspot_fastpq_dsa_z_ntt44_avx512@PLT
	movq	%rax, -48(%rbp)                 # 8-byte Spill
	leaq	1024(%rbx), %rdi
	leaq	608(%r14), %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt44_avx512@PLT
	movq	%rax, %r15
	leaq	2048(%rbx), %rdi
	leaq	1184(%r14), %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt44_avx512@PLT
	movq	%rax, %r12
	leaq	3072(%rbx), %rdi
	leaq	1760(%r14), %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt44_avx512@PLT
	movq	%rax, %rcx
	vmovups	(%r14), %ymm0
	vmovups	%ymm0, -192(%rbp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, -160(%rbp)
	vmovups	%ymm0, -128(%rbp)
	vmovups	%ymm0, -96(%rbp)
	movq	$0, -64(%rbp)
	movb	$31, -160(%rbp)
	movb	$-128, -57(%rbp)
	vmovups	-192(%rbp), %ymm1
	movzbl	-160(%rbp), %eax
	vmovups	-159(%rbp), %xmm2
	movq	-143(%rbp), %rdx
	movl	-135(%rbp), %esi
	movzwl	-131(%rbp), %edi
	movzbl	-129(%rbp), %r8d
	vmovups	%ymm1, 12800(%rbx)
	movb	%al, 12832(%rbx)
	vmovups	%xmm2, 12833(%rbx)
	movq	%rdx, 12849(%rbx)
	movl	%esi, 12857(%rbx)
	movw	%di, 12861(%rbx)
	movb	%r8b, 12863(%rbx)
	vmovups	-128(%rbp), %ymm1
	vmovups	-96(%rbp), %ymm2
	vmovups	%ymm1, 12864(%rbx)
	vmovups	%ymm2, 12896(%rbx)
	vmovsd	-64(%rbp), %xmm1                # xmm1 = mem[0],zero
	vmovups	%ymm1, 12928(%rbx)
	vmovups	%ymm0, 12960(%rbx)
	movq	$0, 12992(%rbx)
	orq	-48(%rbp), %r15                 # 8-byte Folded Reload
	orq	%r12, %r15
	xorl	%eax, %eax
	orq	%rcx, %r15
	sete	%al
	addq	$152, %rsp
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	.cfi_def_cfa %rsp, 8
	.cfi_restore %rbx
	.cfi_restore %r12
	.cfi_restore %r13
	.cfi_restore %r14
	.cfi_restore %r15
	.cfi_restore %rbp
                                        # kill: def $eax killed $eax killed $rax
	vzeroupper
	retq
.LBB98_40:
	addq	$1, %rdx
	cmpq	$79, %rdx
	jbe	.LBB98_44
	jmp	.LBB98_42
.Lfunc_end98:
	.size	read44, .Lfunc_end98-read44
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function row_of_w144
	.type	row_of_w144,@function
row_of_w144:                            # @row_of_w144
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	pushq	%rax
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rcx, %r13
	movq	%rdx, %r15
	movq	%rsi, %r14
	movq	%rdi, %rbx
	leaq	(%rsi,%rsi,2), %rax
	shlq	$6, %rax
	leaq	(%rdi,%rax), %r12
	addq	$11456, %r12                    # imm = 0x2CC0
	testq	%rcx, %rcx
	je	.LBB99_2
# %bb.1:
	leaq	5696(%rbx), %rdi
	leaq	(%r14,%r14,4), %rsi
	shlq	$6, %rsi
	addq	%r13, %rsi
	leaq	7296(%rbx), %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512@PLT
.LBB99_2:
	movq	%r14, %rax
	shlq	$5, %rax
	imulq	$1600, %r14, %rdx               # imm = 0x640
	xorl	%ecx, %ecx
	testq	%r13, %r13
	vmovups	12416(%rbx,%rax), %ymm0
	vmovups	%ymm0, (%r12)
	cmoveq	%rdx, %rcx
	leaq	4096(%rbx), %r8
	leaq	7296(%rbx), %r9
	movq	%r12, %rdi
	movq	%r15, %rsi
	movq	%rbx, %rdx
	vzeroupper
	callq	baskingspot_fastpq_dsa_verify_row44_avx512@PLT
	cmpq	$3, %r14
	jne	.LBB99_4
# %bb.3:
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 12311(%rbx)
	vmovups	%ymm0, 12289(%rbx)
	vmovups	%ymm0, 12257(%rbx)
	vmovups	%ymm0, 12225(%rbx)
	movb	$31, 12224(%rbx)
	movb	$-128, 12343(%rbx)
.LBB99_4:
	addq	$8, %rsp
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	.cfi_def_cfa %rsp, 8
	vzeroupper
	retq
.Lfunc_end99:
	.size	row_of_w144, .Lfunc_end99-row_of_w144
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function entries65
	.type	entries65,@function
entries65:                              # @entries65
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$640, %rsp                      # imm = 0x280
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r12
	movl	%esi, 28(%rsp)                  # 4-byte Spill
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %rax
	addq	%rdx, %rcx
	movq	%rcx, 56(%rsp)                  # 8-byte Spill
	imulq	$168, %rax, %rcx
	movq	%rcx, 48(%rsp)                  # 8-byte Spill
	movl	$5, %ecx
	subq	%rax, %rcx
	movq	%rcx, 40(%rsp)                  # 8-byte Spill
	movq	%rdx, %r15
	shlq	$10, %r15
	addq	%rdi, %r15
	imulq	$896, %r9, %rax                 # imm = 0x380
	movq	%r8, 32(%rsp)                   # 8-byte Spill
	leaq	(%rax,%r8), %r13
	addq	$2048, %r13                     # imm = 0x800
	movl	$1, %eax
	jmp	.LBB100_1
	.p2align	4
.LBB100_7:                              #   in Loop: Header=BB100_1 Depth=1
	vmovd	12(%rsp), %xmm15
	vmovd	%xmm15, %eax
	cmpq	$256, %rbx                      # imm = 0x100
	movl	$0, %ecx
	cmovnel	%ecx, %eax
	addq	$1, %r12
	addq	$1024, %r15                     # imm = 0x400
	addq	$896, %r13                      # imm = 0x380
	addl	$1, %r9d
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %r11
	cmpq	%r11, %r12
	jae	.LBB100_8
.LBB100_1:                              # =>This Inner Loop Header: Depth=1
	movl	%eax, 12(%rsp)                  # 4-byte Spill
	movq	%r9, 16(%rsp)                   # 8-byte Spill
	movq	%r12, %rdx
	movabsq	$-3689348814741910323, %rax     # imm = 0xCCCCCCCCCCCCCCCD
	mulxq	%rax, %rdx, %rdx
	shrq	$2, %rdx
	movq	%rdx, %rax
	vmovd	28(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	cmpl	$0, %r11d
	jne	.LBB100_3
# %bb.2:                                #   in Loop: Header=BB100_1 Depth=1
	movabsq	$6148914691236517206, %rax      # imm = 0x5555555555555556
	mulxq	%rax, %rax, %rax
	leaq	(%rax,%rax,2), %rcx
	movq	%rdx, %rax
	subq	%rcx, %rax
.LBB100_3:                              #   in Loop: Header=BB100_1 Depth=1
	shlq	$10, %rdx
	leaq	(%rdx,%rdx,4), %rcx
	movq	%r15, %rdx
	subq	%rcx, %rdx
	imulq	$5184, %rax, %r14               # imm = 0x1440
	addq	%rdx, %r14
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %rax
	leaq	(%rax,%r13), %rsi
	movq	%r14, %rdi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_dsa_sample_avx512@PLT
	movq	%rax, %rbx
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %rdx
	testq	%rdx, %rdx
	je	.LBB100_5
# %bb.4:                                #   in Loop: Header=BB100_1 Depth=1
	movq	%r14, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_dsa_sample_avx512@PLT
	movq	%rax, %rbx
.LBB100_5:                              #   in Loop: Header=BB100_1 Depth=1
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %r9
	cmpq	$255, %rbx
	ja	.LBB100_7
# %bb.6:                                #   in Loop: Header=BB100_1 Depth=1
	leaq	64(%rsp), %rdi
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	movl	%r9d, %edx
	callq	slot_out
	movl	$1, %edx
	leaq	64(%rsp), %rdi
	leaq	nothing(%rip), %rsi
	callq	baskingspot_fastpq_keccak_one136_avx512@PLT
	movl	$168, %edx
	leaq	320(%rsp), %rdi
	leaq	64(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$1, %edx
	movq	%r14, %rdi
	leaq	320(%rsp), %rsi
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_dsa_sample_avx512@PLT
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %r9
	movq	%rax, %rbx
	jmp	.LBB100_7
.LBB100_8:
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end100:
	.size	entries65, .Lfunc_end100-entries65
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function small65
	.type	small65,@function
small65:                                # @small65
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$640, %rsp                      # imm = 0x280
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movl	%r8d, %r14d
	movq	%rcx, %rbx
	movq	%rdx, %r12
	movq	%rsi, 56(%rsp)                  # 8-byte Spill
	movq	%rdx, %rax
	subq	$5, %rax
	movl	$6, %ecx
	cmovaeq	%rax, %rcx
	leaq	(%rcx,%rcx,4), %rax
	shlq	$6, %rax
	movq	%rdi, 48(%rsp)                  # 8-byte Spill
	leaq	(%rdi,%rax), %r15
	addq	$5120, %r15                     # imm = 0x1400
	movq	%r15, %rdi
	movq	%r9, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_dsa_eta4_avx512@PLT
	movq	%rax, %r13
	cmpq	$255, %rax
	ja	.LBB101_6
# %bb.1:
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %rsi
	movq	%r15, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_eta4_avx512@PLT
	movq	%rax, %r13
	cmpq	$255, %rax
	ja	.LBB101_6
# %bb.2:
	movq	%r12, 40(%rsp)                  # 8-byte Spill
	leaq	64(%rsp), %r12
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movl	%r14d, %edx
	callq	slot_out
	movl	$2, %ebx
	leaq	320(%rsp), %r14
	.p2align	4
.LBB101_3:                              # =>This Inner Loop Header: Depth=1
	movl	$1, %edx
	movq	%r12, %rdi
	leaq	nothing(%rip), %rsi
	callq	baskingspot_fastpq_keccak_one136_avx512@PLT
	movl	$168, %edx
	movq	%r14, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	%r15, %rdi
	movq	%r14, %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_eta4_avx512@PLT
	movq	%rax, %r13
	cmpl	$2, %ebx
	ja	.LBB101_5
# %bb.4:                                #   in Loop: Header=BB101_3 Depth=1
	addl	$1, %ebx
	cmpq	$256, %r13                      # imm = 0x100
	jb	.LBB101_3
.LBB101_5:
	leaq	64(%rsp), %rdi
	movl	$512, %esi                      # imm = 0x200
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r12
.LBB101_6:
	movq	%r12, %rax
	shlq	$7, %rax
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	leaq	(%rcx,%rax), %rdi
	addq	$128, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_dsa_pack_eta4_avx512@PLT
	cmpq	$4, %r12
	ja	.LBB101_8
# %bb.7:
	shlq	$10, %r12
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	addq	%rdx, %r12
	addq	$7360, %rdx                     # imm = 0x1CC0
	movq	%r12, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_dsa_ntt_small_avx512@PLT
.LBB101_8:
	xorl	%eax, %eax
	cmpq	$256, %r13                      # imm = 0x100
	sete	%al
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end101:
	.size	small65, .Lfunc_end101-small65
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function open65
	.type	open65,@function
open65:                                 # @open65
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	subq	$24, %rsp
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %rbx
	movq	%rsi, %r14
	movq	%rdi, %r15
	addq	$128, %rsi
	callq	baskingspot_fastpq_dsa_windows4_avx512@PLT
	movq	%rax, %r12
	leaq	832(%r15), %rdi
	leaq	256(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows4_avx512@PLT
	movq	%rax, %r13
	orq	%r12, %r13
	leaq	1664(%r15), %rdi
	leaq	384(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows4_avx512@PLT
	movq	%rax, -48(%rbp)                 # 8-byte Spill
	leaq	2496(%r15), %rdi
	leaq	512(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows4_avx512@PLT
	movq	%rax, %r12
	vmovq	-48(%rbp), %xmm15
	vmovq	%xmm15, %r11
	orq	%r11, %r12
	orq	%r13, %r12
	leaq	3328(%r15), %rdi
	leaq	640(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows4_avx512@PLT
	movq	%rax, -48(%rbp)                 # 8-byte Spill
	leaq	4160(%r15), %rdi
	leaq	768(%r14), %rsi
	movq	%rbx, %rdx
	movq	%rbx, %r13
	movq	%rbx, -56(%rbp)                 # 8-byte Spill
	callq	baskingspot_fastpq_dsa_windows4_avx512@PLT
	movq	%rax, %rbx
	vmovq	-48(%rbp), %xmm15
	vmovq	%xmm15, %r11
	orq	%r11, %rbx
	leaq	4992(%r15), %rdi
	leaq	896(%r14), %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_windows4_avx512@PLT
	movq	%rax, %r13
	orq	%rbx, %r13
	orq	%r12, %r13
	leaq	5824(%r15), %rdi
	leaq	1024(%r14), %rsi
	vmovq	-56(%rbp), %xmm15
	vmovq	%xmm15, %rbx
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows4_avx512@PLT
	movq	%rax, -48(%rbp)                 # 8-byte Spill
	leaq	6656(%r15), %rdi
	leaq	1152(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows4_avx512@PLT
	movq	%rax, %r12
	vmovq	-48(%rbp), %xmm15
	vmovq	%xmm15, %r11
	orq	%r11, %r12
	leaq	7488(%r15), %rdi
	leaq	1280(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows4_avx512@PLT
	movq	%rax, %rbx
	orq	%r12, %rbx
	orq	%r13, %rbx
	addq	$8320, %r15                     # imm = 0x2080
	addq	$1408, %r14                     # imm = 0x580
	movq	%r15, %rdi
	movq	%r14, %rsi
	vmovq	-56(%rbp), %xmm15
	vmovq	%xmm15, %rdx
	callq	baskingspot_fastpq_dsa_windows4_avx512@PLT
	xorl	%ecx, %ecx
	orq	%rbx, %rax
	sete	%cl
	movl	%ecx, %eax
	addq	$24, %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end102:
	.size	open65, .Lfunc_end102-open65
	.cfi_endproc
                                        # -- End function
	.section	.rodata.cst32,"aM",@progbits,32
	.p2align	5, 0x0                          # -- Begin function ride65
.LCPI103_0:
	.quad	2                               # 0x2
	.quad	3                               # 0x3
	.zero	8
	.zero	8
.LCPI103_2:
	.quad	4                               # 0x4
	.quad	5                               # 0x5
	.quad	6                               # 0x6
	.quad	7                               # 0x7
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0
.LCPI103_1:
	.quad	2031616                         # 0x1f0000
	.text
	.p2align	4
	.type	ride65,@function
ride65:                                 # @ride65
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$192, %rsp
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r12
	movq	%rsi, %r14
	movq	%rdi, %rbx
	leaq	28672(%rdi), %r15
	vmovq	54976(%rdi), %xmm15
	vmovq	%xmm15, %rax
	vpbroadcastq	.LCPI103_1(%rip), %ymm0 # ymm0 = [2031616,2031616,2031616,2031616]
	vmovdqa	%ymm0, 32(%rsp)                 # 32-byte Spill
	jmp	.LBB103_1
	.p2align	4
.LBB103_9:                              #   in Loop: Header=BB103_1 Depth=1
	movq	%r13, %rcx
	shlq	$7, %rcx
	leaq	(%rcx,%r13,8), %rcx
	addq	%rcx, %r14
	subq	%r13, %r12
	je	.LBB103_10
.LBB103_1:                              # =>This Inner Loop Header: Depth=1
	cmpq	$5, %rax
	jne	.LBB103_7
# %bb.2:                                #   in Loop: Header=BB103_1 Depth=1
	vmovq	54952(%rbx), %xmm15
	vmovq	%xmm15, %rax
	cmpq	$12, %rax
	jae	.LBB103_3
# %bb.6:                                #   in Loop: Header=BB103_1 Depth=1
	vmovq	54944(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	addq	%rcx, %rax
	addq	$65535, %rax                    # imm = 0xFFFF
	leal	1(%rax), %ecx
	vmovd	%ecx, %xmm0
	vmovq	%rax, %xmm1
	vpbroadcastq	%xmm1, %ymm1
	vpunpcklqdq	%xmm0, %xmm1, %xmm0     # xmm0 = xmm1[0],xmm0[0]
	vpaddq	.LCPI103_0(%rip), %xmm1, %xmm2
	vinserti128	$1, %xmm2, %ymm0, %ymm0
	vpxor	%xmm2, %xmm2, %xmm2
	vpblendw	$17, %ymm0, %ymm2, %ymm0        # ymm0 = ymm0[0],ymm2[1,2,3],ymm0[4],ymm2[5,6,7],ymm0[8],ymm2[9,10,11],ymm0[12],ymm2[13,14,15]
	vmovdqa	32(%rsp), %ymm3                 # 32-byte Reload
	vpor	%ymm3, %ymm0, %ymm0
	vmovdqa	%ymm0, 64(%rsp)
	vpaddq	.LCPI103_2(%rip), %ymm1, %ymm0
	vpblendw	$17, %ymm0, %ymm2, %ymm0        # ymm0 = ymm0[0],ymm2[1,2,3],ymm0[4],ymm2[5,6,7],ymm0[8],ymm2[9,10,11],ymm0[12],ymm2[13,14,15]
	vpor	%ymm3, %ymm0, %ymm0
	vmovdqa	%ymm0, 96(%rsp)
	movl	$917518, %esi                   # imm = 0xE000E
	movq	%r15, %rdi
	leaq	52160(%rbx), %rdx
	leaq	64(%rsp), %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	vmovq	54984(%rbx), %xmm15
	vmovq	%xmm15, %rax
	leaq	-8(%rax), %rcx
	cmpq	$-9, %rcx
	movl	$1, %ecx
	cmovbq	%rcx, %rax
	vmovq	54952(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	imulq	$3584, %rax, %rdx               # imm = 0xE00
	leaq	(%rbx,%rdx), %rsi
	movq	%rsi, 55000(%rbx)
	addq	$1, %rax
	movq	%rax, 54984(%rbx)
	vmovq	54992(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	cmpq	%rsi, %rax
	cmovbeq	%rsi, %rax
	movq	%rax, 54992(%rbx)
	leaq	(%rbx,%rdx), %rax
	addq	$896, %rax                      # imm = 0x380
	movq	%rax, 54792(%rbx,%rcx,8)
	vmovq	55000(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movl	$1792, %edx                     # imm = 0x700
	addq	%rdx, %rax
	movq	%rax, 54800(%rbx,%rcx,8)
	vmovq	55000(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movl	$2688, %edx                     # imm = 0xA80
	addq	%rdx, %rax
	movq	%rax, 54808(%rbx,%rcx,8)
	addq	$3, %rcx
	movq	%rcx, 54952(%rbx)
	movq	$0, 54976(%rbx)
	xorl	%eax, %eax
.LBB103_7:                              #   in Loop: Header=BB103_1 Depth=1
	movl	$5, %r13d
	subq	%rax, %r13
	cmpq	%r13, %r12
	cmovbq	%r12, %r13
	movq	%rax, %rcx
	shlq	$7, %rcx
	leaq	(%rcx,%rax,8), %rsi
	vmovq	55000(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rsi
	movq	%r13, %r8
	orq	$512, %r8                       # imm = 0x200
	movl	$136, %r9d
	movq	%r15, %rdi
	movq	%r14, %rdx
	leaq	zeros(%rip), %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	vmovq	54976(%rbx), %xmm15
	vmovq	%xmm15, %rax
	addq	%r13, %rax
	movq	%rax, 54976(%rbx)
	cmpq	$5, %rax
	jne	.LBB103_9
# %bb.8:                                #   in Loop: Header=BB103_1 Depth=1
	vmovq	54952(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rcx, 54960(%rbx)
	jmp	.LBB103_9
.LBB103_10:
	vmovq	55000(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rax, %rdx
	shlq	$7, %rdx
	leaq	(%rdx,%rax,8), %rax
	leaq	(%rcx,%rax), %rbx
	addq	$-136, %rbx
	jmp	.LBB103_11
.LBB103_3:
	cmpq	$1, %r12
	jne	.LBB103_5
# %bb.4:
	leaq	zeros(%rip), %rcx
	movl	$1, %r8d
	movl	$136, %r9d
	movq	%r15, %rdi
	movq	%rbx, %rsi
	movq	%r14, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_run1_avx512@PLT
	jmp	.LBB103_11
.LBB103_5:
	movq	%r15, %rdi
	movq	%rbx, %rsi
	movq	%r14, %rdx
	movq	%r12, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
.LBB103_11:
	movq	%rbx, %rax
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end103:
	.size	ride65, .Lfunc_end103-ride65
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function read65
	.type	read65,@function
read65:                                 # @read65
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	subq	$152, %rsp
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	leaq	13440(%rdi), %rdx
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 13600(%rdi)
	vmovups	%ymm0, 13568(%rdi)
	vmovups	%ymm0, 13536(%rdi)
	vmovups	%ymm0, 13504(%rdi)
	vmovups	%ymm0, 13472(%rdi)
	vmovups	%ymm0, 13440(%rdi)
	xorl	%eax, %eax
	xorl	%r8d, %r8d
	xorl	%r10d, %r10d
	jmp	.LBB104_1
	.p2align	4
.LBB104_4:                              #   in Loop: Header=BB104_1 Depth=1
	movq	%r10, %r9
.LBB104_10:                             #   in Loop: Header=BB104_1 Depth=1
	addq	$1, %r8
	movq	%r9, %r10
	cmpq	$6, %r8
	je	.LBB104_11
.LBB104_1:                              # =>This Loop Header: Depth=1
                                        #     Child Loop BB104_6 Depth 2
	movzbl	3303(%rsi,%r8), %ecx
	cmpq	$55, %rcx
	ja	.LBB104_15
# %bb.2:                                #   in Loop: Header=BB104_1 Depth=1
	cmpq	%rcx, %r10
	ja	.LBB104_15
# %bb.3:                                #   in Loop: Header=BB104_1 Depth=1
	jae	.LBB104_4
# %bb.5:                                #   in Loop: Header=BB104_1 Depth=1
	movq	%r8, %r11
	shlq	$5, %r11
	addq	%rdx, %r11
	movq	%r10, %r9
	jmp	.LBB104_6
	.p2align	4
.LBB104_7:                              #   in Loop: Header=BB104_6 Depth=2
	movzbl	3248(%rsi,%r9), %ecx
.LBB104_9:                              #   in Loop: Header=BB104_6 Depth=2
	movzbl	%cl, %ebx
	andb	$7, %cl
	movb	$1, %r14b
	shlb	%cl, %r14b
	shrl	$3, %ebx
	orb	%r14b, (%r11,%rbx)
	addq	$1, %r9
	movzbl	3303(%rsi,%r8), %ecx
	cmpq	%rcx, %r9
	jae	.LBB104_10
.LBB104_6:                              #   Parent Loop BB104_1 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	cmpq	%r10, %r9
	jbe	.LBB104_7
# %bb.8:                                #   in Loop: Header=BB104_6 Depth=2
	movzbl	3248(%rsi,%r9), %ecx
	cmpb	%cl, 3247(%rsi,%r9)
	jb	.LBB104_9
.LBB104_15:
                                        # kill: def $eax killed $eax killed $rax
	addq	$152, %rsp
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	.cfi_def_cfa %rsp, 8
	vzeroupper
	retq
.LBB104_11:
	.cfi_def_cfa %rbp, 16
	cmpq	$54, %r9
	ja	.LBB104_12
	.p2align	4
.LBB104_14:                             # =>This Inner Loop Header: Depth=1
	cmpb	$0, 3248(%rsi,%r9)
	jne	.LBB104_15
# %bb.13:                               #   in Loop: Header=BB104_14 Depth=1
	addq	$1, %r9
	cmpq	$55, %r9
	jne	.LBB104_14
.LBB104_12:
	leaq	48(%rsi), %rax
	leaq	8320(%rdi), %r14
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rax, %rsi
	movq	%r14, %rdx
	vzeroupper
	callq	baskingspot_fastpq_dsa_z_ntt65_avx512@PLT
	movq	%rax, -56(%rbp)                 # 8-byte Spill
	leaq	1024(%rbx), %rdi
	leaq	688(%r12), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt65_avx512@PLT
	movq	%rax, %r15
	leaq	2048(%rbx), %rdi
	leaq	1328(%r12), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt65_avx512@PLT
	movq	%rax, -48(%rbp)                 # 8-byte Spill
	leaq	3072(%rbx), %rdi
	leaq	1968(%r12), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt65_avx512@PLT
	movq	%rax, %r13
	leaq	4096(%rbx), %rdi
	leaq	2608(%r12), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt65_avx512@PLT
	movq	%rax, %rcx
	vmovups	(%r12), %ymm0
	vmovups	16(%r12), %ymm1
	vmovups	%ymm1, -176(%rbp)
	vmovups	%ymm0, -192(%rbp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, -144(%rbp)
	vmovups	%ymm0, -88(%rbp)
	vmovups	%ymm0, -112(%rbp)
	movb	$31, -144(%rbp)
	movb	$-128, -57(%rbp)
	vmovups	-192(%rbp), %ymm1
	vmovups	-160(%rbp), %xmm2
	movzbl	-144(%rbp), %eax
	movq	-143(%rbp), %rdx
	movl	-135(%rbp), %esi
	movzwl	-131(%rbp), %edi
	movzbl	-129(%rbp), %r8d
	vmovups	%ymm1, 13888(%rbx)
	vmovups	%xmm2, 13920(%rbx)
	movb	%al, 13936(%rbx)
	movq	%rdx, 13937(%rbx)
	movl	%esi, 13945(%rbx)
	movw	%di, 13949(%rbx)
	movb	%r8b, 13951(%rbx)
	vmovups	-128(%rbp), %ymm1
	vmovups	-96(%rbp), %ymm2
	vmovups	%ymm1, 13952(%rbx)
	vmovups	%ymm2, 13984(%rbx)
	vmovsd	-64(%rbp), %xmm1                # xmm1 = mem[0],zero
	vmovups	%ymm1, 14016(%rbx)
	vmovups	%ymm0, 14048(%rbx)
	movq	$0, 14080(%rbx)
	orq	-56(%rbp), %r15                 # 8-byte Folded Reload
	orq	-48(%rbp), %r13                 # 8-byte Folded Reload
	orq	%r15, %r13
	xorl	%eax, %eax
	orq	%rcx, %r13
	sete	%al
	jmp	.LBB104_15
.Lfunc_end104:
	.size	read65, .Lfunc_end104-read65
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function row_of_w165
	.type	row_of_w165,@function
row_of_w165:                            # @row_of_w165
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	pushq	%rax
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rcx, %r13
	movq	%rdx, %r15
	movq	%rsi, %r14
	movq	%rdi, %rbx
	movq	%rsi, %rax
	shlq	$7, %rax
	leaq	(%rdi,%rax), %r12
	addq	$12480, %r12                    # imm = 0x30C0
	testq	%rcx, %rcx
	je	.LBB105_2
# %bb.1:
	leaq	6720(%rbx), %rdi
	leaq	(%r14,%r14,4), %rsi
	shlq	$6, %rsi
	addq	%r13, %rsi
	leaq	8320(%rbx), %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512@PLT
.LBB105_2:
	movq	%r14, %rax
	shlq	$5, %rax
	imulq	$1600, %r14, %rdx               # imm = 0x640
	xorl	%ecx, %ecx
	testq	%r13, %r13
	vmovups	13440(%rbx,%rax), %ymm0
	vmovups	%ymm0, (%r12)
	cmoveq	%rdx, %rcx
	leaq	5120(%rbx), %r8
	leaq	8320(%rbx), %r9
	movq	%r12, %rdi
	movq	%r15, %rsi
	movq	%rbx, %rdx
	vzeroupper
	callq	baskingspot_fastpq_dsa_verify_row65_avx512@PLT
	cmpq	$5, %r14
	jne	.LBB105_4
# %bb.3:
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 13335(%rbx)
	vmovups	%ymm0, 13313(%rbx)
	vmovups	%ymm0, 13281(%rbx)
	vmovups	%ymm0, 13249(%rbx)
	movb	$31, 13248(%rbx)
	movb	$-128, 13367(%rbx)
.LBB105_4:
	addq	$8, %rsp
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	.cfi_def_cfa %rsp, 8
	vzeroupper
	retq
.Lfunc_end105:
	.size	row_of_w165, .Lfunc_end105-row_of_w165
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function entries87
	.type	entries87,@function
entries87:                              # @entries87
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$640, %rsp                      # imm = 0x280
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r12
	movl	%esi, 28(%rsp)                  # 4-byte Spill
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %rax
	addq	%rdx, %rcx
	movq	%rcx, 56(%rsp)                  # 8-byte Spill
	imulq	$168, %rax, %rcx
	movq	%rcx, 48(%rsp)                  # 8-byte Spill
	movl	$5, %ecx
	subq	%rax, %rcx
	movq	%rcx, 40(%rsp)                  # 8-byte Spill
	movq	%rdx, %r15
	shlq	$10, %r15
	addq	%rdi, %r15
	imulq	$896, %r9, %rax                 # imm = 0x380
	movq	%r8, 32(%rsp)                   # 8-byte Spill
	leaq	(%rax,%r8), %r13
	addq	$2048, %r13                     # imm = 0x800
	movl	$1, %eax
	jmp	.LBB106_1
	.p2align	4
.LBB106_7:                              #   in Loop: Header=BB106_1 Depth=1
	vmovd	12(%rsp), %xmm15
	vmovd	%xmm15, %eax
	cmpq	$256, %rbx                      # imm = 0x100
	movl	$0, %ecx
	cmovnel	%ecx, %eax
	addq	$1, %r12
	addq	$1024, %r15                     # imm = 0x400
	addq	$896, %r13                      # imm = 0x380
	addl	$1, %r9d
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %r11
	cmpq	%r11, %r12
	jae	.LBB106_8
.LBB106_1:                              # =>This Inner Loop Header: Depth=1
	movl	%eax, 12(%rsp)                  # 4-byte Spill
	movq	%r9, 16(%rsp)                   # 8-byte Spill
	movq	%r12, %rdx
	movabsq	$2635249153387078803, %rax      # imm = 0x2492492492492493
	mulxq	%rax, %rax, %rax
	subq	%rax, %rdx
	shrq	%rdx
	addq	%rax, %rdx
	shrq	$2, %rdx
	movq	%rdx, %rax
	vmovd	28(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	cmpl	$0, %r11d
	jne	.LBB106_3
# %bb.2:                                #   in Loop: Header=BB106_1 Depth=1
	movabsq	$6148914691236517206, %rax      # imm = 0x5555555555555556
	mulxq	%rax, %rax, %rax
	leaq	(%rax,%rax,2), %rcx
	movq	%rdx, %rax
	subq	%rcx, %rax
.LBB106_3:                              #   in Loop: Header=BB106_1 Depth=1
	imulq	$-7168, %rdx, %rcx              # imm = 0xE400
	addq	%r15, %rcx
	imulq	$7232, %rax, %r14               # imm = 0x1C40
	addq	%rcx, %r14
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %rax
	leaq	(%rax,%r13), %rsi
	movq	%r14, %rdi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_dsa_sample_avx512@PLT
	movq	%rax, %rbx
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %rdx
	testq	%rdx, %rdx
	je	.LBB106_5
# %bb.4:                                #   in Loop: Header=BB106_1 Depth=1
	movq	%r14, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_dsa_sample_avx512@PLT
	movq	%rax, %rbx
.LBB106_5:                              #   in Loop: Header=BB106_1 Depth=1
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %r9
	cmpq	$255, %rbx
	ja	.LBB106_7
# %bb.6:                                #   in Loop: Header=BB106_1 Depth=1
	leaq	64(%rsp), %rdi
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	movl	%r9d, %edx
	callq	slot_out
	movl	$1, %edx
	leaq	64(%rsp), %rdi
	leaq	nothing(%rip), %rsi
	callq	baskingspot_fastpq_keccak_one136_avx512@PLT
	movl	$168, %edx
	leaq	320(%rsp), %rdi
	leaq	64(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$1, %edx
	movq	%r14, %rdi
	leaq	320(%rsp), %rsi
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_dsa_sample_avx512@PLT
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %r9
	movq	%rax, %rbx
	jmp	.LBB106_7
.LBB106_8:
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end106:
	.size	entries87, .Lfunc_end106-entries87
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function small87
	.type	small87,@function
small87:                                # @small87
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$640, %rsp                      # imm = 0x280
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movl	%r8d, %r14d
	movq	%rcx, %rbx
	movq	%rdx, %r12
	movq	%rsi, 56(%rsp)                  # 8-byte Spill
	movq	%rdx, %rax
	subq	$7, %rax
	movl	$8, %ecx
	cmovaeq	%rax, %rcx
	leaq	(%rcx,%rcx,4), %rax
	shlq	$6, %rax
	movq	%rdi, 48(%rsp)                  # 8-byte Spill
	leaq	(%rdi,%rax), %r15
	addq	$7168, %r15                     # imm = 0x1C00
	movq	%r15, %rdi
	movq	%r9, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_dsa_eta2_avx512@PLT
	movq	%rax, %r13
	cmpq	$255, %rax
	ja	.LBB107_6
# %bb.1:
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %rsi
	movq	%r15, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_eta2_avx512@PLT
	movq	%rax, %r13
	cmpq	$255, %rax
	ja	.LBB107_6
# %bb.2:
	movq	%r12, 40(%rsp)                  # 8-byte Spill
	leaq	64(%rsp), %r12
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movl	%r14d, %edx
	callq	slot_out
	movl	$2, %ebx
	leaq	320(%rsp), %r14
	.p2align	4
.LBB107_3:                              # =>This Inner Loop Header: Depth=1
	movl	$1, %edx
	movq	%r12, %rdi
	leaq	nothing(%rip), %rsi
	callq	baskingspot_fastpq_keccak_one136_avx512@PLT
	movl	$168, %edx
	movq	%r14, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	%r15, %rdi
	movq	%r14, %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_eta2_avx512@PLT
	movq	%rax, %r13
	cmpl	$2, %ebx
	ja	.LBB107_5
# %bb.4:                                #   in Loop: Header=BB107_3 Depth=1
	addl	$1, %ebx
	cmpq	$256, %r13                      # imm = 0x100
	jb	.LBB107_3
.LBB107_5:
	leaq	64(%rsp), %rdi
	movl	$512, %esi                      # imm = 0x200
	callq	baskingspot_fastpq_edge_wipe_avx512@PLT
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r12
.LBB107_6:
	leaq	(%r12,%r12,2), %rax
	shlq	$5, %rax
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	leaq	(%rcx,%rax), %rdi
	addq	$128, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_dsa_pack_eta2_avx512@PLT
	cmpq	$6, %r12
	ja	.LBB107_8
# %bb.7:
	shlq	$10, %r12
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	addq	%rdx, %r12
	addq	$10048, %rdx                    # imm = 0x2740
	movq	%r12, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_dsa_ntt_small_avx512@PLT
.LBB107_8:
	xorl	%eax, %eax
	cmpq	$256, %r13                      # imm = 0x100
	sete	%al
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end107:
	.size	small87, .Lfunc_end107-small87
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function open87
	.type	open87,@function
open87:                                 # @open87
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	subq	$24, %rsp
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %rbx
	movq	%rsi, %r14
	movq	%rdi, %r15
	addq	$128, %rsi
	callq	baskingspot_fastpq_dsa_windows2_avx512@PLT
	movq	%rax, %r13
	leaq	832(%r15), %rdi
	leaq	224(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512@PLT
	movq	%rax, %r12
	orq	%r13, %r12
	leaq	1664(%r15), %rdi
	leaq	320(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512@PLT
	movq	%rax, -48(%rbp)                 # 8-byte Spill
	leaq	2496(%r15), %rdi
	leaq	416(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512@PLT
	movq	%rax, %r13
	vmovq	-48(%rbp), %xmm15
	vmovq	%xmm15, %r11
	orq	%r11, %r13
	orq	%r12, %r13
	leaq	3328(%r15), %rdi
	leaq	512(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512@PLT
	movq	%rax, -48(%rbp)                 # 8-byte Spill
	leaq	4160(%r15), %rdi
	leaq	608(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512@PLT
	movq	%rax, %r12
	vmovq	-48(%rbp), %xmm15
	vmovq	%xmm15, %r11
	orq	%r11, %r12
	leaq	4992(%r15), %rdi
	leaq	704(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512@PLT
	orq	%r12, %rax
	orq	%r13, %rax
	movq	%rax, -48(%rbp)                 # 8-byte Spill
	leaq	5824(%r15), %rdi
	leaq	800(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512@PLT
	movq	%rax, %r12
	leaq	6656(%r15), %rdi
	leaq	896(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512@PLT
	movq	%rax, %r13
	orq	%r12, %r13
	leaq	7488(%r15), %rdi
	leaq	992(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512@PLT
	movq	%rax, %r12
	orq	%r13, %r12
	leaq	8320(%r15), %rdi
	leaq	1088(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512@PLT
	movq	%rax, %r13
	orq	%r12, %r13
	vmovq	-48(%rbp), %xmm15
	vmovq	%xmm15, %r11
	orq	%r11, %r13
	leaq	9152(%r15), %rdi
	leaq	1184(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512@PLT
	movq	%rax, -48(%rbp)                 # 8-byte Spill
	leaq	9984(%r15), %rdi
	leaq	1280(%r14), %rsi
	movq	%rbx, %rdx
	movq	%rbx, -56(%rbp)                 # 8-byte Spill
	callq	baskingspot_fastpq_dsa_windows2_avx512@PLT
	movq	%rax, %r12
	vmovq	-48(%rbp), %xmm15
	vmovq	%xmm15, %r11
	orq	%r11, %r12
	leaq	10816(%r15), %rdi
	leaq	1376(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512@PLT
	movq	%rax, %rbx
	orq	%r12, %rbx
	orq	%r13, %rbx
	addq	$11648, %r15                    # imm = 0x2D80
	addq	$1472, %r14                     # imm = 0x5C0
	movq	%r15, %rdi
	movq	%r14, %rsi
	vmovq	-56(%rbp), %xmm15
	vmovq	%xmm15, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512@PLT
	xorl	%ecx, %ecx
	orq	%rbx, %rax
	sete	%cl
	movl	%ecx, %eax
	addq	$24, %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end108:
	.size	open87, .Lfunc_end108-open87
	.cfi_endproc
                                        # -- End function
	.section	.rodata.cst32,"aM",@progbits,32
	.p2align	5, 0x0                          # -- Begin function ride87
.LCPI109_0:
	.quad	2                               # 0x2
	.quad	3                               # 0x3
	.zero	8
	.zero	8
.LCPI109_2:
	.quad	4                               # 0x4
	.quad	5                               # 0x5
	.quad	6                               # 0x6
	.quad	7                               # 0x7
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0
.LCPI109_1:
	.quad	2031616                         # 0x1f0000
	.text
	.p2align	4
	.type	ride87,@function
ride87:                                 # @ride87
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	andq	$-64, %rsp
	subq	$192, %rsp
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r12
	movq	%rsi, %r14
	movq	%rdi, %rbx
	leaq	32256(%rdi), %r15
	vmovq	64368(%rdi), %xmm15
	vmovq	%xmm15, %rax
	vpbroadcastq	.LCPI109_1(%rip), %ymm0 # ymm0 = [2031616,2031616,2031616,2031616]
	vmovdqa	%ymm0, 32(%rsp)                 # 32-byte Spill
	jmp	.LBB109_1
	.p2align	4
.LBB109_9:                              #   in Loop: Header=BB109_1 Depth=1
	movq	%r13, %rcx
	shlq	$7, %rcx
	leaq	(%rcx,%r13,8), %rcx
	addq	%rcx, %r14
	subq	%r13, %r12
	je	.LBB109_10
.LBB109_1:                              # =>This Inner Loop Header: Depth=1
	cmpq	$5, %rax
	jne	.LBB109_7
# %bb.2:                                #   in Loop: Header=BB109_1 Depth=1
	vmovq	64344(%rbx), %xmm15
	vmovq	%xmm15, %rax
	cmpq	$16, %rax
	jae	.LBB109_3
# %bb.6:                                #   in Loop: Header=BB109_1 Depth=1
	vmovq	64336(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	addq	%rcx, %rax
	addq	$65535, %rax                    # imm = 0xFFFF
	leal	1(%rax), %ecx
	vmovd	%ecx, %xmm0
	vmovq	%rax, %xmm1
	vpbroadcastq	%xmm1, %ymm1
	vpunpcklqdq	%xmm0, %xmm1, %xmm0     # xmm0 = xmm1[0],xmm0[0]
	vpaddq	.LCPI109_0(%rip), %xmm1, %xmm2
	vinserti128	$1, %xmm2, %ymm0, %ymm0
	vpxor	%xmm2, %xmm2, %xmm2
	vpblendw	$17, %ymm0, %ymm2, %ymm0        # ymm0 = ymm0[0],ymm2[1,2,3],ymm0[4],ymm2[5,6,7],ymm0[8],ymm2[9,10,11],ymm0[12],ymm2[13,14,15]
	vmovdqa	32(%rsp), %ymm3                 # 32-byte Reload
	vpor	%ymm3, %ymm0, %ymm0
	vmovdqa	%ymm0, 64(%rsp)
	vpaddq	.LCPI109_2(%rip), %ymm1, %ymm0
	vpblendw	$17, %ymm0, %ymm2, %ymm0        # ymm0 = ymm0[0],ymm2[1,2,3],ymm0[4],ymm2[5,6,7],ymm0[8],ymm2[9,10,11],ymm0[12],ymm2[13,14,15]
	vpor	%ymm3, %ymm0, %ymm0
	vmovdqa	%ymm0, 96(%rsp)
	movl	$917518, %esi                   # imm = 0xE000E
	movq	%r15, %rdi
	leaq	61440(%rbx), %rdx
	leaq	64(%rsp), %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed8_avx512@PLT
	vmovq	64376(%rbx), %xmm15
	vmovq	%xmm15, %rax
	leaq	-9(%rax), %rcx
	cmpq	$-10, %rcx
	movl	$1, %ecx
	cmovbq	%rcx, %rax
	vmovq	64344(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	imulq	$3584, %rax, %rdx               # imm = 0xE00
	leaq	(%rbx,%rdx), %rsi
	movq	%rsi, 64392(%rbx)
	addq	$1, %rax
	movq	%rax, 64376(%rbx)
	vmovq	64384(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	cmpq	%rsi, %rax
	cmovbeq	%rsi, %rax
	movq	%rax, 64384(%rbx)
	leaq	(%rbx,%rdx), %rax
	addq	$896, %rax                      # imm = 0x380
	movq	%rax, 64136(%rbx,%rcx,8)
	vmovq	64392(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movl	$1792, %edx                     # imm = 0x700
	addq	%rdx, %rax
	movq	%rax, 64144(%rbx,%rcx,8)
	vmovq	64392(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movl	$2688, %edx                     # imm = 0xA80
	addq	%rdx, %rax
	movq	%rax, 64152(%rbx,%rcx,8)
	addq	$3, %rcx
	movq	%rcx, 64344(%rbx)
	movq	$0, 64368(%rbx)
	xorl	%eax, %eax
.LBB109_7:                              #   in Loop: Header=BB109_1 Depth=1
	movl	$5, %r13d
	subq	%rax, %r13
	cmpq	%r13, %r12
	cmovbq	%r12, %r13
	movq	%rax, %rcx
	shlq	$7, %rcx
	leaq	(%rcx,%rax,8), %rsi
	vmovq	64392(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rsi
	movq	%r13, %r8
	orq	$512, %r8                       # imm = 0x200
	movl	$136, %r9d
	movq	%r15, %rdi
	movq	%r14, %rdx
	leaq	zeros(%rip), %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_run4_avx512@PLT
	vmovq	64368(%rbx), %xmm15
	vmovq	%xmm15, %rax
	addq	%r13, %rax
	movq	%rax, 64368(%rbx)
	cmpq	$5, %rax
	jne	.LBB109_9
# %bb.8:                                #   in Loop: Header=BB109_1 Depth=1
	vmovq	64344(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rcx, 64352(%rbx)
	jmp	.LBB109_9
.LBB109_10:
	vmovq	64392(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rax, %rdx
	shlq	$7, %rdx
	leaq	(%rdx,%rax,8), %rax
	leaq	(%rcx,%rax), %rbx
	addq	$-136, %rbx
	jmp	.LBB109_11
.LBB109_3:
	cmpq	$1, %r12
	jne	.LBB109_5
# %bb.4:
	leaq	zeros(%rip), %rcx
	movl	$1, %r8d
	movl	$136, %r9d
	movq	%r15, %rdi
	movq	%rbx, %rsi
	movq	%r14, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_run1_avx512@PLT
	jmp	.LBB109_11
.LBB109_5:
	movq	%r15, %rdi
	movq	%rbx, %rsi
	movq	%r14, %rdx
	movq	%r12, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_chain1_avx512@PLT
.LBB109_11:
	movq	%rbx, %rax
	leaq	-40(%rbp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8(%rsp), %rsp
	vmovq	(%rsp), %xmm15
	leaq	8(%rsp), %rsp
	vmovq	%xmm15, %rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end109:
	.size	ride87, .Lfunc_end109-ride87
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function read87
	.type	read87,@function
read87:                                 # @read87
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	subq	$168, %rsp
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	leaq	15808(%rdi), %rdx
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 16032(%rdi)
	vmovups	%ymm0, 16000(%rdi)
	vmovups	%ymm0, 15968(%rdi)
	vmovups	%ymm0, 15936(%rdi)
	vmovups	%ymm0, 15904(%rdi)
	vmovups	%ymm0, 15872(%rdi)
	vmovups	%ymm0, 15840(%rdi)
	vmovups	%ymm0, 15808(%rdi)
	xorl	%eax, %eax
	xorl	%r8d, %r8d
	xorl	%r10d, %r10d
	jmp	.LBB110_1
	.p2align	4
.LBB110_4:                              #   in Loop: Header=BB110_1 Depth=1
	movq	%r10, %r9
.LBB110_10:                             #   in Loop: Header=BB110_1 Depth=1
	addq	$1, %r8
	movq	%r9, %r10
	cmpq	$8, %r8
	je	.LBB110_11
.LBB110_1:                              # =>This Loop Header: Depth=1
                                        #     Child Loop BB110_6 Depth 2
	movzbl	4619(%rsi,%r8), %ecx
	cmpq	$75, %rcx
	ja	.LBB110_15
# %bb.2:                                #   in Loop: Header=BB110_1 Depth=1
	cmpq	%rcx, %r10
	ja	.LBB110_15
# %bb.3:                                #   in Loop: Header=BB110_1 Depth=1
	jae	.LBB110_4
# %bb.5:                                #   in Loop: Header=BB110_1 Depth=1
	movq	%r8, %r11
	shlq	$5, %r11
	addq	%rdx, %r11
	movq	%r10, %r9
	jmp	.LBB110_6
	.p2align	4
.LBB110_7:                              #   in Loop: Header=BB110_6 Depth=2
	movzbl	4544(%rsi,%r9), %ecx
.LBB110_9:                              #   in Loop: Header=BB110_6 Depth=2
	movzbl	%cl, %ebx
	andb	$7, %cl
	movb	$1, %r14b
	shlb	%cl, %r14b
	shrl	$3, %ebx
	orb	%r14b, (%r11,%rbx)
	addq	$1, %r9
	movzbl	4619(%rsi,%r8), %ecx
	cmpq	%rcx, %r9
	jae	.LBB110_10
.LBB110_6:                              #   Parent Loop BB110_1 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	cmpq	%r10, %r9
	jbe	.LBB110_7
# %bb.8:                                #   in Loop: Header=BB110_6 Depth=2
	movzbl	4544(%rsi,%r9), %ecx
	cmpb	%cl, 4543(%rsi,%r9)
	jb	.LBB110_9
.LBB110_15:
                                        # kill: def $eax killed $eax killed $rax
	addq	$168, %rsp
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	.cfi_def_cfa %rsp, 8
	vzeroupper
	retq
.LBB110_11:
	.cfi_def_cfa %rbp, 16
	cmpq	$74, %r9
	ja	.LBB110_12
	.p2align	4
.LBB110_14:                             # =>This Inner Loop Header: Depth=1
	cmpb	$0, 4544(%rsi,%r9)
	jne	.LBB110_15
# %bb.13:                               #   in Loop: Header=BB110_14 Depth=1
	addq	$1, %r9
	cmpq	$75, %r9
	jne	.LBB110_14
.LBB110_12:
	leaq	64(%rsi), %rax
	leaq	10368(%rdi), %r12
	movq	%rdi, %rbx
	movq	%rsi, %r15
	movq	%rax, %rsi
	movq	%r12, %rdx
	vzeroupper
	callq	baskingspot_fastpq_dsa_z_ntt87_avx512@PLT
	movq	%rax, -72(%rbp)                 # 8-byte Spill
	leaq	1024(%rbx), %rdi
	leaq	704(%r15), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt87_avx512@PLT
	movq	%rax, -64(%rbp)                 # 8-byte Spill
	leaq	2048(%rbx), %rdi
	leaq	1344(%r15), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt87_avx512@PLT
	movq	%rax, -56(%rbp)                 # 8-byte Spill
	leaq	3072(%rbx), %rdi
	leaq	1984(%r15), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt87_avx512@PLT
	movq	%rax, %r13
	leaq	4096(%rbx), %rdi
	leaq	2624(%r15), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt87_avx512@PLT
	movq	%rax, -48(%rbp)                 # 8-byte Spill
	leaq	5120(%rbx), %rdi
	leaq	3264(%r15), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt87_avx512@PLT
	movq	%rax, %r14
	leaq	6144(%rbx), %rdi
	leaq	3904(%r15), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt87_avx512@PLT
	movq	%rax, %rcx
	vmovups	(%r15), %ymm0
	vmovups	32(%r15), %ymm1
	vmovups	%ymm0, -208(%rbp)
	vmovups	%ymm1, -176(%rbp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, -144(%rbp)
	vmovups	%ymm0, -112(%rbp)
	movq	$0, -80(%rbp)
	movb	$31, -144(%rbp)
	movb	$-128, -73(%rbp)
	vmovups	-208(%rbp), %ymm1
	vmovups	-176(%rbp), %ymm2
	vmovups	%ymm1, 16320(%rbx)
	vmovups	%ymm2, 16352(%rbx)
	movzbl	-144(%rbp), %eax
	vmovups	-143(%rbp), %xmm1
	movq	-127(%rbp), %rdx
	movl	-119(%rbp), %esi
	movzwl	-115(%rbp), %edi
	movzbl	-113(%rbp), %r8d
	vmovups	-112(%rbp), %ymm2
	movb	%al, 16384(%rbx)
	vmovups	%xmm1, 16385(%rbx)
	movq	%rdx, 16401(%rbx)
	movl	%esi, 16409(%rbx)
	movw	%di, 16413(%rbx)
	movb	%r8b, 16415(%rbx)
	vmovups	%ymm2, 16416(%rbx)
	vmovsd	-80(%rbp), %xmm1                # xmm1 = mem[0],zero
	vmovups	%ymm1, 16448(%rbx)
	vmovups	%ymm0, 16480(%rbx)
	movq	$0, 16512(%rbx)
	movq	-64(%rbp), %rax                 # 8-byte Reload
	orq	-72(%rbp), %rax                 # 8-byte Folded Reload
	orq	-56(%rbp), %r13                 # 8-byte Folded Reload
	orq	%rax, %r13
	orq	-48(%rbp), %r14                 # 8-byte Folded Reload
	orq	%r13, %r14
	xorl	%eax, %eax
	orq	%rcx, %r14
	sete	%al
	jmp	.LBB110_15
.Lfunc_end110:
	.size	read87, .Lfunc_end110-read87
	.cfi_endproc
                                        # -- End function
	.p2align	4                               # -- Begin function row_of_w187
	.type	row_of_w187,@function
row_of_w187:                            # @row_of_w187
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	pushq	%rax
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rcx, %r13
	movq	%rdx, %r15
	movq	%rsi, %r14
	movq	%rdi, %rbx
	movq	%rsi, %rax
	shlq	$7, %rax
	leaq	(%rdi,%rax), %r12
	addq	$14528, %r12                    # imm = 0x38C0
	testq	%rcx, %rcx
	je	.LBB111_2
# %bb.1:
	leaq	8768(%rbx), %rdi
	leaq	(%r14,%r14,4), %rsi
	shlq	$6, %rsi
	addq	%r13, %rsi
	leaq	10368(%rbx), %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512@PLT
.LBB111_2:
	movq	%r14, %rax
	shlq	$5, %rax
	imulq	$1600, %r14, %rdx               # imm = 0x640
	xorl	%ecx, %ecx
	testq	%r13, %r13
	vmovups	15808(%rbx,%rax), %ymm0
	vmovups	%ymm0, (%r12)
	cmoveq	%rdx, %rcx
	leaq	7168(%rbx), %r8
	leaq	10368(%rbx), %r9
	movq	%r12, %rdi
	movq	%r15, %rsi
	movq	%rbx, %rdx
	vzeroupper
	callq	baskingspot_fastpq_dsa_verify_row87_avx512@PLT
	cmpq	$7, %r14
	jne	.LBB111_4
# %bb.3:
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 15649(%rbx)
	vmovups	%ymm0, 15617(%rbx)
	vmovups	%ymm0, 15585(%rbx)
	vmovups	%ymm0, 15553(%rbx)
	movq	$0, 15679(%rbx)
	movb	$31, 15552(%rbx)
	movb	$-128, 15687(%rbx)
.LBB111_4:
	addq	$8, %rsp
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	.cfi_def_cfa %rsp, 8
	vzeroupper
	retq
.Lfunc_end111:
	.size	row_of_w187, .Lfunc_end111-row_of_w187
	.cfi_endproc
                                        # -- End function
	.type	baskingspot_fastpq_mlkem512_encaps_avx512.tail,@object # @baskingspot_fastpq_mlkem512_encaps_avx512.tail
	.section	.rodata,"a",@progbits
	.p2align	6, 0x0
baskingspot_fastpq_mlkem512_encaps_avx512.tail:
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.quad	2031872                         # 0x1f0100
	.quad	2031617                         # 0x1f0001
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem512_encaps_avx512.tail, 64

	.type	nothing,@object                 # @nothing
	.p2align	6, 0x0
nothing:
	.zero	136
	.size	nothing, 136

	.type	zeros,@object                   # @zeros
	.p2align	6, 0x0
zeros:
	.zero	680
	.size	zeros, 680

	.type	baskingspot_fastpq_mlkem512_encaps_avx512.tail.1,@object # @baskingspot_fastpq_mlkem512_encaps_avx512.tail.1
	.p2align	6, 0x0
baskingspot_fastpq_mlkem512_encaps_avx512.tail.1:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031873                         # 0x1f0101
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem512_encaps_avx512.tail.1, 64

	.type	baskingspot_fastpq_mlkem512_encaps_avx512.tail.2,@object # @baskingspot_fastpq_mlkem512_encaps_avx512.tail.2
	.p2align	6, 0x0
baskingspot_fastpq_mlkem512_encaps_avx512.tail.2:
	.quad	6                               # 0x6
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem512_encaps_avx512.tail.2, 64

	.type	baskingspot_fastpq_mlkem512_encaps_avx512.tail.3,@object # @baskingspot_fastpq_mlkem512_encaps_avx512.tail.3
	.p2align	6, 0x0
baskingspot_fastpq_mlkem512_encaps_avx512.tail.3:
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.quad	7938                            # 0x1f02
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem512_encaps_avx512.tail.3, 64

	.type	baskingspot_fastpq_mlkem512_encaps_avx512.tail.4,@object # @baskingspot_fastpq_mlkem512_encaps_avx512.tail.4
	.p2align	6, 0x0
baskingspot_fastpq_mlkem512_encaps_avx512.tail.4:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	7939                            # 0x1f03
	.quad	7940                            # 0x1f04
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem512_encaps_avx512.tail.4, 64

	.type	baskingspot_fastpq_mlkem512_encaps_prepared_avx512.tail,@object # @baskingspot_fastpq_mlkem512_encaps_prepared_avx512.tail
	.p2align	6, 0x0
baskingspot_fastpq_mlkem512_encaps_prepared_avx512.tail:
	.quad	6                               # 0x6
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem512_encaps_prepared_avx512.tail, 64

	.type	baskingspot_fastpq_mlkem512_encaps_prepared_avx512.tail.5,@object # @baskingspot_fastpq_mlkem512_encaps_prepared_avx512.tail.5
	.p2align	6, 0x0
baskingspot_fastpq_mlkem512_encaps_prepared_avx512.tail.5:
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.quad	7938                            # 0x1f02
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem512_encaps_prepared_avx512.tail.5, 64

	.type	baskingspot_fastpq_mlkem512_encaps_prepared_avx512.tail.6,@object # @baskingspot_fastpq_mlkem512_encaps_prepared_avx512.tail.6
	.p2align	6, 0x0
baskingspot_fastpq_mlkem512_encaps_prepared_avx512.tail.6:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	7939                            # 0x1f03
	.quad	7940                            # 0x1f04
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem512_encaps_prepared_avx512.tail.6, 64

	.type	baskingspot_fastpq_mlkem512_decaps_avx512.tail,@object # @baskingspot_fastpq_mlkem512_decaps_avx512.tail
	.p2align	6, 0x0
baskingspot_fastpq_mlkem512_decaps_avx512.tail:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	6                               # 0x6
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem512_decaps_avx512.tail, 64

	.type	baskingspot_fastpq_mlkem512_decaps_avx512.tail.7,@object # @baskingspot_fastpq_mlkem512_decaps_avx512.tail.7
	.p2align	6, 0x0
baskingspot_fastpq_mlkem512_decaps_avx512.tail.7:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.quad	2031872                         # 0x1f0100
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem512_decaps_avx512.tail.7, 64

	.type	baskingspot_fastpq_mlkem512_decaps_avx512.tail.8,@object # @baskingspot_fastpq_mlkem512_decaps_avx512.tail.8
	.p2align	6, 0x0
baskingspot_fastpq_mlkem512_decaps_avx512.tail.8:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem512_decaps_avx512.tail.8, 64

	.type	baskingspot_fastpq_mlkem512_decaps_avx512.tail.9,@object # @baskingspot_fastpq_mlkem512_decaps_avx512.tail.9
	.p2align	6, 0x0
baskingspot_fastpq_mlkem512_decaps_avx512.tail.9:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031617                         # 0x1f0001
	.quad	2031873                         # 0x1f0101
	.size	baskingspot_fastpq_mlkem512_decaps_avx512.tail.9, 64

	.type	baskingspot_fastpq_mlkem512_decaps_avx512.tail.10,@object # @baskingspot_fastpq_mlkem512_decaps_avx512.tail.10
	.p2align	6, 0x0
baskingspot_fastpq_mlkem512_decaps_avx512.tail.10:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	7938                            # 0x1f02
	.quad	7939                            # 0x1f03
	.quad	7940                            # 0x1f04
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem512_decaps_avx512.tail.10, 64

	.type	baskingspot_fastpq_mlkem512_decaps_prepared_avx512.tail,@object # @baskingspot_fastpq_mlkem512_decaps_prepared_avx512.tail
	.p2align	6, 0x0
baskingspot_fastpq_mlkem512_decaps_prepared_avx512.tail:
	.quad	0                               # 0x0
	.quad	6                               # 0x6
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem512_decaps_prepared_avx512.tail, 64

	.type	baskingspot_fastpq_mlkem512_decaps_prepared_avx512.tail.11,@object # @baskingspot_fastpq_mlkem512_decaps_prepared_avx512.tail.11
	.p2align	6, 0x0
baskingspot_fastpq_mlkem512_decaps_prepared_avx512.tail.11:
	.quad	0                               # 0x0
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem512_decaps_prepared_avx512.tail.11, 64

	.type	baskingspot_fastpq_mlkem512_decaps_prepared_avx512.tail.12,@object # @baskingspot_fastpq_mlkem512_decaps_prepared_avx512.tail.12
	.p2align	6, 0x0
baskingspot_fastpq_mlkem512_decaps_prepared_avx512.tail.12:
	.quad	0                               # 0x0
	.quad	7938                            # 0x1f02
	.quad	7939                            # 0x1f03
	.quad	7940                            # 0x1f04
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem512_decaps_prepared_avx512.tail.12, 64

	.type	baskingspot_fastpq_mlkem768_encaps_avx512.tail,@object # @baskingspot_fastpq_mlkem768_encaps_avx512.tail
	.p2align	6, 0x0
baskingspot_fastpq_mlkem768_encaps_avx512.tail:
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.quad	2031872                         # 0x1f0100
	.quad	2032128                         # 0x1f0200
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem768_encaps_avx512.tail, 64

	.type	baskingspot_fastpq_mlkem768_encaps_avx512.tail.13,@object # @baskingspot_fastpq_mlkem768_encaps_avx512.tail.13
	.p2align	6, 0x0
baskingspot_fastpq_mlkem768_encaps_avx512.tail.13:
	.quad	0                               # 0x0
	.quad	2031617                         # 0x1f0001
	.quad	2031873                         # 0x1f0101
	.quad	2032129                         # 0x1f0201
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem768_encaps_avx512.tail.13, 64

	.type	baskingspot_fastpq_mlkem768_encaps_avx512.tail.14,@object # @baskingspot_fastpq_mlkem768_encaps_avx512.tail.14
	.p2align	6, 0x0
baskingspot_fastpq_mlkem768_encaps_avx512.tail.14:
	.quad	0                               # 0x0
	.quad	2031618                         # 0x1f0002
	.quad	2031874                         # 0x1f0102
	.quad	2032130                         # 0x1f0202
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem768_encaps_avx512.tail.14, 64

	.type	baskingspot_fastpq_mlkem768_encaps_avx512.tail.15,@object # @baskingspot_fastpq_mlkem768_encaps_avx512.tail.15
	.p2align	6, 0x0
baskingspot_fastpq_mlkem768_encaps_avx512.tail.15:
	.quad	6                               # 0x6
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem768_encaps_avx512.tail.15, 64

	.type	baskingspot_fastpq_mlkem768_encaps_avx512.tail.16,@object # @baskingspot_fastpq_mlkem768_encaps_avx512.tail.16
	.p2align	6, 0x0
baskingspot_fastpq_mlkem768_encaps_avx512.tail.16:
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.quad	7938                            # 0x1f02
	.quad	7939                            # 0x1f03
	.quad	7940                            # 0x1f04
	.quad	7941                            # 0x1f05
	.quad	7942                            # 0x1f06
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem768_encaps_avx512.tail.16, 64

	.type	baskingspot_fastpq_mlkem768_encaps_prepared_avx512.tail,@object # @baskingspot_fastpq_mlkem768_encaps_prepared_avx512.tail
	.p2align	6, 0x0
baskingspot_fastpq_mlkem768_encaps_prepared_avx512.tail:
	.quad	6                               # 0x6
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem768_encaps_prepared_avx512.tail, 64

	.type	baskingspot_fastpq_mlkem768_encaps_prepared_avx512.tail.17,@object # @baskingspot_fastpq_mlkem768_encaps_prepared_avx512.tail.17
	.p2align	6, 0x0
baskingspot_fastpq_mlkem768_encaps_prepared_avx512.tail.17:
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.quad	7938                            # 0x1f02
	.quad	7939                            # 0x1f03
	.quad	7940                            # 0x1f04
	.quad	7941                            # 0x1f05
	.quad	7942                            # 0x1f06
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem768_encaps_prepared_avx512.tail.17, 64

	.type	baskingspot_fastpq_mlkem768_decaps_avx512.tail,@object # @baskingspot_fastpq_mlkem768_decaps_avx512.tail
	.p2align	6, 0x0
baskingspot_fastpq_mlkem768_decaps_avx512.tail:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.quad	2031872                         # 0x1f0100
	.quad	2032128                         # 0x1f0200
	.quad	2031617                         # 0x1f0001
	.quad	2031873                         # 0x1f0101
	.size	baskingspot_fastpq_mlkem768_decaps_avx512.tail, 64

	.type	baskingspot_fastpq_mlkem768_decaps_avx512.tail.18,@object # @baskingspot_fastpq_mlkem768_decaps_avx512.tail.18
	.p2align	6, 0x0
baskingspot_fastpq_mlkem768_decaps_avx512.tail.18:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	6                               # 0x6
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem768_decaps_avx512.tail.18, 64

	.type	baskingspot_fastpq_mlkem768_decaps_avx512.tail.19,@object # @baskingspot_fastpq_mlkem768_decaps_avx512.tail.19
	.p2align	6, 0x0
baskingspot_fastpq_mlkem768_decaps_avx512.tail.19:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	7939                            # 0x1f03
	.quad	7938                            # 0x1f02
	.quad	7937                            # 0x1f01
	.quad	7936                            # 0x1f00
	.size	baskingspot_fastpq_mlkem768_decaps_avx512.tail.19, 64

	.type	baskingspot_fastpq_mlkem768_decaps_avx512.tail.20,@object # @baskingspot_fastpq_mlkem768_decaps_avx512.tail.20
	.p2align	6, 0x0
baskingspot_fastpq_mlkem768_decaps_avx512.tail.20:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031618                         # 0x1f0002
	.quad	2032129                         # 0x1f0201
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem768_decaps_avx512.tail.20, 64

	.type	baskingspot_fastpq_mlkem768_decaps_avx512.tail.21,@object # @baskingspot_fastpq_mlkem768_decaps_avx512.tail.21
	.p2align	6, 0x0
baskingspot_fastpq_mlkem768_decaps_avx512.tail.21:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031874                         # 0x1f0102
	.quad	2032130                         # 0x1f0202
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem768_decaps_avx512.tail.21, 64

	.type	baskingspot_fastpq_mlkem768_decaps_avx512.tail.22,@object # @baskingspot_fastpq_mlkem768_decaps_avx512.tail.22
	.p2align	6, 0x0
baskingspot_fastpq_mlkem768_decaps_avx512.tail.22:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	7940                            # 0x1f04
	.quad	7941                            # 0x1f05
	.quad	7942                            # 0x1f06
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem768_decaps_avx512.tail.22, 64

	.type	baskingspot_fastpq_mlkem768_decaps_prepared_avx512.tail,@object # @baskingspot_fastpq_mlkem768_decaps_prepared_avx512.tail
	.p2align	6, 0x0
baskingspot_fastpq_mlkem768_decaps_prepared_avx512.tail:
	.quad	0                               # 0x0
	.quad	6                               # 0x6
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem768_decaps_prepared_avx512.tail, 64

	.type	baskingspot_fastpq_mlkem768_decaps_prepared_avx512.tail.23,@object # @baskingspot_fastpq_mlkem768_decaps_prepared_avx512.tail.23
	.p2align	6, 0x0
baskingspot_fastpq_mlkem768_decaps_prepared_avx512.tail.23:
	.quad	0                               # 0x0
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.quad	7938                            # 0x1f02
	.quad	7939                            # 0x1f03
	.quad	7940                            # 0x1f04
	.quad	7941                            # 0x1f05
	.quad	7942                            # 0x1f06
	.size	baskingspot_fastpq_mlkem768_decaps_prepared_avx512.tail.23, 64

	.type	baskingspot_fastpq_mlkem1024_encaps_avx512.tail,@object # @baskingspot_fastpq_mlkem1024_encaps_avx512.tail
	.p2align	6, 0x0
baskingspot_fastpq_mlkem1024_encaps_avx512.tail:
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.quad	2031872                         # 0x1f0100
	.quad	2032128                         # 0x1f0200
	.quad	2032384                         # 0x1f0300
	.quad	2031617                         # 0x1f0001
	.quad	2031873                         # 0x1f0101
	.quad	2032129                         # 0x1f0201
	.size	baskingspot_fastpq_mlkem1024_encaps_avx512.tail, 64

	.type	baskingspot_fastpq_mlkem1024_encaps_avx512.tail.24,@object # @baskingspot_fastpq_mlkem1024_encaps_avx512.tail.24
	.p2align	6, 0x0
baskingspot_fastpq_mlkem1024_encaps_avx512.tail.24:
	.quad	0                               # 0x0
	.quad	2032385                         # 0x1f0301
	.quad	2031618                         # 0x1f0002
	.quad	2031874                         # 0x1f0102
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem1024_encaps_avx512.tail.24, 64

	.type	baskingspot_fastpq_mlkem1024_encaps_avx512.tail.25,@object # @baskingspot_fastpq_mlkem1024_encaps_avx512.tail.25
	.p2align	6, 0x0
baskingspot_fastpq_mlkem1024_encaps_avx512.tail.25:
	.quad	0                               # 0x0
	.quad	2032130                         # 0x1f0202
	.quad	2032386                         # 0x1f0302
	.quad	2031619                         # 0x1f0003
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem1024_encaps_avx512.tail.25, 64

	.type	baskingspot_fastpq_mlkem1024_encaps_avx512.tail.26,@object # @baskingspot_fastpq_mlkem1024_encaps_avx512.tail.26
	.p2align	6, 0x0
baskingspot_fastpq_mlkem1024_encaps_avx512.tail.26:
	.quad	0                               # 0x0
	.quad	2031875                         # 0x1f0103
	.quad	2032131                         # 0x1f0203
	.quad	2032387                         # 0x1f0303
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem1024_encaps_avx512.tail.26, 64

	.type	baskingspot_fastpq_mlkem1024_encaps_avx512.tail.27,@object # @baskingspot_fastpq_mlkem1024_encaps_avx512.tail.27
	.p2align	6, 0x0
baskingspot_fastpq_mlkem1024_encaps_avx512.tail.27:
	.quad	6                               # 0x6
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem1024_encaps_avx512.tail.27, 64

	.type	baskingspot_fastpq_mlkem1024_encaps_avx512.tail.28,@object # @baskingspot_fastpq_mlkem1024_encaps_avx512.tail.28
	.p2align	6, 0x0
baskingspot_fastpq_mlkem1024_encaps_avx512.tail.28:
	.quad	7936                            # 0x1f00
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem1024_encaps_avx512.tail.28, 64

	.type	baskingspot_fastpq_mlkem1024_encaps_avx512.tail.29,@object # @baskingspot_fastpq_mlkem1024_encaps_avx512.tail.29
	.p2align	6, 0x0
baskingspot_fastpq_mlkem1024_encaps_avx512.tail.29:
	.quad	7937                            # 0x1f01
	.quad	7938                            # 0x1f02
	.quad	7939                            # 0x1f03
	.quad	7940                            # 0x1f04
	.quad	7941                            # 0x1f05
	.quad	7942                            # 0x1f06
	.quad	7943                            # 0x1f07
	.quad	7944                            # 0x1f08
	.size	baskingspot_fastpq_mlkem1024_encaps_avx512.tail.29, 64

	.type	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512.tail,@object # @baskingspot_fastpq_mlkem1024_encaps_prepared_avx512.tail
	.p2align	6, 0x0
baskingspot_fastpq_mlkem1024_encaps_prepared_avx512.tail:
	.quad	6                               # 0x6
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512.tail, 64

	.type	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512.tail.30,@object # @baskingspot_fastpq_mlkem1024_encaps_prepared_avx512.tail.30
	.p2align	6, 0x0
baskingspot_fastpq_mlkem1024_encaps_prepared_avx512.tail.30:
	.quad	7936                            # 0x1f00
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512.tail.30, 64

	.type	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512.tail.31,@object # @baskingspot_fastpq_mlkem1024_encaps_prepared_avx512.tail.31
	.p2align	6, 0x0
baskingspot_fastpq_mlkem1024_encaps_prepared_avx512.tail.31:
	.quad	7937                            # 0x1f01
	.quad	7938                            # 0x1f02
	.quad	7939                            # 0x1f03
	.quad	7940                            # 0x1f04
	.quad	7941                            # 0x1f05
	.quad	7942                            # 0x1f06
	.quad	7943                            # 0x1f07
	.quad	7944                            # 0x1f08
	.size	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512.tail.31, 64

	.type	baskingspot_fastpq_mlkem1024_decaps_avx512.tail,@object # @baskingspot_fastpq_mlkem1024_decaps_avx512.tail
	.p2align	6, 0x0
baskingspot_fastpq_mlkem1024_decaps_avx512.tail:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.quad	2031872                         # 0x1f0100
	.quad	2032128                         # 0x1f0200
	.quad	2032384                         # 0x1f0300
	.quad	2031617                         # 0x1f0001
	.quad	2031873                         # 0x1f0101
	.size	baskingspot_fastpq_mlkem1024_decaps_avx512.tail, 64

	.type	baskingspot_fastpq_mlkem1024_decaps_avx512.tail.32,@object # @baskingspot_fastpq_mlkem1024_decaps_avx512.tail.32
	.p2align	6, 0x0
baskingspot_fastpq_mlkem1024_decaps_avx512.tail.32:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2032129                         # 0x1f0201
	.quad	2032385                         # 0x1f0301
	.quad	2031618                         # 0x1f0002
	.quad	2031874                         # 0x1f0102
	.quad	2032130                         # 0x1f0202
	.quad	2032386                         # 0x1f0302
	.size	baskingspot_fastpq_mlkem1024_decaps_avx512.tail.32, 64

	.type	baskingspot_fastpq_mlkem1024_decaps_avx512.tail.33,@object # @baskingspot_fastpq_mlkem1024_decaps_avx512.tail.33
	.p2align	6, 0x0
baskingspot_fastpq_mlkem1024_decaps_avx512.tail.33:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	6                               # 0x6
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem1024_decaps_avx512.tail.33, 64

	.type	baskingspot_fastpq_mlkem1024_decaps_avx512.tail.34,@object # @baskingspot_fastpq_mlkem1024_decaps_avx512.tail.34
	.p2align	6, 0x0
baskingspot_fastpq_mlkem1024_decaps_avx512.tail.34:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.quad	7938                            # 0x1f02
	.quad	7939                            # 0x1f03
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem1024_decaps_avx512.tail.34, 64

	.type	baskingspot_fastpq_mlkem1024_decaps_avx512.tail.35,@object # @baskingspot_fastpq_mlkem1024_decaps_avx512.tail.35
	.p2align	6, 0x0
baskingspot_fastpq_mlkem1024_decaps_avx512.tail.35:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031619                         # 0x1f0003
	.quad	2031875                         # 0x1f0103
	.size	baskingspot_fastpq_mlkem1024_decaps_avx512.tail.35, 64

	.type	baskingspot_fastpq_mlkem1024_decaps_avx512.tail.36,@object # @baskingspot_fastpq_mlkem1024_decaps_avx512.tail.36
	.p2align	6, 0x0
baskingspot_fastpq_mlkem1024_decaps_avx512.tail.36:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	7940                            # 0x1f04
	.quad	7941                            # 0x1f05
	.quad	7942                            # 0x1f06
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem1024_decaps_avx512.tail.36, 64

	.type	baskingspot_fastpq_mlkem1024_decaps_avx512.tail.37,@object # @baskingspot_fastpq_mlkem1024_decaps_avx512.tail.37
	.p2align	6, 0x0
baskingspot_fastpq_mlkem1024_decaps_avx512.tail.37:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	7944                            # 0x1f08
	.quad	7943                            # 0x1f07
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem1024_decaps_avx512.tail.37, 64

	.type	baskingspot_fastpq_mlkem1024_decaps_avx512.tail.38,@object # @baskingspot_fastpq_mlkem1024_decaps_avx512.tail.38
	.p2align	6, 0x0
baskingspot_fastpq_mlkem1024_decaps_avx512.tail.38:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2032387                         # 0x1f0303
	.quad	2032131                         # 0x1f0203
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem1024_decaps_avx512.tail.38, 64

	.type	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512.tail,@object # @baskingspot_fastpq_mlkem1024_decaps_prepared_avx512.tail
	.p2align	6, 0x0
baskingspot_fastpq_mlkem1024_decaps_prepared_avx512.tail:
	.quad	0                               # 0x0
	.quad	6                               # 0x6
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512.tail, 64

	.type	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512.tail.39,@object # @baskingspot_fastpq_mlkem1024_decaps_prepared_avx512.tail.39
	.p2align	6, 0x0
baskingspot_fastpq_mlkem1024_decaps_prepared_avx512.tail.39:
	.quad	0                               # 0x0
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.quad	7938                            # 0x1f02
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512.tail.39, 64

	.type	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512.tail.40,@object # @baskingspot_fastpq_mlkem1024_decaps_prepared_avx512.tail.40
	.p2align	6, 0x0
baskingspot_fastpq_mlkem1024_decaps_prepared_avx512.tail.40:
	.quad	0                               # 0x0
	.quad	7939                            # 0x1f03
	.quad	7940                            # 0x1f04
	.quad	7941                            # 0x1f05
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512.tail.40, 64

	.type	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512.tail.41,@object # @baskingspot_fastpq_mlkem1024_decaps_prepared_avx512.tail.41
	.p2align	6, 0x0
baskingspot_fastpq_mlkem1024_decaps_prepared_avx512.tail.41:
	.quad	0                               # 0x0
	.quad	7942                            # 0x1f06
	.quad	7943                            # 0x1f07
	.quad	7944                            # 0x1f08
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512.tail.41, 64

	.type	generate2.tail,@object          # @generate2.tail
	.p2align	6, 0x0
generate2.tail:
	.quad	1538                            # 0x602
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate2.tail, 64

	.type	generate2.tail.42,@object       # @generate2.tail.42
	.p2align	6, 0x0
generate2.tail.42:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	7939                            # 0x1f03
	.quad	7938                            # 0x1f02
	.quad	7937                            # 0x1f01
	.quad	7936                            # 0x1f00
	.size	generate2.tail.42, 64

	.type	generate2.tail.43,@object       # @generate2.tail.43
	.p2align	6, 0x0
generate2.tail.43:
	.quad	2031873                         # 0x1f0101
	.quad	2031872                         # 0x1f0100
	.quad	2031617                         # 0x1f0001
	.quad	2031616                         # 0x1f0000
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate2.tail.43, 64

	.type	prepare2.tail,@object           # @prepare2.tail
	.p2align	6, 0x0
prepare2.tail:
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.quad	2031872                         # 0x1f0100
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	prepare2.tail, 64

	.type	prepare2.tail.44,@object        # @prepare2.tail.44
	.p2align	6, 0x0
prepare2.tail.44:
	.quad	0                               # 0x0
	.quad	2031617                         # 0x1f0001
	.quad	2031873                         # 0x1f0101
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	prepare2.tail.44, 64

	.type	generate3.tail,@object          # @generate3.tail
	.p2align	6, 0x0
generate3.tail:
	.quad	1539                            # 0x603
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate3.tail, 64

	.type	generate3.tail.45,@object       # @generate3.tail.45
	.p2align	6, 0x0
generate3.tail.45:
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate3.tail.45, 64

	.type	generate3.tail.46,@object       # @generate3.tail.46
	.p2align	6, 0x0
generate3.tail.46:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031872                         # 0x1f0100
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.size	generate3.tail.46, 64

	.type	generate3.tail.47,@object       # @generate3.tail.47
	.p2align	6, 0x0
generate3.tail.47:
	.quad	7938                            # 0x1f02
	.quad	7939                            # 0x1f03
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate3.tail.47, 64

	.type	generate3.tail.48,@object       # @generate3.tail.48
	.p2align	6, 0x0
generate3.tail.48:
	.quad	7940                            # 0x1f04
	.quad	7941                            # 0x1f05
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate3.tail.48, 64

	.type	generate3.tail.49,@object       # @generate3.tail.49
	.p2align	6, 0x0
generate3.tail.49:
	.quad	0                               # 0x0
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.quad	2032130                         # 0x1f0202
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate3.tail.49, 64

	.type	prepare3.tail,@object           # @prepare3.tail
	.p2align	6, 0x0
prepare3.tail:
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.quad	2031872                         # 0x1f0100
	.quad	2032128                         # 0x1f0200
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	prepare3.tail, 64

	.type	prepare3.tail.50,@object        # @prepare3.tail.50
	.p2align	6, 0x0
prepare3.tail.50:
	.quad	0                               # 0x0
	.quad	2031617                         # 0x1f0001
	.quad	2031873                         # 0x1f0101
	.quad	2032129                         # 0x1f0201
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	prepare3.tail.50, 64

	.type	prepare3.tail.51,@object        # @prepare3.tail.51
	.p2align	6, 0x0
prepare3.tail.51:
	.quad	0                               # 0x0
	.quad	2031618                         # 0x1f0002
	.quad	2031874                         # 0x1f0102
	.quad	2032130                         # 0x1f0202
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	prepare3.tail.51, 64

	.type	generate4.tail,@object          # @generate4.tail
	.p2align	6, 0x0
generate4.tail:
	.quad	1540                            # 0x604
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate4.tail, 64

	.type	generate4.tail.52,@object       # @generate4.tail.52
	.p2align	6, 0x0
generate4.tail.52:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.quad	2031872                         # 0x1f0100
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.quad	2031875                         # 0x1f0103
	.size	generate4.tail.52, 64

	.type	generate4.tail.53,@object       # @generate4.tail.53
	.p2align	6, 0x0
generate4.tail.53:
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.quad	7938                            # 0x1f02
	.quad	7939                            # 0x1f03
	.quad	7940                            # 0x1f04
	.quad	7941                            # 0x1f05
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate4.tail.53, 64

	.type	generate4.tail.54,@object       # @generate4.tail.54
	.p2align	6, 0x0
generate4.tail.54:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.size	generate4.tail.54, 64

	.type	generate4.tail.55,@object       # @generate4.tail.55
	.p2align	6, 0x0
generate4.tail.55:
	.quad	0                               # 0x0
	.quad	2032130                         # 0x1f0202
	.quad	2032131                         # 0x1f0203
	.quad	2032384                         # 0x1f0300
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate4.tail.55, 64

	.type	generate4.tail.56,@object       # @generate4.tail.56
	.p2align	6, 0x0
generate4.tail.56:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	7942                            # 0x1f06
	.quad	7943                            # 0x1f07
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate4.tail.56, 64

	.type	generate4.tail.57,@object       # @generate4.tail.57
	.p2align	6, 0x0
generate4.tail.57:
	.quad	0                               # 0x0
	.quad	2032385                         # 0x1f0301
	.quad	2032386                         # 0x1f0302
	.quad	2032387                         # 0x1f0303
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate4.tail.57, 64

	.type	prepare4.tail,@object           # @prepare4.tail
	.p2align	6, 0x0
prepare4.tail:
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.quad	2031872                         # 0x1f0100
	.quad	2032128                         # 0x1f0200
	.quad	2032384                         # 0x1f0300
	.quad	2031617                         # 0x1f0001
	.quad	2031873                         # 0x1f0101
	.quad	2032129                         # 0x1f0201
	.size	prepare4.tail, 64

	.type	prepare4.tail.58,@object        # @prepare4.tail.58
	.p2align	6, 0x0
prepare4.tail.58:
	.quad	0                               # 0x0
	.quad	2032385                         # 0x1f0301
	.quad	2031618                         # 0x1f0002
	.quad	2031874                         # 0x1f0102
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	prepare4.tail.58, 64

	.type	prepare4.tail.59,@object        # @prepare4.tail.59
	.p2align	6, 0x0
prepare4.tail.59:
	.quad	0                               # 0x0
	.quad	2032130                         # 0x1f0202
	.quad	2032386                         # 0x1f0302
	.quad	2031619                         # 0x1f0003
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	prepare4.tail.59, 64

	.type	prepare4.tail.60,@object        # @prepare4.tail.60
	.p2align	6, 0x0
prepare4.tail.60:
	.quad	0                               # 0x0
	.quad	2031875                         # 0x1f0103
	.quad	2032131                         # 0x1f0203
	.quad	2032387                         # 0x1f0303
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	prepare4.tail.60, 64

	.type	generate44.tail,@object         # @generate44.tail
	.p2align	6, 0x0
generate44.tail:
	.quad	2032644                         # 0x1f0404
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate44.tail, 64

	.type	generate44.tail.61,@object      # @generate44.tail.61
	.p2align	6, 0x0
generate44.tail.61:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.quad	2031872                         # 0x1f0100
	.size	generate44.tail.61, 64

	.type	generate44.tail.62,@object      # @generate44.tail.62
	.p2align	6, 0x0
generate44.tail.62:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate44.tail.62, 64

	.type	generate44.tail.63,@object      # @generate44.tail.63
	.p2align	6, 0x0
generate44.tail.63:
	.quad	2031619                         # 0x1f0003
	.quad	2031620                         # 0x1f0004
	.quad	2031621                         # 0x1f0005
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate44.tail.63, 64

	.type	generate44.tail.64,@object      # @generate44.tail.64
	.p2align	6, 0x0
generate44.tail.64:
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.quad	2031875                         # 0x1f0103
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate44.tail.64, 64

	.type	generate44.tail.65,@object      # @generate44.tail.65
	.p2align	6, 0x0
generate44.tail.65:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.quad	2032130                         # 0x1f0202
	.quad	2032131                         # 0x1f0203
	.quad	2032384                         # 0x1f0300
	.size	generate44.tail.65, 64

	.type	generate44.tail.66,@object      # @generate44.tail.66
	.p2align	6, 0x0
generate44.tail.66:
	.quad	0                               # 0x0
	.quad	2031622                         # 0x1f0006
	.quad	2031623                         # 0x1f0007
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate44.tail.66, 64

	.type	generate44.tail.67,@object      # @generate44.tail.67
	.p2align	6, 0x0
generate44.tail.67:
	.quad	0                               # 0x0
	.quad	2032385                         # 0x1f0301
	.quad	2032386                         # 0x1f0302
	.quad	2032387                         # 0x1f0303
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate44.tail.67, 64

	.type	expand44.tail,@object           # @expand44.tail
	.p2align	6, 0x0
expand44.tail:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.quad	2031872                         # 0x1f0100
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.quad	2031875                         # 0x1f0103
	.size	expand44.tail, 64

	.type	expand44.tail.68,@object        # @expand44.tail.68
	.p2align	6, 0x0
expand44.tail.68:
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.quad	2032130                         # 0x1f0202
	.quad	2032131                         # 0x1f0203
	.quad	2032384                         # 0x1f0300
	.quad	2032385                         # 0x1f0301
	.quad	2032386                         # 0x1f0302
	.quad	2032387                         # 0x1f0303
	.size	expand44.tail.68, 64

	.type	sign44.tail,@object             # @sign44.tail
	.p2align	6, 0x0
sign44.tail:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.quad	2031872                         # 0x1f0100
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.quad	2031875                         # 0x1f0103
	.size	sign44.tail, 64

	.type	sign44.tail.69,@object          # @sign44.tail.69
	.p2align	6, 0x0
sign44.tail.69:
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.quad	2032130                         # 0x1f0202
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	sign44.tail.69, 64

	.type	sign44.tail.71,@object          # @sign44.tail.71
	.p2align	6, 0x0
sign44.tail.71:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2032131                         # 0x1f0203
	.quad	2032384                         # 0x1f0300
	.quad	2032385                         # 0x1f0301
	.quad	2032386                         # 0x1f0302
	.quad	2032387                         # 0x1f0303
	.size	sign44.tail.71, 64

	.type	sign44.tail.72,@object          # @sign44.tail.72
	.p2align	6, 0x0
sign44.tail.72:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	sign44.tail.72, 64

	.type	verify44.tail,@object           # @verify44.tail
	.p2align	6, 0x0
verify44.tail:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.quad	2031872                         # 0x1f0100
	.quad	2031873                         # 0x1f0101
	.size	verify44.tail, 64

	.type	verify44.tail.74,@object        # @verify44.tail.74
	.p2align	6, 0x0
verify44.tail.74:
	.quad	0                               # 0x0
	.quad	2031874                         # 0x1f0102
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	verify44.tail.74, 64

	.type	verify44.tail.75,@object        # @verify44.tail.75
	.p2align	6, 0x0
verify44.tail.75:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031875                         # 0x1f0103
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.quad	2032130                         # 0x1f0202
	.quad	2032131                         # 0x1f0203
	.quad	2032384                         # 0x1f0300
	.size	verify44.tail.75, 64

	.type	verify44.tail.76,@object        # @verify44.tail.76
	.p2align	6, 0x0
verify44.tail.76:
	.quad	0                               # 0x0
	.quad	2032385                         # 0x1f0301
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	verify44.tail.76, 64

	.type	verify44.tail.77,@object        # @verify44.tail.77
	.p2align	6, 0x0
verify44.tail.77:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2032386                         # 0x1f0302
	.quad	2032387                         # 0x1f0303
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	verify44.tail.77, 64

	.type	generate65.tail,@object         # @generate65.tail
	.p2align	6, 0x0
generate65.tail:
	.quad	2032902                         # 0x1f0506
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate65.tail, 64

	.type	generate65.tail.80,@object      # @generate65.tail.80
	.p2align	6, 0x0
generate65.tail.80:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.quad	2031620                         # 0x1f0004
	.quad	2031872                         # 0x1f0100
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.size	generate65.tail.80, 64

	.type	generate65.tail.81,@object      # @generate65.tail.81
	.p2align	6, 0x0
generate65.tail.81:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.quad	2031620                         # 0x1f0004
	.quad	2031621                         # 0x1f0005
	.quad	2031622                         # 0x1f0006
	.quad	2031623                         # 0x1f0007
	.size	generate65.tail.81, 64

	.type	generate65.tail.82,@object      # @generate65.tail.82
	.p2align	6, 0x0
generate65.tail.82:
	.quad	2031875                         # 0x1f0103
	.quad	2031876                         # 0x1f0104
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.quad	2032130                         # 0x1f0202
	.quad	2032131                         # 0x1f0203
	.quad	2032132                         # 0x1f0204
	.quad	2032384                         # 0x1f0300
	.size	generate65.tail.82, 64

	.type	generate65.tail.83,@object      # @generate65.tail.83
	.p2align	6, 0x0
generate65.tail.83:
	.quad	0                               # 0x0
	.quad	2032385                         # 0x1f0301
	.quad	2032386                         # 0x1f0302
	.quad	2032387                         # 0x1f0303
	.quad	2032388                         # 0x1f0304
	.quad	2032640                         # 0x1f0400
	.quad	2032641                         # 0x1f0401
	.quad	2032642                         # 0x1f0402
	.size	generate65.tail.83, 64

	.type	generate65.tail.84,@object      # @generate65.tail.84
	.p2align	6, 0x0
generate65.tail.84:
	.quad	2031624                         # 0x1f0008
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate65.tail.84, 64

	.type	generate65.tail.85,@object      # @generate65.tail.85
	.p2align	6, 0x0
generate65.tail.85:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2032643                         # 0x1f0403
	.quad	2032644                         # 0x1f0404
	.quad	2032896                         # 0x1f0500
	.quad	2032897                         # 0x1f0501
	.quad	2032898                         # 0x1f0502
	.size	generate65.tail.85, 64

	.type	generate65.tail.86,@object      # @generate65.tail.86
	.p2align	6, 0x0
generate65.tail.86:
	.quad	0                               # 0x0
	.quad	2031625                         # 0x1f0009
	.quad	2031626                         # 0x1f000a
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate65.tail.86, 64

	.type	generate65.tail.87,@object      # @generate65.tail.87
	.p2align	6, 0x0
generate65.tail.87:
	.quad	0                               # 0x0
	.quad	2032899                         # 0x1f0503
	.quad	2032900                         # 0x1f0504
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate65.tail.87, 64

	.type	expand65.tail,@object           # @expand65.tail
	.p2align	6, 0x0
expand65.tail:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.quad	2031620                         # 0x1f0004
	.quad	2031872                         # 0x1f0100
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.size	expand65.tail, 64

	.type	expand65.tail.88,@object        # @expand65.tail.88
	.p2align	6, 0x0
expand65.tail.88:
	.quad	2031875                         # 0x1f0103
	.quad	2031876                         # 0x1f0104
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.quad	2032130                         # 0x1f0202
	.quad	2032131                         # 0x1f0203
	.quad	2032132                         # 0x1f0204
	.quad	2032384                         # 0x1f0300
	.size	expand65.tail.88, 64

	.type	expand65.tail.89,@object        # @expand65.tail.89
	.p2align	6, 0x0
expand65.tail.89:
	.quad	2032385                         # 0x1f0301
	.quad	2032386                         # 0x1f0302
	.quad	2032387                         # 0x1f0303
	.quad	2032388                         # 0x1f0304
	.quad	2032640                         # 0x1f0400
	.quad	2032641                         # 0x1f0401
	.quad	2032642                         # 0x1f0402
	.quad	2032643                         # 0x1f0403
	.size	expand65.tail.89, 64

	.type	expand65.tail.90,@object        # @expand65.tail.90
	.p2align	6, 0x0
expand65.tail.90:
	.quad	2032644                         # 0x1f0404
	.quad	2032896                         # 0x1f0500
	.quad	2032897                         # 0x1f0501
	.quad	2032898                         # 0x1f0502
	.quad	2032899                         # 0x1f0503
	.quad	2032900                         # 0x1f0504
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	expand65.tail.90, 64

	.type	sign65.tail,@object             # @sign65.tail
	.p2align	6, 0x0
sign65.tail:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.quad	2031620                         # 0x1f0004
	.quad	2031872                         # 0x1f0100
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.size	sign65.tail, 64

	.type	sign65.tail.91,@object          # @sign65.tail.91
	.p2align	6, 0x0
sign65.tail.91:
	.quad	2031875                         # 0x1f0103
	.quad	2031876                         # 0x1f0104
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.quad	2032130                         # 0x1f0202
	.quad	2032131                         # 0x1f0203
	.quad	2032132                         # 0x1f0204
	.quad	2032384                         # 0x1f0300
	.size	sign65.tail.91, 64

	.type	sign65.tail.92,@object          # @sign65.tail.92
	.p2align	6, 0x0
sign65.tail.92:
	.quad	0                               # 0x0
	.quad	2032385                         # 0x1f0301
	.quad	2032386                         # 0x1f0302
	.quad	2032387                         # 0x1f0303
	.quad	2032388                         # 0x1f0304
	.quad	2032640                         # 0x1f0400
	.quad	2032641                         # 0x1f0401
	.quad	2032642                         # 0x1f0402
	.size	sign65.tail.92, 64

	.type	sign65.tail.94,@object          # @sign65.tail.94
	.p2align	6, 0x0
sign65.tail.94:
	.quad	2032643                         # 0x1f0403
	.quad	2032644                         # 0x1f0404
	.quad	2032896                         # 0x1f0500
	.quad	2032897                         # 0x1f0501
	.quad	2032898                         # 0x1f0502
	.quad	2032899                         # 0x1f0503
	.quad	2032900                         # 0x1f0504
	.quad	0                               # 0x0
	.size	sign65.tail.94, 64

	.type	sign65.tail.95,@object          # @sign65.tail.95
	.p2align	6, 0x0
sign65.tail.95:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.size	sign65.tail.95, 64

	.type	sign65.tail.96,@object          # @sign65.tail.96
	.p2align	6, 0x0
sign65.tail.96:
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.quad	2031620                         # 0x1f0004
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	sign65.tail.96, 64

	.type	verify65.tail,@object           # @verify65.tail
	.p2align	6, 0x0
verify65.tail:
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.quad	2031620                         # 0x1f0004
	.quad	2031872                         # 0x1f0100
	.quad	2031873                         # 0x1f0101
	.size	verify65.tail, 64

	.type	verify65.tail.98,@object        # @verify65.tail.98
	.p2align	6, 0x0
verify65.tail.98:
	.quad	0                               # 0x0
	.quad	2031874                         # 0x1f0102
	.quad	2031875                         # 0x1f0103
	.quad	2031876                         # 0x1f0104
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.quad	2032130                         # 0x1f0202
	.quad	2032131                         # 0x1f0203
	.size	verify65.tail.98, 64

	.type	verify65.tail.99,@object        # @verify65.tail.99
	.p2align	6, 0x0
verify65.tail.99:
	.quad	0                               # 0x0
	.quad	2032132                         # 0x1f0204
	.quad	2032384                         # 0x1f0300
	.quad	2032385                         # 0x1f0301
	.quad	2032386                         # 0x1f0302
	.quad	2032387                         # 0x1f0303
	.quad	2032388                         # 0x1f0304
	.quad	2032640                         # 0x1f0400
	.size	verify65.tail.99, 64

	.type	verify65.tail.100,@object       # @verify65.tail.100
	.p2align	6, 0x0
verify65.tail.100:
	.quad	0                               # 0x0
	.quad	2032641                         # 0x1f0401
	.quad	2032642                         # 0x1f0402
	.quad	2032643                         # 0x1f0403
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	verify65.tail.100, 64

	.type	verify65.tail.101,@object       # @verify65.tail.101
	.p2align	6, 0x0
verify65.tail.101:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2032644                         # 0x1f0404
	.quad	2032896                         # 0x1f0500
	.quad	2032897                         # 0x1f0501
	.quad	2032898                         # 0x1f0502
	.size	verify65.tail.101, 64

	.type	verify65.tail.103,@object       # @verify65.tail.103
	.p2align	6, 0x0
verify65.tail.103:
	.quad	0                               # 0x0
	.quad	2032899                         # 0x1f0503
	.quad	2032900                         # 0x1f0504
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	verify65.tail.103, 64

	.type	generate87.tail,@object         # @generate87.tail
	.p2align	6, 0x0
generate87.tail:
	.quad	2033416                         # 0x1f0708
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate87.tail, 64

	.type	generate87.tail.105,@object     # @generate87.tail.105
	.p2align	6, 0x0
generate87.tail.105:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.quad	2031620                         # 0x1f0004
	.quad	2031621                         # 0x1f0005
	.quad	2031622                         # 0x1f0006
	.quad	2031872                         # 0x1f0100
	.size	generate87.tail.105, 64

	.type	generate87.tail.106,@object     # @generate87.tail.106
	.p2align	6, 0x0
generate87.tail.106:
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.quad	2031875                         # 0x1f0103
	.quad	2031876                         # 0x1f0104
	.quad	2031877                         # 0x1f0105
	.quad	2031878                         # 0x1f0106
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate87.tail.106, 64

	.type	generate87.tail.107,@object     # @generate87.tail.107
	.p2align	6, 0x0
generate87.tail.107:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.size	generate87.tail.107, 64

	.type	generate87.tail.108,@object     # @generate87.tail.108
	.p2align	6, 0x0
generate87.tail.108:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.size	generate87.tail.108, 64

	.type	generate87.tail.109,@object     # @generate87.tail.109
	.p2align	6, 0x0
generate87.tail.109:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031620                         # 0x1f0004
	.quad	2031621                         # 0x1f0005
	.size	generate87.tail.109, 64

	.type	generate87.tail.110,@object     # @generate87.tail.110
	.p2align	6, 0x0
generate87.tail.110:
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.quad	2032130                         # 0x1f0202
	.quad	2032131                         # 0x1f0203
	.quad	2032132                         # 0x1f0204
	.quad	2032133                         # 0x1f0205
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate87.tail.110, 64

	.type	generate87.tail.111,@object     # @generate87.tail.111
	.p2align	6, 0x0
generate87.tail.111:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031622                         # 0x1f0006
	.quad	2031623                         # 0x1f0007
	.size	generate87.tail.111, 64

	.type	generate87.tail.112,@object     # @generate87.tail.112
	.p2align	6, 0x0
generate87.tail.112:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031624                         # 0x1f0008
	.quad	2031625                         # 0x1f0009
	.size	generate87.tail.112, 64

	.type	generate87.tail.113,@object     # @generate87.tail.113
	.p2align	6, 0x0
generate87.tail.113:
	.quad	2032134                         # 0x1f0206
	.quad	2032384                         # 0x1f0300
	.quad	2032385                         # 0x1f0301
	.quad	2032386                         # 0x1f0302
	.quad	2032387                         # 0x1f0303
	.quad	2032388                         # 0x1f0304
	.quad	2032389                         # 0x1f0305
	.quad	2032390                         # 0x1f0306
	.size	generate87.tail.113, 64

	.type	generate87.tail.114,@object     # @generate87.tail.114
	.p2align	6, 0x0
generate87.tail.114:
	.quad	0                               # 0x0
	.quad	2032640                         # 0x1f0400
	.quad	2032641                         # 0x1f0401
	.quad	2032642                         # 0x1f0402
	.quad	2032643                         # 0x1f0403
	.quad	2032644                         # 0x1f0404
	.quad	2032645                         # 0x1f0405
	.quad	2032646                         # 0x1f0406
	.size	generate87.tail.114, 64

	.type	generate87.tail.115,@object     # @generate87.tail.115
	.p2align	6, 0x0
generate87.tail.115:
	.quad	2031626                         # 0x1f000a
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate87.tail.115, 64

	.type	generate87.tail.116,@object     # @generate87.tail.116
	.p2align	6, 0x0
generate87.tail.116:
	.quad	2031627                         # 0x1f000b
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate87.tail.116, 64

	.type	generate87.tail.117,@object     # @generate87.tail.117
	.p2align	6, 0x0
generate87.tail.117:
	.quad	2031628                         # 0x1f000c
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate87.tail.117, 64

	.type	generate87.tail.118,@object     # @generate87.tail.118
	.p2align	6, 0x0
generate87.tail.118:
	.quad	0                               # 0x0
	.quad	2032896                         # 0x1f0500
	.quad	2032897                         # 0x1f0501
	.quad	2032898                         # 0x1f0502
	.quad	2032899                         # 0x1f0503
	.quad	2032900                         # 0x1f0504
	.quad	2032901                         # 0x1f0505
	.quad	2032902                         # 0x1f0506
	.size	generate87.tail.118, 64

	.type	generate87.tail.119,@object     # @generate87.tail.119
	.p2align	6, 0x0
generate87.tail.119:
	.quad	0                               # 0x0
	.quad	2033152                         # 0x1f0600
	.quad	2033153                         # 0x1f0601
	.quad	2033154                         # 0x1f0602
	.quad	2033155                         # 0x1f0603
	.quad	2033156                         # 0x1f0604
	.quad	2033157                         # 0x1f0605
	.quad	2033158                         # 0x1f0606
	.size	generate87.tail.119, 64

	.type	generate87.tail.120,@object     # @generate87.tail.120
	.p2align	6, 0x0
generate87.tail.120:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2033408                         # 0x1f0700
	.quad	2033409                         # 0x1f0701
	.quad	2033410                         # 0x1f0702
	.quad	2033411                         # 0x1f0703
	.quad	2033412                         # 0x1f0704
	.size	generate87.tail.120, 64

	.type	generate87.tail.121,@object     # @generate87.tail.121
	.p2align	6, 0x0
generate87.tail.121:
	.quad	0                               # 0x0
	.quad	2031629                         # 0x1f000d
	.quad	2031630                         # 0x1f000e
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate87.tail.121, 64

	.type	generate87.tail.122,@object     # @generate87.tail.122
	.p2align	6, 0x0
generate87.tail.122:
	.quad	0                               # 0x0
	.quad	2033413                         # 0x1f0705
	.quad	2033414                         # 0x1f0706
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate87.tail.122, 64

	.type	expand87.tail,@object           # @expand87.tail
	.p2align	6, 0x0
expand87.tail:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.quad	2031620                         # 0x1f0004
	.quad	2031621                         # 0x1f0005
	.quad	2031622                         # 0x1f0006
	.quad	2031872                         # 0x1f0100
	.size	expand87.tail, 64

	.type	expand87.tail.123,@object       # @expand87.tail.123
	.p2align	6, 0x0
expand87.tail.123:
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.quad	2031875                         # 0x1f0103
	.quad	2031876                         # 0x1f0104
	.quad	2031877                         # 0x1f0105
	.quad	2031878                         # 0x1f0106
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.size	expand87.tail.123, 64

	.type	expand87.tail.124,@object       # @expand87.tail.124
	.p2align	6, 0x0
expand87.tail.124:
	.quad	2032130                         # 0x1f0202
	.quad	2032131                         # 0x1f0203
	.quad	2032132                         # 0x1f0204
	.quad	2032133                         # 0x1f0205
	.quad	2032134                         # 0x1f0206
	.quad	2032384                         # 0x1f0300
	.quad	2032385                         # 0x1f0301
	.quad	2032386                         # 0x1f0302
	.size	expand87.tail.124, 64

	.type	expand87.tail.125,@object       # @expand87.tail.125
	.p2align	6, 0x0
expand87.tail.125:
	.quad	2032387                         # 0x1f0303
	.quad	2032388                         # 0x1f0304
	.quad	2032389                         # 0x1f0305
	.quad	2032390                         # 0x1f0306
	.quad	2032640                         # 0x1f0400
	.quad	2032641                         # 0x1f0401
	.quad	2032642                         # 0x1f0402
	.quad	2032643                         # 0x1f0403
	.size	expand87.tail.125, 64

	.type	expand87.tail.126,@object       # @expand87.tail.126
	.p2align	6, 0x0
expand87.tail.126:
	.quad	2032644                         # 0x1f0404
	.quad	2032645                         # 0x1f0405
	.quad	2032646                         # 0x1f0406
	.quad	2032896                         # 0x1f0500
	.quad	2032897                         # 0x1f0501
	.quad	2032898                         # 0x1f0502
	.quad	2032899                         # 0x1f0503
	.quad	2032900                         # 0x1f0504
	.size	expand87.tail.126, 64

	.type	expand87.tail.127,@object       # @expand87.tail.127
	.p2align	6, 0x0
expand87.tail.127:
	.quad	2032901                         # 0x1f0505
	.quad	2032902                         # 0x1f0506
	.quad	2033152                         # 0x1f0600
	.quad	2033153                         # 0x1f0601
	.quad	2033154                         # 0x1f0602
	.quad	2033155                         # 0x1f0603
	.quad	2033156                         # 0x1f0604
	.quad	2033157                         # 0x1f0605
	.size	expand87.tail.127, 64

	.type	expand87.tail.128,@object       # @expand87.tail.128
	.p2align	6, 0x0
expand87.tail.128:
	.quad	2033158                         # 0x1f0606
	.quad	2033408                         # 0x1f0700
	.quad	2033409                         # 0x1f0701
	.quad	2033410                         # 0x1f0702
	.quad	2033411                         # 0x1f0703
	.quad	2033412                         # 0x1f0704
	.quad	2033413                         # 0x1f0705
	.quad	2033414                         # 0x1f0706
	.size	expand87.tail.128, 64

	.type	sign87.tail,@object             # @sign87.tail
	.p2align	6, 0x0
sign87.tail:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.quad	2031620                         # 0x1f0004
	.quad	2031621                         # 0x1f0005
	.quad	2031622                         # 0x1f0006
	.quad	2031872                         # 0x1f0100
	.size	sign87.tail, 64

	.type	sign87.tail.129,@object         # @sign87.tail.129
	.p2align	6, 0x0
sign87.tail.129:
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.quad	2031875                         # 0x1f0103
	.quad	2031876                         # 0x1f0104
	.quad	2031877                         # 0x1f0105
	.quad	2031878                         # 0x1f0106
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.size	sign87.tail.129, 64

	.type	sign87.tail.130,@object         # @sign87.tail.130
	.p2align	6, 0x0
sign87.tail.130:
	.quad	2032130                         # 0x1f0202
	.quad	2032131                         # 0x1f0203
	.quad	2032132                         # 0x1f0204
	.quad	2032133                         # 0x1f0205
	.quad	2032134                         # 0x1f0206
	.quad	2032384                         # 0x1f0300
	.quad	2032385                         # 0x1f0301
	.quad	2032386                         # 0x1f0302
	.size	sign87.tail.130, 64

	.type	sign87.tail.131,@object         # @sign87.tail.131
	.p2align	6, 0x0
sign87.tail.131:
	.quad	2032387                         # 0x1f0303
	.quad	2032388                         # 0x1f0304
	.quad	2032389                         # 0x1f0305
	.quad	2032390                         # 0x1f0306
	.quad	2032640                         # 0x1f0400
	.quad	2032641                         # 0x1f0401
	.quad	2032642                         # 0x1f0402
	.quad	2032643                         # 0x1f0403
	.size	sign87.tail.131, 64

	.type	sign87.tail.132,@object         # @sign87.tail.132
	.p2align	6, 0x0
sign87.tail.132:
	.quad	2032644                         # 0x1f0404
	.quad	2032645                         # 0x1f0405
	.quad	2032646                         # 0x1f0406
	.quad	2032896                         # 0x1f0500
	.quad	2032897                         # 0x1f0501
	.quad	2032898                         # 0x1f0502
	.quad	2032899                         # 0x1f0503
	.quad	2032900                         # 0x1f0504
	.size	sign87.tail.132, 64

	.type	sign87.tail.133,@object         # @sign87.tail.133
	.p2align	6, 0x0
sign87.tail.133:
	.quad	2032901                         # 0x1f0505
	.quad	2032902                         # 0x1f0506
	.quad	2033152                         # 0x1f0600
	.quad	2033153                         # 0x1f0601
	.quad	2033154                         # 0x1f0602
	.quad	2033155                         # 0x1f0603
	.quad	2033156                         # 0x1f0604
	.quad	2033157                         # 0x1f0605
	.size	sign87.tail.133, 64

	.type	sign87.tail.134,@object         # @sign87.tail.134
	.p2align	6, 0x0
sign87.tail.134:
	.quad	0                               # 0x0
	.quad	2033158                         # 0x1f0606
	.quad	2033408                         # 0x1f0700
	.quad	2033409                         # 0x1f0701
	.quad	2033410                         # 0x1f0702
	.quad	2033411                         # 0x1f0703
	.quad	2033412                         # 0x1f0704
	.quad	2033413                         # 0x1f0705
	.size	sign87.tail.134, 64

	.type	sign87.tail.136,@object         # @sign87.tail.136
	.p2align	6, 0x0
sign87.tail.136:
	.quad	2033414                         # 0x1f0706
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	sign87.tail.136, 64

	.type	sign87.tail.137,@object         # @sign87.tail.137
	.p2align	6, 0x0
sign87.tail.137:
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.quad	2031620                         # 0x1f0004
	.quad	2031621                         # 0x1f0005
	.quad	2031622                         # 0x1f0006
	.size	sign87.tail.137, 64

	.type	verify87.tail,@object           # @verify87.tail
	.p2align	6, 0x0
verify87.tail:
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.quad	2031620                         # 0x1f0004
	.quad	2031621                         # 0x1f0005
	.quad	2031622                         # 0x1f0006
	.size	verify87.tail, 64

	.type	verify87.tail.138,@object       # @verify87.tail.138
	.p2align	6, 0x0
verify87.tail.138:
	.quad	0                               # 0x0
	.quad	2031872                         # 0x1f0100
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.quad	2031875                         # 0x1f0103
	.quad	2031876                         # 0x1f0104
	.quad	2031877                         # 0x1f0105
	.quad	2031878                         # 0x1f0106
	.size	verify87.tail.138, 64

	.type	verify87.tail.139,@object       # @verify87.tail.139
	.p2align	6, 0x0
verify87.tail.139:
	.quad	0                               # 0x0
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.quad	2032130                         # 0x1f0202
	.quad	2032131                         # 0x1f0203
	.quad	2032132                         # 0x1f0204
	.quad	2032133                         # 0x1f0205
	.quad	0                               # 0x0
	.size	verify87.tail.139, 64

	.type	verify87.tail.141,@object       # @verify87.tail.141
	.p2align	6, 0x0
verify87.tail.141:
	.quad	0                               # 0x0
	.quad	2032134                         # 0x1f0206
	.quad	2032384                         # 0x1f0300
	.quad	2032385                         # 0x1f0301
	.quad	2032386                         # 0x1f0302
	.quad	2032387                         # 0x1f0303
	.quad	2032388                         # 0x1f0304
	.quad	2032389                         # 0x1f0305
	.size	verify87.tail.141, 64

	.type	verify87.tail.142,@object       # @verify87.tail.142
	.p2align	6, 0x0
verify87.tail.142:
	.quad	2032390                         # 0x1f0306
	.quad	2032640                         # 0x1f0400
	.quad	2032641                         # 0x1f0401
	.quad	2032642                         # 0x1f0402
	.quad	2032643                         # 0x1f0403
	.quad	2032644                         # 0x1f0404
	.quad	2032645                         # 0x1f0405
	.quad	2032646                         # 0x1f0406
	.size	verify87.tail.142, 64

	.type	verify87.tail.143,@object       # @verify87.tail.143
	.p2align	6, 0x0
verify87.tail.143:
	.quad	2032896                         # 0x1f0500
	.quad	2032897                         # 0x1f0501
	.quad	2032898                         # 0x1f0502
	.quad	2032899                         # 0x1f0503
	.quad	2032900                         # 0x1f0504
	.quad	2032901                         # 0x1f0505
	.quad	2032902                         # 0x1f0506
	.quad	2033152                         # 0x1f0600
	.size	verify87.tail.143, 64

	.type	verify87.tail.144,@object       # @verify87.tail.144
	.p2align	6, 0x0
verify87.tail.144:
	.quad	0                               # 0x0
	.quad	2033153                         # 0x1f0601
	.quad	2033154                         # 0x1f0602
	.quad	2033155                         # 0x1f0603
	.quad	2033156                         # 0x1f0604
	.quad	2033157                         # 0x1f0605
	.quad	2033158                         # 0x1f0606
	.quad	2033408                         # 0x1f0700
	.size	verify87.tail.144, 64

	.type	verify87.tail.146,@object       # @verify87.tail.146
	.p2align	6, 0x0
verify87.tail.146:
	.quad	0                               # 0x0
	.quad	2033409                         # 0x1f0701
	.quad	2033410                         # 0x1f0702
	.quad	2033411                         # 0x1f0703
	.quad	2033412                         # 0x1f0704
	.quad	2033413                         # 0x1f0705
	.quad	2033414                         # 0x1f0706
	.quad	0                               # 0x0
	.size	verify87.tail.146, 64

	.section	".note.GNU-stack","",@progbits
	.addrsig
	.addrsig_sym baskingspot_fastpq_mlkem512_encaps_avx512.tail
	.addrsig_sym nothing
	.addrsig_sym zeros
	.addrsig_sym baskingspot_fastpq_mlkem512_encaps_avx512.tail.1
	.addrsig_sym baskingspot_fastpq_mlkem512_encaps_avx512.tail.2
	.addrsig_sym baskingspot_fastpq_mlkem512_encaps_avx512.tail.3
	.addrsig_sym baskingspot_fastpq_mlkem512_encaps_avx512.tail.4
	.addrsig_sym baskingspot_fastpq_mlkem512_encaps_prepared_avx512.tail
	.addrsig_sym baskingspot_fastpq_mlkem512_encaps_prepared_avx512.tail.5
	.addrsig_sym baskingspot_fastpq_mlkem512_encaps_prepared_avx512.tail.6
	.addrsig_sym baskingspot_fastpq_mlkem512_decaps_avx512.tail
	.addrsig_sym baskingspot_fastpq_mlkem512_decaps_avx512.tail.7
	.addrsig_sym baskingspot_fastpq_mlkem512_decaps_avx512.tail.8
	.addrsig_sym baskingspot_fastpq_mlkem512_decaps_avx512.tail.9
	.addrsig_sym baskingspot_fastpq_mlkem512_decaps_avx512.tail.10
	.addrsig_sym baskingspot_fastpq_mlkem512_decaps_prepared_avx512.tail
	.addrsig_sym baskingspot_fastpq_mlkem512_decaps_prepared_avx512.tail.11
	.addrsig_sym baskingspot_fastpq_mlkem512_decaps_prepared_avx512.tail.12
	.addrsig_sym baskingspot_fastpq_mlkem768_encaps_avx512.tail
	.addrsig_sym baskingspot_fastpq_mlkem768_encaps_avx512.tail.13
	.addrsig_sym baskingspot_fastpq_mlkem768_encaps_avx512.tail.14
	.addrsig_sym baskingspot_fastpq_mlkem768_encaps_avx512.tail.15
	.addrsig_sym baskingspot_fastpq_mlkem768_encaps_avx512.tail.16
	.addrsig_sym baskingspot_fastpq_mlkem768_encaps_prepared_avx512.tail
	.addrsig_sym baskingspot_fastpq_mlkem768_encaps_prepared_avx512.tail.17
	.addrsig_sym baskingspot_fastpq_mlkem768_decaps_avx512.tail
	.addrsig_sym baskingspot_fastpq_mlkem768_decaps_avx512.tail.18
	.addrsig_sym baskingspot_fastpq_mlkem768_decaps_avx512.tail.19
	.addrsig_sym baskingspot_fastpq_mlkem768_decaps_avx512.tail.20
	.addrsig_sym baskingspot_fastpq_mlkem768_decaps_avx512.tail.21
	.addrsig_sym baskingspot_fastpq_mlkem768_decaps_avx512.tail.22
	.addrsig_sym baskingspot_fastpq_mlkem768_decaps_prepared_avx512.tail
	.addrsig_sym baskingspot_fastpq_mlkem768_decaps_prepared_avx512.tail.23
	.addrsig_sym baskingspot_fastpq_mlkem1024_encaps_avx512.tail
	.addrsig_sym baskingspot_fastpq_mlkem1024_encaps_avx512.tail.24
	.addrsig_sym baskingspot_fastpq_mlkem1024_encaps_avx512.tail.25
	.addrsig_sym baskingspot_fastpq_mlkem1024_encaps_avx512.tail.26
	.addrsig_sym baskingspot_fastpq_mlkem1024_encaps_avx512.tail.27
	.addrsig_sym baskingspot_fastpq_mlkem1024_encaps_avx512.tail.28
	.addrsig_sym baskingspot_fastpq_mlkem1024_encaps_avx512.tail.29
	.addrsig_sym baskingspot_fastpq_mlkem1024_encaps_prepared_avx512.tail
	.addrsig_sym baskingspot_fastpq_mlkem1024_encaps_prepared_avx512.tail.30
	.addrsig_sym baskingspot_fastpq_mlkem1024_encaps_prepared_avx512.tail.31
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_avx512.tail
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_avx512.tail.32
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_avx512.tail.33
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_avx512.tail.34
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_avx512.tail.35
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_avx512.tail.36
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_avx512.tail.37
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_avx512.tail.38
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_prepared_avx512.tail
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_prepared_avx512.tail.39
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_prepared_avx512.tail.40
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_prepared_avx512.tail.41
	.addrsig_sym generate2.tail
	.addrsig_sym generate2.tail.42
	.addrsig_sym generate2.tail.43
	.addrsig_sym prepare2.tail
	.addrsig_sym prepare2.tail.44
	.addrsig_sym generate3.tail
	.addrsig_sym generate3.tail.45
	.addrsig_sym generate3.tail.46
	.addrsig_sym generate3.tail.47
	.addrsig_sym generate3.tail.48
	.addrsig_sym generate3.tail.49
	.addrsig_sym prepare3.tail
	.addrsig_sym prepare3.tail.50
	.addrsig_sym prepare3.tail.51
	.addrsig_sym generate4.tail
	.addrsig_sym generate4.tail.52
	.addrsig_sym generate4.tail.53
	.addrsig_sym generate4.tail.54
	.addrsig_sym generate4.tail.55
	.addrsig_sym generate4.tail.56
	.addrsig_sym generate4.tail.57
	.addrsig_sym prepare4.tail
	.addrsig_sym prepare4.tail.58
	.addrsig_sym prepare4.tail.59
	.addrsig_sym prepare4.tail.60
	.addrsig_sym generate44.tail
	.addrsig_sym generate44.tail.61
	.addrsig_sym generate44.tail.62
	.addrsig_sym generate44.tail.63
	.addrsig_sym generate44.tail.64
	.addrsig_sym generate44.tail.65
	.addrsig_sym generate44.tail.66
	.addrsig_sym generate44.tail.67
	.addrsig_sym expand44.tail
	.addrsig_sym expand44.tail.68
	.addrsig_sym sign44.tail
	.addrsig_sym sign44.tail.69
	.addrsig_sym sign44.tail.71
	.addrsig_sym sign44.tail.72
	.addrsig_sym verify44.tail
	.addrsig_sym verify44.tail.74
	.addrsig_sym verify44.tail.75
	.addrsig_sym verify44.tail.76
	.addrsig_sym verify44.tail.77
	.addrsig_sym generate65.tail
	.addrsig_sym generate65.tail.80
	.addrsig_sym generate65.tail.81
	.addrsig_sym generate65.tail.82
	.addrsig_sym generate65.tail.83
	.addrsig_sym generate65.tail.84
	.addrsig_sym generate65.tail.85
	.addrsig_sym generate65.tail.86
	.addrsig_sym generate65.tail.87
	.addrsig_sym expand65.tail
	.addrsig_sym expand65.tail.88
	.addrsig_sym expand65.tail.89
	.addrsig_sym expand65.tail.90
	.addrsig_sym sign65.tail
	.addrsig_sym sign65.tail.91
	.addrsig_sym sign65.tail.92
	.addrsig_sym sign65.tail.94
	.addrsig_sym sign65.tail.95
	.addrsig_sym sign65.tail.96
	.addrsig_sym verify65.tail
	.addrsig_sym verify65.tail.98
	.addrsig_sym verify65.tail.99
	.addrsig_sym verify65.tail.100
	.addrsig_sym verify65.tail.101
	.addrsig_sym verify65.tail.103
	.addrsig_sym generate87.tail
	.addrsig_sym generate87.tail.105
	.addrsig_sym generate87.tail.106
	.addrsig_sym generate87.tail.107
	.addrsig_sym generate87.tail.108
	.addrsig_sym generate87.tail.109
	.addrsig_sym generate87.tail.110
	.addrsig_sym generate87.tail.111
	.addrsig_sym generate87.tail.112
	.addrsig_sym generate87.tail.113
	.addrsig_sym generate87.tail.114
	.addrsig_sym generate87.tail.115
	.addrsig_sym generate87.tail.116
	.addrsig_sym generate87.tail.117
	.addrsig_sym generate87.tail.118
	.addrsig_sym generate87.tail.119
	.addrsig_sym generate87.tail.120
	.addrsig_sym generate87.tail.121
	.addrsig_sym generate87.tail.122
	.addrsig_sym expand87.tail
	.addrsig_sym expand87.tail.123
	.addrsig_sym expand87.tail.124
	.addrsig_sym expand87.tail.125
	.addrsig_sym expand87.tail.126
	.addrsig_sym expand87.tail.127
	.addrsig_sym expand87.tail.128
	.addrsig_sym sign87.tail
	.addrsig_sym sign87.tail.129
	.addrsig_sym sign87.tail.130
	.addrsig_sym sign87.tail.131
	.addrsig_sym sign87.tail.132
	.addrsig_sym sign87.tail.133
	.addrsig_sym sign87.tail.134
	.addrsig_sym sign87.tail.136
	.addrsig_sym sign87.tail.137
	.addrsig_sym verify87.tail
	.addrsig_sym verify87.tail.138
	.addrsig_sym verify87.tail.139
	.addrsig_sym verify87.tail.141
	.addrsig_sym verify87.tail.142
	.addrsig_sym verify87.tail.143
	.addrsig_sym verify87.tail.144
	.addrsig_sym verify87.tail.146
