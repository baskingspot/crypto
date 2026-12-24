// SPDX-License-Identifier: MIT OR CC0-1.0
// Generated from src/fastpq/target_avx512y.c by zig cc -target x86_64-linux-gnu
// and tools/loads.awk; vendored from anthropics/crypto-notes
// a9d52cd52f439085d5bcb306a8c318cd258878e9 (note 000003-fast-mlkem-mldsa).
	.file	"target_avx512y.c"
	.text
	.hidden	baskingspot_fastpq_sha3_absorb_avx512y # -- Begin function baskingspot_fastpq_sha3_absorb_avx512y
	.globl	baskingspot_fastpq_sha3_absorb_avx512y
	.p2align	4
	.type	baskingspot_fastpq_sha3_absorb_avx512y,@function
baskingspot_fastpq_sha3_absorb_avx512y: # @baskingspot_fastpq_sha3_absorb_avx512y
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
	callq	baskingspot_fastpq_keccak_one136_avx512y@PLT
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
	vmovq	baskingspot_fastpq_keccak_one168_avx512y@GOTPCREL(%rip), %xmm15
	vmovq	%xmm15, %rax
	cmpq	$136, %r12
	jne	.LBB0_11
# %bb.10:                               #   in Loop: Header=BB0_2 Depth=1
	vmovq	baskingspot_fastpq_keccak_one136_avx512y@GOTPCREL(%rip), %xmm15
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
	.size	baskingspot_fastpq_sha3_absorb_avx512y, .Lfunc_end0-baskingspot_fastpq_sha3_absorb_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_sha3_squeeze_avx512y # -- Begin function baskingspot_fastpq_sha3_squeeze_avx512y
	.globl	baskingspot_fastpq_sha3_squeeze_avx512y
	.p2align	4
	.type	baskingspot_fastpq_sha3_squeeze_avx512y,@function
baskingspot_fastpq_sha3_squeeze_avx512y: # @baskingspot_fastpq_sha3_squeeze_avx512y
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
	callq	baskingspot_fastpq_keccak_one136_avx512y@PLT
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
	.size	baskingspot_fastpq_sha3_squeeze_avx512y, .Lfunc_end1-baskingspot_fastpq_sha3_squeeze_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem512_keygen_avx512y # -- Begin function baskingspot_fastpq_mlkem512_keygen_avx512y
	.globl	baskingspot_fastpq_mlkem512_keygen_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mlkem512_keygen_avx512y,@function
baskingspot_fastpq_mlkem512_keygen_avx512y: # @baskingspot_fastpq_mlkem512_keygen_avx512y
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
	.size	baskingspot_fastpq_mlkem512_keygen_avx512y, .Lfunc_end2-baskingspot_fastpq_mlkem512_keygen_avx512y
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
	subq	$3072, %rsp                     # imm = 0xC00
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rcx, 16(%rsp)                  # 8-byte Spill
	movq	%rdx, %r13
	movq	%rsi, %rbx
	movq	%rdi, %r12
	leaq	generate2.tail(%rip), %rcx
	leaq	192(%rsp), %r14
	movl	$257, %esi                      # imm = 0x101
	movq	%r14, %rdi
	movq	%r8, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1216(%rsp), %r15
	leaq	zeros(%rip), %rdx
	movl	$1, %ecx
	movq	%r14, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	leaq	8960(%rsp), %rdi
	movl	$64, %edx
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovaps	8960(%rsp), %ymm0
	movq	%r12, 24(%rsp)                  # 8-byte Spill
	vmovups	%ymm0, 768(%r12)
	movq	%r13, %r12
	leaq	8992(%rsp), %rdx
	leaq	generate2.tail.53(%rip), %rcx
	movl	$983055, %esi                   # imm = 0xF000F
	movq	%r14, %rdi
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$770, %r8d                      # imm = 0x302
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r15, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	1352(%rsp), %rdi
	leaq	1384(%rsp), %rsi
	movl	$56, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	7744(%rsp), %r13
	leaq	8320(%rsp), %r14
	movq	%r14, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_bytes3_avx512y@PLT
	movq	%r13, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_widen3_avx512y@PLT
	movq	%r14, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	5696(%rsp), %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	testq	%rbx, %rbx
	movq	%rbx, %rdi
	cmoveq	%r13, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_pack12_avx512y@PLT
	testq	%r12, %r12
	je	.LBB3_2
# %bb.1:
	movq	%r14, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	3584(%r12), %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
.LBB3_2:
	leaq	2112(%rsp), %r15
	leaq	2248(%rsp), %rdi
	leaq	2280(%rsp), %rsi
	movl	$56, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	%r14, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_bytes3_avx512y@PLT
	movq	%r13, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_widen3_avx512y@PLT
	movq	%r14, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	6720(%rsp), %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	384(%rbx), %rdi
	testq	%rbx, %rbx
	cmoveq	%r13, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_pack12_avx512y@PLT
	testq	%r12, %r12
	je	.LBB3_4
# %bb.3:
	movq	%r14, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	addq	$4608, %r12                     # imm = 0x1200
	movq	%r12, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
.LBB3_4:
	leaq	3008(%rsp), %rbx
	leaq	3144(%rsp), %rdi
	leaq	3176(%rsp), %rsi
	movl	$56, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	%r14, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_bytes3_avx512y@PLT
	movq	%r13, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_widen3_avx512y@PLT
	leaq	9024(%rsp), %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	3904(%rsp), %rbx
	leaq	4040(%rsp), %rdi
	leaq	4072(%rsp), %rsi
	movl	$56, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	%r14, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_bytes3_avx512y@PLT
	movq	%r13, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_widen3_avx512y@PLT
	leaq	9600(%rsp), %r15
	movq	%r15, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	generate2.tail.54(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%rbx, %rdi
	leaq	8960(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	zeros(%rip), %rcx
	movl	$771, %r8d                      # imm = 0x303
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1216(%rsp), %r14
	movq	%r14, %rsi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %rax
	leaq	64(%rax), %rbx
	movl	$3, %edx
	movq	%rbx, %rdi
	movq	%r14, %rsi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB3_6
# %bb.5:
	leaq	192(%rsp), %rdx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	xorl	%ecx, %ecx
	callq	kem_more
.LBB3_6:
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %rax
	leaq	1216(%rax), %r14
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB3_8
# %bb.7:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB3_8:
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %rax
	leaq	640(%rax), %r13
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB3_10
# %bb.9:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB3_10:
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %rax
	leaq	1792(%rax), %r14
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB3_12
# %bb.11:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB3_12:
	leaq	5696(%rsp), %r14
	movl	$2, %r8d
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %r12
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movq	%r14, %rdx
	leaq	9024(%rsp), %rcx
	callq	baskingspot_fastpq_kem_key_row_avx512y@PLT
	leaq	384(%r12), %rdi
	movl	$2, %r8d
	movq	%r13, %rsi
	movq	%r14, %rdx
	movq	%r15, %rcx
	callq	baskingspot_fastpq_kem_key_row_avx512y@PLT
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
	leaq	nothing(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$1, %esi
	movq	%rbx, %rdi
	movq	%rcx, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$5, %ecx
	movq	%rbx, %rdi
	leaq	1216(%rsp), %r15
	movq	%r15, %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	leaq	32(%rsp), %rdx
	movl	$1, %ecx
	movq	%rbx, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	vmovaps	(%r15), %ymm0
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovaps	%ymm0, 32(%rax)
	movl	$384, %esi                      # imm = 0x180
	movq	%r15, %rdi
	vzeroupper
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	2112(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	3008(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	3904(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$1024, %esi                     # imm = 0x400
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$4480, %esi                     # imm = 0x1180
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	.hidden	baskingspot_fastpq_mlkem512_keygen_prepared_avx512y # -- Begin function baskingspot_fastpq_mlkem512_keygen_prepared_avx512y
	.globl	baskingspot_fastpq_mlkem512_keygen_prepared_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mlkem512_keygen_prepared_avx512y,@function
baskingspot_fastpq_mlkem512_keygen_prepared_avx512y: # @baskingspot_fastpq_mlkem512_keygen_prepared_avx512y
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
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	2944(%r14), %rdi
	addq	$384, %r15                      # imm = 0x180
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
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
	.size	baskingspot_fastpq_mlkem512_keygen_prepared_avx512y, .Lfunc_end4-baskingspot_fastpq_mlkem512_keygen_prepared_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem512_prepare_ek_avx512y # -- Begin function baskingspot_fastpq_mlkem512_prepare_ek_avx512y
	.globl	baskingspot_fastpq_mlkem512_prepare_ek_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mlkem512_prepare_ek_avx512y,@function
baskingspot_fastpq_mlkem512_prepare_ek_avx512y: # @baskingspot_fastpq_mlkem512_prepare_ek_avx512y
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
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	movq	%rax, %r15
	leaq	2944(%r14), %rdi
	leaq	384(%rbx), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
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
	.size	baskingspot_fastpq_mlkem512_prepare_ek_avx512y, .Lfunc_end5-baskingspot_fastpq_mlkem512_prepare_ek_avx512y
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
	subq	$1728, %rsp                     # imm = 0x6C0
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
	movl	$33554434, %esi                 # imm = 0x2000002
	movq	%r13, %rdi
	movq	%r15, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r13, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1216(%rsp), %r12
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r12, %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	64(%rbx), %r13
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB6_2
# %bb.1:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB6_2:
	leaq	prepare2.tail.55(%rip), %rcx
	leaq	192(%rsp), %r13
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%r13, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	addq	$408, %r14                      # imm = 0x198
	leaq	zeros(%rip), %r15
	movl	$514, %r8d                      # imm = 0x202
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r12, %rsi
	movq	%r14, %rdx
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	1552(%rsp), %rsi
	leaq	32(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovups	1552(%rsp), %ymm0
	vmovups	%ymm0, 32(%rbx)
	leaq	640(%rbx), %r14
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	vzeroupper
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB6_4
# %bb.3:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB6_4:
	leaq	1216(%rbx), %r14
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB6_6
# %bb.5:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB6_6:
	addq	$1792, %rbx                     # imm = 0x700
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB6_8
# %bb.7:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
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
	.hidden	baskingspot_fastpq_mlkem512_prepare_dk_avx512y # -- Begin function baskingspot_fastpq_mlkem512_prepare_dk_avx512y
	.globl	baskingspot_fastpq_mlkem512_prepare_dk_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mlkem512_prepare_dk_avx512y,@function
baskingspot_fastpq_mlkem512_prepare_dk_avx512y: # @baskingspot_fastpq_mlkem512_prepare_dk_avx512y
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
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	2944(%rbx), %rdi
	leaq	1152(%r14), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	3520(%rbx), %rdi
	leaq	1600(%r14), %rsi
	movl	$32, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3584(%rbx), %r15
	movq	%rsp, %r12
	movq	%r12, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	movq	%r15, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	addq	$384, %r14                      # imm = 0x180
	movq	%r12, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	addq	$4608, %rbx                     # imm = 0x1200
	movq	%rbx, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	movl	$576, %esi                      # imm = 0x240
	movq	%r12, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	.size	baskingspot_fastpq_mlkem512_prepare_dk_avx512y, .Lfunc_end7-baskingspot_fastpq_mlkem512_prepare_dk_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem512_encaps_avx512y # -- Begin function baskingspot_fastpq_mlkem512_encaps_avx512y
	.globl	baskingspot_fastpq_mlkem512_encaps_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mlkem512_encaps_avx512y,@function
baskingspot_fastpq_mlkem512_encaps_avx512y: # @baskingspot_fastpq_mlkem512_encaps_avx512y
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
	subq	$2496, %rsp                     # imm = 0x9C0
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rcx, %rbx
	movq	%rdx, %r12
	movq	%rsi, %r13
	movq	%rdi, %r14
	leaq	8064(%rsp), %rdi
	movq	%rdx, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	movq	%rax, %r15
	leaq	8640(%rsp), %rdi
	leaq	384(%r12), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	movq	%rax, %rcx
	xorl	%eax, %eax
	orq	%r15, %rcx
	jne	.LBB8_10
# %bb.1:
	leaq	12416(%rsp), %rdi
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
	leaq	768(%r12), %r15
	leaq	baskingspot_fastpq_mlkem512_encaps_avx512y.tail(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	movq	%r15, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%rbx, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1216(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	5760(%rsp), %rbx
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB8_3
# %bb.2:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB8_3:
	leaq	6336(%rsp), %rbx
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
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
	leaq	6912(%rsp), %rbx
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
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
	leaq	1216(%rsp), %r13
	movq	%r13, %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem512_encaps_avx512y.tail.1(%rip), %rcx
	movl	$134217736, %esi                # imm = 0x8000008
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	zeros(%rip), %r12
	leaq	32(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovaps	(%r13), %ymm0
	vmovaps	%ymm0, 12448(%rsp)
	leaq	baskingspot_fastpq_mlkem512_encaps_avx512y.tail.2(%rip), %rcx
	movl	$257, %esi                      # imm = 0x101
	movq	%rbx, %rdi
	leaq	12416(%rsp), %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	leaq	1384(%rsp), %r15
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r15, %rsi
	movq	%r12, %rdx
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	12480(%rsp), %rdi
	movl	$64, %edx
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	12512(%rsp), %r13
	leaq	baskingspot_fastpq_mlkem512_encaps_avx512y.tail.3(%rip), %rcx
	movl	$458759, %esi                   # imm = 0x70007
	movq	%rbx, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1552(%rsp), %r15
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r15, %rsi
	movq	%r12, %rdx
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	7488(%rsp), %rbx
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB8_9
# %bb.8:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB8_9:
	leaq	baskingspot_fastpq_mlkem512_encaps_avx512y.tail.4(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$786444, %esi                   # imm = 0xC000C
	movq	%rbx, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1720(%rsp), %r12
	leaq	zeros(%rip), %rcx
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r12, %rsi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	11264(%rsp), %r13
	leaq	11840(%rsp), %rbx
	leaq	1688(%rsp), %rdi
	movl	$56, %edx
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	%rbx, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_bytes3_avx512y@PLT
	movq	%r13, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_widen3_avx512y@PLT
	movq	%rbx, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	9216(%rsp), %r15
	movq	%r15, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	2448(%rsp), %r12
	leaq	2584(%rsp), %rdi
	leaq	2616(%rsp), %rsi
	movl	$56, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	%rbx, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_bytes3_avx512y@PLT
	movq	%r13, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_widen3_avx512y@PLT
	movq	%rbx, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	10240(%rsp), %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	3344(%rsp), %rsi
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	movl	$2, %ecx
	movq	%r13, %rdi
	leaq	5760(%rsp), %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	movq	%r14, %rdi
	movq	%r13, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress10_avx512y@PLT
	leaq	3512(%rsp), %rsi
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	6912(%rsp), %rsi
	movl	$2, %ecx
	movq	%r13, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	320(%r14), %rdi
	movq	%r13, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress10_avx512y@PLT
	leaq	3904(%rsp), %r12
	leaq	4408(%rsp), %rsi
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	movl	$2, %ecx
	movq	%r13, %rdi
	leaq	8064(%rsp), %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	addq	$640, %r14                      # imm = 0x280
	movq	%r14, %rdi
	movq	%r13, %rsi
	leaq	12416(%rsp), %rdx
	callq	baskingspot_fastpq_kem_compress4_avx512y@PLT
	movl	$704, %esi                      # imm = 0x2C0
	leaq	1216(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$704, %esi                      # imm = 0x2C0
	leaq	2112(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$704, %esi                      # imm = 0x2C0
	leaq	3008(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$704, %esi                      # imm = 0x2C0
	movq	%r12, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$32, %edx
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	leaq	12480(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$1024, %esi                     # imm = 0x400
	leaq	192(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$3328, %esi                     # imm = 0xD00
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	.size	baskingspot_fastpq_mlkem512_encaps_avx512y, .Lfunc_end8-baskingspot_fastpq_mlkem512_encaps_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem512_encaps_prepared_avx512y # -- Begin function baskingspot_fastpq_mlkem512_encaps_prepared_avx512y
	.globl	baskingspot_fastpq_mlkem512_encaps_prepared_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mlkem512_encaps_prepared_avx512y,@function
baskingspot_fastpq_mlkem512_encaps_prepared_avx512y: # @baskingspot_fastpq_mlkem512_encaps_prepared_avx512y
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
	subq	$2944, %rsp                     # imm = 0xB80
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r12
	movq	%rsi, 56(%rsp)                  # 8-byte Spill
	movq	%rdi, 48(%rsp)                  # 8-byte Spill
	leaq	8768(%rsp), %rbx
	movl	$32, %edx
	movq	%rbx, %rdi
	movq	%rcx, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovaps	32(%r12), %ymm0
	vmovaps	%ymm0, 8800(%rsp)
	leaq	baskingspot_fastpq_mlkem512_encaps_prepared_avx512y.tail(%rip), %rcx
	leaq	64(%rsp), %r15
	movl	$257, %esi                      # imm = 0x101
	movq	%r15, %rdi
	movq	%rbx, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	leaq	1088(%rsp), %r13
	leaq	zeros(%rip), %rbx
	movl	$1, %ecx
	movq	%r15, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	leaq	8832(%rsp), %rdi
	movl	$64, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	8864(%rsp), %r14
	leaq	baskingspot_fastpq_mlkem512_encaps_prepared_avx512y.tail.5(%rip), %rcx
	movl	$458759, %esi                   # imm = 0x70007
	movq	%r15, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem512_encaps_prepared_avx512y.tail.6(%rip), %rcx
	movl	$786444, %esi                   # imm = 0xC000C
	movq	%r15, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1256(%rsp), %r13
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	7616(%rsp), %rbx
	leaq	8192(%rsp), %r14
	leaq	1224(%rsp), %rdi
	movl	$56, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	%r14, %rdi
	leaq	1088(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes3_avx512y@PLT
	movq	%rbx, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_widen3_avx512y@PLT
	movq	%r14, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	5568(%rsp), %r15
	movq	%r15, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	1984(%rsp), %r13
	leaq	2120(%rsp), %rdi
	leaq	2152(%rsp), %rsi
	movl	$56, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	%r14, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_bytes3_avx512y@PLT
	movq	%rbx, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_widen3_avx512y@PLT
	movq	%r14, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	6592(%rsp), %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	2880(%rsp), %rsi
	movq	%r14, %rdi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	64(%r12), %rsi
	movl	$2, %ecx
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %r13
	movq	%r13, %rdi
	movq	%rbx, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress10_avx512y@PLT
	leaq	3048(%rsp), %rsi
	movq	%r14, %rdi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	1216(%r12), %rsi
	movl	$2, %ecx
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	320(%r13), %rdi
	movq	%rbx, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress10_avx512y@PLT
	leaq	3944(%rsp), %rsi
	movq	%r14, %rdi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	addq	$2368, %r12                     # imm = 0x940
	movl	$2, %ecx
	movq	%rbx, %rdi
	movq	%r12, %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	addq	$640, %r13                      # imm = 0x280
	movq	%r13, %rdi
	movq	%rbx, %rsi
	leaq	8768(%rsp), %rdx
	callq	baskingspot_fastpq_kem_compress4_avx512y@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	1088(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	1984(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	2880(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	3776(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$32, %edx
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	leaq	8832(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$1024, %esi                     # imm = 0x400
	leaq	64(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$3328, %esi                     # imm = 0xD00
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	.size	baskingspot_fastpq_mlkem512_encaps_prepared_avx512y, .Lfunc_end9-baskingspot_fastpq_mlkem512_encaps_prepared_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem512_decaps_avx512y # -- Begin function baskingspot_fastpq_mlkem512_decaps_avx512y
	.globl	baskingspot_fastpq_mlkem512_decaps_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mlkem512_decaps_avx512y,@function
baskingspot_fastpq_mlkem512_decaps_avx512y: # @baskingspot_fastpq_mlkem512_decaps_avx512y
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
	subq	$2688, %rsp                     # imm = 0xA80
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r15
	movq	%rsi, %rbx
	movq	%rdi, 56(%rsp)                  # 8-byte Spill
	leaq	3712(%rsp), %r14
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
	movq	%r14, %rdi
	movq	%r15, %rsi
	vzeroupper
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	4288(%rsp), %rdi
	leaq	384(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	768(%r15), %rsi
	leaq	13696(%rsp), %rdi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	14272(%rsp), %rdi
	leaq	1152(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	2432(%rsp), %r12
	movq	%r12, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_unpack10_avx512y@PLT
	leaq	3008(%rsp), %r13
	movq	%r13, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	384(%rsp), %r14
	movq	%r14, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	320(%rbx), %rsi
	movq	%r12, %rdi
	callq	baskingspot_fastpq_kem_unpack10_avx512y@PLT
	movq	%r13, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	1408(%rsp), %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	movl	$2, %ecx
	movq	%r12, %rdi
	leaq	3712(%rsp), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	3584(%rsp), %r14
	leaq	640(%rbx), %rsi
	movq	%r14, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_kem_recover4_avx512y@PLT
	leaq	1536(%r15), %rdx
	leaq	baskingspot_fastpq_mlkem512_decaps_avx512y.tail(%rip), %rcx
	leaq	5824(%rsp), %r12
	movl	$201326604, %esi                # imm = 0xC00000C
	movq	%r12, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem512_decaps_avx512y.tail.7(%rip), %rcx
	movl	$257, %esi                      # imm = 0x101
	movq	%r12, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	leaq	nothing(%rip), %r14
	movl	$2, %esi
	movq	%r12, %rdi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	6848(%rsp), %r13
	leaq	zeros(%rip), %rdx
	movl	$257, %r8d                      # imm = 0x101
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r13, %rsi
	leaq	768(%r15), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	3648(%rsp), %rdi
	movl	$64, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$1, %esi
	movq	%r12, %rdi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	7016(%rsp), %rsi
	leaq	904(%r15), %rcx
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r12, %rdi
	leaq	4864(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	7184(%rsp), %rax
	leaq	104(%rbx), %rdx
	leaq	1040(%r15), %rcx
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%rax, %r12
	movq	%rax, %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	11392(%rsp), %r14
	leaq	8640(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB10_2
# %bb.1:
	leaq	5824(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB10_2:
	leaq	11968(%rsp), %r14
	leaq	9536(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB10_4
# %bb.3:
	leaq	5824(%rsp), %rdx
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB10_4:
	leaq	baskingspot_fastpq_mlkem512_decaps_avx512y.tail.8(%rip), %rcx
	leaq	5824(%rsp), %r14
	movl	$201326604, %esi                # imm = 0xC00000C
	movq	%r14, %rdi
	leaq	1536(%r15), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	240(%rbx), %rdx
	leaq	1176(%r15), %rcx
	movl	$2, %r8d
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	512(%rbx), %rdx
	leaq	224(%rsp), %rcx
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovups	8080(%rsp), %ymm0
	vmovaps	%ymm0, 11360(%rsp)
	leaq	12544(%rsp), %r14
	leaq	8640(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	vzeroupper
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB10_6
# %bb.5:
	leaq	5824(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB10_6:
	addq	$1568, %r15                     # imm = 0x620
	leaq	13120(%rsp), %r14
	leaq	9536(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB10_8
# %bb.7:
	leaq	5824(%rsp), %rdx
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB10_8:
	leaq	3680(%rsp), %rdx
	leaq	baskingspot_fastpq_mlkem512_decaps_avx512y.tail.9(%rip), %rcx
	leaq	5824(%rsp), %r12
	movl	$917518, %esi                   # imm = 0xE000E
	movq	%r12, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	zeros(%rip), %r14
	leaq	64(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r12, %rdi
	leaq	6848(%rsp), %r13
	movq	%r13, %rsi
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	5000(%rsp), %rdi
	movl	$32, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	baskingspot_fastpq_mlkem512_decaps_avx512y.tail.10(%rip), %rcx
	movl	$589833, %esi                   # imm = 0x90009
	movq	%r12, %rdi
	leaq	3680(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r12, %rdi
	leaq	7016(%rsp), %rsi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	7880(%rsp), %rdi
	leaq	7912(%rsp), %rsi
	movl	$56, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3008(%rsp), %r13
	movq	%r13, %rdi
	leaq	7744(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes3_avx512y@PLT
	leaq	2432(%rsp), %r14
	movq	%r14, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_widen3_avx512y@PLT
	movq	%r13, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	384(%rsp), %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	8640(%rsp), %r12
	leaq	8776(%rsp), %rdi
	leaq	8808(%rsp), %rsi
	movl	$56, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	%r13, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_bytes3_avx512y@PLT
	movq	%r14, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_widen3_avx512y@PLT
	movq	%r13, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	1408(%rsp), %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	9536(%rsp), %rsi
	movq	%r13, %rdi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	movl	$2, %ecx
	movq	%r14, %rdi
	leaq	11392(%rsp), %rsi
	leaq	384(%rsp), %r12
	movq	%r12, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	5056(%rsp), %rdi
	movq	%r14, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress10_avx512y@PLT
	movq	%r13, %rdi
	leaq	7016(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	12544(%rsp), %rsi
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	5376(%rsp), %rdi
	movq	%r14, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress10_avx512y@PLT
	leaq	9704(%rsp), %rsi
	movq	%r13, %rdi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	movl	$2, %ecx
	movq	%r14, %rdi
	leaq	13696(%rsp), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	5696(%rsp), %rdi
	movq	%r14, %rsi
	leaq	3584(%rsp), %rdx
	callq	baskingspot_fastpq_kem_compress4_avx512y@PLT
	movl	$512, %esi                      # imm = 0x200
	leaq	6848(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	7744(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	8640(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	9536(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	vmovdqa	11360(%rsp), %ymm0
	vpxor	(%r15), %ymm0, %ymm0
	vptest	%ymm0, %ymm0
	movl	$0, %r14d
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
	callq	baskingspot_fastpq_kem_select_avx512y@PLT
	movl	$1, %r14d
.LBB10_10:
	leaq	5824(%rsp), %rdi
	movl	$1024, %esi                     # imm = 0x400
	vzeroupper
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	leaq	384(%rsp), %rdi
	movl	$5440, %esi                     # imm = 0x1540
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	%r14d, %eax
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
	.size	baskingspot_fastpq_mlkem512_decaps_avx512y, .Lfunc_end10-baskingspot_fastpq_mlkem512_decaps_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem512_decaps_prepared_avx512y # -- Begin function baskingspot_fastpq_mlkem512_decaps_prepared_avx512y
	.globl	baskingspot_fastpq_mlkem512_decaps_prepared_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mlkem512_decaps_prepared_avx512y,@function
baskingspot_fastpq_mlkem512_decaps_prepared_avx512y: # @baskingspot_fastpq_mlkem512_decaps_prepared_avx512y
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
	subq	$3072, %rsp                     # imm = 0xC00
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %rbx
	movq	%rdi, 24(%rsp)                  # 8-byte Spill
	leaq	3520(%rdx), %rsi
	vmovups	32(%rdx), %ymm0
	movq	%rdx, %r15
	movq	%rdx, 16(%rsp)                  # 8-byte Spill
	vmovaps	%ymm0, 3424(%rsp)
	leaq	4672(%rsp), %r12
	movl	$32, %edx
	movq	%r12, %rdi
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
	leaq	2240(%rsp), %r13
	movq	%r13, %rdi
	movq	%rbx, %rsi
	vzeroupper
	callq	baskingspot_fastpq_kem_unpack10_avx512y@PLT
	leaq	3520(%rsp), %r14
	movq	%r14, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	320(%rbx), %rsi
	movq	%r13, %rdi
	callq	baskingspot_fastpq_kem_unpack10_avx512y@PLT
	leaq	4096(%rsp), %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	3584(%r15), %rdx
	movl	$2, %ecx
	movq	%r13, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	3392(%rsp), %r15
	leaq	640(%rbx), %rsi
	movq	%r15, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_kem_recover4_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem512_decaps_prepared_avx512y.tail(%rip), %rcx
	leaq	5632(%rsp), %r14
	movl	$514, %esi                      # imm = 0x202
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r14, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	6656(%rsp), %r15
	leaq	zeros(%rip), %rcx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r15, %rsi
	movq	%r12, %rdx
	movq	%rcx, %r12
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	3456(%rsp), %rdi
	leaq	7552(%rsp), %rsi
	movl	$64, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3488(%rsp), %rdx
	leaq	baskingspot_fastpq_mlkem512_decaps_prepared_avx512y.tail.11(%rip), %rcx
	movl	$393222, %esi                   # imm = 0x60006
	movq	%r14, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	104(%rbx), %rdx
	movl	$514, %r8d                      # imm = 0x202
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r15, %rsi
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	2816(%rsp), %r15
	leaq	7688(%rsp), %rdi
	leaq	7720(%rsp), %rsi
	movl	$56, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	%r15, %rdi
	leaq	7552(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes3_avx512y@PLT
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_widen3_avx512y@PLT
	movq	%r15, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	192(%rsp), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	8448(%rsp), %r12
	leaq	8584(%rsp), %rdi
	leaq	8616(%rsp), %rsi
	movl	$56, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	%r15, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_bytes3_avx512y@PLT
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_widen3_avx512y@PLT
	movq	%r15, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	1216(%rsp), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	376(%rbx), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	leaq	6656(%rsp), %r12
	movq	%r12, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem512_decaps_prepared_avx512y.tail.12(%rip), %rcx
	movl	$917518, %esi                   # imm = 0xE000E
	movq	%r14, %rdi
	leaq	3488(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	32(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r12, %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	4808(%rsp), %rdi
	movl	$32, %edx
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	%r15, %rdi
	leaq	7552(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	64(%r12), %rsi
	movl	$2, %ecx
	movq	%r13, %rdi
	leaq	192(%rsp), %r14
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	4864(%rsp), %rdi
	movq	%r13, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress10_avx512y@PLT
	movq	%r15, %rdi
	leaq	8448(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	1216(%r12), %rsi
	movl	$2, %ecx
	movq	%r13, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	5184(%rsp), %rdi
	movq	%r13, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress10_avx512y@PLT
	leaq	9344(%rsp), %rsi
	movq	%r15, %rdi
	movq	%rsi, %r15
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	movq	%r12, %rsi
	addq	$2368, %rsi                     # imm = 0x940
	movl	$2, %ecx
	movq	%r13, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	5504(%rsp), %rdi
	movq	%r13, %rsi
	leaq	3392(%rsp), %rdx
	callq	baskingspot_fastpq_kem_compress4_avx512y@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	6656(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	7552(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	8448(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$192, %esi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$768, %r9d                      # imm = 0x300
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	leaq	3456(%rsp), %rsi
	leaq	4808(%rsp), %rdx
	movq	%rbx, %rcx
	leaq	4864(%rsp), %r8
	callq	baskingspot_fastpq_kem_select_avx512y@PLT
	movl	$1024, %esi                     # imm = 0x400
	leaq	5632(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$5440, %esi                     # imm = 0x1540
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	.size	baskingspot_fastpq_mlkem512_decaps_prepared_avx512y, .Lfunc_end11-baskingspot_fastpq_mlkem512_decaps_prepared_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem768_keygen_avx512y # -- Begin function baskingspot_fastpq_mlkem768_keygen_avx512y
	.globl	baskingspot_fastpq_mlkem768_keygen_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mlkem768_keygen_avx512y,@function
baskingspot_fastpq_mlkem768_keygen_avx512y: # @baskingspot_fastpq_mlkem768_keygen_avx512y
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
	.size	baskingspot_fastpq_mlkem768_keygen_avx512y, .Lfunc_end12-baskingspot_fastpq_mlkem768_keygen_avx512y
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
	subq	$896, %rsp                      # imm = 0x380
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rcx, 8(%rsp)                   # 8-byte Spill
	movq	%rdx, %r14
	movq	%rsi, %rbx
	movq	%rdi, %r13
	leaq	generate3.tail(%rip), %rcx
	leaq	192(%rsp), %r12
	movl	$257, %esi                      # imm = 0x101
	movq	%r12, %rdi
	movq	%r8, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1216(%rsp), %r15
	leaq	zeros(%rip), %rdx
	movl	$1, %ecx
	movq	%r12, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	leaq	9984(%rsp), %rdi
	movl	$64, %edx
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovaps	9984(%rsp), %ymm0
	movq	%r13, 16(%rsp)                  # 8-byte Spill
	vmovups	%ymm0, 1152(%r13)
	leaq	10016(%rsp), %rdx
	leaq	generate3.tail.56(%rip), %rcx
	movl	$983055, %esi                   # imm = 0xF000F
	movq	%r12, %rdi
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r15, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	8768(%rsp), %r12
	leaq	9344(%rsp), %r13
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r12, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r13, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	5696(%rsp), %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	testq	%rbx, %rbx
	movq	%rbx, %rdi
	cmoveq	%r12, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_pack12_avx512y@PLT
	testq	%r14, %r14
	je	.LBB13_2
# %bb.1:
	movq	%r13, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	7040(%r14), %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
.LBB13_2:
	leaq	2112(%rsp), %rsi
	movq	%r13, %rdi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r12, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r13, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	6720(%rsp), %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	384(%rbx), %rdi
	testq	%rbx, %rbx
	cmoveq	%r12, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_pack12_avx512y@PLT
	testq	%r14, %r14
	je	.LBB13_4
# %bb.3:
	movq	%r13, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	8064(%r14), %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
.LBB13_4:
	leaq	3008(%rsp), %rsi
	movq	%r13, %rdi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r12, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r13, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	7744(%rsp), %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	768(%rbx), %rdi
	testq	%rbx, %rbx
	cmoveq	%r12, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_pack12_avx512y@PLT
	testq	%r14, %r14
	je	.LBB13_6
# %bb.5:
	movq	%r13, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	addq	$9088, %r14                     # imm = 0x2380
	movq	%r14, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
.LBB13_6:
	leaq	3904(%rsp), %rsi
	movq	%r13, %rdi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r12, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	leaq	10048(%rsp), %r15
	movq	%r15, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	generate3.tail.57(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%rbx, %rdi
	leaq	9984(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	zeros(%rip), %rcx
	movl	$771, %r8d                      # imm = 0x303
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1216(%rsp), %rbx
	movq	%rbx, %rsi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %rax
	leaq	64(%rax), %r14
	movl	$3, %edx
	movq	%r14, %rdi
	movq	%rbx, %rsi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB13_8
# %bb.7:
	leaq	192(%rsp), %rdx
	movq	%r14, %rdi
	movq	%rax, %rsi
	xorl	%ecx, %ecx
	callq	kem_more
.LBB13_8:
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %rax
	leaq	1792(%rax), %rbx
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB13_10
# %bb.9:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB13_10:
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %rax
	leaq	3520(%rax), %rbx
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB13_12
# %bb.11:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB13_12:
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %rax
	leaq	640(%rax), %rbx
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB13_14
# %bb.13:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB13_14:
	movq	%rbx, 24(%rsp)                  # 8-byte Spill
	leaq	5696(%rsp), %rdx
	movl	$3, %r8d
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %r12
	movq	%r12, %rdi
	movq	%r14, %rsi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_kem_key_row_avx512y@PLT
	leaq	generate3.tail.58(%rip), %rcx
	leaq	192(%rsp), %r14
	movl	$196611, %esi                   # imm = 0x30003
	movq	%r14, %rdi
	leaq	10016(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	generate3.tail.59(%rip), %rcx
	movl	$201326604, %esi                # imm = 0xC00000C
	movq	%r14, %rdi
	leaq	9984(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	zeros(%rip), %rbx
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1216(%rsp), %r15
	movq	%r15, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	leaq	8768(%rsp), %r15
	movq	%r15, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	leaq	10624(%rsp), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	movq	%r13, %rdi
	leaq	2112(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r15, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	leaq	11200(%rsp), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r14, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1384(%rsp), %rsi
	movl	$514, %r8d                      # imm = 0x202
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r12, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	2368(%r12), %rbx
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB13_16
# %bb.15:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB13_16:
	leaq	4096(%r12), %rbx
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB13_18
# %bb.17:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB13_18:
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	384(%r14), %rdi
	leaq	5696(%rsp), %rdx
	movl	$3, %r8d
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	leaq	10624(%rsp), %rcx
	callq	baskingspot_fastpq_kem_key_row_avx512y@PLT
	leaq	generate3.tail.60(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	leaq	9984(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	272(%r14), %rdx
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1216(%rsp), %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	1216(%r12), %rbx
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB13_20
# %bb.19:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB13_20:
	leaq	2944(%r12), %r14
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB13_22
# %bb.21:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB13_22:
	leaq	4672(%r12), %r14
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB13_24
# %bb.23:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB13_24:
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	768(%r13), %rdi
	leaq	5696(%rsp), %r14
	movl	$3, %r8d
	movq	%rbx, %rsi
	movq	%r14, %rdx
	leaq	11200(%rsp), %rcx
	callq	baskingspot_fastpq_kem_key_row_avx512y@PLT
	vmovups	1088(%r13), %ymm0
	vmovups	1120(%r13), %ymm1
	vmovups	1152(%r13), %ymm2
	vmovaps	%ymm2, 96(%rsp)
	vmovaps	%ymm1, 64(%rsp)
	vmovaps	%ymm0, 32(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 128(%rsp)
	movq	$0, 160(%rsp)
	movb	$6, 128(%rsp)
	movb	$-128, 167(%rsp)
	addq	$680, %r13                      # imm = 0x2A8
	leaq	192(%rsp), %rbx
	movl	$3, %ecx
	movq	%rbx, %rdi
	leaq	1216(%rsp), %r15
	movq	%r15, %rsi
	movq	%r13, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	leaq	32(%rsp), %rdx
	movl	$1, %ecx
	movq	%rbx, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	vmovaps	(%r15), %ymm0
	vmovaps	%ymm0, 32(%r12)
	movl	$192, %esi
	movq	%r15, %rdi
	vzeroupper
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$512, %esi                      # imm = 0x200
	leaq	2112(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$192, %esi
	leaq	3008(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$192, %esi
	leaq	3904(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$1024, %esi                     # imm = 0x400
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$6080, %esi                     # imm = 0x17C0
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	.hidden	baskingspot_fastpq_mlkem768_keygen_prepared_avx512y # -- Begin function baskingspot_fastpq_mlkem768_keygen_prepared_avx512y
	.globl	baskingspot_fastpq_mlkem768_keygen_prepared_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mlkem768_keygen_prepared_avx512y,@function
baskingspot_fastpq_mlkem768_keygen_prepared_avx512y: # @baskingspot_fastpq_mlkem768_keygen_prepared_avx512y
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
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	5824(%r14), %rdi
	leaq	384(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	6400(%r14), %rdi
	addq	$768, %r15                      # imm = 0x300
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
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
	.size	baskingspot_fastpq_mlkem768_keygen_prepared_avx512y, .Lfunc_end14-baskingspot_fastpq_mlkem768_keygen_prepared_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem768_prepare_ek_avx512y # -- Begin function baskingspot_fastpq_mlkem768_prepare_ek_avx512y
	.globl	baskingspot_fastpq_mlkem768_prepare_ek_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mlkem768_prepare_ek_avx512y,@function
baskingspot_fastpq_mlkem768_prepare_ek_avx512y: # @baskingspot_fastpq_mlkem768_prepare_ek_avx512y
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
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	movq	%rax, %r15
	leaq	5824(%r14), %rdi
	leaq	384(%rbx), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	movq	%rax, %r12
	orq	%r15, %r12
	leaq	6400(%r14), %rdi
	leaq	768(%rbx), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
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
	.size	baskingspot_fastpq_mlkem768_prepare_ek_avx512y, .Lfunc_end15-baskingspot_fastpq_mlkem768_prepare_ek_avx512y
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
	subq	$1728, %rsp                     # imm = 0x6C0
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
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r13, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1216(%rsp), %r12
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r12, %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	64(%rbx), %r13
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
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
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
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
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB16_6
# %bb.5:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB16_6:
	leaq	prepare3.tail.61(%rip), %rcx
	leaq	192(%rsp), %r13
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%r13, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	408(%r14), %rdx
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	1792(%rbx), %r13
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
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
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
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
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB16_12
# %bb.11:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB16_12:
	leaq	prepare3.tail.62(%rip), %rcx
	leaq	192(%rsp), %r13
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%r13, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	addq	$816, %r14                      # imm = 0x330
	leaq	zeros(%rip), %r15
	movl	$514, %r8d                      # imm = 0x202
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r12, %rsi
	movq	%r14, %rdx
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	1552(%rsp), %rsi
	leaq	32(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovups	1552(%rsp), %ymm0
	vmovups	%ymm0, 32(%rbx)
	leaq	3520(%rbx), %r14
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	vzeroupper
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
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
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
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
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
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
	.hidden	baskingspot_fastpq_mlkem768_prepare_dk_avx512y # -- Begin function baskingspot_fastpq_mlkem768_prepare_dk_avx512y
	.globl	baskingspot_fastpq_mlkem768_prepare_dk_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mlkem768_prepare_dk_avx512y,@function
baskingspot_fastpq_mlkem768_prepare_dk_avx512y: # @baskingspot_fastpq_mlkem768_prepare_dk_avx512y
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
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	5824(%rbx), %rdi
	leaq	1536(%r14), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	6400(%rbx), %rdi
	leaq	1920(%r14), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	6976(%rbx), %rdi
	leaq	2368(%r14), %rsi
	movl	$32, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	7040(%rbx), %r12
	movq	%rsp, %r15
	movq	%r15, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	movq	%r12, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	384(%r14), %rsi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	8064(%rbx), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	addq	$768, %r14                      # imm = 0x300
	movq	%r15, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	addq	$9088, %rbx                     # imm = 0x2380
	movq	%rbx, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	movl	$576, %esi                      # imm = 0x240
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	.size	baskingspot_fastpq_mlkem768_prepare_dk_avx512y, .Lfunc_end17-baskingspot_fastpq_mlkem768_prepare_dk_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem768_encaps_avx512y # -- Begin function baskingspot_fastpq_mlkem768_encaps_avx512y
	.globl	baskingspot_fastpq_mlkem768_encaps_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mlkem768_encaps_avx512y,@function
baskingspot_fastpq_mlkem768_encaps_avx512y: # @baskingspot_fastpq_mlkem768_encaps_avx512y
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
	subq	$3776, %rsp                     # imm = 0xEC0
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rcx, 24(%rsp)                  # 8-byte Spill
	movq	%rdx, %r12
	movq	%rsi, %rbx
	movq	%rdi, %r13
	leaq	10944(%rsp), %rdi
	movq	%rdx, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	movq	%rax, %r14
	leaq	11520(%rsp), %rdi
	leaq	384(%r12), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	movq	%rax, %r15
	orq	%r14, %r15
	leaq	12096(%rsp), %rdi
	leaq	768(%r12), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	movq	%rax, %rcx
	xorl	%eax, %eax
	orq	%r15, %rcx
	jne	.LBB18_20
# %bb.1:
	movq	%rbx, 16(%rsp)                  # 8-byte Spill
	movq	%r13, 8(%rsp)                   # 8-byte Spill
	leaq	16896(%rsp), %rdi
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
	leaq	baskingspot_fastpq_mlkem768_encaps_avx512y.tail(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	movq	%r15, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%rbx, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1216(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%rsi, %r13
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	5760(%rsp), %rbx
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB18_3
# %bb.2:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB18_3:
	leaq	6336(%rsp), %rbx
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB18_5
# %bb.4:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB18_5:
	leaq	6912(%rsp), %rbx
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB18_7
# %bb.6:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB18_7:
	leaq	baskingspot_fastpq_mlkem768_encaps_avx512y.tail.13(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	408(%r12), %rdx
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	7488(%rsp), %rbx
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB18_9
# %bb.8:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB18_9:
	leaq	8064(%rsp), %rbx
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB18_11
# %bb.10:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB18_11:
	leaq	8640(%rsp), %rbx
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB18_13
# %bb.12:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB18_13:
	leaq	baskingspot_fastpq_mlkem768_encaps_avx512y.tail.14(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	addq	$816, %r12                      # imm = 0x330
	leaq	zeros(%rip), %r14
	movl	$514, %r8d                      # imm = 0x202
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movq	%r12, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	1552(%rsp), %rsi
	leaq	32(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovups	1552(%rsp), %ymm0
	vmovaps	%ymm0, 16928(%rsp)
	leaq	9216(%rsp), %rbx
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	vzeroupper
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB18_15
# %bb.14:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB18_15:
	leaq	9792(%rsp), %rbx
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB18_17
# %bb.16:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB18_17:
	leaq	10368(%rsp), %rbx
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB18_19
# %bb.18:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB18_19:
	leaq	baskingspot_fastpq_mlkem768_encaps_avx512y.tail.15(%rip), %rcx
	leaq	192(%rsp), %r12
	movl	$257, %esi                      # imm = 0x101
	movq	%r12, %rdi
	leaq	16896(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	leaq	zeros(%rip), %r14
	movl	$1, %ecx
	movq	%r12, %rdi
	movq	%r13, %rbx
	movq	%r13, %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	leaq	16960(%rsp), %rdi
	movl	$64, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	16992(%rsp), %rdx
	leaq	baskingspot_fastpq_mlkem768_encaps_avx512y.tail.16(%rip), %rcx
	movl	$458759, %esi                   # imm = 0x70007
	movq	%r12, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	15744(%rsp), %r15
	leaq	16320(%rsp), %r13
	movq	%r13, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r15, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	12672(%rsp), %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	2112(%rsp), %rsi
	movq	%r13, %rdi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r15, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	13696(%rsp), %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	3008(%rsp), %rsi
	movq	%r13, %rdi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r15, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	14720(%rsp), %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem768_encaps_avx512y.tail.17(%rip), %rcx
	movl	$983055, %esi                   # imm = 0xF000F
	movq	%r12, %rdi
	leaq	16992(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	%r13, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	movl	$3, %ecx
	movq	%r15, %rdi
	leaq	5760(%rsp), %rsi
	leaq	12672(%rsp), %r14
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r12
	movq	%r12, %rdi
	movq	%r15, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress10_avx512y@PLT
	movq	%r13, %rdi
	leaq	2112(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	7488(%rsp), %rsi
	movl	$3, %ecx
	movq	%r15, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	320(%r12), %rdi
	movq	%r15, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress10_avx512y@PLT
	movq	%r13, %rdi
	leaq	3008(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	9216(%rsp), %rsi
	movl	$3, %ecx
	movq	%r15, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	640(%r12), %rdi
	movq	%r15, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress10_avx512y@PLT
	leaq	3904(%rsp), %rbx
	movq	%r13, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	movl	$3, %ecx
	movq	%r15, %rdi
	leaq	10944(%rsp), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	addq	$960, %r12                      # imm = 0x3C0
	movq	%r12, %rdi
	movq	%r15, %rsi
	leaq	16896(%rsp), %rdx
	callq	baskingspot_fastpq_kem_compress4_avx512y@PLT
	movl	$192, %esi
	leaq	1216(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$192, %esi
	leaq	2112(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$192, %esi
	leaq	3008(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$192, %esi
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$32, %edx
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	leaq	16960(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$1024, %esi                     # imm = 0x400
	leaq	192(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$4352, %esi                     # imm = 0x1100
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	.size	baskingspot_fastpq_mlkem768_encaps_avx512y, .Lfunc_end18-baskingspot_fastpq_mlkem768_encaps_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem768_encaps_prepared_avx512y # -- Begin function baskingspot_fastpq_mlkem768_encaps_prepared_avx512y
	.globl	baskingspot_fastpq_mlkem768_encaps_prepared_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mlkem768_encaps_prepared_avx512y,@function
baskingspot_fastpq_mlkem768_encaps_prepared_avx512y: # @baskingspot_fastpq_mlkem768_encaps_prepared_avx512y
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
	subq	$768, %rsp                      # imm = 0x300
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r12
	movq	%rsi, 56(%rsp)                  # 8-byte Spill
	movq	%rdi, %r13
	leaq	9792(%rsp), %rbx
	movl	$32, %edx
	movq	%rbx, %rdi
	movq	%rcx, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovaps	32(%r12), %ymm0
	vmovaps	%ymm0, 9824(%rsp)
	leaq	baskingspot_fastpq_mlkem768_encaps_prepared_avx512y.tail(%rip), %rcx
	leaq	64(%rsp), %r14
	movl	$257, %esi                      # imm = 0x101
	movq	%r14, %rdi
	movq	%rbx, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	leaq	1088(%rsp), %rbx
	leaq	zeros(%rip), %rdx
	movl	$1, %ecx
	movq	%r14, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	leaq	9856(%rsp), %rdi
	movl	$64, %edx
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	9888(%rsp), %rdx
	leaq	baskingspot_fastpq_mlkem768_encaps_prepared_avx512y.tail.18(%rip), %rcx
	movl	$458759, %esi                   # imm = 0x70007
	movq	%r14, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%rbx, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	8640(%rsp), %r14
	leaq	9216(%rsp), %r15
	movq	%r15, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r14, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r15, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	5568(%rsp), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	1984(%rsp), %rsi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r14, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r15, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	6592(%rsp), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	2880(%rsp), %rsi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r14, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r15, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	7616(%rsp), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem768_encaps_prepared_avx512y.tail.19(%rip), %rcx
	movl	$983055, %esi                   # imm = 0xF000F
	leaq	64(%rsp), %rbx
	movq	%rbx, %rdi
	leaq	9888(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1088(%rsp), %rbx
	movq	%rbx, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	%r15, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	64(%r12), %rsi
	movl	$3, %ecx
	movq	%r14, %rdi
	leaq	5568(%rsp), %rbx
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	movq	%r13, %rdi
	movq	%r14, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress10_avx512y@PLT
	movq	%r15, %rdi
	leaq	1984(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	1792(%r12), %rsi
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	320(%r13), %rdi
	movq	%r14, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress10_avx512y@PLT
	movq	%r15, %rdi
	leaq	2880(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	3520(%r12), %rsi
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	640(%r13), %rdi
	movq	%r14, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress10_avx512y@PLT
	leaq	3776(%rsp), %rsi
	movq	%r15, %rdi
	movq	%rsi, %r15
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	addq	$5248, %r12                     # imm = 0x1480
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%r12, %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	addq	$960, %r13                      # imm = 0x3C0
	movq	%r13, %rdi
	movq	%r14, %rsi
	leaq	9792(%rsp), %rdx
	callq	baskingspot_fastpq_kem_compress4_avx512y@PLT
	movl	$192, %esi
	leaq	1088(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$192, %esi
	leaq	1984(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$192, %esi
	leaq	2880(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$192, %esi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$32, %edx
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	leaq	9856(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$1024, %esi                     # imm = 0x400
	leaq	64(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$4352, %esi                     # imm = 0x1100
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	.size	baskingspot_fastpq_mlkem768_encaps_prepared_avx512y, .Lfunc_end19-baskingspot_fastpq_mlkem768_encaps_prepared_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem768_decaps_avx512y # -- Begin function baskingspot_fastpq_mlkem768_decaps_avx512y
	.globl	baskingspot_fastpq_mlkem768_decaps_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mlkem768_decaps_avx512y,@function
baskingspot_fastpq_mlkem768_decaps_avx512y: # @baskingspot_fastpq_mlkem768_decaps_avx512y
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
	subq	$3968, %rsp                     # imm = 0xF80
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r15
	movq	%rsi, %r14
	movq	%rdi, 56(%rsp)                  # 8-byte Spill
	leaq	10240(%rsp), %rbx
	leaq	2368(%rdx), %rsi
	vmovups	2336(%rdx), %ymm0
	vmovaps	%ymm0, 10144(%rsp)
	leaq	11968(%rsp), %rdi
	movl	$32, %edx
	vzeroupper
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	96(%r14), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 12096(%rsp)
	vmovups	(%r14), %ymm0
	vmovups	32(%r14), %ymm1
	vmovups	64(%r14), %ymm2
	vmovaps	%ymm2, 12064(%rsp)
	vmovups	%ymm1, 12032(%rsp)
	vmovaps	%ymm0, 12000(%rsp)
	vmovups	1056(%r14), %ymm0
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
	movq	%rbx, %rdi
	movq	%r15, %rsi
	vzeroupper
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	10816(%rsp), %rdi
	leaq	384(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	11392(%rsp), %rdi
	leaq	768(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	1152(%r15), %rsi
	leaq	18496(%rsp), %rdi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	19072(%rsp), %rdi
	leaq	1536(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	19648(%rsp), %rdi
	leaq	1920(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	8960(%rsp), %r13
	movq	%r13, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_unpack10_avx512y@PLT
	leaq	9536(%rsp), %rbx
	movq	%rbx, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	5888(%rsp), %r12
	movq	%r12, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	320(%r14), %rsi
	movq	%r13, %rdi
	callq	baskingspot_fastpq_kem_unpack10_avx512y@PLT
	movq	%rbx, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	6912(%rsp), %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	640(%r14), %rsi
	movq	%r13, %rdi
	callq	baskingspot_fastpq_kem_unpack10_avx512y@PLT
	movq	%rbx, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	7936(%rsp), %rdi
	movq	%rbx, %rsi
	movq	%r14, %rbx
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	movl	$3, %ecx
	movq	%r13, %rdi
	leaq	10240(%rsp), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	10112(%rsp), %rdi
	leaq	960(%r14), %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_kem_recover4_avx512y@PLT
	leaq	2304(%r15), %r13
	leaq	baskingspot_fastpq_mlkem768_decaps_avx512y.tail(%rip), %rcx
	leaq	384(%rsp), %r12
	movl	$201326604, %esi                # imm = 0xC00000C
	movq	%r12, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	nothing(%rip), %rcx
	movl	$3, %esi
	movq	%r12, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1408(%rsp), %rsi
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r12, %rdi
	leaq	1152(%r15), %rdx
	leaq	11968(%rsp), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	1576(%rsp), %rax
	leaq	1288(%r15), %rdx
	leaq	104(%r14), %rcx
	movl	$2, %r8d
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%rax, %r12
	movq	%rax, %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	13312(%rsp), %r14
	leaq	3200(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB20_2
# %bb.1:
	leaq	384(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB20_2:
	leaq	13888(%rsp), %r14
	leaq	4096(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB20_4
# %bb.3:
	leaq	384(%rsp), %rdx
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB20_4:
	leaq	baskingspot_fastpq_mlkem768_decaps_avx512y.tail.20(%rip), %rcx
	leaq	384(%rsp), %r14
	movl	$201326604, %esi                # imm = 0xC00000C
	movq	%r14, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1560(%r15), %rdx
	leaq	376(%rbx), %rcx
	movl	$3, %r8d
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1408(%rsp), %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	14464(%rsp), %r14
	leaq	3200(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB20_6
# %bb.5:
	leaq	384(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB20_6:
	leaq	15040(%rsp), %r14
	leaq	4096(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB20_8
# %bb.7:
	leaq	384(%rsp), %rdx
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB20_8:
	leaq	baskingspot_fastpq_mlkem768_decaps_avx512y.tail.21(%rip), %rcx
	leaq	384(%rsp), %r14
	movl	$134217736, %esi                # imm = 0x8000008
	movq	%r14, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem768_decaps_avx512y.tail.22(%rip), %rcx
	movl	$1028, %esi                     # imm = 0x404
	movq	%r14, %rdi
	leaq	10112(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	leaq	1968(%r15), %rdx
	leaq	784(%rbx), %rcx
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1408(%rsp), %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	10176(%rsp), %rdi
	leaq	3200(%rsp), %rsi
	movl	$64, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2104(%r15), %rdx
	movq	%rbx, 48(%rsp)                  # 8-byte Spill
	leaq	920(%rbx), %rcx
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	1744(%rsp), %rsi
	leaq	224(%rsp), %rdx
	leaq	64(%rsp), %rcx
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r14, %rdi
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovups	1744(%rsp), %ymm0
	vmovaps	%ymm0, 13280(%rsp)
	leaq	12104(%rsp), %rdi
	leaq	2640(%rsp), %rsi
	movl	$32, %edx
	vzeroupper
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	15616(%rsp), %r14
	leaq	4096(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB20_10
# %bb.9:
	leaq	384(%rsp), %rdx
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB20_10:
	leaq	2304(%rsp), %r12
	leaq	10208(%rsp), %rdx
	leaq	baskingspot_fastpq_mlkem768_decaps_avx512y.tail.23(%rip), %rcx
	leaq	384(%rsp), %rbx
	movl	$458759, %esi                   # imm = 0x70007
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	zeros(%rip), %rcx
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1408(%rsp), %r13
	movq	%r13, %rsi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	9536(%rsp), %rbx
	movq	%rbx, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	leaq	8960(%rsp), %r14
	movq	%r14, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%rbx, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	5888(%rsp), %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	movq	%rbx, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r14, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%rbx, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	6912(%rsp), %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	movq	%rbx, %rdi
	leaq	3200(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r14, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%rbx, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	7936(%rsp), %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem768_decaps_avx512y.tail.24(%rip), %rcx
	movl	$983055, %esi                   # imm = 0xF000F
	leaq	384(%rsp), %r12
	movq	%r12, %rdi
	leaq	10208(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r13, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	%rbx, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	movl	$3, %ecx
	movq	%r14, %rdi
	leaq	13312(%rsp), %rsi
	leaq	5888(%rsp), %r13
	movq	%r13, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	12160(%rsp), %rdi
	movq	%r14, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress10_avx512y@PLT
	leaq	4096(%rsp), %rsi
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	movl	$3, %ecx
	movq	%r14, %rdi
	leaq	18496(%rsp), %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	13120(%rsp), %rdi
	movq	%r14, %rsi
	leaq	10112(%rsp), %rdx
	callq	baskingspot_fastpq_kem_compress4_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem768_decaps_avx512y.tail.25(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r12, %rdi
	leaq	2304(%r15), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1600(%rsp), %r13
	movl	$771, %r8d                      # imm = 0x303
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r13, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	16192(%rsp), %r14
	movl	$3, %edx
	movq	%r14, %rdi
	movq	%r13, %rsi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB20_12
# %bb.11:
	leaq	384(%rsp), %rdx
	movq	%r14, %rdi
	movq	%rax, %rsi
	xorl	%ecx, %ecx
	callq	kem_more
.LBB20_12:
	leaq	16768(%rsp), %r14
	leaq	2496(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB20_14
# %bb.13:
	leaq	384(%rsp), %rdx
	movl	$1, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB20_14:
	leaq	17344(%rsp), %r14
	leaq	3392(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	leaq	8960(%rsp), %r13
	ja	.LBB20_16
# %bb.15:
	leaq	384(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB20_16:
	addq	$2336, %r15                     # imm = 0x920
	leaq	17920(%rsp), %r12
	leaq	4288(%rsp), %rsi
	movl	$3, %edx
	movq	%r12, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB20_18
# %bb.17:
	leaq	384(%rsp), %rdx
	movl	$3, %ecx
	movq	%r12, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB20_18:
	leaq	9536(%rsp), %rbx
	movq	%rbx, %rdi
	leaq	2304(%rsp), %r14
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	15040(%rsp), %rsi
	leaq	5888(%rsp), %r12
	movl	$3, %ecx
	movq	%r13, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	12480(%rsp), %rdi
	movq	%r13, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress10_avx512y@PLT
	movq	%rbx, %rdi
	leaq	3200(%rsp), %rbx
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	16768(%rsp), %rsi
	movl	$3, %ecx
	movq	%r13, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	12800(%rsp), %rdi
	movq	%r13, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress10_avx512y@PLT
	movl	$192, %esi
	leaq	1408(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$512, %esi                      # imm = 0x200
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$512, %esi                      # imm = 0x200
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$192, %esi
	leaq	4096(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	vmovdqa	13280(%rsp), %ymm0
	vpxor	(%r15), %ymm0, %ymm0
	vptest	%ymm0, %ymm0
	movl	$0, %ebx
	jne	.LBB20_20
# %bb.19:
	movl	$1088, %r9d                     # imm = 0x440
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	leaq	10176(%rsp), %rsi
	leaq	12104(%rsp), %rdx
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	leaq	12160(%rsp), %r8
	vzeroupper
	callq	baskingspot_fastpq_kem_select_avx512y@PLT
	movl	$1, %ebx
.LBB20_20:
	leaq	384(%rsp), %rdi
	movl	$1024, %esi                     # imm = 0x400
	vzeroupper
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	leaq	5888(%rsp), %rdi
	movl	$7360, %esi                     # imm = 0x1CC0
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
.Lfunc_end20:
	.size	baskingspot_fastpq_mlkem768_decaps_avx512y, .Lfunc_end20-baskingspot_fastpq_mlkem768_decaps_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem768_decaps_prepared_avx512y # -- Begin function baskingspot_fastpq_mlkem768_decaps_prepared_avx512y
	.globl	baskingspot_fastpq_mlkem768_decaps_prepared_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mlkem768_decaps_prepared_avx512y,@function
baskingspot_fastpq_mlkem768_decaps_prepared_avx512y: # @baskingspot_fastpq_mlkem768_decaps_prepared_avx512y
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
	subq	$896, %rsp                      # imm = 0x380
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %rbx
	movq	%rdi, 24(%rsp)                  # 8-byte Spill
	leaq	6976(%rdx), %rsi
	vmovups	32(%rdx), %ymm0
	movq	%rdx, %r15
	movq	%rdx, 16(%rsp)                  # 8-byte Spill
	vmovaps	%ymm0, 4448(%rsp)
	leaq	6272(%rsp), %r12
	movl	$32, %edx
	movq	%r12, %rdi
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
	leaq	3264(%rsp), %r13
	movq	%r13, %rdi
	movq	%rbx, %rsi
	vzeroupper
	callq	baskingspot_fastpq_kem_unpack10_avx512y@PLT
	leaq	4544(%rsp), %r14
	movq	%r14, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	320(%rbx), %rsi
	movq	%r13, %rdi
	callq	baskingspot_fastpq_kem_unpack10_avx512y@PLT
	leaq	5120(%rsp), %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	640(%rbx), %rsi
	movq	%r13, %rdi
	callq	baskingspot_fastpq_kem_unpack10_avx512y@PLT
	leaq	5696(%rsp), %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	7040(%r15), %rdx
	movl	$3, %ecx
	movq	%r13, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	4416(%rsp), %r15
	leaq	960(%rbx), %rsi
	movq	%r15, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_kem_recover4_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem768_decaps_prepared_avx512y.tail(%rip), %rcx
	leaq	7552(%rsp), %r14
	movl	$514, %esi                      # imm = 0x202
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r14, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	8576(%rsp), %r15
	leaq	zeros(%rip), %rcx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r15, %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	4480(%rsp), %rdi
	leaq	9472(%rsp), %r12
	movl	$64, %edx
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	4512(%rsp), %rdx
	leaq	baskingspot_fastpq_mlkem768_decaps_prepared_avx512y.tail.26(%rip), %rcx
	movl	$917518, %esi                   # imm = 0xE000E
	movq	%r14, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	104(%rbx), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r15, %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	3840(%rsp), %r15
	movq	%r15, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r15, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	192(%rsp), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	10368(%rsp), %rsi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r15, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	1216(%rsp), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	11264(%rsp), %rsi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r15, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	2240(%rsp), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem768_decaps_prepared_avx512y.tail.27(%rip), %rcx
	movl	$131074, %esi                   # imm = 0x20002
	movq	%r14, %rdi
	leaq	4512(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	240(%rbx), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	8576(%rsp), %r12
	movq	%r12, %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	%r15, %rdi
	leaq	9472(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	64(%r14), %rsi
	movl	$3, %ecx
	movq	%r13, %rdi
	leaq	192(%rsp), %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	6464(%rsp), %rdi
	movq	%r13, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress10_avx512y@PLT
	leaq	376(%rbx), %rdx
	movl	$5, %ecx
	leaq	7552(%rsp), %r13
	movq	%r13, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem768_decaps_prepared_avx512y.tail.28(%rip), %rcx
	movl	$917518, %esi                   # imm = 0xE000E
	movq	%r13, %rdi
	leaq	4512(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	32(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r12, %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	6408(%rsp), %rdi
	movl	$32, %edx
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	%r15, %rdi
	leaq	9472(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	1792(%r14), %rsi
	movl	$3, %ecx
	leaq	3264(%rsp), %r13
	movq	%r13, %rdi
	leaq	192(%rsp), %r12
	movq	%r12, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	6784(%rsp), %rdi
	movq	%r13, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress10_avx512y@PLT
	movq	%r15, %rdi
	leaq	10368(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	3520(%r14), %rsi
	movl	$3, %ecx
	movq	%r13, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	7104(%rsp), %rdi
	movq	%r13, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress10_avx512y@PLT
	movq	%r15, %rdi
	leaq	11264(%rsp), %r15
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	movq	%r14, %rsi
	addq	$5248, %rsi                     # imm = 0x1480
	movl	$3, %ecx
	movq	%r13, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	7424(%rsp), %rdi
	movq	%r13, %rsi
	leaq	4416(%rsp), %rdx
	callq	baskingspot_fastpq_kem_compress4_avx512y@PLT
	movl	$192, %esi
	leaq	8576(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$192, %esi
	leaq	9472(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$192, %esi
	leaq	10368(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$192, %esi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$1088, %r9d                     # imm = 0x440
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	leaq	4480(%rsp), %rsi
	leaq	6408(%rsp), %rdx
	movq	%rbx, %rcx
	leaq	6464(%rsp), %r8
	callq	baskingspot_fastpq_kem_select_avx512y@PLT
	movl	$1024, %esi                     # imm = 0x400
	leaq	7552(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$7360, %esi                     # imm = 0x1CC0
	movq	%r12, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	.size	baskingspot_fastpq_mlkem768_decaps_prepared_avx512y, .Lfunc_end21-baskingspot_fastpq_mlkem768_decaps_prepared_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem1024_keygen_avx512y # -- Begin function baskingspot_fastpq_mlkem1024_keygen_avx512y
	.globl	baskingspot_fastpq_mlkem1024_keygen_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mlkem1024_keygen_avx512y,@function
baskingspot_fastpq_mlkem1024_keygen_avx512y: # @baskingspot_fastpq_mlkem1024_keygen_avx512y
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
	.size	baskingspot_fastpq_mlkem1024_keygen_avx512y, .Lfunc_end22-baskingspot_fastpq_mlkem1024_keygen_avx512y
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
	subq	$3008, %rsp                     # imm = 0xBC0
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rcx, 8(%rsp)                   # 8-byte Spill
	movq	%rdx, %r14
	movq	%rsi, %r15
	movq	%rdi, %r13
	leaq	generate4.tail(%rip), %rcx
	leaq	192(%rsp), %r12
	movl	$257, %esi                      # imm = 0x101
	movq	%r12, %rdi
	movq	%r8, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1216(%rsp), %rbx
	leaq	zeros(%rip), %rdx
	movl	$1, %ecx
	movq	%r12, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	leaq	11008(%rsp), %rdi
	movl	$64, %edx
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovaps	11008(%rsp), %ymm0
	movq	%r13, (%rsp)                    # 8-byte Spill
	vmovups	%ymm0, 1536(%r13)
	leaq	11040(%rsp), %rdx
	leaq	generate4.tail.63(%rip), %rcx
	movl	$983055, %esi                   # imm = 0xF000F
	movq	%r12, %rdi
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%rbx, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	9792(%rsp), %rax
	leaq	10368(%rsp), %r12
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movq	%rax, %rbx
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%rbx, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r12, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	5696(%rsp), %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	testq	%r15, %r15
	movq	%r15, %rdi
	cmoveq	%rbx, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_pack12_avx512y@PLT
	testq	%r14, %r14
	je	.LBB23_2
# %bb.1:
	movq	%r12, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	11648(%r14), %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
.LBB23_2:
	leaq	2112(%rsp), %rsi
	movq	%r12, %rdi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%rbx, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r12, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	6720(%rsp), %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	384(%r15), %rdi
	testq	%r15, %r15
	cmoveq	%rbx, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_pack12_avx512y@PLT
	testq	%r14, %r14
	je	.LBB23_4
# %bb.3:
	movq	%r12, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	12672(%r14), %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
.LBB23_4:
	leaq	3008(%rsp), %rsi
	movq	%r12, %rdi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%rbx, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r12, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	7744(%rsp), %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	768(%r15), %rdi
	testq	%r15, %r15
	cmoveq	%rbx, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_pack12_avx512y@PLT
	testq	%r14, %r14
	leaq	11008(%rsp), %r13
	je	.LBB23_6
# %bb.5:
	movq	%r12, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	13696(%r14), %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
.LBB23_6:
	leaq	3904(%rsp), %rsi
	movq	%r12, %rdi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%rbx, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r12, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	8768(%rsp), %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	1152(%r15), %rdi
	testq	%r15, %r15
	cmoveq	%rbx, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_pack12_avx512y@PLT
	testq	%r14, %r14
	je	.LBB23_8
# %bb.7:
	movq	%r12, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	addq	$14720, %r14                    # imm = 0x3980
	movq	%r14, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
.LBB23_8:
	leaq	generate4.tail.64(%rip), %rcx
	leaq	192(%rsp), %r14
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	zeros(%rip), %rcx
	movl	$771, %r8d                      # imm = 0x303
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1216(%rsp), %rbx
	movq	%rbx, %rsi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	64(%r15), %r14
	movl	$3, %edx
	movq	%r14, %rdi
	movq	%rbx, %rsi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB23_10
# %bb.9:
	leaq	192(%rsp), %rdx
	movq	%r14, %rdi
	movq	%rax, %rsi
	xorl	%ecx, %ecx
	callq	kem_more
.LBB23_10:
	movq	%r14, 24(%rsp)                  # 8-byte Spill
	leaq	2368(%r15), %r14
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB23_12
# %bb.11:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_12:
	leaq	4672(%r15), %r14
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB23_14
# %bb.13:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_14:
	leaq	6976(%r15), %r14
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB23_16
# %bb.15:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_16:
	leaq	generate4.tail.65(%rip), %rcx
	leaq	192(%rsp), %r14
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	zeros(%rip), %rcx
	movl	$771, %r8d                      # imm = 0x303
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1216(%rsp), %rbx
	movq	%rbx, %rsi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	640(%r15), %r14
	movl	$3, %edx
	movq	%r14, %rdi
	movq	%rbx, %rsi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB23_18
# %bb.17:
	leaq	192(%rsp), %rdx
	movq	%r14, %rdi
	movq	%rax, %rsi
	xorl	%ecx, %ecx
	callq	kem_more
.LBB23_18:
	movq	%r14, 16(%rsp)                  # 8-byte Spill
	leaq	2944(%r15), %r14
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB23_20
# %bb.19:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_20:
	leaq	5248(%r15), %r14
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB23_22
# %bb.21:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_22:
	leaq	7552(%r15), %r14
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB23_24
# %bb.23:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_24:
	leaq	generate4.tail.66(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$196611, %esi                   # imm = 0x30003
	movq	%rbx, %rdi
	leaq	11040(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	generate4.tail.67(%rip), %rcx
	movl	$201326604, %esi                # imm = 0xC00000C
	movq	%rbx, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	zeros(%rip), %rcx
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1216(%rsp), %rbx
	movq	%rbx, %rsi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	10368(%rsp), %r14
	movq	%r14, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	leaq	9792(%rsp), %r15
	movq	%r15, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	leaq	11072(%rsp), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	movq	%r14, %rdi
	leaq	2112(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r15, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	leaq	11648(%rsp), %r12
	movq	%r12, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	5696(%rsp), %rbx
	movl	$4, %r8d
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	movq	%r13, %rdi
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	movq	%rbx, %rdx
	leaq	11072(%rsp), %rcx
	callq	baskingspot_fastpq_kem_key_row_avx512y@PLT
	leaq	384(%r13), %rdi
	movl	$4, %r8d
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	movq	%rbx, %rdx
	movq	%r12, %rcx
	callq	baskingspot_fastpq_kem_key_row_avx512y@PLT
	leaq	generate4.tail.68(%rip), %rcx
	movl	$131074, %esi                   # imm = 0x20002
	leaq	192(%rsp), %rbx
	movq	%rbx, %rdi
	leaq	11040(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%rbx, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1384(%rsp), %rsi
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rdx
	leaq	zeros(%rip), %r12
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	2280(%rsp), %rsi
	movq	%r14, %rdi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r15, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	leaq	12224(%rsp), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	generate4.tail.69(%rip), %rcx
	movl	$131074, %esi                   # imm = 0x20002
	movq	%rbx, %rdi
	leaq	11040(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1552(%rsp), %rsi
	leaq	136(%r13), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	1216(%rbx), %r15
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%r15, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB23_26
# %bb.25:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%r15, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_26:
	leaq	3520(%rbx), %r14
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB23_28
# %bb.27:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_28:
	leaq	2448(%rsp), %rsi
	leaq	10368(%rsp), %r14
	movq	%r14, %rdi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	leaq	9792(%rsp), %rbx
	movq	%rbx, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	leaq	12800(%rsp), %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	generate4.tail.70(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	leaq	11008(%rsp), %r13
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %rax
	leaq	272(%rax), %rdx
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1216(%rsp), %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	5824(%rbx), %r14
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB23_30
# %bb.29:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_30:
	leaq	8128(%rbx), %r14
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB23_32
# %bb.31:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_32:
	leaq	1792(%rbx), %r12
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%r12, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB23_34
# %bb.33:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%r12, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_34:
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	768(%r14), %rdi
	leaq	5696(%rsp), %rdx
	movl	$4, %r8d
	movq	%r15, %rsi
	leaq	12224(%rsp), %rcx
	callq	baskingspot_fastpq_kem_key_row_avx512y@PLT
	leaq	generate4.tail.71(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	680(%r14), %rdx
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1216(%rsp), %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	4096(%rbx), %r14
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB23_36
# %bb.35:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_36:
	leaq	6400(%rbx), %r14
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB23_38
# %bb.37:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_38:
	leaq	8704(%rbx), %r14
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB23_40
# %bb.39:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB23_40:
	vmovq	(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	1152(%r13), %rdi
	leaq	5696(%rsp), %r14
	movl	$4, %r8d
	movq	%r12, %rsi
	movq	%r14, %rdx
	leaq	12800(%rsp), %rcx
	callq	baskingspot_fastpq_kem_key_row_avx512y@PLT
	vmovq	1560(%r13), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 96(%rsp)
	vmovups	1496(%r13), %ymm0
	vmovups	1528(%r13), %ymm1
	vmovaps	%ymm1, 64(%rsp)
	vmovaps	%ymm0, 32(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 104(%rsp)
	vmovups	%ymm0, 136(%rsp)
	movb	$6, 104(%rsp)
	movb	$-128, 167(%rsp)
	addq	$1088, %r13                     # imm = 0x440
	leaq	192(%rsp), %r15
	movl	$3, %ecx
	movq	%r15, %rdi
	leaq	1216(%rsp), %r12
	movq	%r12, %rsi
	movq	%r13, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	leaq	32(%rsp), %rdx
	movl	$1, %ecx
	movq	%r15, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	vmovaps	(%r12), %ymm0
	vmovaps	%ymm0, 32(%rbx)
	movl	$192, %esi
	movq	%r12, %rdi
	vzeroupper
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$512, %esi                      # imm = 0x200
	leaq	2112(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$192, %esi
	leaq	3008(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$192, %esi
	leaq	3904(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$1024, %esi                     # imm = 0x400
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$7680, %esi                     # imm = 0x1E00
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	.hidden	baskingspot_fastpq_mlkem1024_keygen_prepared_avx512y # -- Begin function baskingspot_fastpq_mlkem1024_keygen_prepared_avx512y
	.globl	baskingspot_fastpq_mlkem1024_keygen_prepared_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mlkem1024_keygen_prepared_avx512y,@function
baskingspot_fastpq_mlkem1024_keygen_prepared_avx512y: # @baskingspot_fastpq_mlkem1024_keygen_prepared_avx512y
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
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	9856(%r14), %rdi
	leaq	384(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	10432(%r14), %rdi
	leaq	768(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	11008(%r14), %rdi
	addq	$1152, %r15                     # imm = 0x480
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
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
	.size	baskingspot_fastpq_mlkem1024_keygen_prepared_avx512y, .Lfunc_end24-baskingspot_fastpq_mlkem1024_keygen_prepared_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem1024_prepare_ek_avx512y # -- Begin function baskingspot_fastpq_mlkem1024_prepare_ek_avx512y
	.globl	baskingspot_fastpq_mlkem1024_prepare_ek_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mlkem1024_prepare_ek_avx512y,@function
baskingspot_fastpq_mlkem1024_prepare_ek_avx512y: # @baskingspot_fastpq_mlkem1024_prepare_ek_avx512y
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
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	movq	%rax, %r15
	leaq	9856(%r14), %rdi
	leaq	384(%rbx), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	movq	%rax, %r12
	orq	%r15, %r12
	leaq	10432(%r14), %rdi
	leaq	768(%rbx), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	movq	%rax, %r15
	orq	%r12, %r15
	leaq	11008(%r14), %rdi
	leaq	1152(%rbx), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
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
	.size	baskingspot_fastpq_mlkem1024_prepare_ek_avx512y, .Lfunc_end25-baskingspot_fastpq_mlkem1024_prepare_ek_avx512y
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
	subq	$1728, %rsp                     # imm = 0x6C0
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
	leaq	1536(%rsi), %r12
	leaq	prepare4.tail(%rip), %rcx
	leaq	192(%rsp), %r13
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r13, %rdi
	movq	%r12, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1216(%rsp), %r15
	leaq	zeros(%rip), %rcx
	movl	$771, %r8d                      # imm = 0x303
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r15, %rsi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	64(%rbx), %r13
	movl	$3, %edx
	movq	%r13, %rdi
	movq	%r15, %rsi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB26_2
# %bb.1:
	leaq	192(%rsp), %rdx
	movq	%r13, %rdi
	movq	%rax, %rsi
	xorl	%ecx, %ecx
	callq	kem_more
.LBB26_2:
	leaq	640(%rbx), %r13
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB26_4
# %bb.3:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB26_4:
	leaq	1216(%rbx), %r13
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB26_6
# %bb.5:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB26_6:
	leaq	1792(%rbx), %r13
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB26_8
# %bb.7:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB26_8:
	leaq	prepare4.tail.72(%rip), %rcx
	leaq	192(%rsp), %r13
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%r13, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r13, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r15, %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	2368(%rbx), %r13
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB26_10
# %bb.9:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB26_10:
	leaq	2944(%rbx), %r13
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB26_12
# %bb.11:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB26_12:
	leaq	3520(%rbx), %r13
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB26_14
# %bb.13:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB26_14:
	leaq	prepare4.tail.73(%rip), %rcx
	leaq	192(%rsp), %r13
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%r13, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	408(%r14), %rdx
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	4096(%rbx), %r13
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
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
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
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
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB26_20
# %bb.19:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB26_20:
	leaq	prepare4.tail.74(%rip), %rcx
	leaq	192(%rsp), %r13
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%r13, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	816(%r14), %rdx
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	5824(%rbx), %r13
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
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
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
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
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%r13, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB26_26
# %bb.25:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB26_26:
	leaq	prepare4.tail.75(%rip), %rcx
	leaq	192(%rsp), %r13
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%r13, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	addq	$1224, %r14                     # imm = 0x4C8
	leaq	zeros(%rip), %r12
	movl	$514, %r8d                      # imm = 0x202
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r15, %rsi
	movq	%r14, %rdx
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	1552(%rsp), %rsi
	leaq	32(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovups	1552(%rsp), %ymm0
	vmovups	%ymm0, 32(%rbx)
	leaq	7552(%rbx), %r14
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	vzeroupper
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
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
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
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
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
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
	.hidden	baskingspot_fastpq_mlkem1024_prepare_dk_avx512y # -- Begin function baskingspot_fastpq_mlkem1024_prepare_dk_avx512y
	.globl	baskingspot_fastpq_mlkem1024_prepare_dk_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mlkem1024_prepare_dk_avx512y,@function
baskingspot_fastpq_mlkem1024_prepare_dk_avx512y: # @baskingspot_fastpq_mlkem1024_prepare_dk_avx512y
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
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	9856(%rbx), %rdi
	leaq	1920(%r14), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	10432(%rbx), %rdi
	leaq	2304(%r14), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	11008(%rbx), %rdi
	leaq	2688(%r14), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	11584(%rbx), %rdi
	leaq	3136(%r14), %rsi
	movl	$32, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	11648(%rbx), %r12
	movq	%rsp, %r15
	movq	%r15, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	movq	%r12, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	384(%r14), %rsi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	12672(%rbx), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	768(%r14), %rsi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	13696(%rbx), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	addq	$1152, %r14                     # imm = 0x480
	movq	%r15, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	addq	$14720, %rbx                    # imm = 0x3980
	movq	%rbx, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	movl	$576, %esi                      # imm = 0x240
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	.size	baskingspot_fastpq_mlkem1024_prepare_dk_avx512y, .Lfunc_end27-baskingspot_fastpq_mlkem1024_prepare_dk_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem1024_encaps_avx512y # -- Begin function baskingspot_fastpq_mlkem1024_encaps_avx512y
	.globl	baskingspot_fastpq_mlkem1024_encaps_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mlkem1024_encaps_avx512y,@function
baskingspot_fastpq_mlkem1024_encaps_avx512y: # @baskingspot_fastpq_mlkem1024_encaps_avx512y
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
	subq	$2304, %rsp                     # imm = 0x900
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rcx, 24(%rsp)                  # 8-byte Spill
	movq	%rdx, %r15
	movq	%rsi, %rbx
	movq	%rdi, %r13
	leaq	14976(%rsp), %rdi
	movq	%rdx, %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	movq	%rax, %r14
	leaq	15552(%rsp), %rdi
	leaq	384(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	movq	%rax, %r12
	orq	%r14, %r12
	leaq	16128(%rsp), %rdi
	leaq	768(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	movq	%rax, %r14
	orq	%r12, %r14
	leaq	16704(%rsp), %rdi
	leaq	1152(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	movq	%rax, %rcx
	xorl	%eax, %eax
	orq	%r14, %rcx
	jne	.LBB28_34
# %bb.1:
	movq	%rbx, 16(%rsp)                  # 8-byte Spill
	movq	%r13, 8(%rsp)                   # 8-byte Spill
	leaq	22528(%rsp), %r13
	movl	$32, %edx
	movq	%r13, %rdi
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	1560(%r15), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 96(%rsp)
	vmovups	1496(%r15), %ymm0
	vmovups	1528(%r15), %ymm1
	vmovaps	%ymm1, 64(%rsp)
	vmovaps	%ymm0, 32(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 104(%rsp)
	vmovups	%ymm0, 136(%rsp)
	movb	$6, 104(%rsp)
	movb	$-128, 167(%rsp)
	leaq	1536(%r15), %r12
	leaq	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	movq	%r12, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%rbx, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1216(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	5760(%rsp), %rbx
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB28_3
# %bb.2:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_3:
	leaq	6336(%rsp), %rbx
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB28_5
# %bb.4:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_5:
	leaq	6912(%rsp), %rbx
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB28_7
# %bb.6:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_7:
	leaq	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.29(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	408(%r15), %rdx
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1216(%rsp), %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	7488(%rsp), %rbx
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB28_9
# %bb.8:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_9:
	leaq	8064(%rsp), %rbx
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB28_11
# %bb.10:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_11:
	leaq	8640(%rsp), %rbx
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB28_13
# %bb.12:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_13:
	leaq	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.30(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	816(%r15), %rdx
	leaq	zeros(%rip), %rcx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1216(%rsp), %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	9216(%rsp), %rbx
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB28_15
# %bb.14:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_15:
	leaq	9792(%rsp), %rbx
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB28_17
# %bb.16:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_17:
	leaq	10368(%rsp), %rbx
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB28_19
# %bb.18:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_19:
	leaq	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.31(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	addq	$1224, %r15                     # imm = 0x4C8
	leaq	zeros(%rip), %r14
	movl	$514, %r8d                      # imm = 0x202
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1216(%rsp), %rsi
	movq	%r15, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	1552(%rsp), %rsi
	leaq	32(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovups	1552(%rsp), %ymm0
	vmovaps	%ymm0, 22560(%rsp)
	leaq	10944(%rsp), %rbx
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	vzeroupper
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB28_21
# %bb.20:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_21:
	leaq	11520(%rsp), %rbx
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB28_23
# %bb.22:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_23:
	leaq	12096(%rsp), %rbx
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB28_25
# %bb.24:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_25:
	leaq	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.32(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.33(%rip), %rcx
	movl	$257, %esi                      # imm = 0x101
	movq	%rbx, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	leaq	zeros(%rip), %r14
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1216(%rsp), %r15
	movq	%r15, %rsi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	22592(%rsp), %rdi
	movl	$64, %edx
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1384(%rsp), %rsi
	movl	$770, %r8d                      # imm = 0x302
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	12672(%rsp), %rbx
	leaq	2112(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB28_27
# %bb.26:
	leaq	192(%rsp), %rdx
	movl	$1, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_27:
	leaq	13248(%rsp), %rbx
	leaq	3008(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB28_29
# %bb.28:
	leaq	192(%rsp), %rdx
	movl	$2, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_29:
	leaq	13824(%rsp), %rbx
	leaq	3904(%rsp), %rsi
	movl	$3, %edx
	movq	%rbx, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB28_31
# %bb.30:
	leaq	192(%rsp), %rdx
	movl	$3, %ecx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB28_31:
	leaq	22624(%rsp), %rdx
	leaq	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.34(%rip), %rcx
	leaq	192(%rsp), %rbx
	movl	$917518, %esi                   # imm = 0xE000E
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.35(%rip), %rcx
	movl	$16777217, %esi                 # imm = 0x1000001
	movq	%rbx, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	zeros(%rip), %r14
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1216(%rsp), %rsi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	21376(%rsp), %r12
	leaq	21952(%rsp), %r15
	leaq	2112(%rsp), %rsi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r12, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r15, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	19328(%rsp), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	3008(%rsp), %rsi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r12, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r15, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	18304(%rsp), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	3904(%rsp), %rsi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r12, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r15, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	17280(%rsp), %r13
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.36(%rip), %rcx
	movl	$917518, %esi                   # imm = 0xE000E
	movq	%rbx, %rdi
	leaq	22624(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1384(%rsp), %rsi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	2280(%rsp), %rsi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r12, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r15, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	20352(%rsp), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	3176(%rsp), %rsi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	movl	$4, %ecx
	movq	%r12, %rdi
	leaq	5760(%rsp), %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r14
	movq	%r14, %rdi
	movq	%r12, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress11_avx512y@PLT
	leaq	4072(%rsp), %rsi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	8064(%rsp), %rsi
	movl	$4, %ecx
	movq	%r12, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	352(%r14), %rdi
	movq	%r12, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress11_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.37(%rip), %rcx
	movl	$917518, %esi                   # imm = 0xE000E
	movq	%rbx, %rdi
	leaq	22624(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1552(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	14400(%rsp), %rbx
	movl	$3, %edx
	movq	%rbx, %rdi
	leaq	1216(%rsp), %rsi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB28_33
# %bb.32:
	leaq	192(%rsp), %rdx
	movq	%rbx, %rdi
	movq	%rax, %rsi
	xorl	%ecx, %ecx
	callq	kem_more
.LBB28_33:
	leaq	2448(%rsp), %rsi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	10368(%rsp), %rsi
	leaq	17280(%rsp), %rbx
	movl	$4, %ecx
	movq	%r12, %rdi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	704(%r14), %rdi
	movq	%r12, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress11_avx512y@PLT
	leaq	4240(%rsp), %rsi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	movl	$4, %ecx
	movq	%r12, %rdi
	leaq	14976(%rsp), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	1408(%r14), %rdi
	movq	%r12, %rsi
	leaq	22528(%rsp), %rdx
	callq	baskingspot_fastpq_kem_compress5_avx512y@PLT
	leaq	3344(%rsp), %rsi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	12672(%rsp), %rsi
	movl	$4, %ecx
	movq	%r12, %rdi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	addq	$1056, %r14                     # imm = 0x420
	movq	%r14, %rdi
	movq	%r12, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress11_avx512y@PLT
	movl	$512, %esi                      # imm = 0x200
	leaq	1216(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$512, %esi                      # imm = 0x200
	leaq	2112(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$512, %esi                      # imm = 0x200
	leaq	3008(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$512, %esi                      # imm = 0x200
	leaq	3904(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$32, %edx
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	leaq	22592(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	192(%rsp), %rdi
	movl	$1024, %esi                     # imm = 0x400
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$5376, %esi                     # imm = 0x1500
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	.size	baskingspot_fastpq_mlkem1024_encaps_avx512y, .Lfunc_end28-baskingspot_fastpq_mlkem1024_encaps_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y # -- Begin function baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y
	.globl	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y,@function
baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y: # @baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y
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
	subq	$2880, %rsp                     # imm = 0xB40
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r14
	movq	%rdx, 40(%rsp)                  # 8-byte Spill
	movq	%rsi, 56(%rsp)                  # 8-byte Spill
	movq	%rdi, 48(%rsp)                  # 8-byte Spill
	leaq	10816(%rsp), %rbx
	movl	$32, %edx
	movq	%rbx, %rdi
	movq	%rcx, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovaps	32(%r14), %ymm0
	vmovaps	%ymm0, 10848(%rsp)
	leaq	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y.tail(%rip), %rcx
	leaq	64(%rsp), %r14
	movl	$257, %esi                      # imm = 0x101
	movq	%r14, %rdi
	movq	%rbx, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	leaq	1088(%rsp), %r12
	leaq	zeros(%rip), %rbx
	movl	$1, %ecx
	movq	%r14, %rdi
	movq	%r12, %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	leaq	10880(%rsp), %rdi
	movl	$64, %edx
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	10912(%rsp), %r13
	leaq	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y.tail.38(%rip), %rcx
	movl	$983055, %esi                   # imm = 0xF000F
	movq	%r14, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r12, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	9664(%rsp), %r15
	leaq	10240(%rsp), %r14
	movq	%r14, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r15, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r14, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	5568(%rsp), %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	1984(%rsp), %rsi
	movq	%r14, %rdi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r15, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r14, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	6592(%rsp), %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	2880(%rsp), %rsi
	movq	%r14, %rdi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r15, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r14, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	7616(%rsp), %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	3776(%rsp), %rsi
	movq	%r14, %rdi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r15, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r14, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	8640(%rsp), %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y.tail.39(%rip), %rcx
	movl	$65537, %esi                    # imm = 0x10001
	leaq	64(%rsp), %rbx
	movq	%rbx, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%rbx, %r13
	movq	%r12, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run1_avx512y@PLT
	movq	%r14, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	64(%rbx), %rsi
	movl	$4, %ecx
	movq	%r15, %rdi
	leaq	5568(%rsp), %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %r12
	movq	%r12, %rdi
	movq	%r15, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress11_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y.tail.40(%rip), %rcx
	movl	$983055, %esi                   # imm = 0xF000F
	movq	%r13, %rdi
	leaq	10912(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r13, %rdi
	leaq	1088(%rsp), %r13
	movq	%r13, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	%r14, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	2368(%rbx), %rsi
	movl	$4, %ecx
	movq	%r15, %rdi
	leaq	5568(%rsp), %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	352(%r12), %rdi
	movq	%r15, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress11_avx512y@PLT
	movq	%r14, %rdi
	leaq	1984(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	4672(%rbx), %rsi
	movl	$4, %ecx
	movq	%r15, %rdi
	leaq	5568(%rsp), %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	704(%r12), %rdi
	movq	%r12, %r13
	movq	%r15, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress11_avx512y@PLT
	movq	%r14, %rdi
	leaq	2880(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	6976(%rbx), %rsi
	movl	$4, %ecx
	movq	%r15, %rdi
	leaq	5568(%rsp), %r12
	movq	%r12, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	1056(%r13), %rdi
	movq	%r15, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress11_avx512y@PLT
	movq	%r14, %rdi
	leaq	3776(%rsp), %r14
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	addq	$9280, %rbx                     # imm = 0x2440
	movl	$4, %ecx
	movq	%r15, %rdi
	movq	%rbx, %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	movq	%r13, %rdi
	addq	$1408, %rdi                     # imm = 0x580
	movq	%r15, %rsi
	leaq	10816(%rsp), %rdx
	callq	baskingspot_fastpq_kem_compress5_avx512y@PLT
	movl	$192, %esi
	leaq	1088(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$192, %esi
	leaq	1984(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$192, %esi
	leaq	2880(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$192, %esi
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$32, %edx
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	leaq	10880(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$1024, %esi                     # imm = 0x400
	leaq	64(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$5376, %esi                     # imm = 0x1500
	movq	%r12, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	.size	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y, .Lfunc_end29-baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem1024_decaps_avx512y # -- Begin function baskingspot_fastpq_mlkem1024_decaps_avx512y
	.globl	baskingspot_fastpq_mlkem1024_decaps_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mlkem1024_decaps_avx512y,@function
baskingspot_fastpq_mlkem1024_decaps_avx512y: # @baskingspot_fastpq_mlkem1024_decaps_avx512y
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
	subq	$2496, %rsp                     # imm = 0x9C0
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r15
	movq	%rsi, %rbx
	movq	%rdi, 40(%rsp)                  # 8-byte Spill
	leaq	11264(%rsp), %r14
	leaq	3136(%rdx), %rsi
	vmovups	3104(%rdx), %ymm0
	vmovaps	%ymm0, 11168(%rsp)
	leaq	13568(%rsp), %rdi
	movl	$32, %edx
	vzeroupper
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	96(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 13696(%rsp)
	vmovups	(%rbx), %ymm0
	vmovups	32(%rbx), %ymm1
	vmovups	64(%rbx), %ymm2
	vmovaps	%ymm2, 13664(%rsp)
	vmovups	%ymm1, 13632(%rsp)
	vmovaps	%ymm0, 13600(%rsp)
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
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	11840(%rsp), %rdi
	leaq	384(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	12416(%rsp), %rdi
	leaq	768(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	12992(%rsp), %rdi
	leaq	1152(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	1536(%r15), %rsi
	leaq	24640(%rsp), %rdi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	25216(%rsp), %rdi
	leaq	1920(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	25792(%rsp), %rdi
	leaq	2304(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	26368(%rsp), %rdi
	leaq	2688(%r15), %rsi
	callq	baskingspot_fastpq_kem_unpack12_avx512y@PLT
	leaq	9984(%rsp), %r14
	movq	%r14, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_unpack11_avx512y@PLT
	leaq	10560(%rsp), %r13
	movq	%r13, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	5888(%rsp), %r12
	movq	%r12, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	352(%rbx), %rsi
	movq	%r14, %rdi
	callq	baskingspot_fastpq_kem_unpack11_avx512y@PLT
	movq	%r13, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	6912(%rsp), %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	704(%rbx), %rsi
	movq	%r14, %rdi
	callq	baskingspot_fastpq_kem_unpack11_avx512y@PLT
	movq	%r13, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	7936(%rsp), %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	1056(%rbx), %rsi
	movq	%r14, %rdi
	callq	baskingspot_fastpq_kem_unpack11_avx512y@PLT
	movq	%r13, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	8960(%rsp), %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	movl	$4, %ecx
	movq	%r14, %rdi
	leaq	11264(%rsp), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	11136(%rsp), %r13
	leaq	1408(%rbx), %rsi
	movq	%r13, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_recover5_avx512y@PLT
	leaq	3072(%r15), %rdx
	leaq	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail(%rip), %rcx
	leaq	384(%rsp), %r14
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1408(%rsp), %r12
	leaq	zeros(%rip), %rcx
	movl	$771, %r8d                      # imm = 0x303
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r12, %rsi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	15424(%rsp), %r14
	movl	$3, %edx
	movq	%r14, %rdi
	movq	%r12, %rsi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB30_2
# %bb.1:
	leaq	384(%rsp), %rdx
	movq	%r14, %rdi
	movq	%rax, %rsi
	xorl	%ecx, %ecx
	callq	kem_more
.LBB30_2:
	leaq	16000(%rsp), %r14
	leaq	2304(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB30_4
# %bb.3:
	leaq	384(%rsp), %rdx
	movl	$1, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_4:
	leaq	16576(%rsp), %r14
	leaq	3200(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB30_6
# %bb.5:
	leaq	384(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_6:
	leaq	17152(%rsp), %r14
	leaq	4096(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB30_8
# %bb.7:
	leaq	384(%rsp), %rdx
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_8:
	leaq	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.41(%rip), %rcx
	leaq	384(%rsp), %r14
	movl	$201326604, %esi                # imm = 0xC00000C
	movq	%r14, %rdi
	leaq	3072(%r15), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.42(%rip), %rcx
	movl	$514, %esi                      # imm = 0x202
	movq	%r14, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	leaq	zeros(%rip), %rcx
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r12, %rsi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	11200(%rsp), %rdi
	leaq	2304(%rsp), %rsi
	movl	$64, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	nothing(%rip), %rcx
	movl	$3, %esi
	movq	%r14, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1576(%rsp), %rsi
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1536(%r15), %rdx
	leaq	13568(%rsp), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	1744(%rsp), %rsi
	leaq	1672(%r15), %rdx
	leaq	104(%rbx), %rcx
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r14, %rdi
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	17728(%rsp), %r14
	leaq	3200(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB30_10
# %bb.9:
	leaq	384(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_10:
	leaq	18304(%rsp), %r14
	leaq	4096(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB30_12
# %bb.11:
	leaq	384(%rsp), %rdx
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_12:
	leaq	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.43(%rip), %rcx
	leaq	384(%rsp), %r14
	movl	$201326604, %esi                # imm = 0xC00000C
	movq	%r14, %rdi
	leaq	3072(%r15), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1808(%r15), %rdx
	leaq	240(%rbx), %rcx
	movl	$3, %r8d
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	18880(%rsp), %r14
	leaq	3200(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB30_14
# %bb.13:
	leaq	384(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_14:
	leaq	19456(%rsp), %r14
	leaq	4096(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB30_16
# %bb.15:
	leaq	384(%rsp), %rdx
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_16:
	leaq	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.44(%rip), %rcx
	leaq	384(%rsp), %r14
	movl	$201326604, %esi                # imm = 0xC00000C
	movq	%r14, %rdi
	leaq	3072(%r15), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	2216(%r15), %rdx
	leaq	648(%rbx), %rcx
	movl	$3, %r8d
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	20032(%rsp), %r14
	leaq	3200(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB30_18
# %bb.17:
	leaq	384(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_18:
	leaq	20608(%rsp), %r14
	leaq	4096(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB30_20
# %bb.19:
	leaq	384(%rsp), %rdx
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_20:
	leaq	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.45(%rip), %rcx
	leaq	384(%rsp), %r14
	movl	$201326604, %esi                # imm = 0xC00000C
	movq	%r14, %rdi
	leaq	3072(%r15), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	2624(%r15), %rdx
	movl	$3, %r8d
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r12, %rsi
	leaq	1056(%rbx), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	21184(%rsp), %r14
	leaq	3200(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB30_22
# %bb.21:
	leaq	384(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_22:
	movq	%r15, 48(%rsp)                  # 8-byte Spill
	movq	%rbx, 56(%rsp)                  # 8-byte Spill
	leaq	21760(%rsp), %r14
	leaq	4096(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB30_24
# %bb.23:
	leaq	384(%rsp), %rdx
	movl	$3, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_24:
	leaq	11232(%rsp), %rdx
	leaq	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.46(%rip), %rcx
	leaq	384(%rsp), %r13
	movl	$786444, %esi                   # imm = 0xC000C
	movq	%r13, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	224(%rsp), %rdx
	leaq	64(%rsp), %rcx
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovaps	(%r12), %ymm0
	vmovaps	%ymm0, 15392(%rsp)
	leaq	13704(%rsp), %rdi
	movl	$32, %edx
	leaq	2304(%rsp), %r15
	movq	%r15, %rsi
	vzeroupper
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3200(%rsp), %rsi
	leaq	10560(%rsp), %r14
	movq	%r14, %rdi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	leaq	9984(%rsp), %rbx
	movq	%rbx, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r14, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	5888(%rsp), %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	4096(%rsp), %rsi
	movq	%r14, %rdi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%rbx, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r14, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	6912(%rsp), %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.47(%rip), %rcx
	movl	$983055, %esi                   # imm = 0xF000F
	movq	%r13, %rdi
	leaq	11232(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	zeros(%rip), %rcx
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r12, %rsi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	%r14, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%rbx, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r14, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	7936(%rsp), %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	movq	%r14, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%rbx, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r14, %rdi
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	8960(%rsp), %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	movq	%r14, %rdi
	leaq	3200(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	movl	$4, %ecx
	movq	%rbx, %rdi
	leaq	15424(%rsp), %rsi
	leaq	5888(%rsp), %r15
	movq	%r15, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	13760(%rsp), %rdi
	movq	%rbx, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress11_avx512y@PLT
	movq	%r14, %rdi
	leaq	4096(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	17728(%rsp), %rsi
	movl	$4, %ecx
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	14112(%rsp), %rdi
	movq	%rbx, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress11_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.48(%rip), %rcx
	movl	$458759, %esi                   # imm = 0x70007
	movq	%r13, %rdi
	leaq	11232(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r13, %r15
	movq	%r12, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	movq	%rcx, %r13
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	%r14, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	20032(%rsp), %rsi
	movl	$4, %ecx
	movq	%rbx, %rdi
	leaq	5888(%rsp), %r12
	movq	%r12, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	14464(%rsp), %rdi
	movq	%rbx, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress11_avx512y@PLT
	movq	%r14, %rdi
	leaq	3200(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	movl	$4, %ecx
	movq	%rbx, %rdi
	leaq	24640(%rsp), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	15168(%rsp), %rdi
	movq	%rbx, %rsi
	leaq	11136(%rsp), %rdx
	callq	baskingspot_fastpq_kem_compress5_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.49(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r15, %r14
	movq	%r15, %rdi
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	3072(%r15), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1600(%rsp), %rbx
	movl	$771, %r8d                      # imm = 0x303
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%rbx, %rsi
	movq	%r13, %rdx
	movq	%r13, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	22336(%rsp), %r14
	movl	$3, %edx
	movq	%r14, %rdi
	movq	%rbx, %rsi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB30_26
# %bb.25:
	leaq	384(%rsp), %rdx
	movq	%r14, %rdi
	movq	%rax, %rsi
	xorl	%ecx, %ecx
	callq	kem_more
.LBB30_26:
	leaq	22912(%rsp), %r14
	leaq	2496(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	ja	.LBB30_28
# %bb.27:
	leaq	384(%rsp), %rdx
	movl	$1, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_28:
	leaq	23488(%rsp), %r14
	leaq	3392(%rsp), %rsi
	movl	$3, %edx
	movq	%r14, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB30_30
# %bb.29:
	leaq	384(%rsp), %rdx
	movl	$2, %ecx
	movq	%r14, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_30:
	addq	$3104, %r15                     # imm = 0xC20
	leaq	24064(%rsp), %r12
	leaq	4288(%rsp), %rsi
	xorl	%r14d, %r14d
	movl	$3, %edx
	movq	%r12, %rdi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
	cmpq	$255, %rax
	ja	.LBB30_32
# %bb.31:
	leaq	384(%rsp), %rdx
	movl	$3, %ecx
	movq	%r12, %rdi
	movq	%rax, %rsi
	callq	kem_more
.LBB30_32:
	leaq	10560(%rsp), %rdi
	leaq	2304(%rsp), %r13
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	22336(%rsp), %rsi
	leaq	5888(%rsp), %rdx
	movl	$4, %ecx
	leaq	9984(%rsp), %r12
	movq	%r12, %rdi
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	14816(%rsp), %rdi
	movq	%r12, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress11_avx512y@PLT
	movl	$192, %esi
	leaq	1408(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$512, %esi                      # imm = 0x200
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$192, %esi
	leaq	3200(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$192, %esi
	leaq	4096(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	vmovdqa	15392(%rsp), %ymm0
	vpxor	(%r15), %ymm0, %ymm0
	vptest	%ymm0, %ymm0
	jne	.LBB30_34
# %bb.33:
	movl	$1568, %r9d                     # imm = 0x620
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	leaq	11200(%rsp), %rsi
	leaq	13704(%rsp), %rdx
	movq	%rbx, %rcx
	leaq	13760(%rsp), %r8
	vzeroupper
	callq	baskingspot_fastpq_kem_select_avx512y@PLT
	movl	$1, %r14d
.LBB30_34:
	leaq	384(%rsp), %rdi
	movl	$1024, %esi                     # imm = 0x400
	vzeroupper
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	leaq	5888(%rsp), %rdi
	movl	$9472, %esi                     # imm = 0x2500
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	%r14d, %eax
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
	.size	baskingspot_fastpq_mlkem1024_decaps_avx512y, .Lfunc_end30-baskingspot_fastpq_mlkem1024_decaps_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y # -- Begin function baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y
	.globl	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y,@function
baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y: # @baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y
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
	subq	$3008, %rsp                     # imm = 0xBC0
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %rbx
	movq	%rdi, 24(%rsp)                  # 8-byte Spill
	leaq	11584(%rdx), %rsi
	vmovups	32(%rdx), %ymm0
	movq	%rdx, %r15
	movq	%rdx, 16(%rsp)                  # 8-byte Spill
	vmovaps	%ymm0, 5472(%rsp)
	leaq	7872(%rsp), %r12
	movl	$32, %edx
	movq	%r12, %rdi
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
	leaq	4288(%rsp), %r13
	movq	%r13, %rdi
	movq	%rbx, %rsi
	vzeroupper
	callq	baskingspot_fastpq_kem_unpack11_avx512y@PLT
	leaq	5568(%rsp), %r14
	movq	%r14, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	352(%rbx), %rsi
	movq	%r13, %rdi
	callq	baskingspot_fastpq_kem_unpack11_avx512y@PLT
	leaq	6144(%rsp), %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	704(%rbx), %rsi
	movq	%r13, %rdi
	callq	baskingspot_fastpq_kem_unpack11_avx512y@PLT
	leaq	6720(%rsp), %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	1056(%rbx), %rsi
	movq	%r13, %rdi
	callq	baskingspot_fastpq_kem_unpack11_avx512y@PLT
	leaq	7296(%rsp), %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	11648(%r15), %rdx
	movl	$4, %ecx
	movq	%r13, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	5440(%rsp), %r15
	leaq	1408(%rbx), %rsi
	movq	%r15, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_kem_recover5_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y.tail(%rip), %rcx
	leaq	9664(%rsp), %r14
	movl	$514, %esi                      # imm = 0x202
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r14, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	10688(%rsp), %r15
	leaq	zeros(%rip), %rcx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r15, %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	5504(%rsp), %rdi
	leaq	11584(%rsp), %r12
	movl	$64, %edx
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	5536(%rsp), %rdx
	leaq	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y.tail.50(%rip), %rcx
	movl	$917518, %esi                   # imm = 0xE000E
	movq	%r14, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	104(%rbx), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r15, %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	4864(%rsp), %r15
	movq	%r15, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r15, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	192(%rsp), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	12480(%rsp), %r12
	movq	%r15, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r15, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	1216(%rsp), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	13376(%rsp), %rsi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r15, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	2240(%rsp), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y.tail.51(%rip), %rcx
	movl	$917518, %esi                   # imm = 0xE000E
	movq	%r14, %rdi
	leaq	5536(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	240(%rbx), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	10688(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	%r15, %rdi
	leaq	11584(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes2_avx512y@PLT
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_widen2_avx512y@PLT
	movq	%r15, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_kem_forward_avx512y@PLT
	leaq	3264(%rsp), %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_prepare_avx512y@PLT
	movq	%r15, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	64(%r12), %rsi
	movl	$4, %ecx
	movq	%r13, %rdi
	leaq	192(%rsp), %r14
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	8064(%rsp), %rdi
	movq	%r13, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress11_avx512y@PLT
	movq	%r15, %rdi
	leaq	13376(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	2368(%r12), %rsi
	movl	$4, %ecx
	movq	%r13, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	8416(%rsp), %rdi
	movq	%r13, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress11_avx512y@PLT
	leaq	376(%rbx), %rdx
	movl	$8, %ecx
	leaq	9664(%rsp), %r14
	movq	%r14, %rdi
	leaq	10688(%rsp), %r12
	movq	%r12, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	leaq	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y.tail.52(%rip), %rcx
	movl	$917518, %esi                   # imm = 0xE000E
	movq	%r14, %rdi
	leaq	5536(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	32(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r12, %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	8008(%rsp), %rdi
	movl	$32, %edx
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	%r15, %rdi
	leaq	11584(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	vmovq	16(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	4672(%r12), %rsi
	movl	$4, %ecx
	movq	%r13, %rdi
	leaq	192(%rsp), %r14
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	8768(%rsp), %rdi
	movq	%r13, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress11_avx512y@PLT
	movq	%r15, %rdi
	leaq	12480(%rsp), %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	leaq	6976(%r12), %rsi
	movl	$4, %ecx
	movq	%r13, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	9120(%rsp), %rdi
	movq	%r13, %rsi
	xorl	%edx, %edx
	callq	baskingspot_fastpq_kem_compress11_avx512y@PLT
	movq	%r15, %rdi
	leaq	13376(%rsp), %r15
	movq	%r15, %rsi
	callq	baskingspot_fastpq_kem_bytes16_avx512y@PLT
	movq	%r12, %rsi
	addq	$9280, %rsi                     # imm = 0x2440
	movl	$4, %ecx
	movq	%r13, %rdi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_kem_row_inverse_avx512y@PLT
	leaq	9472(%rsp), %rdi
	movq	%r13, %rsi
	leaq	5440(%rsp), %rdx
	callq	baskingspot_fastpq_kem_compress5_avx512y@PLT
	movl	$192, %esi
	leaq	10688(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$192, %esi
	leaq	11584(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$192, %esi
	leaq	12480(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$192, %esi
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$1568, %r9d                     # imm = 0x620
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	leaq	5504(%rsp), %rsi
	leaq	8008(%rsp), %rdx
	movq	%rbx, %rcx
	leaq	8064(%rsp), %r8
	callq	baskingspot_fastpq_kem_select_avx512y@PLT
	movl	$1024, %esi                     # imm = 0x400
	leaq	9664(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$9472, %esi                     # imm = 0x2500
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	.size	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y, .Lfunc_end31-baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa_mu_avx512y # -- Begin function baskingspot_fastpq_mldsa_mu_avx512y
	.globl	baskingspot_fastpq_mldsa_mu_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa_mu_avx512y,@function
baskingspot_fastpq_mldsa_mu_avx512y:    # @baskingspot_fastpq_mldsa_mu_avx512y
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
	callq	baskingspot_fastpq_keccak_one136_avx512y@PLT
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
	.size	baskingspot_fastpq_mldsa_mu_avx512y, .Lfunc_end32-baskingspot_fastpq_mldsa_mu_avx512y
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
	callq	baskingspot_fastpq_keccak_one136_avx512y@PLT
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
	callq	baskingspot_fastpq_keccak_one136_avx512y@PLT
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
	.hidden	baskingspot_fastpq_mldsa44_keygen_avx512y # -- Begin function baskingspot_fastpq_mldsa44_keygen_avx512y
	.globl	baskingspot_fastpq_mldsa44_keygen_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa44_keygen_avx512y,@function
baskingspot_fastpq_mldsa44_keygen_avx512y: # @baskingspot_fastpq_mldsa44_keygen_avx512y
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
	.size	baskingspot_fastpq_mldsa44_keygen_avx512y, .Lfunc_end34-baskingspot_fastpq_mldsa44_keygen_avx512y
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
	subq	$3520, %rsp                     # imm = 0xDC0
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movl	%r8d, 60(%rsp)                  # 4-byte Spill
	movq	%rcx, 80(%rsp)                  # 8-byte Spill
	movq	%rsi, %rbx
	movq	%rdi, %r12
	movq	%rdi, 64(%rsp)                  # 8-byte Spill
	leaq	generate44.tail(%rip), %rcx
	leaq	256(%rsp), %r14
	movl	$65537, %esi                    # imm = 0x10001
	movq	%r14, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1280(%rsp), %r15
	leaq	zeros(%rip), %rcx
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r15, %rsi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run1_avx512y@PLT
	leaq	15552(%rsp), %r13
	movl	$128, %edx
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovaps	15552(%rsp), %ymm0
	vmovups	%ymm0, (%r12)
	vmovaps	15552(%rsp), %ymm0
	movq	%rbx, 72(%rsp)                  # 8-byte Spill
	vmovups	%ymm0, (%rbx)
	leaq	32(%rbx), %rdi
	leaq	15648(%rsp), %rsi
	movl	$32, %edx
	vzeroupper
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	generate44.tail.76(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r15, %rsi
	movq	%r15, %rbx
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	$0, (%rsp)
	movl	$4, %ecx
	vmovq	80(%rsp), %xmm15
	vmovq	%xmm15, %r13
	movq	%r13, %rdi
	vmovd	60(%rsp), %xmm15
	vmovd	%xmm15, %r15d
	movl	%r15d, %esi
	xorl	%edx, %edx
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries44
	movl	%eax, %r12d
	leaq	generate44.tail.77(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	leaq	15552(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%rbx, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	$0, (%rsp)
	movl	$4, %edx
	movl	$4, %ecx
	movq	%r13, %rdi
	movl	%r15d, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries44
	movl	%eax, %r15d
	andl	%r12d, %r15d
	leaq	generate44.tail.78(%rip), %rcx
	movl	$134217736, %esi                # imm = 0x8000008
	movq	%r14, %rdi
	leaq	15552(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	15584(%rsp), %rdx
	leaq	generate44.tail.79(%rip), %rcx
	movl	$458759, %esi                   # imm = 0x70007
	movq	%r14, %rdi
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	movl	$770, %r8d                      # imm = 0x302
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%rbx, %r12
	movq	%rbx, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	1448(%rsp), %rax
	movq	%rax, (%rsp)
	leaq	5760(%rsp), %r13
	movq	%r13, %rdi
	vmovq	72(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	movq	%rbx, %rsi
	xorl	%edx, %edx
	movq	%r14, %rcx
	xorl	%r8d, %r8d
	movq	%r12, %r9
	callq	small44
	movl	%eax, %r12d
	leaq	2176(%rsp), %r9
	leaq	2344(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$1, %edx
	movq	%r13, %rdi
	movq	%rbx, %rsi
	movq	%r14, %rcx
	movl	$1, %r8d
	callq	small44
	movl	%eax, %r13d
	andl	%r12d, %r13d
	andl	%r15d, %r13d
	leaq	3072(%rsp), %r9
	leaq	3240(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$2, %edx
	leaq	5760(%rsp), %rdi
	movq	%rbx, %rsi
	movq	%r14, %rcx
	movl	$2, %r8d
	callq	small44
	movl	%eax, 56(%rsp)                  # 4-byte Spill
	leaq	generate44.tail.80(%rip), %rcx
	movl	$458759, %esi                   # imm = 0x70007
	movq	%r14, %rdi
	leaq	15584(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	leaq	1616(%rsp), %r12
	movl	$770, %r8d                      # imm = 0x302
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r14, %r15
	movq	%r12, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	1784(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$3, %edx
	leaq	5760(%rsp), %r14
	movq	%r14, %rdi
	movq	%rbx, %rsi
	movq	%r15, %rcx
	xorl	%r8d, %r8d
	movq	%r12, %r9
	callq	small44
	movl	%eax, %r12d
	vmovd	56(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %r12d
	leaq	2512(%rsp), %r9
	leaq	2680(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$4, %edx
	movq	%r14, %rdi
	movq	%rbx, %rsi
	movq	%r15, %rcx
	movl	$1, %r8d
	callq	small44
	andl	%r12d, %eax
	andl	%r13d, %eax
	movl	%eax, 56(%rsp)                  # 4-byte Spill
	leaq	3408(%rsp), %r9
	leaq	3576(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$5, %edx
	movq	%r14, %rdi
	movq	%rbx, %rsi
	movq	%r15, %rcx
	movl	$2, %r8d
	callq	small44
	movl	%eax, 92(%rsp)                  # 4-byte Spill
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	32(%r13), %rdi
	leaq	896(%rbx), %rsi
	leaq	9856(%rsp), %r8
	leaq	11456(%rsp), %r15
	vmovq	80(%rsp), %xmm15
	vmovq	%xmm15, %r12
	movq	%r12, %rdx
	movq	%r14, %rcx
	movq	%r15, %r9
	callq	baskingspot_fastpq_dsa_key_row44_avx512y@PLT
	leaq	352(%r13), %rdi
	leaq	1312(%rbx), %rsi
	leaq	4160(%r12), %rdx
	movq	%r12, %r13
	leaq	10176(%rsp), %r8
	movq	%r14, %rcx
	movq	%r15, %r9
	callq	baskingspot_fastpq_dsa_key_row44_avx512y@PLT
	leaq	generate44.tail.81(%rip), %rcx
	movl	$117440519, %esi                # imm = 0x7000007
	leaq	256(%rsp), %r14
	movq	%r14, %rdi
	leaq	15552(%rsp), %r12
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1952(%rsp), %rsi
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	$0, (%rsp)
	movl	$8, %edx
	movl	$1, %ecx
	movl	$3, %r9d
	movq	%r13, %r15
	movq	%r13, %rdi
	vmovd	60(%rsp), %xmm15
	vmovd	%xmm15, %ebx
	movl	%ebx, %esi
	movq	%r14, %r8
	callq	entries44
	movl	%eax, %r13d
	vmovd	92(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %r13d
	leaq	generate44.tail.82(%rip), %rcx
	movl	$134217736, %esi                # imm = 0x8000008
	movq	%r14, %rdi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$772, %r8d                      # imm = 0x304
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1280(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	$4, (%rsp)
	movl	$9, %edx
	movl	$3, %ecx
	movq	%r15, %rdi
	movl	%ebx, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries44
	movl	%eax, %r12d
	andl	%r13d, %r12d
	leaq	generate44.tail.83(%rip), %rcx
	movl	$393222, %esi                   # imm = 0x60006
	movq	%r14, %rdi
	leaq	15584(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r14, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r14, %r13
	leaq	1952(%rsp), %rsi
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %r14
	movq	%r14, %rdx
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	$0, (%rsp)
	movl	$12, %edx
	movl	$1, %ecx
	movl	$3, %r9d
	movq	%r15, %rdi
	movl	%ebx, %esi
	movq	%r13, %r8
	movq	%r13, %rbx
	callq	entries44
	movl	%eax, %r13d
	andl	%r12d, %r13d
	vmovd	56(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %r13d
	leaq	136(%r14), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%rbx, %r14
	movq	%rbx, %rdi
	leaq	1280(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	2848(%rsp), %r9
	leaq	2176(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$6, %edx
	leaq	5760(%rsp), %r12
	movq	%r12, %rdi
	vmovq	72(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	movq	%rbx, %rsi
	movq	%r14, %rcx
	movl	$1, %r8d
	callq	small44
	movl	%eax, %r15d
	leaq	3744(%rsp), %r9
	leaq	3072(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$7, %edx
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movq	%r14, %rcx
	movl	$2, %r8d
	callq	small44
	movl	%eax, %r12d
	andl	%r15d, %r12d
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	672(%r14), %rdi
	leaq	1728(%rbx), %rsi
	vmovq	80(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	8320(%r15), %rdx
	leaq	10496(%rsp), %r8
	leaq	5760(%rsp), %rcx
	leaq	11456(%rsp), %r9
	callq	baskingspot_fastpq_dsa_key_row44_avx512y@PLT
	leaq	generate44.tail.84(%rip), %rcx
	movl	$234881038, %esi                # imm = 0xE00000E
	leaq	256(%rsp), %rbx
	movq	%rbx, %rdi
	leaq	15552(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	272(%r14), %rdx
	movl	$517, %r8d                      # imm = 0x205
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%rbx, %r14
	leaq	1280(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	$0, (%rsp)
	movl	$13, %edx
	movl	$3, %ecx
	movl	$1, %r9d
	movq	%r15, %rdi
	vmovd	60(%rsp), %xmm15
	vmovd	%xmm15, %ebx
	movl	%ebx, %esi
	movq	%r14, %r8
	callq	entries44
	movl	%eax, %r14d
	andl	%r12d, %r14d
	andl	%r13d, %r14d
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	992(%r12), %rdi
	vmovq	72(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	leaq	2144(%rcx), %rsi
	leaq	12480(%r15), %rdx
	testl	%ebx, %ebx
	movq	%rcx, %rbx
	cmoveq	%r15, %rdx
	leaq	10816(%rsp), %r8
	leaq	5760(%rsp), %r15
	movq	%r15, %rcx
	leaq	11456(%rsp), %r9
	callq	baskingspot_fastpq_dsa_key_row44_avx512y@PLT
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
	leaq	256(%rsp), %r13
	movq	%r13, %rdi
	leaq	1280(%rsp), %r12
	movq	%r12, %rsi
	vzeroupper
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	leaq	96(%rsp), %rdx
	movl	$1, %ecx
	movq	%r13, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	vmovaps	1280(%rsp), %ymm0
	vmovaps	1312(%rsp), %ymm1
	vmovups	%ymm1, 96(%rbx)
	vmovups	%ymm0, 64(%rbx)
	movl	$704, %esi                      # imm = 0x2C0
	movq	%r12, %rdi
	vzeroupper
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$896, %esi                      # imm = 0x380
	leaq	2176(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$896, %esi                      # imm = 0x380
	leaq	3072(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$1024, %esi                     # imm = 0x400
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$9920, %esi                     # imm = 0x26C0
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	testl	%r14d, %r14d
	jne	.LBB35_2
# %bb.1:
	movl	$2560, %edx                     # imm = 0xA00
	movq	%rbx, %rdi
	xorl	%esi, %esi
	callq	baskingspot_fastpq_memset@PLT
	#APP
	#NO_APP
.LBB35_2:
	movl	%r14d, %eax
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
	.hidden	baskingspot_fastpq_mldsa44_keygen_prepared_avx512y # -- Begin function baskingspot_fastpq_mldsa44_keygen_prepared_avx512y
	.globl	baskingspot_fastpq_mldsa44_keygen_prepared_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa44_keygen_prepared_avx512y,@function
baskingspot_fastpq_mldsa44_keygen_prepared_avx512y: # @baskingspot_fastpq_mldsa44_keygen_prepared_avx512y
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
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	leaq	25024(%rbx), %rdi
	leaq	1312(%rsp), %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	leaq	26624(%rbx), %rdi
	leaq	1728(%rsp), %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	leaq	28224(%rbx), %rdi
	leaq	2144(%rsp), %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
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
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	jmp	.LBB36_3
.LBB36_1:
	xorl	%r14d, %r14d
.LBB36_3:
	movq	%rsp, %rdi
	movl	$2560, %esi                     # imm = 0xA00
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	.size	baskingspot_fastpq_mldsa44_keygen_prepared_avx512y, .Lfunc_end36-baskingspot_fastpq_mldsa44_keygen_prepared_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa44_prepare_sk_avx512y # -- Begin function baskingspot_fastpq_mldsa44_prepare_sk_avx512y
	.globl	baskingspot_fastpq_mldsa44_prepare_sk_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa44_prepare_sk_avx512y,@function
baskingspot_fastpq_mldsa44_prepare_sk_avx512y: # @baskingspot_fastpq_mldsa44_prepare_sk_avx512y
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
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	leaq	25024(%r14), %rdi
	leaq	1312(%r15), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	leaq	26624(%r14), %rdi
	leaq	1728(%r15), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	leaq	28224(%r14), %rdi
	leaq	2144(%r15), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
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
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	.size	baskingspot_fastpq_mldsa44_prepare_sk_avx512y, .Lfunc_end37-baskingspot_fastpq_mldsa44_prepare_sk_avx512y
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
	subq	$1600, %rsp                     # imm = 0x640
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %r15
	movq	%rdi, %r13
	leaq	expand44.tail(%rip), %rcx
	leaq	64(%rsp), %r14
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1088(%rsp), %rsi
	leaq	zeros(%rip), %r12
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r12, %rdx
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	$0, (%rsp)
	movl	$4, %ecx
	movq	%r13, %rdi
	movl	$1, %esi
	xorl	%edx, %edx
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries44
	movl	%eax, %ebx
	leaq	expand44.tail.85(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1088(%rsp), %rsi
	movq	%r12, %rdx
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	$0, (%rsp)
	movl	$4, %edx
	movl	$4, %ecx
	movq	%r13, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries44
	movl	%eax, %r12d
	andl	%ebx, %r12d
	leaq	expand44.tail.86(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1088(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	$0, (%rsp)
	movl	$8, %edx
	movl	$4, %ecx
	movq	%r13, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries44
	movl	%eax, %ebx
	leaq	expand44.tail.87(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1088(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	$0, (%rsp)
	movl	$12, %edx
	movl	$4, %ecx
	movq	%r13, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries44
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
.Lfunc_end38:
	.size	expand44, .Lfunc_end38-expand44
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa44_sign_avx512y # -- Begin function baskingspot_fastpq_mldsa44_sign_avx512y
	.globl	baskingspot_fastpq_mldsa44_sign_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa44_sign_avx512y,@function
baskingspot_fastpq_mldsa44_sign_avx512y: # @baskingspot_fastpq_mldsa44_sign_avx512y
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
	.size	baskingspot_fastpq_mldsa44_sign_avx512y, .Lfunc_end39-baskingspot_fastpq_mldsa44_sign_avx512y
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
	subq	$69632, %r11                    # imm = 0x11000
.LBB40_1:                               # =>This Inner Loop Header: Depth=1
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LBB40_1
# %bb.2:
	subq	$2304, %rsp                     # imm = 0x900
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
	vmovq	24(%rbp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	38144(%rsp), %rdx
	leaq	48640(%rsp), %rdi
	callq	open44
	movl	%eax, 60(%rsp)                  # 4-byte Spill
	leaq	32(%r13), %rsi
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%xmm0, 48520(%rsp)
	movq	$0, 48536(%rsp)
	movq	$5, 48552(%rsp)
	movq	$1, 48560(%rsp)
	movq	$1, 48568(%rsp)
	leaq	45632(%rsp), %rdi
	movl	$32, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	45664(%rsp), %rdi
	movl	$32, %edx
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movabsq	$-9223372036854775777, %rax     # imm = 0x800000000000001F
	movq	%rax, 45760(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 48160(%rsp)
	vmovaps	%ymm0, 48192(%rsp)
	vmovaps	%ymm0, 48224(%rsp)
	movq	$0, 48256(%rsp)
	movb	$31, 48160(%rsp)
	movb	$-128, 48263(%rsp)
	leaq	64(%r13), %rax
	movq	%rax, 64(%rsp)                  # 8-byte Spill
	leaq	sign44.tail(%rip), %rcx
	leaq	320(%rsp), %r15
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r15, %rdi
	movq	%r13, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1344(%rsp), %r12
	leaq	zeros(%rip), %r14
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%r12, %rsi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	$0, (%rsp)
	leaq	55296(%rsp), %rdi
	movl	$4, %ecx
	movl	$1, %esi
	xorl	%edx, %edx
	movq	%r15, %r8
	xorl	%r9d, %r9d
	callq	entries44
	movl	%eax, 56(%rsp)                  # 4-byte Spill
	leaq	sign44.tail.88(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r15, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%r12, %rsi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	$0, (%rsp)
	movl	$4, %edx
	movl	$4, %ecx
	leaq	55296(%rsp), %rbx
	movq	%rbx, %rdi
	movl	$1, %esi
	movq	%r15, %r8
	xorl	%r9d, %r9d
	callq	entries44
	movl	%eax, 52(%rsp)                  # 4-byte Spill
	leaq	sign44.tail.89(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r15, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%r12, %rsi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	$0, (%rsp)
	movl	$8, %edx
	movl	$4, %ecx
	movq	%rbx, %rdi
	movl	$1, %esi
	movq	%r15, %r8
	xorl	%r9d, %r9d
	callq	entries44
	movl	%eax, 48(%rsp)                  # 4-byte Spill
	leaq	sign44.tail.90(%rip), %rcx
	movl	$117440519, %esi                # imm = 0x7000007
	movq	%r15, %rdi
	movq	%r13, 96(%rsp)                  # 8-byte Spill
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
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
	movq	%rax, 344(%rsp)
	movq	%rcx, 376(%rsp)
	vmovq	128(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 408(%rsp)
	vmovq	136(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 440(%rsp)
	vmovq	144(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 472(%rsp)
	vmovq	152(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 504(%rsp)
	vmovq	160(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 536(%rsp)
	vmovq	168(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 568(%rsp)
	vmovq	176(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 600(%rsp)
	vmovq	184(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 632(%rsp)
	vmovq	192(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovq	200(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rax, 664(%rsp)
	movq	%rcx, 696(%rsp)
	vmovq	208(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 728(%rsp)
	vmovq	216(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 760(%rsp)
	vmovq	224(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 792(%rsp)
	vmovq	232(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 824(%rsp)
	vmovq	240(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 856(%rsp)
	vmovq	248(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 888(%rsp)
	vmovq	256(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 920(%rsp)
	vmovq	264(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovq	272(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rax, 952(%rsp)
	movq	%rcx, 984(%rsp)
	vmovq	280(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1016(%rsp)
	vmovq	288(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1048(%rsp)
	vmovq	296(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1080(%rsp)
	vmovq	304(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1112(%rsp)
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%r12, %rsi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %rcx
	testq	%rcx, %rcx
	leaq	4032(%rsp), %rax
	cmoveq	%rax, %rcx
	vmovups	(%rcx), %ymm0
	vmovups	32(%rcx), %ymm1
	vmovaps	%ymm1, 45728(%rsp)
	vmovaps	%ymm0, 45696(%rsp)
	leaq	sign44.tail.92(%rip), %rcx
	movl	$134217736, %esi                # imm = 0x8000008
	movq	%r15, %rdi
	movq	%r13, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1512(%rsp), %rsi
	movl	$772, %r8d                      # imm = 0x304
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	$0, (%rsp)
	movl	$12, %edx
	movl	$3, %ecx
	leaq	55296(%rsp), %rbx
	movq	%rbx, %rdi
	movl	$1, %esi
	movq	%r15, %r8
	xorl	%r9d, %r9d
	callq	entries44
	movl	%eax, 40(%rsp)                  # 4-byte Spill
	leaq	nothing(%rip), %rcx
	movl	$1, %r13d
	movl	$1, %esi
	movq	%r15, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%r12, %rsi
	leaq	45632(%rsp), %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	$1, (%rsp)
	movl	$15, %edx
	movl	$1, %ecx
	movl	$3, %r9d
	movq	%rbx, %rdi
	movl	$1, %esi
	movq	%r15, %r8
	callq	entries44
	movl	%eax, %r14d
	leaq	45824(%rsp), %rbx
	movl	$64, %edx
	movq	%rbx, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	48560(%rsp), %xmm15
	vmovq	%xmm15, %rax
	leaq	-6(%rax), %rcx
	cmpq	$-7, %rcx
	cmovaeq	%rax, %r13
	vmovq	48528(%rsp), %xmm15
	vmovq	%xmm15, %rax
	imulq	$3584, %r13, %rcx               # imm = 0xE00
	addq	%rsp, %rcx
	addq	$5824, %rcx                     # imm = 0x16C0
	movq	%rcx, 48576(%rsp)
	addq	$1, %r13
	movq	%r13, 48560(%rsp)
	vmovq	48568(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	cmpq	%rdx, %r13
	cmovbeq	%rdx, %r13
	movq	%r13, 48568(%rsp)
	movq	%rcx, 48392(%rsp,%rax,8)
	movl	$896, %ecx                      # imm = 0x380
	vmovq	48576(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 48400(%rsp,%rax,8)
	movl	$1792, %ecx                     # imm = 0x700
	vmovq	48576(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 48408(%rsp,%rax,8)
	movl	$2688, %ecx                     # imm = 0xA80
	vmovq	48576(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 48416(%rsp,%rax,8)
	addq	$4, %rax
	movq	%rax, 48528(%rsp)
	movq	$4, 48536(%rsp)
	leaq	sign44.tail.93(%rip), %rcx
	movl	$983055, %esi                   # imm = 0xF000F
	movq	%r15, %rdi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r15, %rdi
	movq	%r12, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovq	48576(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	movl	$136, %edx
	movq	%rbx, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	136(%rbx), %rdi
	movl	$136, %edx
	leaq	1512(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	272(%rbx), %rdi
	leaq	1680(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	408(%rbx), %rdi
	leaq	1848(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$544, %rbx                      # imm = 0x220
	leaq	2016(%rsp), %rsi
	movl	$136, %edx
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	48576(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	896(%rbx), %rdi
	leaq	2240(%rsp), %r13
	movl	$136, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1032(%rbx), %rdi
	leaq	2408(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1168(%rbx), %rdi
	leaq	2576(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1304(%rbx), %rdi
	leaq	2744(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$1440, %rbx                     # imm = 0x5A0
	leaq	2912(%rsp), %rsi
	movl	$136, %edx
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	48576(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	1792(%rbx), %rdi
	leaq	3136(%rsp), %r12
	movl	$136, %edx
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1928(%rbx), %rdi
	leaq	3304(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2064(%rbx), %rdi
	leaq	3472(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2200(%rbx), %rdi
	leaq	3640(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$2336, %rbx                     # imm = 0x920
	leaq	3808(%rsp), %rsi
	movl	$136, %edx
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	48576(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	2688(%rbx), %rdi
	movl	$136, %edx
	leaq	4032(%rsp), %r15
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2824(%rbx), %rdi
	leaq	4200(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2960(%rbx), %rdi
	leaq	4368(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3096(%rbx), %rdi
	leaq	4536(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$3232, %rbx                     # imm = 0xCA0
	leaq	4704(%rsp), %rsi
	movl	$136, %edx
	movq	%rbx, %rdi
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
	vmovd	%xmm15, %r10d
	andl	%r10d, %r14d
	andl	%ecx, %r14d
	movl	$896, %esi                      # imm = 0x380
	leaq	1344(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$896, %esi                      # imm = 0x380
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$896, %esi                      # imm = 0x380
	movq	%r12, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$896, %esi                      # imm = 0x380
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$1024, %esi                     # imm = 0x400
	leaq	320(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	vmovaps	45696(%rsp), %ymm0
	vmovaps	45728(%rsp), %ymm1
	vmovaps	%ymm0, 44608(%rsp)
	vmovaps	%ymm1, 44640(%rsp)
	leaq	36544(%rsp), %r9
	vmovq	96(%rsp), %xmm15
	vmovq	%xmm15, %rax
	addq	$896, %rax                      # imm = 0x380
	movq	%rax, (%rsp)
	leaq	5824(%rsp), %rsi
	vmovq	104(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	movl	%r14d, %edx
	leaq	55296(%rsp), %rcx
	leaq	48640(%rsp), %r14
	movq	%r14, %r8
	vzeroupper
	callq	finish44
	movl	%eax, %ebx
	movl	$6656, %esi                     # imm = 0x1A00
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	.hidden	baskingspot_fastpq_mldsa44_sign_mu_avx512y # -- Begin function baskingspot_fastpq_mldsa44_sign_mu_avx512y
	.globl	baskingspot_fastpq_mldsa44_sign_mu_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa44_sign_mu_avx512y,@function
baskingspot_fastpq_mldsa44_sign_mu_avx512y: # @baskingspot_fastpq_mldsa44_sign_mu_avx512y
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
	.size	baskingspot_fastpq_mldsa44_sign_mu_avx512y, .Lfunc_end41-baskingspot_fastpq_mldsa44_sign_mu_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa44_sign_prepared_mu_avx512y # -- Begin function baskingspot_fastpq_mldsa44_sign_prepared_mu_avx512y
	.globl	baskingspot_fastpq_mldsa44_sign_prepared_mu_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa44_sign_prepared_mu_avx512y,@function
baskingspot_fastpq_mldsa44_sign_prepared_mu_avx512y: # @baskingspot_fastpq_mldsa44_sign_prepared_mu_avx512y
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
	subq	$40960, %r11                    # imm = 0xA000
.LBB42_1:                               # =>This Inner Loop Header: Depth=1
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LBB42_1
# %bb.2:
	subq	$1920, %rsp                     # imm = 0x780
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
	vmovups	%xmm0, 42760(%rsp)
	movq	$0, 42776(%rsp)
	movq	$5, 42792(%rsp)
	movq	$1, 42800(%rsp)
	movq	$1, 42808(%rsp)
	leaq	39872(%rsp), %r15
	movl	$32, %edx
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	39904(%rsp), %rdi
	movl	$32, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movabsq	$-9223372036854775777, %rax     # imm = 0x800000000000001F
	movq	%rax, 40000(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 42400(%rsp)
	vmovaps	%ymm0, 42432(%rsp)
	vmovaps	%ymm0, 42464(%rsp)
	movq	$0, 42496(%rsp)
	movb	$31, 42400(%rsp)
	movb	$-128, 42503(%rsp)
	vmovups	(%r12), %ymm0
	vmovups	32(%r12), %ymm1
	vmovaps	%ymm0, 39936(%rsp)
	vmovaps	%ymm1, 39968(%rsp)
	vmovups	(%r12), %ymm0
	vmovups	32(%r12), %ymm1
	vmovaps	%ymm0, 38848(%rsp)
	vmovaps	%ymm1, 38880(%rsp)
	leaq	21568(%rsp), %r12
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r12, %rdi
	movq	%rcx, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	64(%rsp), %r13
	movl	$1, %ecx
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	leaq	40064(%rsp), %rdi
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
	.size	baskingspot_fastpq_mldsa44_sign_prepared_mu_avx512y, .Lfunc_end42-baskingspot_fastpq_mldsa44_sign_prepared_mu_avx512y
	.cfi_endproc
                                        # -- End function
	.section	.rodata.cst32,"aM",@progbits,32
	.p2align	5, 0x0                          # -- Begin function finish44
.LCPI43_0:
	.quad	2                               # 0x2
	.quad	3                               # 0x3
	.zero	8
	.zero	8
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0
.LCPI43_1:
	.quad	2031616                         # 0x1f0000
	.section	.rodata.cst16,"aM",@progbits,16
	.p2align	4, 0x0
.LCPI43_2:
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
	leaq	21504(%rbx), %r14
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
	vmovq	42712(%rbx), %xmm15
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
	vmovq	42728(%rbx), %xmm15
	vmovq	%xmm15, %rax
	cmpq	$5, %rax
	jae	.LBB43_5
# %bb.6:                                #   in Loop: Header=BB43_3 Depth=1
	movq	%rax, %rdx
	shlq	$7, %rdx
	leaq	(%rdx,%rax,8), %rsi
	vmovq	42752(%rbx), %xmm15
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
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovq	42704(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 42712(%rbx)
	movq	$5, 42728(%rbx)
	cmpq	$3, %rax
	leaq	40000(%rbx), %r15
	vmovdqa	.LCPI43_0(%rip), %xmm3          # xmm3 = [2,3]
	vpxor	%xmm2, %xmm2, %xmm2
	vmovdqa	160(%rsp), %ymm4                # 32-byte Reload
	jbe	.LBB43_7
	jmp	.LBB43_8
	.p2align	4
.LBB43_5:                               #   in Loop: Header=BB43_3 Depth=1
	vmovq	42704(%rbx), %xmm15
	vmovq	%xmm15, %rax
	leaq	40000(%rbx), %r15
	vmovdqa	.LCPI43_0(%rip), %xmm3          # xmm3 = [2,3]
	vpxor	%xmm2, %xmm2, %xmm2
	vmovdqa	160(%rsp), %ymm4                # 32-byte Reload
	leaq	zeros(%rip), %r13
	.p2align	4
.LBB43_7:                               #   Parent Loop BB43_3 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	vmovq	42696(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rax
	leal	1(%rax), %esi
	vmovd	%esi, %xmm0
	vmovq	%rax, %xmm1
	vpbroadcastq	%xmm1, %xmm1
	vpunpcklqdq	%xmm0, %xmm1, %xmm0     # xmm0 = xmm1[0],xmm0[0]
	vpaddq	%xmm3, %xmm1, %xmm1
	vinserti128	$1, %xmm1, %ymm0, %ymm0
	vpblendw	$17, %ymm0, %ymm2, %ymm0        # ymm0 = ymm0[0],ymm2[1,2,3],ymm0[4],ymm2[5,6,7],ymm0[8],ymm2[9,10,11],ymm0[12],ymm2[13,14,15]
	vpor	%ymm4, %ymm0, %ymm0
	vmovdqa	%ymm0, 192(%rsp)
	movl	$983055, %esi                   # imm = 0xF000F
	movq	%r14, %rdi
	movq	%r15, %rdx
	movq	%r12, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	vmovq	42704(%rbx), %xmm15
	vmovq	%xmm15, %rax
	vmovq	42736(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	leaq	-6(%rcx), %rdx
	cmpq	$-7, %rdx
	movl	$1, %edx
	cmovbq	%rdx, %rcx
	imulq	$3584, %rcx, %rdx               # imm = 0xE00
	addq	%rbx, %rdx
	movq	%rdx, 42752(%rbx)
	addq	$1, %rcx
	movq	%rcx, 42736(%rbx)
	vmovq	42744(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	cmpq	%rsi, %rcx
	cmovbeq	%rsi, %rcx
	movq	%rcx, 42744(%rbx)
	movq	%rdx, 42568(%rbx,%rax,8)
	vmovq	42752(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$896, %edx                      # imm = 0x380
	addq	%rdx, %rcx
	movq	%rcx, 42576(%rbx,%rax,8)
	vmovq	42752(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$1792, %edx                     # imm = 0x700
	addq	%rdx, %rcx
	movq	%rcx, 42584(%rbx,%rax,8)
	vmovq	42752(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movl	$2688, %edx                     # imm = 0xA80
	addq	%rdx, %rcx
	movq	%rcx, 42592(%rbx,%rax,8)
	addq	$4, %rax
	movq	%rax, 42704(%rbx)
	vmovq	42752(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$773, %r8d                      # imm = 0x305
	movl	$136, %r9d
	movq	%r14, %rdi
	movq	%r13, %rdx
	movq	%r13, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovdqa	160(%rsp), %ymm4                # 32-byte Reload
	vmovdqa	.LCPI43_0(%rip), %xmm3          # xmm3 = [2,3]
	vpxor	%xmm2, %xmm2, %xmm2
	vmovq	42704(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 42712(%rbx)
	cmpq	$4, %rax
	jb	.LBB43_7
.LBB43_8:                               #   in Loop: Header=BB43_3 Depth=1
	vmovq	42568(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	22528(%rbx), %r13
	movq	%r13, %rdi
	leaq	32320(%rbx), %r15
	movq	%r15, %rdx
	vzeroupper
	callq	baskingspot_fastpq_dsa_mask_ntt17_avx512y@PLT
	vmovq	42576(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	23552(%rbx), %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt17_avx512y@PLT
	vmovq	42584(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	24576(%rbx), %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt17_avx512y@PLT
	vmovq	42592(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	25600(%rbx), %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt17_avx512y@PLT
	leaq	38848(%rbx), %rdi
	leaq	26624(%rbx), %rsi
	vmovq	136(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r13, %rcx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_commit_row44_avx512y@PLT
	leaq	39040(%rbx), %rdi
	leaq	27648(%rbx), %rsi
	vmovq	128(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r13, %rcx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_commit_row44_avx512y@PLT
	leaq	39232(%rbx), %rdi
	leaq	28672(%rbx), %rsi
	vmovq	120(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r13, %rcx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_commit_row44_avx512y@PLT
	leaq	39424(%rbx), %rdi
	leaq	29696(%rbx), %rsi
	vmovq	112(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r13, %rcx
	movq	%r15, %r12
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_commit_row44_avx512y@PLT
	leaq	39617(%rbx), %rax
	vpxor	%xmm0, %xmm0, %xmm0
	vmovdqu	%ymm0, 86(%rax)
	vmovdqu	%ymm0, 64(%rax)
	vmovdqu	%ymm0, 32(%rax)
	vmovdqu	%ymm0, (%rax)
	movb	$31, 39616(%rbx)
	movb	$-128, 39735(%rbx)
	movl	$1, %esi
	movq	%r14, %rdi
	leaq	nothing(%rip), %r15
	movq	%r15, %rdx
	movq	%r15, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$7, %edx
	movq	%rbx, %rdi
	leaq	38784(%rbx), %rsi
	callq	ride44
	movl	$32, %edx
	leaq	42304(%rbx), %r13
	movq	%r13, %rdi
	movq	%rax, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$1, %esi
	movq	%r14, %rdi
	movq	%r15, %rdx
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$1, %edx
	movq	%rbx, %rdi
	movq	%r13, %rsi
	callq	ride44
	movl	$0, 52(%rsp)                    # 4-byte Folded Spill
	movl	$39, %r8d
	leaq	42440(%rbx), %r13
	movq	%r13, %rdi
	movq	%rax, %rsi
	movq	%r14, %rdx
	xorl	%ecx, %ecx
	callq	challenge
	testl	%eax, %eax
	je	.LBB43_28
# %bb.9:                                #   in Loop: Header=BB43_3 Depth=1
	leaq	41792(%rbx), %r15
	movq	%r15, %rdi
	movq	%r13, %rsi
	vmovq	144(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	callq	baskingspot_fastpq_dsa_aim44_avx512y@PLT
	leaq	42568(%rbx), %rax
	vmovq	(%rax), %xmm15
	vmovq	%xmm15, %rsi
	leaq	36416(%rbx), %rdi
	movq	%r15, %rdx
	xorl	%ecx, %ecx
	movq	%r12, %r8
	callq	baskingspot_fastpq_dsa_z_44_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB43_24
# %bb.10:                               #   in Loop: Header=BB43_3 Depth=1
	vmovq	42576(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$832, %ecx                      # imm = 0x340
	leaq	36992(%rbx), %rdi
	movq	%r15, %rdx
	movq	%r12, %r8
	callq	baskingspot_fastpq_dsa_z_44_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB43_24
# %bb.11:                               #   in Loop: Header=BB43_3 Depth=1
	vmovq	42584(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$1664, %ecx                     # imm = 0x680
	leaq	37568(%rbx), %rdi
	movq	%r15, %rdx
	movq	%r12, %r8
	callq	baskingspot_fastpq_dsa_z_44_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB43_24
# %bb.12:                               #   in Loop: Header=BB43_3 Depth=1
	vmovq	42592(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$2496, %ecx                     # imm = 0x9C0
	leaq	38144(%rbx), %rdi
	movq	%r15, %rdx
	movq	%r12, %r8
	callq	baskingspot_fastpq_dsa_z_44_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB43_24
# %bb.13:                               #   in Loop: Header=BB43_3 Depth=1
	movl	$3328, %edx                     # imm = 0xD00
	leaq	26624(%rbx), %rdi
	movq	%r15, %rsi
	movq	%r12, %rcx
	callq	baskingspot_fastpq_dsa_r0_44_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB43_24
# %bb.14:                               #   in Loop: Header=BB43_3 Depth=1
	movl	$4160, %edx                     # imm = 0x1040
	leaq	27648(%rbx), %rdi
	movq	%r15, %rsi
	movq	%r12, %rcx
	callq	baskingspot_fastpq_dsa_r0_44_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB43_24
# %bb.15:                               #   in Loop: Header=BB43_3 Depth=1
	movl	$4992, %edx                     # imm = 0x1380
	leaq	28672(%rbx), %rdi
	movq	%r15, %rsi
	movq	%r12, %rcx
	callq	baskingspot_fastpq_dsa_r0_44_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB43_24
# %bb.16:                               #   in Loop: Header=BB43_3 Depth=1
	movl	$5824, %edx                     # imm = 0x16C0
	leaq	29696(%rbx), %rdi
	movq	%r15, %rsi
	movq	%r12, %rcx
	callq	baskingspot_fastpq_dsa_r0_44_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB43_24
# %bb.17:                               #   in Loop: Header=BB43_3 Depth=1
	leaq	40192(%rbx), %rdi
	movq	%rdi, 64(%rsp)                  # 8-byte Spill
	movq	%r13, %rsi
	vmovq	104(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r12, %r13
	movq	%r12, %rcx
	callq	baskingspot_fastpq_dsa_hint_c44_avx512y@PLT
	movq	$0, 42720(%rbx)
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %r15
	testq	%r15, %r15
	je	.LBB43_19
# %bb.18:                               #   in Loop: Header=BB43_3 Depth=1
	movq	%r13, 56(%rsp)                  # 8-byte Spill
	leaq	30720(%rbx), %r13
	movq	%r13, %rdi
	movq	%r15, %rsi
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	leaq	40064(%rbx), %rdi
	leaq	26624(%rbx), %rsi
	leaq	38848(%rbx), %rdx
	xorl	%ecx, %ecx
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %r12
	movq	%r12, %r8
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %r9
	callq	baskingspot_fastpq_dsa_hint44_avx512y@PLT
	vmovq	42720(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 42720(%rbx)
	movq	%r13, %rdi
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %r13
	vmovq	96(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	xorl	%ecx, %ecx
	jmp	.LBB43_20
.LBB43_19:                              #   in Loop: Header=BB43_3 Depth=1
	leaq	40064(%rbx), %rdi
	leaq	26624(%rbx), %rsi
	leaq	38848(%rbx), %rdx
	xorl	%ecx, %ecx
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %r12
	movq	%r12, %r8
	movq	%r13, %r9
	callq	baskingspot_fastpq_dsa_hint44_avx512y@PLT
	vmovq	42720(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 42720(%rbx)
	movl	$1600, %ecx                     # imm = 0x640
.LBB43_20:                              #   in Loop: Header=BB43_3 Depth=1
	leaq	40096(%rbx), %rdi
	leaq	27648(%rbx), %rsi
	leaq	39040(%rbx), %rdx
	movq	%r12, %r8
	movq	%r13, %r9
	callq	baskingspot_fastpq_dsa_hint44_avx512y@PLT
	vmovq	42720(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 42720(%rbx)
	testq	%r15, %r15
	je	.LBB43_22
# %bb.21:                               #   in Loop: Header=BB43_3 Depth=1
	leaq	30720(%rbx), %r15
	movq	%r15, %rdi
	vmovq	88(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	leaq	40128(%rbx), %rdi
	leaq	28672(%rbx), %rsi
	leaq	39232(%rbx), %rdx
	xorl	%ecx, %ecx
	movq	%r12, %r8
	movq	%r13, %r9
	callq	baskingspot_fastpq_dsa_hint44_avx512y@PLT
	vmovq	42720(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 42720(%rbx)
	movq	%r15, %rdi
	vmovq	80(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	xorl	%ecx, %ecx
	jmp	.LBB43_23
.LBB43_22:                              #   in Loop: Header=BB43_3 Depth=1
	movl	$3200, %ecx                     # imm = 0xC80
	leaq	40128(%rbx), %rdi
	leaq	28672(%rbx), %rsi
	leaq	39232(%rbx), %rdx
	movq	%r12, %r8
	movq	%r13, %r9
	callq	baskingspot_fastpq_dsa_hint44_avx512y@PLT
	vmovq	42720(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 42720(%rbx)
	movl	$4800, %ecx                     # imm = 0x12C0
.LBB43_23:                              #   in Loop: Header=BB43_3 Depth=1
	leaq	40160(%rbx), %rdi
	leaq	29696(%rbx), %rsi
	leaq	39424(%rbx), %rdx
	movq	%r12, %r8
	movq	%r13, %r9
	callq	baskingspot_fastpq_dsa_hint44_avx512y@PLT
	vmovq	42720(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rax
	movq	%rax, 42720(%rbx)
	cmpq	$81, %rax
	jb	.LBB43_27
	.p2align	4
.LBB43_24:                              #   in Loop: Header=BB43_3 Depth=1
	vmovq	42704(%rbx), %xmm15
	vmovq	%xmm15, %rax
	vmovdqa	.LCPI43_2(%rip), %xmm0          # xmm0 = [4,18446744073709551612]
	vpaddq	42696(%rbx), %xmm0, %xmm0
	vmovdqu	%xmm0, 42696(%rbx)
	vmovq	42712(%rbx), %xmm15
	vmovq	%xmm15, %r15
	addq	$-4, %r15
	movq	%r15, 42712(%rbx)
	cmpq	$4, %rax
	vmovq	152(%rsp), %xmm15
	vmovq	%xmm15, %r13
	je	.LBB43_26
# %bb.25:                               #   in Loop: Header=BB43_3 Depth=1
	leaq	-32(,%rax,8), %rdx
	leaq	42568(%rbx), %rdi
	leaq	42600(%rbx), %rsi
	callq	baskingspot_fastpq_memmove@PLT
	jmp	.LBB43_26
.LBB43_1:
	movl	$0, 52(%rsp)                    # 4-byte Folded Spill
.LBB43_28:
	vmovq	42744(%rbx), %xmm15
	vmovq	%xmm15, %r11
	imulq	$3584, %r11, %rsi
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	addq	$21504, %rbx                    # imm = 0x5400
	movl	$21312, %esi                    # imm = 0x5340
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	leaq	42304(%rbx), %rax
	vmovups	(%rax), %ymm0
	vmovq	72(%rsp), %xmm15
	vmovq	%xmm15, %r14
	vmovups	%ymm0, (%r14)
	leaq	32(%r14), %rdi
	movl	$2304, %edx                     # imm = 0x900
	leaq	36416(%rbx), %rsi
	vzeroupper
	callq	baskingspot_fastpq_memcpy@PLT
	addq	$2336, %r14                     # imm = 0x920
	movl	$4, %edx
	movl	$80, %ecx
	movq	%r14, %rdi
	leaq	40064(%rbx), %rsi
	callq	pack_hints
	movl	$1, 52(%rsp)                    # 4-byte Folded Spill
	jmp	.LBB43_28
.Lfunc_end43:
	.size	finish44, .Lfunc_end43-finish44
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa44_sign_prepared_avx512y # -- Begin function baskingspot_fastpq_mldsa44_sign_prepared_avx512y
	.globl	baskingspot_fastpq_mldsa44_sign_prepared_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa44_sign_prepared_avx512y,@function
baskingspot_fastpq_mldsa44_sign_prepared_avx512y: # @baskingspot_fastpq_mldsa44_sign_prepared_avx512y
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
	subq	$40960, %r11                    # imm = 0xA000
.LBB44_3:                               # =>This Inner Loop Header: Depth=1
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LBB44_3
# %bb.4:
	subq	$1984, %rsp                     # imm = 0x7C0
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
	callq	baskingspot_fastpq_keccak_one136_avx512y@PLT
	leaq	64(%rsp), %rdi
	movl	$64, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	32(%rbx), %rsi
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%xmm0, 42824(%rsp)
	movq	$0, 42840(%rsp)
	movq	$5, 42856(%rsp)
	movq	$1, 42864(%rsp)
	movq	$1, 42872(%rsp)
	leaq	39936(%rsp), %r13
	movl	$32, %edx
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	39968(%rsp), %rdi
	movl	$32, %edx
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movabsq	$-9223372036854775777, %rax     # imm = 0x800000000000001F
	movq	%rax, 40064(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 42464(%rsp)
	vmovaps	%ymm0, 42496(%rsp)
	vmovaps	%ymm0, 42528(%rsp)
	movq	$0, 42560(%rsp)
	movb	$31, 42464(%rsp)
	movb	$-128, 42567(%rsp)
	vmovups	64(%rsp), %ymm0
	vmovups	96(%rsp), %ymm1
	vmovaps	%ymm0, 40000(%rsp)
	vmovaps	%ymm1, 40032(%rsp)
	vmovaps	%ymm0, 38912(%rsp)
	vmovaps	%ymm1, 38944(%rsp)
	leaq	21632(%rsp), %r12
	movl	$1, %esi
	movq	%r12, %rdi
	movq	%r15, %rdx
	movq	%r15, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	128(%rsp), %r15
	movl	$1, %ecx
	movq	%r12, %rdi
	movq	%r15, %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	leaq	40128(%rsp), %rdi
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
	.size	baskingspot_fastpq_mldsa44_sign_prepared_avx512y, .Lfunc_end44-baskingspot_fastpq_mldsa44_sign_prepared_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa44_verify_avx512y # -- Begin function baskingspot_fastpq_mldsa44_verify_avx512y
	.globl	baskingspot_fastpq_mldsa44_verify_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa44_verify_avx512y,@function
baskingspot_fastpq_mldsa44_verify_avx512y: # @baskingspot_fastpq_mldsa44_verify_avx512y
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
	.size	baskingspot_fastpq_mldsa44_verify_avx512y, .Lfunc_end45-baskingspot_fastpq_mldsa44_verify_avx512y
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
	subq	$3136, %rsp                     # imm = 0xC40
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%r9, %rbx
	movq	%r8, %r12
	movq	%rcx, 72(%rsp)                  # 8-byte Spill
	movq	%rdx, %r14
	movq	%rsi, %r15
	movq	%rdi, %r13
	leaq	6016(%rsp), %rdi
	callq	read44
	testl	%eax, %eax
	je	.LBB46_1
# %bb.2:
	movq	%r15, 64(%rsp)                  # 8-byte Spill
	movq	%r12, 40(%rsp)                  # 8-byte Spill
	movq	%r14, 48(%rsp)                  # 8-byte Spill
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
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%rbx, %rdi
	movq	%r13, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1536(%rsp), %r14
	leaq	zeros(%rip), %r15
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r14, %rsi
	movq	%r15, %rdx
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	$0, (%rsp)
	leaq	19200(%rsp), %r12
	movl	$4, %ecx
	movq	%r12, %rdi
	xorl	%esi, %esi
	xorl	%edx, %edx
	movq	%rbx, %r8
	xorl	%r9d, %r9d
	callq	entries44
	movl	%eax, 28(%rsp)                  # 4-byte Spill
	leaq	verify44.tail.94(%rip), %rcx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%rbx, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$517, %r8d                      # imm = 0x205
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r14, %rsi
	movq	%r13, %rdx
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	$0, (%rsp)
	movl	$4, %edx
	movl	$3, %ecx
	movl	$1, %r9d
	movq	%r12, %rdi
	xorl	%esi, %esi
	movq	%rbx, %r8
	callq	entries44
	movl	%eax, 24(%rsp)                  # 4-byte Spill
	leaq	verify44.tail.95(%rip), %rcx
	movl	$100663302, %esi                # imm = 0x6000006
	movq	%rbx, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movq	18816(%rsp), %rax
	movq	18824(%rsp), %rcx
	movq	%rax, 536(%rsp)
	movq	%rcx, 568(%rsp)
	movq	18832(%rsp), %rax
	movq	%rax, 600(%rsp)
	movq	18840(%rsp), %rax
	movq	%rax, 632(%rsp)
	movq	18848(%rsp), %rax
	movq	%rax, 664(%rsp)
	movq	18856(%rsp), %rax
	movq	%rax, 696(%rsp)
	movq	18864(%rsp), %rax
	movq	%rax, 728(%rsp)
	movq	18872(%rsp), %rax
	movq	%rax, 760(%rsp)
	movq	18880(%rsp), %rax
	movq	%rax, 792(%rsp)
	movq	18888(%rsp), %rax
	movq	%rax, 824(%rsp)
	movq	18896(%rsp), %rax
	movq	18904(%rsp), %rcx
	movq	%rax, 856(%rsp)
	movq	%rcx, 888(%rsp)
	movq	18912(%rsp), %rax
	movq	%rax, 920(%rsp)
	movq	18920(%rsp), %rax
	movq	%rax, 952(%rsp)
	movq	18928(%rsp), %rax
	movq	%rax, 984(%rsp)
	movq	18936(%rsp), %rax
	movq	%rax, 1016(%rsp)
	movq	18944(%rsp), %rax
	movq	%rax, 1048(%rsp)
	movq	18952(%rsp), %rax
	movq	%rax, 1080(%rsp)
	movq	18960(%rsp), %rax
	movq	%rax, 1112(%rsp)
	movq	18968(%rsp), %rax
	movq	18976(%rsp), %rcx
	movq	%rax, 1144(%rsp)
	movq	%rcx, 1176(%rsp)
	movq	18984(%rsp), %rax
	movq	%rax, 1208(%rsp)
	movq	18992(%rsp), %rax
	movq	%rax, 1240(%rsp)
	movq	19000(%rsp), %rax
	movq	%rax, 1272(%rsp)
	movq	19008(%rsp), %rax
	movq	%rax, 1304(%rsp)
	leaq	680(%r13), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1536(%rsp), %rsi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	19016(%rsp), %r14
	leaq	4224(%rsp), %rsi
	movl	$39, %r8d
	movq	%r14, %rdi
	movq	%rbx, %rdx
	movl	$3, %ecx
	callq	challenge
	xorl	%ecx, %ecx
	testl	%eax, %eax
	je	.LBB46_8
# %bb.3:
	leaq	11712(%rsp), %rdx
	leaq	32(%r13), %rbx
	leaq	18560(%rsp), %r8
	vpxor	%xmm0, %xmm0, %xmm0
	vmovdqa	%ymm0, 18784(%rsp)
	vmovdqa	%ymm0, 18752(%rsp)
	vmovdqa	%ymm0, 18720(%rsp)
	vmovdqa	%ymm0, 18688(%rsp)
	vmovdqa	%ymm0, 18656(%rsp)
	vmovdqa	%ymm0, 18624(%rsp)
	vmovdqa	%ymm0, 18592(%rsp)
	vmovdqa	%ymm0, 18560(%rsp)
	movl	$6501, %eax                     # imm = 0x1965
	.p2align	4
.LBB46_4:                               # =>This Inner Loop Header: Depth=1
	movzwl	6014(%rsp,%rax,2), %ecx
	cmpl	$257, %ecx                      # imm = 0x101
	movl	$0, %esi
	adcb	$-1, %sil
	orb	$1, %sil
	negl	%ecx
	movzbl	%cl, %ecx
	movb	%sil, 18560(%rsp,%rcx)
	cmpq	$6539, %rax                     # imm = 0x198B
	je	.LBB46_6
# %bb.5:                                #   in Loop: Header=BB46_4 Depth=1
	movzwl	6016(%rsp,%rax,2), %ecx
	cmpl	$257, %ecx                      # imm = 0x101
	movl	$0, %esi
	adcb	$-1, %sil
	orb	$1, %sil
	negl	%ecx
	movzbl	%cl, %ecx
	movb	%sil, 18560(%rsp,%rcx)
	addq	$2, %rax
	jmp	.LBB46_4
.LBB46_6:
	leaq	10112(%rsp), %rdi
	leaq	13312(%rsp), %rcx
	movq	%r14, %rsi
	vzeroupper
	callq	baskingspot_fastpq_dsa_verify_c44_avx512y@PLT
	leaq	6016(%rsp), %r12
	leaq	19200(%rsp), %r14
	movq	%r12, %rdi
	xorl	%esi, %esi
	movq	%r14, %rdx
	movq	%rbx, %rcx
	callq	row_of_w144
	leaq	1704(%rsp), %rsi
	leaq	816(%r13), %rdx
	leaq	zeros(%rip), %r15
	leaq	512(%rsp), %rbx
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	2208(%rsp), %rsi
	leaq	288(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	$0, (%rsp)
	movl	$7, %edx
	movl	$2, %ecx
	movl	$1, %r9d
	movq	%r14, %rdi
	xorl	%esi, %esi
	movq	%rbx, %r8
	callq	entries44
	movl	%eax, 20(%rsp)                  # 4-byte Spill
	vmovaps	2208(%rsp), %ymm0
	vmovaps	2240(%rsp), %ymm1
	vmovaps	%ymm0, 448(%rsp)
	vmovaps	%ymm1, 480(%rsp)
	leaq	23360(%rsp), %rdx
	movl	$1, %esi
	movq	%r12, %r15
	movq	%r12, %rdi
	movl	24(%rsp), %r12d                 # 4-byte Reload
	leaq	32(%r13), %rcx
	movq	%rcx, %r14
	movq	%rcx, 32(%rsp)                  # 8-byte Spill
	vzeroupper
	callq	row_of_w144
	leaq	verify44.tail.97(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%rbx, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1536(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	$0, (%rsp)
	movl	$9, %edx
	movl	$4, %ecx
	leaq	19200(%rsp), %rdi
	xorl	%esi, %esi
	movq	%rbx, %r8
	xorl	%r9d, %r9d
	callq	entries44
	movl	%eax, 16(%rsp)                  # 4-byte Spill
	leaq	27520(%rsp), %rdx
	movl	$2, %esi
	movq	%r15, %rdi
	movq	%r14, %rcx
	callq	row_of_w144
	leaq	verify44.tail.98(%rip), %rcx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movq	72(%rsp), %rax                  # 8-byte Reload
	movq	%rax, (%rsp)
	leaq	80(%rsp), %rdi
	leaq	448(%rsp), %rsi
	xorl	%edx, %edx
	movq	40(%rsp), %rcx                  # 8-byte Reload
	movq	56(%rsp), %r8                   # 8-byte Reload
	movq	48(%rsp), %r9                   # 8-byte Reload
	callq	message_state
	movq	80(%rsp), %rax
	movq	88(%rsp), %rcx
	movq	%rax, 512(%rsp)
	movq	%rcx, 544(%rsp)
	movq	96(%rsp), %rax
	movq	%rax, 576(%rsp)
	movq	104(%rsp), %rax
	movq	%rax, 608(%rsp)
	movq	112(%rsp), %rax
	movq	%rax, 640(%rsp)
	movq	120(%rsp), %rax
	movq	%rax, 672(%rsp)
	movq	128(%rsp), %rax
	movq	%rax, 704(%rsp)
	movq	136(%rsp), %rax
	movq	%rax, 736(%rsp)
	movq	144(%rsp), %rax
	movq	%rax, 768(%rsp)
	movq	152(%rsp), %rax
	movq	%rax, 800(%rsp)
	movq	160(%rsp), %rax
	movq	168(%rsp), %rcx
	movq	%rax, 832(%rsp)
	movq	%rcx, 864(%rsp)
	movq	176(%rsp), %rax
	movq	%rax, 896(%rsp)
	movq	184(%rsp), %rax
	movq	%rax, 928(%rsp)
	movq	192(%rsp), %rax
	movq	%rax, 960(%rsp)
	movq	200(%rsp), %rax
	movq	%rax, 992(%rsp)
	movq	208(%rsp), %rax
	movq	%rax, 1024(%rsp)
	movq	216(%rsp), %rax
	movq	%rax, 1056(%rsp)
	movq	224(%rsp), %rax
	movq	%rax, 1088(%rsp)
	movq	232(%rsp), %rax
	movq	240(%rsp), %rcx
	movq	%rax, 1120(%rsp)
	movq	%rcx, 1152(%rsp)
	movq	248(%rsp), %rax
	movq	%rax, 1184(%rsp)
	movq	256(%rsp), %rax
	movq	%rax, 1216(%rsp)
	movq	264(%rsp), %rax
	movq	%rax, 1248(%rsp)
	movq	272(%rsp), %rax
	movq	%rax, 1280(%rsp)
	andl	28(%rsp), %r12d                 # 4-byte Folded Reload
	andl	20(%rsp), %r12d                 # 4-byte Folded Reload
	andl	16(%rsp), %r12d                 # 4-byte Folded Reload
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1536(%rsp), %r15
	movq	%r15, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	movq	%rcx, %r13
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	17408(%rsp), %r14
	movq	16(%rbp), %rax
	testq	%rax, %rax
	cmoveq	%r15, %rax
	vmovdqu	(%rax), %ymm0
	vmovups	32(%rax), %ymm1
	vmovaps	%ymm1, 17440(%rsp)
	vmovdqa	%ymm0, 17408(%rsp)
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%rbx, %rdi
	movq	%rcx, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$516, %r8d                      # imm = 0x204
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1704(%rsp), %rsi
	movq	%r14, %rdx
	movq	%r13, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	$0, (%rsp)
	movl	$13, %edx
	movl	$3, %ecx
	movl	$1, %r9d
	leaq	19200(%rsp), %r15
	movq	%r15, %rdi
	xorl	%esi, %esi
	movq	%rbx, %r8
	callq	entries44
	movl	%eax, %r14d
	movl	$3, %esi
	leaq	6016(%rsp), %rdi
	movq	%r15, %rdx
	movq	32(%rsp), %rcx                  # 8-byte Reload
	callq	row_of_w144
	leaq	17952(%rsp), %rdx
	movl	$3, %ecx
	movq	%rbx, %rdi
	leaq	1536(%rsp), %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	xorl	%ecx, %ecx
	testl	%r14d, %r12d
	movq	64(%rsp), %rax                  # 8-byte Reload
	je	.LBB46_8
# %bb.7:
	vmovdqa	1536(%rsp), %ymm0
	vpxor	(%rax), %ymm0, %ymm0
	xorl	%ecx, %ecx
	vptest	%ymm0, %ymm0
	sete	%cl
	jmp	.LBB46_8
.LBB46_1:
	xorl	%ecx, %ecx
.LBB46_8:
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
.Lfunc_end46:
	.size	verify44, .Lfunc_end46-verify44
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa44_verify_mu_avx512y # -- Begin function baskingspot_fastpq_mldsa44_verify_mu_avx512y
	.globl	baskingspot_fastpq_mldsa44_verify_mu_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa44_verify_mu_avx512y,@function
baskingspot_fastpq_mldsa44_verify_mu_avx512y: # @baskingspot_fastpq_mldsa44_verify_mu_avx512y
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
	.size	baskingspot_fastpq_mldsa44_verify_mu_avx512y, .Lfunc_end47-baskingspot_fastpq_mldsa44_verify_mu_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa44_verify_prepared_avx512y # -- Begin function baskingspot_fastpq_mldsa44_verify_prepared_avx512y
	.globl	baskingspot_fastpq_mldsa44_verify_prepared_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa44_verify_prepared_avx512y,@function
baskingspot_fastpq_mldsa44_verify_prepared_avx512y: # @baskingspot_fastpq_mldsa44_verify_prepared_avx512y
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
	.size	baskingspot_fastpq_mldsa44_verify_prepared_avx512y, .Lfunc_end48-baskingspot_fastpq_mldsa44_verify_prepared_avx512y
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
	subq	$2688, %rsp                     # imm = 0xA80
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
	leaq	5760(%rsp), %rdi
	movq	%rsi, 40(%rsp)                  # 8-byte Spill
	callq	read44
	testl	%eax, %eax
	je	.LBB49_1
# %bb.2:
	movq	18560(%rsp), %rax
	movq	18568(%rsp), %rcx
	movq	%rax, 256(%rsp)
	movq	%rcx, 288(%rsp)
	movq	18576(%rsp), %rax
	movq	%rax, 320(%rsp)
	movq	18584(%rsp), %rax
	movq	%rax, 352(%rsp)
	movq	18592(%rsp), %rax
	movq	%rax, 384(%rsp)
	movq	18600(%rsp), %rax
	movq	%rax, 416(%rsp)
	movq	18608(%rsp), %rax
	movq	%rax, 448(%rsp)
	movq	18616(%rsp), %rax
	movq	%rax, 480(%rsp)
	movq	18624(%rsp), %rax
	movq	%rax, 512(%rsp)
	movq	18632(%rsp), %rax
	movq	%rax, 544(%rsp)
	movq	18640(%rsp), %rax
	movq	18648(%rsp), %rcx
	movq	%rax, 576(%rsp)
	movq	%rcx, 608(%rsp)
	movq	18656(%rsp), %rax
	movq	%rax, 640(%rsp)
	movq	18664(%rsp), %rax
	movq	%rax, 672(%rsp)
	movq	18672(%rsp), %rax
	movq	%rax, 704(%rsp)
	movq	18680(%rsp), %rax
	movq	%rax, 736(%rsp)
	movq	18688(%rsp), %rax
	movq	%rax, 768(%rsp)
	movq	18696(%rsp), %rax
	movq	%rax, 800(%rsp)
	movq	18704(%rsp), %rax
	movq	%rax, 832(%rsp)
	movq	18712(%rsp), %rax
	movq	18720(%rsp), %rcx
	movq	%rax, 864(%rsp)
	movq	%rcx, 896(%rsp)
	movq	18728(%rsp), %rax
	movq	%rax, 928(%rsp)
	movq	18736(%rsp), %rax
	movq	%rax, 960(%rsp)
	movq	18744(%rsp), %rax
	movq	%rax, 992(%rsp)
	movq	18752(%rsp), %rax
	movq	%rax, 1024(%rsp)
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
	movq	%rcx, 296(%rsp)
	movq	64(%rsp), %rax
	movq	%rax, 328(%rsp)
	movq	72(%rsp), %rax
	movq	%rax, 360(%rsp)
	movq	80(%rsp), %rax
	movq	%rax, 392(%rsp)
	movq	88(%rsp), %rax
	movq	%rax, 424(%rsp)
	movq	96(%rsp), %rax
	movq	%rax, 456(%rsp)
	movq	104(%rsp), %rax
	movq	%rax, 488(%rsp)
	movq	112(%rsp), %rax
	movq	%rax, 520(%rsp)
	movq	120(%rsp), %rax
	movq	%rax, 552(%rsp)
	movq	128(%rsp), %rax
	movq	136(%rsp), %rcx
	movq	%rax, 584(%rsp)
	movq	%rcx, 616(%rsp)
	movq	144(%rsp), %rax
	movq	%rax, 648(%rsp)
	movq	152(%rsp), %rax
	movq	%rax, 680(%rsp)
	movq	160(%rsp), %rax
	movq	%rax, 712(%rsp)
	movq	168(%rsp), %rax
	movq	%rax, 744(%rsp)
	movq	176(%rsp), %rax
	movq	%rax, 776(%rsp)
	movq	184(%rsp), %rax
	movq	%rax, 808(%rsp)
	movq	192(%rsp), %rax
	movq	%rax, 840(%rsp)
	movq	200(%rsp), %rax
	movq	208(%rsp), %rcx
	movq	%rax, 872(%rsp)
	movq	%rcx, 904(%rsp)
	movq	216(%rsp), %rax
	movq	%rax, 936(%rsp)
	movq	224(%rsp), %rax
	movq	%rax, 968(%rsp)
	movq	232(%rsp), %rax
	movq	%rax, 1000(%rsp)
	movq	240(%rsp), %rax
	movq	%rax, 1032(%rsp)
	leaq	1280(%rsp), %r15
	leaq	zeros(%rip), %rcx
	leaq	256(%rsp), %rbx
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r15, %rsi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	18760(%rsp), %r13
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
	leaq	18304(%rsp), %r8
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 18528(%rsp)
	vmovaps	%ymm0, 18496(%rsp)
	vmovaps	%ymm0, 18464(%rsp)
	vmovaps	%ymm0, 18432(%rsp)
	vmovaps	%ymm0, 18400(%rsp)
	vmovaps	%ymm0, 18368(%rsp)
	vmovaps	%ymm0, 18336(%rsp)
	vmovaps	%ymm0, 18304(%rsp)
	movl	$6501, %eax                     # imm = 0x1965
	.p2align	4
.LBB49_4:                               # =>This Inner Loop Header: Depth=1
	movzwl	5758(%rsp,%rax,2), %ecx
	cmpl	$257, %ecx                      # imm = 0x101
	movl	$0, %esi
	adcb	$-1, %sil
	orb	$1, %sil
	negl	%ecx
	movzbl	%cl, %ecx
	movb	%sil, 18304(%rsp,%rcx)
	cmpq	$6539, %rax                     # imm = 0x198B
	je	.LBB49_6
# %bb.5:                                #   in Loop: Header=BB49_4 Depth=1
	movzwl	5760(%rsp,%rax,2), %ecx
	cmpl	$257, %ecx                      # imm = 0x101
	movl	$0, %esi
	adcb	$-1, %sil
	orb	$1, %sil
	negl	%ecx
	movzbl	%cl, %ecx
	movb	%sil, 18304(%rsp,%rcx)
	addq	$2, %rax
	jmp	.LBB49_4
.LBB49_6:
	leaq	9856(%rsp), %rdi
	leaq	13056(%rsp), %rcx
	movq	%r13, %rsi
	vzeroupper
	callq	baskingspot_fastpq_dsa_verify_c44_avx512y@PLT
	leaq	17152(%rsp), %rbx
	testq	%r12, %r12
	leaq	2176(%rsp), %rax
	cmovneq	%r12, %rax
	vmovups	(%rax), %ymm0
	vmovups	32(%rax), %ymm1
	vmovaps	%ymm1, 17184(%rsp)
	vmovaps	%ymm0, 17152(%rsp)
	leaq	5760(%rsp), %r13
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
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$7, %ecx
	movq	%r14, %rdi
	movq	%r15, %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	vmovdqa	1280(%rsp), %ymm0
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
	.hidden	baskingspot_fastpq_mldsa44_verify_prepared_mu_avx512y # -- Begin function baskingspot_fastpq_mldsa44_verify_prepared_mu_avx512y
	.globl	baskingspot_fastpq_mldsa44_verify_prepared_mu_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa44_verify_prepared_mu_avx512y,@function
baskingspot_fastpq_mldsa44_verify_prepared_mu_avx512y: # @baskingspot_fastpq_mldsa44_verify_prepared_mu_avx512y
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
	.size	baskingspot_fastpq_mldsa44_verify_prepared_mu_avx512y, .Lfunc_end50-baskingspot_fastpq_mldsa44_verify_prepared_mu_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa44_prepare_pk_avx512y # -- Begin function baskingspot_fastpq_mldsa44_prepare_pk_avx512y
	.globl	baskingspot_fastpq_mldsa44_prepare_pk_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa44_prepare_pk_avx512y,@function
baskingspot_fastpq_mldsa44_prepare_pk_avx512y: # @baskingspot_fastpq_mldsa44_prepare_pk_avx512y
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
	callq	baskingspot_fastpq_keccak_one136_avx512y@PLT
	leaq	32(%rsp), %rsi
	movl	$1, %edx
	movq	%r15, %rdi
	callq	baskingspot_fastpq_keccak_one136_avx512y@PLT
	leaq	64(%r14), %rdi
	movl	$64, %edx
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	16768(%r14), %rdi
	leaq	32(%rbx), %rsi
	leaq	448(%rsp), %r15
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512y@PLT
	leaq	18368(%r14), %rdi
	leaq	352(%rbx), %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512y@PLT
	leaq	19968(%r14), %rdi
	leaq	672(%rbx), %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512y@PLT
	leaq	21568(%r14), %rdi
	leaq	992(%rbx), %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512y@PLT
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
	.size	baskingspot_fastpq_mldsa44_prepare_pk_avx512y, .Lfunc_end51-baskingspot_fastpq_mldsa44_prepare_pk_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa65_keygen_avx512y # -- Begin function baskingspot_fastpq_mldsa65_keygen_avx512y
	.globl	baskingspot_fastpq_mldsa65_keygen_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa65_keygen_avx512y,@function
baskingspot_fastpq_mldsa65_keygen_avx512y: # @baskingspot_fastpq_mldsa65_keygen_avx512y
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
	.size	baskingspot_fastpq_mldsa65_keygen_avx512y, .Lfunc_end52-baskingspot_fastpq_mldsa65_keygen_avx512y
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
	subq	$1088, %rsp                     # imm = 0x440
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, 40(%rsp)                  # 8-byte Spill
	movq	%rdi, %r15
	movq	%rdi, 56(%rsp)                  # 8-byte Spill
	leaq	5184(%rcx), %rdi
	movq	%rdi, 32(%rsp)                  # 8-byte Spill
	leaq	10368(%rcx), %rsi
	movq	%rsi, 64(%rsp)                  # 8-byte Spill
	leaq	25920(%rcx), %rax
	movl	%r8d, 28(%rsp)                  # 4-byte Spill
	testl	%r8d, %r8d
	cmoveq	%rsi, %rax
	movq	%rax, 88(%rsp)                  # 8-byte Spill
	leaq	20736(%rcx), %rax
	testl	%r8d, %r8d
	cmoveq	%rdi, %rax
	movq	%rax, 80(%rsp)                  # 8-byte Spill
	leaq	15552(%rcx), %rsi
	movq	%rcx, %rax
	movq	%rcx, 48(%rsp)                  # 8-byte Spill
	testl	%r8d, %r8d
	leaq	generate65.tail(%rip), %rcx
	leaq	1280(%rsp), %r13
	cmoveq	%rax, %rsi
	movq	%rsi, 72(%rsp)                  # 8-byte Spill
	leaq	17216(%rsp), %rbx
	leaq	256(%rsp), %r12
	movl	$65537, %esi                    # imm = 0x10001
	movq	%r12, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r13, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run1_avx512y@PLT
	movl	$128, %edx
	movq	%rbx, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovaps	17216(%rsp), %ymm0
	vmovups	%ymm0, (%r15)
	vmovaps	17216(%rsp), %ymm0
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovups	%ymm0, (%rax)
	leaq	17312(%rsp), %rsi
	leaq	generate65.tail.101(%rip), %r14
	leaq	32(%rax), %rdi
	movl	$32, %edx
	vzeroupper
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r12, %rdi
	movq	%rbx, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r13, %r15
	movq	%r13, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$4, %ecx
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	movq	%rbx, %rdi
	vmovd	28(%rsp), %xmm15
	vmovd	%xmm15, %r13d
	movl	%r13d, %esi
	xorl	%edx, %edx
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, %r14d
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r12, %rdi
	leaq	17216(%rsp), %rdx
	leaq	generate65.tail.102(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r15, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$4, %edx
	movl	$4, %ecx
	movq	%rbx, %rdi
	movq	%rbx, %r15
	movl	%r13d, %esi
	movl	%r13d, %ebx
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, %r13d
	andl	%r14d, %r13d
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r12, %rdi
	leaq	17216(%rsp), %rdx
	leaq	generate65.tail.103(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	leaq	1280(%rsp), %r14
	movq	%r14, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$8, %edx
	movl	$4, %ecx
	movq	%r15, %rdi
	movl	%ebx, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, 24(%rsp)                  # 4-byte Spill
	movl	$983055, %esi                   # imm = 0xF000F
	movq	%r12, %rdi
	leaq	17248(%rsp), %rdx
	leaq	generate65.tail.104(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	movl	$770, %r8d                      # imm = 0x302
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r14, %rsi
	movq	%r14, %r15
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	1448(%rsp), %rax
	movq	%rax, (%rsp)
	leaq	2344(%rsp), %rbx
	leaq	5760(%rsp), %rdi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r14
	movq	%r14, %rsi
	xorl	%edx, %edx
	movq	%r12, %rcx
	xorl	%r8d, %r8d
	movq	%r15, %r9
	callq	small65
	movl	%eax, %r15d
	vmovd	24(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %r15d
	andl	%r13d, %r15d
	movq	%rbx, (%rsp)
	leaq	3240(%rsp), %rbx
	movl	$1, %edx
	leaq	5760(%rsp), %rdi
	movq	%r14, %rsi
	movq	%r12, %rcx
	movq	%r12, %r13
	movl	$1, %r8d
	leaq	2176(%rsp), %r9
	callq	small65
	movl	%eax, %r12d
	movq	%rbx, (%rsp)
	movl	$2, %edx
	leaq	5760(%rsp), %rbx
	movq	%rbx, %rdi
	movq	%r14, %rsi
	movq	%r13, %rcx
	movl	$2, %r8d
	leaq	3072(%rsp), %r9
	callq	small65
	movl	%eax, %r13d
	andl	%r12d, %r13d
	leaq	4136(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$3, %edx
	movq	%rbx, %rdi
	movq	%r14, %rsi
	leaq	256(%rsp), %rcx
	movl	$3, %r8d
	leaq	3968(%rsp), %r9
	callq	small65
	movl	%eax, %r12d
	andl	%r13d, %r12d
	andl	%r15d, %r12d
	movl	$983055, %esi                   # imm = 0xF000F
	leaq	256(%rsp), %rbx
	movq	%rbx, %rdi
	leaq	17248(%rsp), %rdx
	leaq	generate65.tail.105(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	movl	$770, %r8d                      # imm = 0x302
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1280(%rsp), %r15
	movq	%r15, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	1448(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$4, %edx
	leaq	5760(%rsp), %r13
	movq	%r13, %rdi
	movq	%r14, %rsi
	movq	%rbx, %rcx
	xorl	%r8d, %r8d
	movq	%r15, %r9
	callq	small65
	movl	%eax, %r15d
	leaq	2344(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$5, %edx
	movq	%r13, %rdi
	movq	%r14, %rsi
	movq	%rbx, %rcx
	movl	$1, %r8d
	leaq	2176(%rsp), %r9
	callq	small65
	movl	%eax, %r13d
	andl	%r15d, %r13d
	leaq	3240(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$6, %edx
	leaq	5760(%rsp), %rdi
	movq	%r14, %rsi
	movq	%rbx, %rcx
	movl	$2, %r8d
	leaq	3072(%rsp), %r9
	callq	small65
	movl	%eax, %r15d
	andl	%r13d, %r15d
	leaq	4136(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$7, %edx
	leaq	5760(%rsp), %r13
	movq	%r13, %rdi
	movq	%r14, %rsi
	movq	%rbx, %rcx
	movl	$3, %r8d
	leaq	3968(%rsp), %r9
	callq	small65
	andl	%r15d, %eax
	andl	%r12d, %eax
	movl	%eax, 24(%rsp)                  # 4-byte Spill
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	32(%r15), %rdi
	leaq	1536(%r14), %rsi
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %r12
	movq	%r12, %rdx
	movq	%r13, %rcx
	leaq	10880(%rsp), %r8
	leaq	13120(%rsp), %rbx
	movq	%rbx, %r9
	callq	baskingspot_fastpq_dsa_key_row65_avx512y@PLT
	leaq	352(%r15), %rdi
	leaq	1952(%r14), %rsi
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r13, %rcx
	leaq	11200(%rsp), %r8
	movq	%rbx, %r9
	callq	baskingspot_fastpq_dsa_key_row65_avx512y@PLT
	movl	$251658255, %esi                # imm = 0xF00000F
	leaq	256(%rsp), %rbx
	movq	%rbx, %rdi
	leaq	17216(%rsp), %rdx
	leaq	generate65.tail.106(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1280(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$12, %edx
	movl	$4, %ecx
	movq	%r12, %rdi
	movq	%r12, %r13
	vmovd	28(%rsp), %xmm15
	vmovd	%xmm15, %r12d
	movl	%r12d, %esi
	movq	%rbx, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, 32(%rsp)                  # 4-byte Spill
	leaq	672(%r15), %rdi
	leaq	2368(%r14), %rsi
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	leaq	5760(%rsp), %rcx
	leaq	11520(%rsp), %r8
	leaq	13120(%rsp), %r9
	callq	baskingspot_fastpq_dsa_key_row65_avx512y@PLT
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%rbx, %rdi
	leaq	17216(%rsp), %rdx
	leaq	generate65.tail.107(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1280(%rsp), %rsi
	movq	%rsi, %r14
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$16, %edx
	movl	$4, %ecx
	movq	%r13, %r15
	movq	%r13, %rdi
	movl	%r12d, %esi
	movl	%r12d, %r13d
	movq	%rbx, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, %r12d
	vmovd	32(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %r12d
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%rbx, %rdi
	leaq	17216(%rsp), %rdx
	leaq	generate65.tail.108(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r14, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$20, %edx
	movl	$4, %ecx
	movq	%r15, %rdi
	movq	%r15, %r14
	movl	%r13d, %esi
	movq	%rbx, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, %r15d
	andl	%r12d, %r15d
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	leaq	17216(%rsp), %rdx
	leaq	generate65.tail.109(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$1, %esi
	movq	%rbx, %rdi
	leaq	nothing(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$517, %r8d                      # imm = 0x205
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1280(%rsp), %rsi
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %r12
	movq	%r12, %rdx
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$24, %edx
	movl	$3, %ecx
	movl	$1, %r9d
	movq	%r14, %rdi
	movl	%r13d, %esi
	movq	%rbx, %r8
	callq	entries65
	movl	%eax, %r13d
	andl	%r15d, %r13d
	movl	$917518, %esi                   # imm = 0xE000E
	movq	%rbx, %rdi
	leaq	17248(%rsp), %rdx
	leaq	generate65.tail.110(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	leaq	680(%r12), %rdx
	movl	$514, %r8d                      # imm = 0x202
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1280(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	2344(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$8, %edx
	leaq	5760(%rsp), %r15
	movq	%r15, %rdi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r14
	movq	%r14, %rsi
	movq	%rbx, %rcx
	movl	$1, %r8d
	leaq	2176(%rsp), %r9
	callq	small65
	movl	%eax, %r12d
	andl	%r13d, %r12d
	vmovd	24(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %r12d
	leaq	3240(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$9, %edx
	movq	%r15, %rdi
	movq	%r15, %rbx
	movq	%r14, %rsi
	leaq	256(%rsp), %r13
	movq	%r13, %rcx
	movl	$2, %r8d
	leaq	3072(%rsp), %r9
	callq	small65
	movl	%eax, %r15d
	leaq	4136(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$10, %edx
	movq	%rbx, %rdi
	movq	%r14, %rsi
	movq	%r13, %rcx
	movl	$3, %r8d
	leaq	3968(%rsp), %r9
	callq	small65
	movl	%eax, %r13d
	andl	%r15d, %r13d
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	992(%rbx), %rdi
	leaq	2784(%r14), %rsi
	leaq	11840(%rsp), %r8
	vmovq	72(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	leaq	5760(%rsp), %rcx
	leaq	13120(%rsp), %r15
	movq	%r15, %r9
	callq	baskingspot_fastpq_dsa_key_row65_avx512y@PLT
	leaq	1312(%rbx), %rdi
	leaq	3200(%r14), %rsi
	leaq	12160(%rsp), %r8
	vmovq	80(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	leaq	5760(%rsp), %rcx
	movq	%r15, %r9
	callq	baskingspot_fastpq_dsa_key_row65_avx512y@PLT
	movl	$234881038, %esi                # imm = 0xE00000E
	leaq	256(%rsp), %r15
	movq	%r15, %rdi
	leaq	17216(%rsp), %rdx
	leaq	generate65.tail.111(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	952(%rbx), %rdx
	movl	$517, %r8d                      # imm = 0x205
	movl	$168, %r9d
	movq	%r15, %rdi
	leaq	1280(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$27, %edx
	movl	$3, %ecx
	movl	$1, %r9d
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	vmovd	28(%rsp), %xmm15
	vmovd	%xmm15, %esi
	movq	%r15, %r8
	callq	entries65
	movl	%eax, %r15d
	andl	%r13d, %r15d
	andl	%r12d, %r15d
	leaq	1632(%rbx), %r12
	leaq	3616(%r14), %rsi
	leaq	12480(%rsp), %r8
	movq	%r12, %rdi
	vmovq	88(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	leaq	5760(%rsp), %rcx
	leaq	13120(%rsp), %r9
	callq	baskingspot_fastpq_dsa_key_row65_avx512y@PLT
	vmovups	1904(%rbx), %ymm0
	vmovups	1920(%rbx), %ymm1
	vmovups	%ymm1, 112(%rsp)
	vmovaps	%ymm0, 96(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 144(%rsp)
	vmovups	%ymm0, 200(%rsp)
	vmovups	%ymm0, 176(%rsp)
	movb	$31, 144(%rsp)
	movb	$-128, 231(%rsp)
	movl	$2, %ecx
	leaq	256(%rsp), %r13
	movq	%r13, %rdi
	leaq	1280(%rsp), %rbx
	movq	%rbx, %rsi
	movq	%r12, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	leaq	96(%rsp), %rdx
	movl	$1, %ecx
	movq	%r13, %rdi
	movq	%rbx, %rsi
	movq	%rbx, %r12
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	vmovaps	1280(%rsp), %ymm0
	vmovaps	1312(%rsp), %ymm1
	vmovups	%ymm1, 96(%r14)
	movq	%r14, %rbx
	vmovups	%ymm0, 64(%r14)
	movl	$384, %esi                      # imm = 0x180
	movq	%r12, %rdi
	vzeroupper
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	2176(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	3072(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	3968(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$1024, %esi                     # imm = 0x400
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$11584, %esi                    # imm = 0x2D40
	leaq	5760(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	testl	%r15d, %r15d
	jne	.LBB53_2
# %bb.1:
	movl	$4032, %edx                     # imm = 0xFC0
	movq	%rbx, %rdi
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
	.hidden	baskingspot_fastpq_mldsa65_keygen_prepared_avx512y # -- Begin function baskingspot_fastpq_mldsa65_keygen_prepared_avx512y
	.globl	baskingspot_fastpq_mldsa65_keygen_prepared_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa65_keygen_prepared_avx512y,@function
baskingspot_fastpq_mldsa65_keygen_prepared_avx512y: # @baskingspot_fastpq_mldsa65_keygen_prepared_avx512y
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
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	.size	baskingspot_fastpq_mldsa65_keygen_prepared_avx512y, .Lfunc_end54-baskingspot_fastpq_mldsa65_keygen_prepared_avx512y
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
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	leaq	41984(%r14), %rdi
	leaq	1952(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	leaq	43584(%r14), %rdi
	leaq	2368(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	leaq	45184(%r14), %rdi
	leaq	2784(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	leaq	46784(%r14), %rdi
	leaq	3200(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	leaq	48384(%r14), %rdi
	leaq	3616(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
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
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	.hidden	baskingspot_fastpq_mldsa65_prepare_sk_avx512y # -- Begin function baskingspot_fastpq_mldsa65_prepare_sk_avx512y
	.globl	baskingspot_fastpq_mldsa65_prepare_sk_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa65_prepare_sk_avx512y,@function
baskingspot_fastpq_mldsa65_prepare_sk_avx512y: # @baskingspot_fastpq_mldsa65_prepare_sk_avx512y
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
	.size	baskingspot_fastpq_mldsa65_prepare_sk_avx512y, .Lfunc_end56-baskingspot_fastpq_mldsa65_prepare_sk_avx512y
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
	subq	$1600, %rsp                     # imm = 0x640
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %r15
	movq	%rdi, %rbx
	leaq	expand65.tail(%rip), %rcx
	leaq	64(%rsp), %r14
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1088(%rsp), %rsi
	leaq	zeros(%rip), %r13
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r13, %rdx
	movq	%r13, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$4, %ecx
	movq	%rbx, %rdi
	movl	$1, %esi
	xorl	%edx, %edx
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, %r12d
	leaq	expand65.tail.112(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1088(%rsp), %rsi
	movq	%r13, %rdx
	movq	%r13, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$4, %edx
	movl	$4, %ecx
	movq	%rbx, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, %r13d
	andl	%r12d, %r13d
	leaq	expand65.tail.113(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r15, %rdx
	movq	%r15, %r12
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1088(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$8, %edx
	movl	$4, %ecx
	movq	%rbx, %rdi
	movq	%rbx, %r15
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, 52(%rsp)                  # 4-byte Spill
	leaq	expand65.tail.114(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r12, %rbx
	movq	%r12, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1088(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$12, %edx
	movl	$4, %ecx
	movq	%r15, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, %r12d
	vmovd	52(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %r12d
	andl	%r13d, %r12d
	leaq	expand65.tail.115(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1088(%rsp), %r13
	movq	%r13, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$16, %edx
	movl	$4, %ecx
	movq	%r15, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, 52(%rsp)                  # 4-byte Spill
	leaq	expand65.tail.116(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%rbx, 56(%rsp)                  # 8-byte Spill
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r13, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$20, %edx
	movl	$4, %ecx
	movq	%r15, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, %r13d
	vmovd	52(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %r13d
	leaq	expand65.tail.117(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1088(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$24, %edx
	movl	$4, %ecx
	movq	%r15, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, %ebx
	andl	%r13d, %ebx
	andl	%r12d, %ebx
	leaq	expand65.tail.118(%rip), %rcx
	movl	$50331651, %esi                 # imm = 0x3000003
	movq	%r14, %rdi
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1088(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$28, %edx
	movl	$2, %ecx
	movq	%r15, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries65
	andl	%ebx, %eax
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
	.hidden	baskingspot_fastpq_mldsa65_sign_avx512y # -- Begin function baskingspot_fastpq_mldsa65_sign_avx512y
	.globl	baskingspot_fastpq_mldsa65_sign_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa65_sign_avx512y,@function
baskingspot_fastpq_mldsa65_sign_avx512y: # @baskingspot_fastpq_mldsa65_sign_avx512y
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
	.size	baskingspot_fastpq_mldsa65_sign_avx512y, .Lfunc_end58-baskingspot_fastpq_mldsa65_sign_avx512y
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
	subq	$94208, %r11                    # imm = 0x17000
.LBB59_1:                               # =>This Inner Loop Header: Depth=1
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LBB59_1
# %bb.2:
	subq	$2304, %rsp                     # imm = 0x900
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%r9, 40(%rsp)                   # 8-byte Spill
	movq	%r8, 88(%rsp)                   # 8-byte Spill
	movq	%rcx, 80(%rsp)                  # 8-byte Spill
	movq	%rdx, 96(%rsp)                  # 8-byte Spill
	movq	%rsi, %r15
	movq	%rdi, 104(%rsp)                 # 8-byte Spill
	vmovq	24(%rbp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	44800(%rsp), %rdx
	leaq	56256(%rsp), %rdi
	callq	open65
	movl	%eax, 76(%rsp)                  # 4-byte Spill
	leaq	32(%r15), %rsi
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%xmm0, 56160(%rsp)
	movq	$0, 56176(%rsp)
	movq	$5, 56192(%rsp)
	movq	$1, 56200(%rsp)
	movq	$1, 56208(%rsp)
	leaq	53184(%rsp), %rdi
	movl	$32, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	53216(%rsp), %rdi
	movl	$32, %edx
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movabsq	$-9223372036854775777, %rax     # imm = 0x800000000000001F
	movq	%rax, 53312(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 55792(%rsp)
	vmovups	%ymm0, 55848(%rsp)
	vmovups	%ymm0, 55824(%rsp)
	movb	$31, 55792(%rsp)
	movb	$-128, 55879(%rsp)
	leaq	sign65.tail(%rip), %rcx
	leaq	320(%rsp), %r12
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r12, %rdi
	movq	%r15, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1344(%rsp), %r14
	leaq	zeros(%rip), %rbx
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r14, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	65408(%rsp), %r13
	movl	$4, %ecx
	movq	%r13, %rdi
	movl	$1, %esi
	xorl	%edx, %edx
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, 72(%rsp)                  # 4-byte Spill
	leaq	sign65.tail.119(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r12, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r14, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$4, %edx
	movl	$4, %ecx
	movq	%r13, %rdi
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, 68(%rsp)                  # 4-byte Spill
	leaq	sign65.tail.120(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r12, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r14, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$8, %edx
	movl	$4, %ecx
	movq	%r13, %rdi
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, 64(%rsp)                  # 4-byte Spill
	leaq	sign65.tail.121(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r12, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r14, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$12, %edx
	movl	$4, %ecx
	movq	%r13, %rdi
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, 60(%rsp)                  # 4-byte Spill
	leaq	sign65.tail.122(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r12, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r14, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$16, %edx
	movl	$4, %ecx
	movq	%r13, %rdi
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, 56(%rsp)                  # 4-byte Spill
	leaq	sign65.tail.123(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r12, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r14, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$20, %edx
	movl	$4, %ecx
	movq	%r13, %rdi
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, 52(%rsp)                  # 4-byte Spill
	leaq	sign65.tail.124(%rip), %rcx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%r12, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	vmovq	80(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, (%rsp)
	leaq	112(%rsp), %rdi
	leaq	64(%r15), %rsi
	xorl	%edx, %edx
	vmovq	88(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r8
	vmovq	96(%rsp), %xmm15
	vmovq	%xmm15, %r9
	callq	message_state
	vmovq	112(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovq	120(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rax, 320(%rsp)
	movq	%rcx, 352(%rsp)
	vmovq	128(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 384(%rsp)
	vmovq	136(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 416(%rsp)
	vmovq	144(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 448(%rsp)
	vmovq	152(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 480(%rsp)
	vmovq	160(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 512(%rsp)
	vmovq	168(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 544(%rsp)
	vmovq	176(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 576(%rsp)
	vmovq	184(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 608(%rsp)
	vmovq	192(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovq	200(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rax, 640(%rsp)
	movq	%rcx, 672(%rsp)
	vmovq	208(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 704(%rsp)
	vmovq	216(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 736(%rsp)
	vmovq	224(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 768(%rsp)
	vmovq	232(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 800(%rsp)
	vmovq	240(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 832(%rsp)
	vmovq	248(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 864(%rsp)
	vmovq	256(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 896(%rsp)
	vmovq	264(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovq	272(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rax, 928(%rsp)
	movq	%rcx, 960(%rsp)
	vmovq	280(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 992(%rsp)
	vmovq	288(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1024(%rsp)
	vmovq	296(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1056(%rsp)
	vmovq	304(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1088(%rsp)
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r14, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %rax
	testq	%rax, %rax
	cmoveq	%r14, %rax
	vmovups	(%rax), %ymm0
	vmovups	32(%rax), %ymm1
	vmovaps	%ymm1, 53280(%rsp)
	vmovaps	%ymm0, 53248(%rsp)
	leaq	nothing(%rip), %rcx
	movl	$1, %r14d
	movl	$1, %esi
	movq	%r12, %rdi
	movq	%rcx, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1512(%rsp), %r13
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r13, %rsi
	leaq	53184(%rsp), %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	53376(%rsp), %rdi
	movl	$64, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	56168(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovq	56200(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	leaq	-6(%rcx), %rdx
	cmpq	$-8, %rdx
	cmovaeq	%rcx, %r14
	imulq	$3584, %r14, %rcx               # imm = 0xE00
	addq	%rsp, %rcx
	addq	$5824, %rcx                     # imm = 0x16C0
	movq	%rcx, 56216(%rsp)
	addq	$2, %r14
	movq	%r14, 56200(%rsp)
	vmovq	56208(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	cmpq	%rdx, %r14
	cmovbeq	%rdx, %r14
	movq	%r14, 56208(%rsp)
	movq	%rcx, 56008(%rsp,%rax,8)
	movl	$896, %ecx                      # imm = 0x380
	vmovq	56216(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 56016(%rsp,%rax,8)
	movl	$1792, %ecx                     # imm = 0x700
	vmovq	56216(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 56024(%rsp,%rax,8)
	movl	$2688, %ecx                     # imm = 0xA80
	vmovq	56216(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 56032(%rsp,%rax,8)
	movl	$3584, %ecx                     # imm = 0xE00
	vmovq	56216(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 56040(%rsp,%rax,8)
	addq	$5, %rax
	movq	%rax, 56168(%rsp)
	movq	$5, 56176(%rsp)
	leaq	1680(%rsp), %rsi
	movl	$771, %r8d                      # imm = 0x303
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$24, %edx
	movl	$3, %ecx
	movl	$1, %r9d
	leaq	65408(%rsp), %rdi
	movl	$1, %esi
	movq	%r12, %r8
	callq	entries65
	movl	%eax, 40(%rsp)                  # 4-byte Spill
	leaq	sign65.tail.126(%rip), %rcx
	movl	$983055, %esi                   # imm = 0xF000F
	movq	%r12, %rdi
	leaq	53376(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	leaq	1344(%rsp), %r14
	movq	%r14, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovq	56216(%rsp), %xmm15
	vmovq	%xmm15, %r13
	movl	$136, %edx
	movq	%r13, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	136(%r13), %rdi
	movl	$136, %edx
	leaq	1512(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	272(%r13), %rdi
	movl	$136, %edx
	leaq	1680(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	408(%r13), %rdi
	leaq	1848(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$544, %r13                      # imm = 0x220
	leaq	2016(%rsp), %rsi
	movl	$136, %edx
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	56216(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	896(%r14), %rdi
	leaq	2240(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1032(%r14), %rdi
	leaq	2408(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1168(%r14), %rdi
	leaq	2576(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1304(%r14), %rdi
	leaq	2744(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$1440, %r14                     # imm = 0x5A0
	leaq	2912(%rsp), %rsi
	movl	$136, %edx
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	56216(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	1792(%r14), %rdi
	leaq	3136(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1928(%r14), %rdi
	leaq	3304(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2064(%r14), %rdi
	leaq	3472(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2200(%r14), %rdi
	leaq	3640(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$2336, %r14                     # imm = 0x920
	leaq	3808(%rsp), %rsi
	movl	$136, %edx
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	56216(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	2688(%r14), %rdi
	leaq	4032(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2824(%r14), %rdi
	leaq	4200(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2960(%r14), %rdi
	leaq	4368(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3096(%r14), %rdi
	leaq	4536(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$3232, %r14                     # imm = 0xCA0
	leaq	4704(%rsp), %rsi
	movl	$136, %edx
	movq	%r14, %rdi
	movq	%rsi, %r14
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	sign65.tail.127(%rip), %rcx
	movl	$117440519, %esi                # imm = 0x7000007
	movq	%r12, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	sign65.tail.128(%rip), %rcx
	movl	$524296, %esi                   # imm = 0x80008
	movq	%r12, %rdi
	leaq	53376(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	leaq	1344(%rsp), %r13
	movq	%r13, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovq	56216(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	3584(%rbx), %rdi
	movl	$136, %edx
	leaq	4032(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3720(%rbx), %rdi
	movl	$136, %edx
	leaq	4200(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3856(%rbx), %rdi
	movl	$136, %edx
	leaq	4368(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3992(%rbx), %rdi
	movl	$136, %edx
	leaq	4536(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$4128, %rbx                     # imm = 0x1020
	movl	$136, %edx
	movq	%rbx, %rdi
	movq	%r14, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovd	72(%rsp), %xmm15
	vmovd	%xmm15, %eax
	vmovd	76(%rsp), %xmm15
	vmovd	%xmm15, %r10d
	andl	%r10d, %eax
	vmovd	64(%rsp), %xmm15
	vmovd	%xmm15, %ecx
	vmovd	68(%rsp), %xmm15
	vmovd	%xmm15, %r10d
	andl	%r10d, %ecx
	andl	%eax, %ecx
	vmovd	56(%rsp), %xmm15
	vmovd	%xmm15, %eax
	vmovd	60(%rsp), %xmm15
	vmovd	%xmm15, %r10d
	andl	%r10d, %eax
	vmovd	52(%rsp), %xmm15
	vmovd	%xmm15, %r10d
	andl	%r10d, %eax
	andl	%ecx, %eax
	movl	%eax, %r14d
	movl	$27, %edx
	movl	$3, %ecx
	leaq	65408(%rsp), %rbx
	movq	%rbx, %rdi
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries65
	vmovd	40(%rsp), %xmm15
	vmovd	%xmm15, %ecx
	andl	%eax, %ecx
	andl	%r14d, %ecx
	movl	%ecx, %r14d
	movl	$896, %esi                      # imm = 0x380
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$896, %esi                      # imm = 0x380
	leaq	2240(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$896, %esi                      # imm = 0x380
	leaq	3136(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$896, %esi                      # imm = 0x380
	leaq	4032(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$1024, %esi                     # imm = 0x400
	movq	%r12, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	vmovaps	53248(%rsp), %ymm0
	vmovaps	53280(%rsp), %ymm1
	vmovaps	%ymm0, 52160(%rsp)
	vmovaps	%ymm1, 52192(%rsp)
	leaq	43200(%rsp), %r9
	addq	$1536, %r15                     # imm = 0x600
	movq	%r15, (%rsp)
	leaq	5824(%rsp), %rsi
	vmovq	104(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	movl	%r14d, %edx
	movq	%rbx, %rcx
	leaq	56256(%rsp), %r14
	movq	%r14, %r8
	vzeroupper
	callq	finish65
	movl	%eax, %ebx
	movl	$9152, %esi                     # imm = 0x23C0
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	.hidden	baskingspot_fastpq_mldsa65_sign_mu_avx512y # -- Begin function baskingspot_fastpq_mldsa65_sign_mu_avx512y
	.globl	baskingspot_fastpq_mldsa65_sign_mu_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa65_sign_mu_avx512y,@function
baskingspot_fastpq_mldsa65_sign_mu_avx512y: # @baskingspot_fastpq_mldsa65_sign_mu_avx512y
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
	.size	baskingspot_fastpq_mldsa65_sign_mu_avx512y, .Lfunc_end60-baskingspot_fastpq_mldsa65_sign_mu_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa65_sign_prepared_mu_avx512y # -- Begin function baskingspot_fastpq_mldsa65_sign_prepared_mu_avx512y
	.globl	baskingspot_fastpq_mldsa65_sign_prepared_mu_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa65_sign_prepared_mu_avx512y,@function
baskingspot_fastpq_mldsa65_sign_prepared_mu_avx512y: # @baskingspot_fastpq_mldsa65_sign_prepared_mu_avx512y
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
	subq	$49152, %r11                    # imm = 0xC000
.LBB61_1:                               # =>This Inner Loop Header: Depth=1
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LBB61_1
# %bb.2:
	subq	$1344, %rsp                     # imm = 0x540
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
	vmovaps	%xmm0, 50400(%rsp)
	movq	$0, 50416(%rsp)
	movq	$5, 50432(%rsp)
	movq	$1, 50440(%rsp)
	movq	$1, 50448(%rsp)
	leaq	47424(%rsp), %r15
	movl	$32, %edx
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	47456(%rsp), %rdi
	movl	$32, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movabsq	$-9223372036854775777, %rax     # imm = 0x800000000000001F
	movq	%rax, 47552(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 50032(%rsp)
	vmovups	%ymm0, 50088(%rsp)
	vmovups	%ymm0, 50064(%rsp)
	movb	$31, 50032(%rsp)
	movb	$-128, 50119(%rsp)
	vmovups	(%r12), %ymm0
	vmovups	32(%r12), %ymm1
	vmovaps	%ymm0, 47488(%rsp)
	vmovaps	%ymm1, 47520(%rsp)
	vmovups	(%r12), %ymm0
	vmovups	32(%r12), %ymm1
	vmovaps	%ymm0, 46400(%rsp)
	vmovaps	%ymm1, 46432(%rsp)
	leaq	25152(%rsp), %r12
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r12, %rdi
	movq	%rcx, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	64(%rsp), %r13
	movl	$1, %ecx
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	leaq	47616(%rsp), %rdi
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
	.size	baskingspot_fastpq_mldsa65_sign_prepared_mu_avx512y, .Lfunc_end61-baskingspot_fastpq_mldsa65_sign_prepared_mu_avx512y
	.cfi_endproc
                                        # -- End function
	.section	.rodata.cst32,"aM",@progbits,32
	.p2align	5, 0x0                          # -- Begin function finish65
.LCPI62_0:
	.quad	2                               # 0x2
	.quad	3                               # 0x3
	.zero	8
	.zero	8
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0
.LCPI62_1:
	.quad	2031616                         # 0x1f0000
	.section	.rodata.cst16,"aM",@progbits,16
	.p2align	4, 0x0
.LCPI62_2:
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
	movq	%r8, 176(%rsp)                  # 8-byte Spill
	movq	%rsi, %rbx
	testl	%edx, %edx
	je	.LBB62_1
# %bb.2:
	movq	%r9, 120(%rsp)                  # 8-byte Spill
	movq	%rdi, 72(%rsp)                  # 8-byte Spill
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %rax
	leaq	25088(%rbx), %r12
	vpbroadcastq	.LCPI62_1(%rip), %ymm0  # ymm0 = [2031616,2031616,2031616,2031616]
	vmovdqa	%ymm0, 224(%rsp)                # 32-byte Spill
	leaq	5184(%rcx), %rdx
	movq	%rdx, 160(%rsp)                 # 8-byte Spill
	leaq	10368(%rcx), %rdx
	movq	%rdx, 152(%rsp)                 # 8-byte Spill
	leaq	15552(%rcx), %rdx
	movq	%rdx, 144(%rsp)                 # 8-byte Spill
	leaq	20736(%rcx), %rdx
	movq	%rdx, 136(%rsp)                 # 8-byte Spill
	movq	%rcx, 168(%rsp)                 # 8-byte Spill
	leaq	25920(%rcx), %rcx
	movq	%rcx, 128(%rsp)                 # 8-byte Spill
	leaq	416(%rax), %rcx
	movq	%rcx, 112(%rsp)                 # 8-byte Spill
	leaq	832(%rax), %rcx
	movq	%rcx, 104(%rsp)                 # 8-byte Spill
	leaq	1248(%rax), %rcx
	movq	%rcx, 96(%rsp)                  # 8-byte Spill
	leaq	1664(%rax), %rcx
	movq	%rcx, 88(%rsp)                  # 8-byte Spill
	addq	$2080, %rax                     # imm = 0x820
	movq	%rax, 80(%rsp)                  # 8-byte Spill
	vmovq	50352(%rbx), %xmm15
	vmovq	%xmm15, %r13
	xorl	%r15d, %r15d
	leaq	zeros(%rip), %r14
	jmp	.LBB62_3
	.p2align	4
.LBB62_31:                              #   in Loop: Header=BB62_3 Depth=1
	addq	$1, %r15
	cmpq	$1024, %r15                     # imm = 0x400
	je	.LBB62_33
.LBB62_3:                               # =>This Loop Header: Depth=1
                                        #     Child Loop BB62_6 Depth 2
	movq	%r15, 184(%rsp)                 # 8-byte Spill
	cmpq	$4, %r13
	leaq	192(%rsp), %r15
	ja	.LBB62_7
# %bb.4:                                #   in Loop: Header=BB62_3 Depth=1
	vmovq	50368(%rbx), %xmm15
	vmovq	%xmm15, %rax
	cmpq	$4, %rax
	ja	.LBB62_6
# %bb.5:                                #   in Loop: Header=BB62_3 Depth=1
	movq	%rax, %rcx
	shlq	$7, %rcx
	leaq	(%rcx,%rax,8), %rsi
	vmovq	50392(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rsi
	movl	$773, %r8d                      # imm = 0x305
	subq	%rax, %r8
	movl	$136, %r9d
	movq	%r12, %rdi
	movq	%r14, %rdx
	movq	%r14, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovq	50344(%rbx), %xmm15
	vmovq	%xmm15, %r13
	movq	%r13, 50352(%rbx)
	movq	$5, 50368(%rbx)
	cmpq	$4, %r13
	ja	.LBB62_7
	.p2align	4
.LBB62_6:                               #   Parent Loop BB62_3 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	testq	%r13, %r13
	vmovq	50344(%rbx), %xmm15
	vmovq	%xmm15, %rax
	vmovq	50336(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rax
	leal	1(%rax), %ecx
	vmovd	%ecx, %xmm0
	vmovq	%rax, %xmm1
	vpbroadcastq	%xmm1, %xmm1
	vpunpcklqdq	%xmm0, %xmm1, %xmm0     # xmm0 = xmm1[0],xmm0[0]
	vpaddq	.LCPI62_0(%rip), %xmm1, %xmm1
	vinserti128	$1, %xmm1, %ymm0, %ymm0
	vpxor	%xmm1, %xmm1, %xmm1
	vpblendw	$17, %ymm0, %ymm1, %ymm0        # ymm0 = ymm0[0],ymm1[1,2,3],ymm0[4],ymm1[5,6,7],ymm0[8],ymm1[9,10,11],ymm0[12],ymm1[13,14,15]
	vpor	224(%rsp), %ymm0, %ymm0         # 32-byte Folded Reload
	vmovdqa	%ymm0, 192(%rsp)
	movl	$983055, %esi                   # imm = 0xF000F
	movq	%r12, %rdi
	leaq	47552(%rbx), %rdx
	movq	%r15, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	vmovq	50344(%rbx), %xmm15
	vmovq	%xmm15, %rax
	vmovq	50376(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	leaq	-7(%rcx), %rdx
	cmpq	$-8, %rdx
	movl	$1, %edx
	cmovbq	%rdx, %rcx
	imulq	$3584, %rcx, %rdx               # imm = 0xE00
	addq	%rbx, %rdx
	movq	%rdx, 50392(%rbx)
	addq	$1, %rcx
	movq	%rcx, 50376(%rbx)
	vmovq	50384(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	cmpq	%rsi, %rcx
	cmovbeq	%rsi, %rcx
	movq	%rdx, 50184(%rbx,%rax,8)
	vmovq	50392(%rbx), %xmm15
	vmovq	%xmm15, %rdx
	movl	$896, %esi                      # imm = 0x380
	addq	%rsi, %rdx
	movq	%rdx, 50192(%rbx,%rax,8)
	vmovq	50392(%rbx), %xmm15
	vmovq	%xmm15, %rdx
	movl	$1792, %esi                     # imm = 0x700
	addq	%rsi, %rdx
	movq	%rdx, 50200(%rbx,%rax,8)
	vmovq	50392(%rbx), %xmm15
	vmovq	%xmm15, %rdx
	movl	$2688, %esi                     # imm = 0xA80
	addq	%rsi, %rdx
	movq	%rdx, 50208(%rbx,%rax,8)
	movq	%rcx, 50384(%rbx)
	addq	$4, %rax
	movq	%rax, 50344(%rbx)
	vmovq	50392(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$773, %r8d                      # imm = 0x305
	movl	$136, %r9d
	movq	%r12, %rdi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovq	50344(%rbx), %xmm15
	vmovq	%xmm15, %r13
	movq	%r13, 50352(%rbx)
	cmpq	$5, %r13
	jb	.LBB62_6
.LBB62_7:                               #   in Loop: Header=BB62_3 Depth=1
	vmovq	50184(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	26112(%rbx), %r15
	movq	%r15, %rdi
	leaq	38976(%rbx), %r13
	movq	%r13, %rdx
	vzeroupper
	callq	baskingspot_fastpq_dsa_mask_ntt19_avx512y@PLT
	vmovq	50192(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	27136(%rbx), %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt19_avx512y@PLT
	vmovq	50200(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	28160(%rbx), %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt19_avx512y@PLT
	vmovq	50208(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	29184(%rbx), %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt19_avx512y@PLT
	vmovq	50216(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	30208(%rbx), %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt19_avx512y@PLT
	leaq	46400(%rbx), %rdi
	leaq	31232(%rbx), %rsi
	vmovq	168(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r15, %rcx
	movq	%r13, %r8
	callq	baskingspot_fastpq_dsa_commit_row65_avx512y@PLT
	leaq	46528(%rbx), %rdi
	leaq	32256(%rbx), %rsi
	vmovq	160(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r15, %rcx
	movq	%r13, %r8
	callq	baskingspot_fastpq_dsa_commit_row65_avx512y@PLT
	leaq	46656(%rbx), %rdi
	leaq	33280(%rbx), %rsi
	vmovq	152(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r15, %rcx
	movq	%r13, %r8
	callq	baskingspot_fastpq_dsa_commit_row65_avx512y@PLT
	leaq	46784(%rbx), %rdi
	leaq	34304(%rbx), %rsi
	vmovq	144(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r15, %rcx
	movq	%r13, %r8
	callq	baskingspot_fastpq_dsa_commit_row65_avx512y@PLT
	leaq	46912(%rbx), %rdi
	leaq	35328(%rbx), %rsi
	vmovq	136(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r15, %rcx
	movq	%r13, %r8
	callq	baskingspot_fastpq_dsa_commit_row65_avx512y@PLT
	leaq	47040(%rbx), %rdi
	leaq	36352(%rbx), %rsi
	vmovq	128(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r15, %rcx
	movq	%r13, 40(%rsp)                  # 8-byte Spill
	movq	%r13, %r8
	callq	baskingspot_fastpq_dsa_commit_row65_avx512y@PLT
	vpxor	%xmm0, %xmm0, %xmm0
	leaq	47169(%rbx), %rax
	vmovdqu	%ymm0, 86(%rax)
	vmovdqu	%ymm0, 64(%rax)
	vmovdqu	%ymm0, 32(%rax)
	vmovdqu	%ymm0, (%rax)
	movb	$31, 47168(%rbx)
	movb	$-128, 47287(%rbx)
	movl	$1, %esi
	movq	%r12, %rdi
	leaq	nothing(%rip), %r13
	movq	%r13, %rdx
	movq	%r13, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$7, %edx
	movq	%rbx, %rdi
	leaq	46336(%rbx), %rsi
	callq	ride65
	movl	$48, %edx
	leaq	49920(%rbx), %r15
	movq	%r15, %rdi
	movq	%rax, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$1, %esi
	movq	%r12, %rdi
	movq	%r13, %rdx
	movq	%r13, %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$1, %edx
	movq	%rbx, %rdi
	movq	%r15, %rsi
	callq	ride65
	movl	$0, 60(%rsp)                    # 4-byte Folded Spill
	movl	$49, %r8d
	leaq	50056(%rbx), %r15
	movq	%r15, %rdi
	movq	%rax, %rsi
	movq	%r12, %rdx
	xorl	%ecx, %ecx
	callq	challenge
	testl	%eax, %eax
	je	.LBB62_33
# %bb.8:                                #   in Loop: Header=BB62_3 Depth=1
	leaq	49408(%rbx), %r13
	movq	%r13, %rdi
	movq	%r15, %rsi
	vmovq	176(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	callq	baskingspot_fastpq_dsa_aim65_avx512y@PLT
	leaq	50184(%rbx), %rax
	vmovq	(%rax), %xmm15
	vmovq	%xmm15, %rsi
	leaq	43072(%rbx), %rdi
	movq	%r13, %rdx
	xorl	%ecx, %ecx
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r8
	callq	baskingspot_fastpq_dsa_z_65_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB62_29
# %bb.9:                                #   in Loop: Header=BB62_3 Depth=1
	vmovq	50192(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$832, %ecx                      # imm = 0x340
	leaq	43712(%rbx), %rdi
	movq	%r13, %rdx
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r8
	callq	baskingspot_fastpq_dsa_z_65_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB62_29
# %bb.10:                               #   in Loop: Header=BB62_3 Depth=1
	vmovq	50200(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$1664, %ecx                     # imm = 0x680
	leaq	44352(%rbx), %rdi
	movq	%r13, %rdx
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r8
	callq	baskingspot_fastpq_dsa_z_65_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB62_29
# %bb.11:                               #   in Loop: Header=BB62_3 Depth=1
	vmovq	50208(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$2496, %ecx                     # imm = 0x9C0
	leaq	44992(%rbx), %rdi
	movq	%r13, %rdx
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r8
	callq	baskingspot_fastpq_dsa_z_65_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB62_29
# %bb.12:                               #   in Loop: Header=BB62_3 Depth=1
	vmovq	50216(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$3328, %ecx                     # imm = 0xD00
	leaq	45632(%rbx), %rdi
	movq	%r13, %rdx
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r8
	callq	baskingspot_fastpq_dsa_z_65_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB62_29
# %bb.13:                               #   in Loop: Header=BB62_3 Depth=1
	movl	$4160, %edx                     # imm = 0x1040
	leaq	31232(%rbx), %rdi
	movq	%r13, %rsi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	callq	baskingspot_fastpq_dsa_r0_65_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB62_29
# %bb.14:                               #   in Loop: Header=BB62_3 Depth=1
	movl	$4992, %edx                     # imm = 0x1380
	leaq	32256(%rbx), %rdi
	movq	%r13, %rsi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	callq	baskingspot_fastpq_dsa_r0_65_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB62_29
# %bb.15:                               #   in Loop: Header=BB62_3 Depth=1
	movl	$5824, %edx                     # imm = 0x16C0
	leaq	33280(%rbx), %rdi
	movq	%r13, %rsi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	callq	baskingspot_fastpq_dsa_r0_65_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB62_29
# %bb.16:                               #   in Loop: Header=BB62_3 Depth=1
	movl	$6656, %edx                     # imm = 0x1A00
	leaq	34304(%rbx), %rdi
	movq	%r13, %rsi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	callq	baskingspot_fastpq_dsa_r0_65_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB62_29
# %bb.17:                               #   in Loop: Header=BB62_3 Depth=1
	movl	$7488, %edx                     # imm = 0x1D40
	leaq	35328(%rbx), %rdi
	movq	%r13, %rsi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	callq	baskingspot_fastpq_dsa_r0_65_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB62_29
# %bb.18:                               #   in Loop: Header=BB62_3 Depth=1
	movl	$8320, %edx                     # imm = 0x2080
	leaq	36352(%rbx), %rdi
	movq	%r13, %rsi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	callq	baskingspot_fastpq_dsa_r0_65_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB62_29
# %bb.19:                               #   in Loop: Header=BB62_3 Depth=1
	leaq	47808(%rbx), %rdi
	movq	%rdi, 48(%rsp)                  # 8-byte Spill
	movq	%r15, %rsi
	vmovq	120(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r15
	movq	%r15, %rcx
	callq	baskingspot_fastpq_dsa_hint_c65_avx512y@PLT
	movq	$0, 50360(%rbx)
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %r13
	testq	%r13, %r13
	je	.LBB62_21
# %bb.20:                               #   in Loop: Header=BB62_3 Depth=1
	leaq	37376(%rbx), %r15
	movq	%r15, %rdi
	movq	%r13, %rsi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	leaq	47616(%rbx), %rdi
	leaq	31232(%rbx), %rsi
	leaq	46400(%rbx), %rdx
	xorl	%ecx, %ecx
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %r8
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r9
	callq	baskingspot_fastpq_dsa_hint65_avx512y@PLT
	vmovq	50360(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 50360(%rbx)
	movq	%r15, %rdi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r15
	vmovq	112(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	xorl	%ecx, %ecx
	jmp	.LBB62_22
.LBB62_21:                              #   in Loop: Header=BB62_3 Depth=1
	leaq	47616(%rbx), %rdi
	leaq	31232(%rbx), %rsi
	leaq	46400(%rbx), %rdx
	xorl	%ecx, %ecx
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %r8
	movq	%r15, %r9
	callq	baskingspot_fastpq_dsa_hint65_avx512y@PLT
	vmovq	50360(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 50360(%rbx)
	movl	$1600, %ecx                     # imm = 0x640
.LBB62_22:                              #   in Loop: Header=BB62_3 Depth=1
	leaq	47648(%rbx), %rdi
	leaq	32256(%rbx), %rsi
	leaq	46528(%rbx), %rdx
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %r8
	movq	%r15, %r9
	callq	baskingspot_fastpq_dsa_hint65_avx512y@PLT
	vmovq	50360(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 50360(%rbx)
	testq	%r13, %r13
	je	.LBB62_24
# %bb.23:                               #   in Loop: Header=BB62_3 Depth=1
	leaq	37376(%rbx), %r15
	movq	%r15, %rdi
	vmovq	104(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	leaq	47680(%rbx), %rdi
	leaq	33280(%rbx), %rsi
	leaq	46656(%rbx), %rdx
	xorl	%ecx, %ecx
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %r8
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r9
	callq	baskingspot_fastpq_dsa_hint65_avx512y@PLT
	vmovq	50360(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 50360(%rbx)
	movq	%r15, %rdi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r15
	vmovq	96(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	xorl	%ecx, %ecx
	jmp	.LBB62_25
.LBB62_24:                              #   in Loop: Header=BB62_3 Depth=1
	movl	$3200, %ecx                     # imm = 0xC80
	leaq	47680(%rbx), %rdi
	leaq	33280(%rbx), %rsi
	leaq	46656(%rbx), %rdx
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %r8
	movq	%r15, %r9
	callq	baskingspot_fastpq_dsa_hint65_avx512y@PLT
	vmovq	50360(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 50360(%rbx)
	movl	$4800, %ecx                     # imm = 0x12C0
.LBB62_25:                              #   in Loop: Header=BB62_3 Depth=1
	leaq	47712(%rbx), %rdi
	leaq	34304(%rbx), %rsi
	leaq	46784(%rbx), %rdx
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %r8
	movq	%r15, %r9
	callq	baskingspot_fastpq_dsa_hint65_avx512y@PLT
	vmovq	50360(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 50360(%rbx)
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %r11
	cmpq	$0, %r11
	je	.LBB62_27
# %bb.26:                               #   in Loop: Header=BB62_3 Depth=1
	leaq	37376(%rbx), %rdi
	movq	%rdi, 64(%rsp)                  # 8-byte Spill
	vmovq	88(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r13
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	leaq	47744(%rbx), %rdi
	leaq	35328(%rbx), %rsi
	leaq	46912(%rbx), %rdx
	xorl	%ecx, %ecx
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %r15
	movq	%r15, %r8
	movq	%r13, %r9
	callq	baskingspot_fastpq_dsa_hint65_avx512y@PLT
	vmovq	50360(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 50360(%rbx)
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	vmovq	80(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	xorl	%ecx, %ecx
	jmp	.LBB62_28
.LBB62_27:                              #   in Loop: Header=BB62_3 Depth=1
	movl	$6400, %ecx                     # imm = 0x1900
	leaq	47744(%rbx), %rdi
	leaq	35328(%rbx), %rsi
	leaq	46912(%rbx), %rdx
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %r15
	movq	%r15, %r8
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r13
	movq	%r13, %r9
	callq	baskingspot_fastpq_dsa_hint65_avx512y@PLT
	vmovq	50360(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%rax, %r11
	movq	%r11, 50360(%rbx)
	movl	$8000, %ecx                     # imm = 0x1F40
.LBB62_28:                              #   in Loop: Header=BB62_3 Depth=1
	leaq	47776(%rbx), %rdi
	leaq	36352(%rbx), %rsi
	leaq	47040(%rbx), %rdx
	movq	%r15, %r8
	movq	%r13, %r9
	callq	baskingspot_fastpq_dsa_hint65_avx512y@PLT
	vmovq	50360(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rax
	movq	%rax, 50360(%rbx)
	cmpq	$56, %rax
	jb	.LBB62_32
	.p2align	4
.LBB62_29:                              #   in Loop: Header=BB62_3 Depth=1
	vmovq	50344(%rbx), %xmm15
	vmovq	%xmm15, %rax
	vmovdqa	.LCPI62_2(%rip), %xmm0          # xmm0 = [5,18446744073709551611]
	vpaddq	50336(%rbx), %xmm0, %xmm0
	vmovdqa	%xmm0, 50336(%rbx)
	vmovq	50352(%rbx), %xmm15
	vmovq	%xmm15, %r13
	addq	$-5, %r13
	movq	%r13, 50352(%rbx)
	cmpq	$5, %rax
	vmovq	184(%rsp), %xmm15
	vmovq	%xmm15, %r15
	je	.LBB62_31
# %bb.30:                               #   in Loop: Header=BB62_3 Depth=1
	leaq	-40(,%rax,8), %rdx
	leaq	50184(%rbx), %rdi
	leaq	50224(%rbx), %rsi
	callq	baskingspot_fastpq_memmove@PLT
	jmp	.LBB62_31
.LBB62_1:
	movl	$0, 60(%rsp)                    # 4-byte Folded Spill
.LBB62_33:
	vmovq	50384(%rbx), %xmm15
	vmovq	%xmm15, %r11
	imulq	$3584, %r11, %rsi
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	addq	$25088, %rbx                    # imm = 0x6200
	movl	$25344, %esi                    # imm = 0x6300
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
.LBB62_32:
	.cfi_def_cfa %rbp, 16
	leaq	49920(%rbx), %rax
	vmovups	(%rax), %ymm0
	vmovups	16(%rax), %ymm1
	vmovq	72(%rsp), %xmm15
	vmovq	%xmm15, %r14
	vmovups	%ymm1, 16(%r14)
	vmovups	%ymm0, (%r14)
	leaq	48(%r14), %rdi
	movl	$3200, %edx                     # imm = 0xC80
	leaq	43072(%rbx), %rsi
	vzeroupper
	callq	baskingspot_fastpq_memcpy@PLT
	addq	$3248, %r14                     # imm = 0xCB0
	movl	$6, %edx
	movl	$55, %ecx
	movq	%r14, %rdi
	leaq	47616(%rbx), %rsi
	callq	pack_hints
	movl	$1, 60(%rsp)                    # 4-byte Folded Spill
	jmp	.LBB62_33
.Lfunc_end62:
	.size	finish65, .Lfunc_end62-finish65
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa65_sign_prepared_avx512y # -- Begin function baskingspot_fastpq_mldsa65_sign_prepared_avx512y
	.globl	baskingspot_fastpq_mldsa65_sign_prepared_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa65_sign_prepared_avx512y,@function
baskingspot_fastpq_mldsa65_sign_prepared_avx512y: # @baskingspot_fastpq_mldsa65_sign_prepared_avx512y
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
	subq	$49152, %r11                    # imm = 0xC000
.LBB63_3:                               # =>This Inner Loop Header: Depth=1
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LBB63_3
# %bb.4:
	subq	$1408, %rsp                     # imm = 0x580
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
	callq	baskingspot_fastpq_keccak_one136_avx512y@PLT
	leaq	64(%rsp), %rdi
	movl	$64, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	32(%rbx), %rsi
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%xmm0, 50464(%rsp)
	movq	$0, 50480(%rsp)
	movq	$5, 50496(%rsp)
	movq	$1, 50504(%rsp)
	movq	$1, 50512(%rsp)
	leaq	47488(%rsp), %r13
	movl	$32, %edx
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	47520(%rsp), %rdi
	movl	$32, %edx
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movabsq	$-9223372036854775777, %rax     # imm = 0x800000000000001F
	movq	%rax, 47616(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 50096(%rsp)
	vmovups	%ymm0, 50152(%rsp)
	vmovups	%ymm0, 50128(%rsp)
	movb	$31, 50096(%rsp)
	movb	$-128, 50183(%rsp)
	vmovups	64(%rsp), %ymm0
	vmovups	96(%rsp), %ymm1
	vmovaps	%ymm0, 47552(%rsp)
	vmovaps	%ymm1, 47584(%rsp)
	vmovaps	%ymm0, 46464(%rsp)
	vmovaps	%ymm1, 46496(%rsp)
	leaq	25216(%rsp), %r12
	movl	$1, %esi
	movq	%r12, %rdi
	movq	%r15, %rdx
	movq	%r15, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	128(%rsp), %r15
	movl	$1, %ecx
	movq	%r12, %rdi
	movq	%r15, %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	leaq	47680(%rsp), %rdi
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
	.size	baskingspot_fastpq_mldsa65_sign_prepared_avx512y, .Lfunc_end63-baskingspot_fastpq_mldsa65_sign_prepared_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa65_verify_avx512y # -- Begin function baskingspot_fastpq_mldsa65_verify_avx512y
	.globl	baskingspot_fastpq_mldsa65_verify_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa65_verify_avx512y,@function
baskingspot_fastpq_mldsa65_verify_avx512y: # @baskingspot_fastpq_mldsa65_verify_avx512y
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
	.size	baskingspot_fastpq_mldsa65_verify_avx512y, .Lfunc_end64-baskingspot_fastpq_mldsa65_verify_avx512y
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
	subq	$32768, %r11                    # imm = 0x8000
.LBB65_1:                               # =>This Inner Loop Header: Depth=1
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LBB65_1
# %bb.2:
	subq	$3072, %rsp                     # imm = 0xC00
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%r9, %r14
	movq	%r8, %r13
	movq	%rcx, 32(%rsp)                  # 8-byte Spill
	movq	%rdx, %r12
	movq	%rsi, %rbx
	movq	%rdi, %r15
	leaq	6016(%rsp), %rdi
	callq	read65
	testl	%eax, %eax
	je	.LBB65_3
# %bb.4:
	movq	%r13, 56(%rsp)                  # 8-byte Spill
	movq	%r12, 64(%rsp)                  # 8-byte Spill
	movq	%r14, 72(%rsp)                  # 8-byte Spill
	movq	%rbx, 48(%rsp)                  # 8-byte Spill
	vmovups	1904(%r15), %ymm0
	vmovups	1920(%r15), %ymm1
	vmovups	%ymm1, 304(%rsp)
	vmovaps	%ymm0, 288(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 336(%rsp)
	vmovups	%ymm0, 392(%rsp)
	vmovups	%ymm0, 368(%rsp)
	movb	$31, 336(%rsp)
	movb	$-128, 423(%rsp)
	leaq	verify65.tail(%rip), %rcx
	leaq	512(%rsp), %r12
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%r12, %rdi
	movq	%r15, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r12, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1536(%rsp), %r14
	leaq	zeros(%rip), %r13
	movl	$517, %r8d                      # imm = 0x205
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r14, %rsi
	movq	%r15, %rdx
	movq	%r13, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	20288(%rsp), %rbx
	movl	$3, %ecx
	movl	$1, %r9d
	movq	%rbx, %rdi
	xorl	%esi, %esi
	xorl	%edx, %edx
	movq	%r12, %r8
	callq	entries65
	movl	%eax, 40(%rsp)                  # 4-byte Spill
	leaq	verify65.tail.129(%rip), %rcx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%r12, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	680(%r15), %rdx
	movl	$517, %r8d                      # imm = 0x205
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r14, %rsi
	movq	%r13, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$3, %edx
	movl	$3, %ecx
	movl	$1, %r9d
	movq	%rbx, %rdi
	xorl	%esi, %esi
	movq	%r12, %r8
	callq	entries65
	movl	%eax, 44(%rsp)                  # 4-byte Spill
	leaq	verify65.tail.130(%rip), %rcx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%r12, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1360(%r15), %rdx
	movl	$516, %r8d                      # imm = 0x204
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r14, %rsi
	movq	%r13, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	2208(%rsp), %rsi
	leaq	288(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r13, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$6, %edx
	movl	$3, %ecx
	movl	$1, %r9d
	movq	%rbx, %rdi
	xorl	%esi, %esi
	movq	%r12, %r8
	callq	entries65
	movl	%eax, %ebx
	vmovdqa	2208(%rsp), %ymm0
	vmovdqa	2240(%rsp), %ymm1
	vmovdqa	%ymm0, 448(%rsp)
	vmovdqa	%ymm1, 480(%rsp)
	leaq	verify65.tail.131(%rip), %rcx
	movl	$117440519, %esi                # imm = 0x7000007
	movq	%r12, %rdi
	movq	%r15, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movq	19904(%rsp), %rax
	movq	19912(%rsp), %rcx
	movq	%rax, 536(%rsp)
	movq	%rcx, 568(%rsp)
	movq	19920(%rsp), %rax
	movq	%rax, 600(%rsp)
	movq	19928(%rsp), %rax
	movq	%rax, 632(%rsp)
	movq	19936(%rsp), %rax
	movq	%rax, 664(%rsp)
	movq	19944(%rsp), %rax
	movq	%rax, 696(%rsp)
	movq	19952(%rsp), %rax
	movq	%rax, 728(%rsp)
	movq	19960(%rsp), %rax
	movq	%rax, 760(%rsp)
	movq	19968(%rsp), %rax
	movq	%rax, 792(%rsp)
	movq	19976(%rsp), %rax
	movq	%rax, 824(%rsp)
	movq	19984(%rsp), %rax
	movq	19992(%rsp), %rcx
	movq	%rax, 856(%rsp)
	movq	%rcx, 888(%rsp)
	movq	20000(%rsp), %rax
	movq	%rax, 920(%rsp)
	movq	20008(%rsp), %rax
	movq	%rax, 952(%rsp)
	movq	20016(%rsp), %rax
	movq	%rax, 984(%rsp)
	movq	20024(%rsp), %rax
	movq	%rax, 1016(%rsp)
	movq	20032(%rsp), %rax
	movq	%rax, 1048(%rsp)
	movq	20040(%rsp), %rax
	movq	%rax, 1080(%rsp)
	movq	20048(%rsp), %rax
	movq	%rax, 1112(%rsp)
	movq	20056(%rsp), %rax
	movq	20064(%rsp), %rcx
	movq	%rax, 1144(%rsp)
	movq	%rcx, 1176(%rsp)
	movq	20072(%rsp), %rax
	movq	%rax, 1208(%rsp)
	movq	20080(%rsp), %rax
	movq	%rax, 1240(%rsp)
	movq	20088(%rsp), %rax
	movq	%rax, 1272(%rsp)
	movq	20096(%rsp), %rax
	movq	%rax, 1304(%rsp)
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r14, %rsi
	movq	%r13, %rdx
	movq	%r13, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	20104(%rsp), %r13
	leaq	4224(%rsp), %rsi
	movl	$49, %r8d
	movq	%r13, %rdi
	movq	%r12, %rdx
	movl	$3, %ecx
	callq	challenge
	testl	%eax, %eax
	movl	$0, %eax
	je	.LBB65_10
# %bb.5:
	movq	16(%rbp), %r12
	leaq	12736(%rsp), %rdx
	leaq	32(%r15), %r14
	leaq	19648(%rsp), %r8
	vpxor	%xmm0, %xmm0, %xmm0
	vmovdqa	%ymm0, 19872(%rsp)
	vmovdqa	%ymm0, 19840(%rsp)
	vmovdqa	%ymm0, 19808(%rsp)
	vmovdqa	%ymm0, 19776(%rsp)
	vmovdqa	%ymm0, 19744(%rsp)
	vmovdqa	%ymm0, 19712(%rsp)
	vmovdqa	%ymm0, 19680(%rsp)
	vmovdqa	%ymm0, 19648(%rsp)
	movl	$7045, %eax                     # imm = 0x1B85
	.p2align	4
.LBB65_6:                               # =>This Inner Loop Header: Depth=1
	movzwl	6014(%rsp,%rax,2), %ecx
	cmpl	$257, %ecx                      # imm = 0x101
	movl	$0, %esi
	adcb	$-1, %sil
	orb	$1, %sil
	negl	%ecx
	movzbl	%cl, %ecx
	movb	%sil, 19648(%rsp,%rcx)
	cmpq	$7093, %rax                     # imm = 0x1BB5
	je	.LBB65_8
# %bb.7:                                #   in Loop: Header=BB65_6 Depth=1
	movzwl	6016(%rsp,%rax,2), %ecx
	cmpl	$257, %ecx                      # imm = 0x101
	movl	$0, %esi
	adcb	$-1, %sil
	orb	$1, %sil
	negl	%ecx
	movzbl	%cl, %ecx
	movb	%sil, 19648(%rsp,%rcx)
	addq	$2, %rax
	jmp	.LBB65_6
.LBB65_8:
	leaq	11136(%rsp), %rdi
	leaq	14336(%rsp), %rcx
	movq	%r13, %rsi
	vzeroupper
	callq	baskingspot_fastpq_dsa_verify_c65_avx512y@PLT
	leaq	6016(%rsp), %rdi
	leaq	20288(%rsp), %rdx
	xorl	%esi, %esi
	movq	%r14, %rcx
	callq	row_of_w165
	movq	32(%rsp), %rax                  # 8-byte Reload
	movq	%rax, (%rsp)
	leaq	80(%rsp), %rdi
	leaq	448(%rsp), %rsi
	xorl	%edx, %edx
	movq	56(%rsp), %rcx                  # 8-byte Reload
	movq	72(%rsp), %r8                   # 8-byte Reload
	movq	64(%rsp), %r9                   # 8-byte Reload
	callq	message_state
	movq	80(%rsp), %rax
	movq	88(%rsp), %rcx
	movq	%rax, 536(%rsp)
	movq	%rcx, 568(%rsp)
	movq	96(%rsp), %rax
	movq	%rax, 600(%rsp)
	movq	104(%rsp), %rax
	movq	%rax, 632(%rsp)
	movq	112(%rsp), %rax
	movq	%rax, 664(%rsp)
	movq	120(%rsp), %rax
	movq	%rax, 696(%rsp)
	movq	128(%rsp), %rax
	movq	%rax, 728(%rsp)
	movq	136(%rsp), %rax
	movq	%rax, 760(%rsp)
	movq	144(%rsp), %rax
	movq	%rax, 792(%rsp)
	movq	152(%rsp), %rax
	movq	%rax, 824(%rsp)
	movq	160(%rsp), %rax
	movq	168(%rsp), %rcx
	movq	%rax, 856(%rsp)
	movq	%rcx, 888(%rsp)
	movq	176(%rsp), %rax
	movq	%rax, 920(%rsp)
	movq	184(%rsp), %rax
	movq	%rax, 952(%rsp)
	movq	192(%rsp), %rax
	movq	%rax, 984(%rsp)
	movq	200(%rsp), %rax
	movq	%rax, 1016(%rsp)
	movq	208(%rsp), %rax
	movq	%rax, 1048(%rsp)
	movq	216(%rsp), %rax
	movq	%rax, 1080(%rsp)
	movq	224(%rsp), %rax
	movq	%rax, 1112(%rsp)
	movq	232(%rsp), %rax
	movq	240(%rsp), %rcx
	movq	%rax, 1144(%rsp)
	movq	%rcx, 1176(%rsp)
	movq	248(%rsp), %rax
	movq	%rax, 1208(%rsp)
	movq	256(%rsp), %rax
	movq	%rax, 1240(%rsp)
	movq	264(%rsp), %rax
	movq	%rax, 1272(%rsp)
	movq	272(%rsp), %rax
	movq	%rax, 1304(%rsp)
	movl	44(%rsp), %r14d                 # 4-byte Reload
	andl	40(%rsp), %r14d                 # 4-byte Folded Reload
	andl	%ebx, %r14d
	leaq	1704(%rsp), %rsi
	leaq	zeros(%rip), %r13
	leaq	512(%rsp), %rbx
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rdx
	movq	%r13, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	testq	%r12, %r12
	leaq	4392(%rsp), %rax
	cmovneq	%r12, %rax
	vmovdqu	(%rax), %ymm0
	vmovdqu	32(%rax), %ymm1
	vmovdqa	%ymm1, 18464(%rsp)
	vmovdqa	%ymm0, 18432(%rsp)
	leaq	1872(%rsp), %rsi
	movl	$771, %r8d                      # imm = 0x303
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rdx
	movq	%r13, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$9, %edx
	movl	$3, %ecx
	leaq	20288(%rsp), %rdi
	xorl	%esi, %esi
	movq	%rbx, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, %r13d
	andl	%r14d, %r13d
	leaq	25472(%rsp), %rdx
	movl	$1, %esi
	leaq	6016(%rsp), %r14
	movq	%r14, %rdi
	leaq	32(%r15), %r12
	movq	%r12, %rcx
	callq	row_of_w165
	leaq	verify65.tail.134(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1536(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$12, %edx
	movl	$4, %ecx
	leaq	20288(%rsp), %rdi
	xorl	%esi, %esi
	movq	%rbx, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, 32(%rsp)                  # 4-byte Spill
	leaq	30656(%rsp), %rdx
	movl	$2, %esi
	movq	%r14, %rdi
	movq	%r12, %rcx
	movq	%r12, %r14
	callq	row_of_w165
	leaq	verify65.tail.135(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1536(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$16, %edx
	movl	$4, %ecx
	leaq	20288(%rsp), %r12
	movq	%r12, %rdi
	xorl	%esi, %esi
	movq	%rbx, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movq	%r14, %rcx
	movl	%eax, %r14d
	andl	32(%rsp), %r14d                 # 4-byte Folded Reload
	andl	%r13d, %r14d
	movl	$3, %esi
	leaq	6016(%rsp), %rdi
	movq	%r12, %rdx
	callq	row_of_w165
	leaq	verify65.tail.136(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1536(%rsp), %r13
	movq	%r13, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$20, %edx
	movl	$4, %ecx
	movq	%r12, %rdi
	xorl	%esi, %esi
	movq	%rbx, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, %r12d
	leaq	verify65.tail.137(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$24, %edx
	movl	$4, %ecx
	leaq	20288(%rsp), %rdi
	xorl	%esi, %esi
	movq	%rbx, %r8
	xorl	%r9d, %r9d
	callq	entries65
	movl	%eax, %r13d
	andl	%r12d, %r13d
	andl	%r14d, %r13d
	movl	$4, %esi
	leaq	6016(%rsp), %rdi
	leaq	25472(%rsp), %rdx
	leaq	32(%r15), %r12
	movq	%r12, %rcx
	callq	row_of_w165
	leaq	verify65.tail.138(%rip), %rcx
	movl	$100663302, %esi                # imm = 0x6000006
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%rbx, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$517, %r8d                      # imm = 0x205
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1536(%rsp), %r15
	movq	%r15, %rsi
	leaq	18432(%rsp), %rdx
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$28, %edx
	movl	$2, %ecx
	movl	$1, %r9d
	leaq	20288(%rsp), %rdi
	xorl	%esi, %esi
	movq	%rbx, %r8
	callq	entries65
	movl	%eax, %r14d
	movl	$5, %esi
	leaq	6016(%rsp), %rdi
	leaq	30656(%rsp), %rdx
	movq	%r12, %rcx
	callq	row_of_w165
	leaq	19112(%rsp), %rdx
	movl	$2, %ecx
	movq	%rbx, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	xorl	%eax, %eax
	testl	%r14d, %r13d
	je	.LBB65_10
# %bb.9:
	vmovdqa	1536(%rsp), %ymm0
	vmovdqa	1568(%rsp), %xmm1
	movq	48(%rsp), %rax                  # 8-byte Reload
	vmovdqu	32(%rax), %xmm2
	vpxor	(%rax), %ymm0, %ymm0
	vpxor	%ymm2, %ymm1, %ymm1
	vpor	%ymm1, %ymm0, %ymm0
	xorl	%eax, %eax
	vptest	%ymm0, %ymm0
	sete	%al
	jmp	.LBB65_10
.LBB65_3:
	xorl	%eax, %eax
.LBB65_10:
                                        # kill: def $eax killed $eax killed $rax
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
	.hidden	baskingspot_fastpq_mldsa65_verify_mu_avx512y # -- Begin function baskingspot_fastpq_mldsa65_verify_mu_avx512y
	.globl	baskingspot_fastpq_mldsa65_verify_mu_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa65_verify_mu_avx512y,@function
baskingspot_fastpq_mldsa65_verify_mu_avx512y: # @baskingspot_fastpq_mldsa65_verify_mu_avx512y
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
	.size	baskingspot_fastpq_mldsa65_verify_mu_avx512y, .Lfunc_end66-baskingspot_fastpq_mldsa65_verify_mu_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa65_verify_prepared_avx512y # -- Begin function baskingspot_fastpq_mldsa65_verify_prepared_avx512y
	.globl	baskingspot_fastpq_mldsa65_verify_prepared_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa65_verify_prepared_avx512y,@function
baskingspot_fastpq_mldsa65_verify_prepared_avx512y: # @baskingspot_fastpq_mldsa65_verify_prepared_avx512y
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
	.size	baskingspot_fastpq_mldsa65_verify_prepared_avx512y, .Lfunc_end67-baskingspot_fastpq_mldsa65_verify_prepared_avx512y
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
	subq	$3776, %rsp                     # imm = 0xEC0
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
	leaq	5760(%rsp), %rdi
	movq	%rsi, 40(%rsp)                  # 8-byte Spill
	callq	read65
	testl	%eax, %eax
	je	.LBB68_1
# %bb.2:
	movq	19648(%rsp), %rax
	movq	19656(%rsp), %rcx
	movq	%rax, 256(%rsp)
	movq	%rcx, 288(%rsp)
	movq	19664(%rsp), %rax
	movq	%rax, 320(%rsp)
	movq	19672(%rsp), %rax
	movq	%rax, 352(%rsp)
	movq	19680(%rsp), %rax
	movq	%rax, 384(%rsp)
	movq	19688(%rsp), %rax
	movq	%rax, 416(%rsp)
	movq	19696(%rsp), %rax
	movq	%rax, 448(%rsp)
	movq	19704(%rsp), %rax
	movq	%rax, 480(%rsp)
	movq	19712(%rsp), %rax
	movq	%rax, 512(%rsp)
	movq	19720(%rsp), %rax
	movq	%rax, 544(%rsp)
	movq	19728(%rsp), %rax
	movq	19736(%rsp), %rcx
	movq	%rax, 576(%rsp)
	movq	%rcx, 608(%rsp)
	movq	19744(%rsp), %rax
	movq	%rax, 640(%rsp)
	movq	19752(%rsp), %rax
	movq	%rax, 672(%rsp)
	movq	19760(%rsp), %rax
	movq	%rax, 704(%rsp)
	movq	19768(%rsp), %rax
	movq	%rax, 736(%rsp)
	movq	19776(%rsp), %rax
	movq	%rax, 768(%rsp)
	movq	19784(%rsp), %rax
	movq	%rax, 800(%rsp)
	movq	19792(%rsp), %rax
	movq	%rax, 832(%rsp)
	movq	19800(%rsp), %rax
	movq	19808(%rsp), %rcx
	movq	%rax, 864(%rsp)
	movq	%rcx, 896(%rsp)
	movq	19816(%rsp), %rax
	movq	%rax, 928(%rsp)
	movq	19824(%rsp), %rax
	movq	%rax, 960(%rsp)
	movq	19832(%rsp), %rax
	movq	%rax, 992(%rsp)
	movq	19840(%rsp), %rax
	movq	%rax, 1024(%rsp)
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
	movq	%rcx, 296(%rsp)
	movq	64(%rsp), %rax
	movq	%rax, 328(%rsp)
	movq	72(%rsp), %rax
	movq	%rax, 360(%rsp)
	movq	80(%rsp), %rax
	movq	%rax, 392(%rsp)
	movq	88(%rsp), %rax
	movq	%rax, 424(%rsp)
	movq	96(%rsp), %rax
	movq	%rax, 456(%rsp)
	movq	104(%rsp), %rax
	movq	%rax, 488(%rsp)
	movq	112(%rsp), %rax
	movq	%rax, 520(%rsp)
	movq	120(%rsp), %rax
	movq	%rax, 552(%rsp)
	movq	128(%rsp), %rax
	movq	136(%rsp), %rcx
	movq	%rax, 584(%rsp)
	movq	%rcx, 616(%rsp)
	movq	144(%rsp), %rax
	movq	%rax, 648(%rsp)
	movq	152(%rsp), %rax
	movq	%rax, 680(%rsp)
	movq	160(%rsp), %rax
	movq	%rax, 712(%rsp)
	movq	168(%rsp), %rax
	movq	%rax, 744(%rsp)
	movq	176(%rsp), %rax
	movq	%rax, 776(%rsp)
	movq	184(%rsp), %rax
	movq	%rax, 808(%rsp)
	movq	192(%rsp), %rax
	movq	%rax, 840(%rsp)
	movq	200(%rsp), %rax
	movq	208(%rsp), %rcx
	movq	%rax, 872(%rsp)
	movq	%rcx, 904(%rsp)
	movq	216(%rsp), %rax
	movq	%rax, 936(%rsp)
	movq	224(%rsp), %rax
	movq	%rax, 968(%rsp)
	movq	232(%rsp), %rax
	movq	%rax, 1000(%rsp)
	movq	240(%rsp), %rax
	movq	%rax, 1032(%rsp)
	leaq	1280(%rsp), %r15
	leaq	zeros(%rip), %rcx
	leaq	256(%rsp), %rbx
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r15, %rsi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	19848(%rsp), %r13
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
	leaq	19392(%rsp), %r8
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 19616(%rsp)
	vmovaps	%ymm0, 19584(%rsp)
	vmovaps	%ymm0, 19552(%rsp)
	vmovaps	%ymm0, 19520(%rsp)
	vmovaps	%ymm0, 19488(%rsp)
	vmovaps	%ymm0, 19456(%rsp)
	vmovaps	%ymm0, 19424(%rsp)
	vmovaps	%ymm0, 19392(%rsp)
	movl	$7045, %eax                     # imm = 0x1B85
	.p2align	4
.LBB68_4:                               # =>This Inner Loop Header: Depth=1
	movzwl	5758(%rsp,%rax,2), %ecx
	cmpl	$257, %ecx                      # imm = 0x101
	movl	$0, %esi
	adcb	$-1, %sil
	orb	$1, %sil
	negl	%ecx
	movzbl	%cl, %ecx
	movb	%sil, 19392(%rsp,%rcx)
	cmpq	$7093, %rax                     # imm = 0x1BB5
	je	.LBB68_6
# %bb.5:                                #   in Loop: Header=BB68_4 Depth=1
	movzwl	5760(%rsp,%rax,2), %ecx
	cmpl	$257, %ecx                      # imm = 0x101
	movl	$0, %esi
	adcb	$-1, %sil
	orb	$1, %sil
	negl	%ecx
	movzbl	%cl, %ecx
	movb	%sil, 19392(%rsp,%rcx)
	addq	$2, %rax
	jmp	.LBB68_4
.LBB68_6:
	leaq	10880(%rsp), %rdi
	leaq	14080(%rsp), %rcx
	movq	%r13, %rsi
	vzeroupper
	callq	baskingspot_fastpq_dsa_verify_c65_avx512y@PLT
	leaq	18176(%rsp), %r13
	testq	%rbx, %rbx
	leaq	2176(%rsp), %rax
	cmovneq	%rbx, %rax
	vmovups	(%rax), %ymm0
	vmovups	32(%rax), %ymm1
	vmovaps	%ymm1, 18208(%rsp)
	vmovaps	%ymm0, 18176(%rsp)
	leaq	5760(%rsp), %rbx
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
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$7, %ecx
	movq	%rbx, %rdi
	movq	%r15, %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	vmovdqa	1280(%rsp), %ymm0
	vmovdqa	1312(%rsp), %xmm1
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
	.hidden	baskingspot_fastpq_mldsa65_verify_prepared_mu_avx512y # -- Begin function baskingspot_fastpq_mldsa65_verify_prepared_mu_avx512y
	.globl	baskingspot_fastpq_mldsa65_verify_prepared_mu_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa65_verify_prepared_mu_avx512y,@function
baskingspot_fastpq_mldsa65_verify_prepared_mu_avx512y: # @baskingspot_fastpq_mldsa65_verify_prepared_mu_avx512y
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
	.size	baskingspot_fastpq_mldsa65_verify_prepared_mu_avx512y, .Lfunc_end69-baskingspot_fastpq_mldsa65_verify_prepared_mu_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa65_prepare_pk_avx512y # -- Begin function baskingspot_fastpq_mldsa65_prepare_pk_avx512y
	.globl	baskingspot_fastpq_mldsa65_prepare_pk_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa65_prepare_pk_avx512y,@function
baskingspot_fastpq_mldsa65_prepare_pk_avx512y: # @baskingspot_fastpq_mldsa65_prepare_pk_avx512y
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
	callq	baskingspot_fastpq_keccak_one136_avx512y@PLT
	leaq	1632(%rbx), %r15
	movl	$2, %edx
	movq	%r12, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_keccak_one136_avx512y@PLT
	leaq	32(%rsp), %rsi
	movl	$1, %edx
	movq	%r12, %rdi
	callq	baskingspot_fastpq_keccak_one136_avx512y@PLT
	leaq	64(%r14), %rdi
	movl	$64, %edx
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	31232(%r14), %rdi
	leaq	32(%rbx), %rsi
	leaq	448(%rsp), %r12
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512y@PLT
	leaq	32832(%r14), %rdi
	leaq	352(%rbx), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512y@PLT
	leaq	34432(%r14), %rdi
	leaq	672(%rbx), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512y@PLT
	leaq	36032(%r14), %rdi
	leaq	992(%rbx), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512y@PLT
	leaq	37632(%r14), %rdi
	leaq	1312(%rbx), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512y@PLT
	leaq	39232(%r14), %rdi
	movq	%r15, %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512y@PLT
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
	.size	baskingspot_fastpq_mldsa65_prepare_pk_avx512y, .Lfunc_end70-baskingspot_fastpq_mldsa65_prepare_pk_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa87_keygen_avx512y # -- Begin function baskingspot_fastpq_mldsa87_keygen_avx512y
	.globl	baskingspot_fastpq_mldsa87_keygen_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa87_keygen_avx512y,@function
baskingspot_fastpq_mldsa87_keygen_avx512y: # @baskingspot_fastpq_mldsa87_keygen_avx512y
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
	.size	baskingspot_fastpq_mldsa87_keygen_avx512y, .Lfunc_end71-baskingspot_fastpq_mldsa87_keygen_avx512y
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
	subq	$3776, %rsp                     # imm = 0xEC0
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, 40(%rsp)                  # 8-byte Spill
	movq	%rdi, %r15
	movq	%rdi, 48(%rsp)                  # 8-byte Spill
	leaq	7232(%rcx), %rdi
	leaq	50624(%rcx), %rax
	movl	%r8d, 28(%rsp)                  # 4-byte Spill
	testl	%r8d, %r8d
	cmoveq	%rdi, %rax
	movq	%rdi, 64(%rsp)                  # 8-byte Spill
	movq	%rax, 104(%rsp)                 # 8-byte Spill
	leaq	43392(%rcx), %rax
	testl	%r8d, %r8d
	cmoveq	%rcx, %rax
	movq	%rax, 96(%rsp)                  # 8-byte Spill
	leaq	14464(%rcx), %rsi
	movq	%rsi, 72(%rsp)                  # 8-byte Spill
	leaq	36160(%rcx), %rax
	testl	%r8d, %r8d
	cmoveq	%rsi, %rax
	movq	%rax, 88(%rsp)                  # 8-byte Spill
	leaq	28928(%rcx), %rax
	testl	%r8d, %r8d
	cmoveq	%rdi, %rax
	movq	%rax, 56(%rsp)                  # 8-byte Spill
	leaq	21696(%rcx), %rax
	movq	%rcx, 32(%rsp)                  # 8-byte Spill
	testl	%r8d, %r8d
	cmoveq	%rcx, %rax
	movq	%rax, 80(%rsp)                  # 8-byte Spill
	leaq	generate87.tail(%rip), %rcx
	leaq	1280(%rsp), %r13
	leaq	zeros(%rip), %rbx
	leaq	19904(%rsp), %r12
	leaq	256(%rsp), %r14
	movl	$65537, %esi                    # imm = 0x10001
	movq	%r14, %rdi
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$1, %r8d
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rcx
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_keccak_run1_avx512y@PLT
	movl	$128, %edx
	movq	%r12, %rdi
	movq	%r12, %rbx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovaps	19904(%rsp), %ymm0
	vmovups	%ymm0, (%r15)
	vmovaps	19904(%rsp), %ymm0
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovups	%ymm0, (%rax)
	leaq	20000(%rsp), %rsi
	leaq	generate87.tail.140(%rip), %r15
	leaq	32(%rax), %rdi
	movl	$32, %edx
	vzeroupper
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r12, %rdx
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r13, %rsi
	movq	%r13, %r15
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$4, %ecx
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %r13
	movq	%r13, %rdi
	vmovd	28(%rsp), %xmm15
	vmovd	%xmm15, %r12d
	movl	%r12d, %esi
	xorl	%edx, %edx
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 24(%rsp)                  # 4-byte Spill
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%rbx, %rdx
	leaq	generate87.tail.141(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r15, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$4, %edx
	movl	$4, %ecx
	movq	%r13, %rdi
	movl	%r12d, %esi
	movl	%r12d, %r13d
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %r15d
	vmovd	24(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %r15d
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%rbx, %rdx
	leaq	generate87.tail.142(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1280(%rsp), %rbx
	movq	%rbx, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$8, %edx
	movl	$4, %ecx
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %r12
	movq	%r12, %rdi
	movl	%r13d, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 24(%rsp)                  # 4-byte Spill
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	leaq	19904(%rsp), %rdx
	leaq	generate87.tail.143(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%rbx, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$12, %edx
	movl	$4, %ecx
	movq	%r12, %rdi
	movl	%r13d, %ebx
	movl	%r13d, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %r13d
	vmovd	24(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %r13d
	andl	%r15d, %r13d
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	leaq	19904(%rsp), %rdx
	leaq	generate87.tail.144(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1280(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	movq	%rcx, %r15
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$16, %edx
	movl	$4, %ecx
	movq	%r12, %rdi
	movl	%ebx, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 24(%rsp)                  # 4-byte Spill
	movl	$983055, %esi                   # imm = 0xF000F
	movq	%r14, %rdi
	leaq	19936(%rsp), %rdx
	leaq	generate87.tail.145(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	movl	$770, %r8d                      # imm = 0x302
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r14, %r12
	leaq	1280(%rsp), %rbx
	movq	%rbx, %rsi
	movq	%r15, %rcx
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	1448(%rsp), %rax
	movq	%rax, (%rsp)
	leaq	2344(%rsp), %r15
	leaq	5760(%rsp), %rdi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r14
	movq	%r14, %rsi
	xorl	%edx, %edx
	movq	%r12, %rcx
	xorl	%r8d, %r8d
	movq	%rbx, %r9
	callq	small87
	movl	%eax, %r12d
	vmovd	24(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %r12d
	movq	%r15, (%rsp)
	movl	$1, %edx
	leaq	5760(%rsp), %rdi
	movq	%r14, %rsi
	leaq	256(%rsp), %rbx
	movq	%rbx, %rcx
	movl	$1, %r8d
	leaq	2176(%rsp), %r9
	callq	small87
	movl	%eax, %r15d
	andl	%r12d, %r15d
	andl	%r13d, %r15d
	leaq	3240(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$2, %edx
	leaq	5760(%rsp), %r13
	movq	%r13, %rdi
	movq	%r14, %r12
	movq	%r14, %rsi
	movq	%rbx, %rcx
	movq	%rbx, %r14
	movl	$2, %r8d
	leaq	3072(%rsp), %r9
	callq	small87
	movl	%eax, %ebx
	leaq	4136(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$3, %edx
	movq	%r13, %rdi
	movq	%r12, %rsi
	movq	%r14, %rcx
	movl	$3, %r8d
	leaq	3968(%rsp), %r9
	callq	small87
	movl	%eax, %r13d
	andl	%ebx, %r13d
	movl	$983055, %esi                   # imm = 0xF000F
	movq	%r14, %rdi
	leaq	19936(%rsp), %rdx
	leaq	generate87.tail.146(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	movl	$770, %r8d                      # imm = 0x302
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1280(%rsp), %rbx
	movq	%rbx, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	1448(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$4, %edx
	leaq	5760(%rsp), %r14
	movq	%r14, %rdi
	movq	%r12, %rsi
	leaq	256(%rsp), %rcx
	xorl	%r8d, %r8d
	movq	%rbx, %r9
	callq	small87
	movl	%eax, %ebx
	andl	%r13d, %ebx
	leaq	2344(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$5, %edx
	movq	%r14, %rdi
	movq	%r12, %rsi
	leaq	256(%rsp), %rcx
	movl	$1, %r8d
	leaq	2176(%rsp), %r9
	callq	small87
	andl	%ebx, %eax
	andl	%r15d, %eax
	movl	%eax, 24(%rsp)                  # 4-byte Spill
	leaq	3240(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$6, %edx
	movq	%r14, %rdi
	movq	%r12, %r13
	movq	%r12, %rsi
	leaq	256(%rsp), %rbx
	movq	%rbx, %rcx
	movl	$2, %r8d
	leaq	3072(%rsp), %r9
	callq	small87
	movl	%eax, %r12d
	leaq	4136(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$7, %edx
	movq	%r14, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rcx
	movl	$3, %r8d
	leaq	3968(%rsp), %r9
	callq	small87
	movl	%eax, %r15d
	andl	%r12d, %r15d
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %rax
	leaq	32(%rax), %rdi
	leaq	1568(%r13), %rsi
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %r12
	movq	%r12, %rdx
	movq	%r14, %rcx
	leaq	12928(%rsp), %r8
	leaq	15808(%rsp), %r9
	callq	baskingspot_fastpq_dsa_key_row87_avx512y@PLT
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%rbx, %rdi
	leaq	19904(%rsp), %rdx
	leaq	generate87.tail.147(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1280(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$20, %edx
	movl	$4, %ecx
	movq	%r12, %rdi
	movq	%r12, %r14
	vmovd	28(%rsp), %xmm15
	vmovd	%xmm15, %r13d
	movl	%r13d, %esi
	movq	%rbx, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %r12d
	andl	%r15d, %r12d
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%rbx, %rdi
	leaq	19904(%rsp), %rdx
	leaq	generate87.tail.148(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%rbx, %rdi
	leaq	1280(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$24, %edx
	movl	$4, %ecx
	movq	%r14, %rdi
	movl	%r13d, %esi
	movq	%rbx, %r15
	movq	%rbx, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %ebx
	andl	%r12d, %ebx
	movl	$983055, %esi                   # imm = 0xF000F
	movq	%r15, %rdi
	leaq	19936(%rsp), %rdx
	leaq	generate87.tail.149(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	movl	$770, %r8d                      # imm = 0x302
	movl	$168, %r9d
	movq	%r15, %rdi
	leaq	1280(%rsp), %r14
	movq	%r14, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	1448(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$8, %edx
	leaq	5760(%rsp), %r13
	movq	%r13, %rdi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r12
	movq	%r12, %rsi
	movq	%r15, %rcx
	xorl	%r8d, %r8d
	movq	%r14, %r9
	callq	small87
	andl	%ebx, %eax
	vmovd	24(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %eax
	movl	%eax, 24(%rsp)                  # 4-byte Spill
	leaq	2344(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$9, %edx
	movq	%r13, %rdi
	movq	%r12, %rsi
	movq	%r12, %rbx
	movq	%r15, %r14
	movq	%r15, %rcx
	movl	$1, %r8d
	leaq	2176(%rsp), %r9
	callq	small87
	movl	%eax, %r15d
	leaq	3240(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$10, %edx
	movq	%r13, %rdi
	movq	%r12, %rsi
	movq	%r14, %rcx
	movl	$2, %r8d
	leaq	3072(%rsp), %r9
	callq	small87
	movl	%eax, %r12d
	andl	%r15d, %r12d
	leaq	4136(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$11, %edx
	movq	%r13, %rdi
	movq	%r13, %r15
	movq	%rbx, %rsi
	movq	%r14, %rcx
	movl	$3, %r8d
	leaq	3968(%rsp), %r9
	callq	small87
	movl	%eax, %r13d
	andl	%r12d, %r13d
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %r12
	leaq	352(%r12), %rdi
	leaq	1984(%rbx), %rsi
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r15, %rcx
	movq	%r15, %r14
	leaq	13248(%rsp), %r8
	leaq	15808(%rsp), %r15
	movq	%r15, %r9
	callq	baskingspot_fastpq_dsa_key_row87_avx512y@PLT
	leaq	672(%r12), %rdi
	leaq	2400(%rbx), %rsi
	vmovq	72(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r14, %rcx
	leaq	13568(%rsp), %r8
	movq	%r15, %r9
	callq	baskingspot_fastpq_dsa_key_row87_avx512y@PLT
	leaq	992(%r12), %rdi
	leaq	2816(%rbx), %rsi
	leaq	13888(%rsp), %r8
	leaq	generate87.tail.150(%rip), %rbx
	vmovq	80(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r14, %rcx
	movq	%r15, %r9
	callq	baskingspot_fastpq_dsa_key_row87_avx512y@PLT
	movl	$251658255, %esi                # imm = 0xF00000F
	leaq	256(%rsp), %r14
	movq	%r14, %rdi
	leaq	19904(%rsp), %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1280(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$28, %edx
	movl	$4, %ecx
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %r15
	movq	%r15, %rdi
	vmovd	28(%rsp), %xmm15
	vmovd	%xmm15, %r12d
	movl	%r12d, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %ebx
	andl	%r13d, %ebx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	leaq	19904(%rsp), %rdx
	leaq	generate87.tail.151(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1280(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$32, %edx
	movl	$4, %ecx
	movq	%r15, %rdi
	movl	%r12d, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %r13d
	andl	%ebx, %r13d
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %rax
	leaq	1312(%rax), %rdi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %rax
	leaq	3232(%rax), %rsi
	leaq	14208(%rsp), %r8
	leaq	generate87.tail.152(%rip), %rbx
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	leaq	5760(%rsp), %rcx
	leaq	15808(%rsp), %r9
	callq	baskingspot_fastpq_dsa_key_row87_avx512y@PLT
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	leaq	19904(%rsp), %r15
	movq	%r15, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1280(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$36, %edx
	movl	$4, %ecx
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %r12
	movq	%r12, %rdi
	vmovd	28(%rsp), %xmm15
	vmovd	%xmm15, %ebx
	movl	%ebx, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	andl	%r13d, %eax
	vmovd	24(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %eax
	movl	%eax, 56(%rsp)                  # 4-byte Spill
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r15, %rdx
	leaq	generate87.tail.153(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1280(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$40, %edx
	movl	$4, %ecx
	movq	%r12, %rdi
	movl	%ebx, %r13d
	movl	%ebx, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %ebx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r15, %rdx
	leaq	generate87.tail.154(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1280(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$44, %edx
	movl	$4, %ecx
	movq	%r12, %rdi
	movl	%r13d, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %r15d
	andl	%ebx, %r15d
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%r14, %rdi
	leaq	19904(%rsp), %rdx
	leaq	generate87.tail.155(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$1, %esi
	movq	%r14, %rdi
	leaq	nothing(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$517, %r8d                      # imm = 0x205
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r14, %rbx
	leaq	1280(%rsp), %rsi
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %r12
	movq	%r12, %rdx
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$48, %edx
	movl	$3, %ecx
	movl	$1, %r9d
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %r14
	movq	%r14, %rdi
	movl	%r13d, %esi
	movq	%rbx, %r8
	callq	entries87
	movl	%eax, %ebx
	andl	%r15d, %ebx
	movl	$234881038, %esi                # imm = 0xE00000E
	leaq	256(%rsp), %rdi
	leaq	19904(%rsp), %rdx
	leaq	generate87.tail.156(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	680(%r12), %rdx
	movq	%r12, %r15
	movl	$517, %r8d                      # imm = 0x205
	movl	$168, %r9d
	leaq	256(%rsp), %r12
	movq	%r12, %rdi
	leaq	1280(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$51, %edx
	movl	$3, %ecx
	movl	$1, %r9d
	movq	%r14, %rdi
	movl	%r13d, %esi
	movq	%r12, %r8
	callq	entries87
	movl	%eax, %r13d
	andl	%ebx, %r13d
	movl	$100663302, %esi                # imm = 0x6000006
	movq	%r12, %rdi
	leaq	19904(%rsp), %rdx
	leaq	generate87.tail.157(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$524296, %esi                   # imm = 0x80008
	movq	%r12, %rdi
	leaq	19936(%rsp), %rdx
	leaq	generate87.tail.158(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	movq	%r15, %r14
	leaq	1360(%r15), %rdx
	movl	$514, %r8d                      # imm = 0x202
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r12, %r15
	leaq	1280(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	4136(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$12, %edx
	leaq	5760(%rsp), %rbx
	movq	%rbx, %rdi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r12
	movq	%r12, %rsi
	movq	%r15, %rcx
	movl	$3, %r8d
	leaq	3968(%rsp), %r9
	callq	small87
	movl	%eax, %r15d
	andl	%r13d, %r15d
	leaq	1632(%r14), %r13
	leaq	3648(%r12), %rsi
	leaq	14528(%rsp), %r8
	movq	%r13, %rdi
	vmovq	88(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%rbx, %rcx
	leaq	15808(%rsp), %r9
	callq	baskingspot_fastpq_dsa_key_row87_avx512y@PLT
	movl	$524296, %esi                   # imm = 0x80008
	leaq	256(%rsp), %r14
	movq	%r14, %rdi
	leaq	19936(%rsp), %rdx
	leaq	generate87.tail.159(%rip), %rcx
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	movl	$514, %r8d                      # imm = 0x202
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1616(%rsp), %rsi
	movq	%r13, %rdx
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	4472(%rsp), %rax
	movq	%rax, (%rsp)
	movl	$13, %edx
	movq	%rbx, %r12
	movq	%rbx, %rdi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	movq	%rbx, %rsi
	movq	%r14, %rcx
	movl	$3, %r8d
	leaq	4304(%rsp), %r9
	callq	small87
	movl	%eax, %r13d
	andl	%r15d, %r13d
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %r14
	leaq	1952(%r14), %rdi
	leaq	4064(%rbx), %rsi
	leaq	14848(%rsp), %r8
	leaq	generate87.tail.160(%rip), %rbx
	leaq	1952(%rsp), %r15
	vmovq	96(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r12, %rcx
	leaq	15808(%rsp), %r9
	callq	baskingspot_fastpq_dsa_key_row87_avx512y@PLT
	movl	$524296, %esi                   # imm = 0x80008
	leaq	256(%rsp), %r12
	movq	%r12, %rdi
	leaq	19936(%rsp), %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	leaq	1904(%r14), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r15, %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$54, %edx
	movl	$2, %ecx
	movl	$1, %r9d
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	vmovd	28(%rsp), %xmm15
	vmovd	%xmm15, %esi
	movq	%r12, %r8
	movq	%r12, %r15
	callq	entries87
	movl	%eax, %ebx
	andl	%r13d, %ebx
	vmovd	56(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %ebx
	leaq	2040(%r14), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r12, %rdi
	leaq	1280(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	3968(%rsp), %r12
	movq	%r12, (%rsp)
	movl	$14, %edx
	leaq	5760(%rsp), %r13
	movq	%r13, %rdi
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r12
	movq	%r12, %rsi
	movq	%r15, %rcx
	movl	$3, %r8d
	leaq	4640(%rsp), %r9
	callq	small87
	movl	%eax, %r15d
	andl	%ebx, %r15d
	movq	%r12, %rbx
	leaq	2272(%r14), %rdi
	leaq	4480(%r12), %rsi
	leaq	15168(%rsp), %r8
	vmovq	104(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r13, %rcx
	leaq	15808(%rsp), %r9
	callq	baskingspot_fastpq_dsa_key_row87_avx512y@PLT
	vmovq	2584(%r14), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 112(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, 120(%rsp)
	vmovups	%ymm0, 216(%rsp)
	vmovups	%ymm0, 152(%rsp)
	vmovups	%ymm0, 184(%rsp)
	movb	$31, 120(%rsp)
	movb	$-128, 247(%rsp)
	addq	$2176, %r14                     # imm = 0x880
	movq	%r14, %r12
	movl	$3, %ecx
	leaq	256(%rsp), %r14
	movq	%r14, %rdi
	leaq	1280(%rsp), %r13
	movq	%r13, %rsi
	movq	%r12, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	leaq	112(%rsp), %rdx
	movl	$1, %ecx
	movq	%r14, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	vmovaps	1280(%rsp), %ymm0
	vmovaps	1312(%rsp), %ymm1
	vmovups	%ymm1, 96(%rbx)
	vmovups	%ymm0, 64(%rbx)
	movl	$384, %esi                      # imm = 0x180
	movq	%r13, %rdi
	vzeroupper
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	2176(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$384, %esi                      # imm = 0x180
	leaq	3072(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$896, %esi                      # imm = 0x380
	leaq	3968(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$1024, %esi                     # imm = 0x400
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$14272, %esi                    # imm = 0x37C0
	leaq	5760(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	testl	%r15d, %r15d
	jne	.LBB72_2
# %bb.1:
	movl	$4896, %edx                     # imm = 0x1320
	movq	%rbx, %rdi
	xorl	%esi, %esi
	callq	baskingspot_fastpq_memset@PLT
	#APP
	#NO_APP
.LBB72_2:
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
.Lfunc_end72:
	.size	generate87, .Lfunc_end72-generate87
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa87_keygen_prepared_avx512y # -- Begin function baskingspot_fastpq_mldsa87_keygen_prepared_avx512y
	.globl	baskingspot_fastpq_mldsa87_keygen_prepared_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa87_keygen_prepared_avx512y,@function
baskingspot_fastpq_mldsa87_keygen_prepared_avx512y: # @baskingspot_fastpq_mldsa87_keygen_prepared_avx512y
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
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	.size	baskingspot_fastpq_mldsa87_keygen_prepared_avx512y, .Lfunc_end73-baskingspot_fastpq_mldsa87_keygen_prepared_avx512y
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
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	leaq	72064(%r14), %rdi
	leaq	1984(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	leaq	73664(%r14), %rdi
	leaq	2400(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	leaq	75264(%r14), %rdi
	leaq	2816(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	leaq	76864(%r14), %rdi
	leaq	3232(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	leaq	78464(%r14), %rdi
	leaq	3648(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	leaq	80064(%r14), %rdi
	leaq	4064(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	leaq	81664(%r14), %rdi
	leaq	4480(%r15), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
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
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	.hidden	baskingspot_fastpq_mldsa87_prepare_sk_avx512y # -- Begin function baskingspot_fastpq_mldsa87_prepare_sk_avx512y
	.globl	baskingspot_fastpq_mldsa87_prepare_sk_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa87_prepare_sk_avx512y,@function
baskingspot_fastpq_mldsa87_prepare_sk_avx512y: # @baskingspot_fastpq_mldsa87_prepare_sk_avx512y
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
	.size	baskingspot_fastpq_mldsa87_prepare_sk_avx512y, .Lfunc_end75-baskingspot_fastpq_mldsa87_prepare_sk_avx512y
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
	subq	$1600, %rsp                     # imm = 0x640
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rsi, %r15
	movq	%rdi, %r13
	leaq	expand87.tail(%rip), %rcx
	leaq	64(%rsp), %r14
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1088(%rsp), %rsi
	leaq	zeros(%rip), %r12
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r12, %rdx
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$4, %ecx
	movq	%r13, %rdi
	movl	$1, %esi
	xorl	%edx, %edx
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %ebx
	leaq	expand87.tail.161(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1088(%rsp), %rsi
	movq	%r12, %rdx
	movq	%r12, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$4, %edx
	movl	$4, %ecx
	movq	%r13, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %r12d
	andl	%ebx, %r12d
	leaq	expand87.tail.162(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1088(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$8, %edx
	movl	$4, %ecx
	movq	%r13, %rdi
	movq	%r13, %rbx
	movq	%r13, 48(%rsp)                  # 8-byte Spill
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %r13d
	leaq	expand87.tail.163(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1088(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$12, %edx
	movl	$4, %ecx
	movq	%rbx, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %ebx
	andl	%r13d, %ebx
	andl	%r12d, %ebx
	leaq	expand87.tail.164(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r15, %rdx
	movq	%r15, %r13
	movq	%r15, 56(%rsp)                  # 8-byte Spill
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1088(%rsp), %rsi
	movq	%rsi, %r12
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$16, %edx
	movl	$4, %ecx
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %r15
	movq	%r15, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 40(%rsp)                  # 4-byte Spill
	leaq	expand87.tail.165(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r12, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$20, %edx
	movl	$4, %ecx
	movq	%r15, %rdi
	movq	%r15, %r12
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %r13d
	vmovd	40(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %r13d
	leaq	expand87.tail.166(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %r15
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1088(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$24, %edx
	movl	$4, %ecx
	movq	%r12, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	andl	%r13d, %eax
	andl	%ebx, %eax
	movl	%eax, 40(%rsp)                  # 4-byte Spill
	leaq	expand87.tail.167(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1088(%rsp), %rbx
	movq	%rbx, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$28, %edx
	movl	$4, %ecx
	movq	%r12, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 44(%rsp)                  # 4-byte Spill
	leaq	expand87.tail.168(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%rbx, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$32, %edx
	movl	$4, %ecx
	movq	%r12, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %ebx
	vmovd	44(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %ebx
	leaq	expand87.tail.169(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1088(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$36, %edx
	movl	$4, %ecx
	movq	%r12, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %r13d
	andl	%ebx, %r13d
	leaq	expand87.tail.170(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1088(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$40, %edx
	movl	$4, %ecx
	movq	%r12, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %ebx
	andl	%r13d, %ebx
	vmovd	40(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %ebx
	leaq	expand87.tail.171(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r15, %r13
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1088(%rsp), %r12
	movq	%r12, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$44, %edx
	movl	$4, %ecx
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %r15
	movq	%r15, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 40(%rsp)                  # 4-byte Spill
	leaq	expand87.tail.172(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	movq	%r12, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$48, %edx
	movl	$4, %ecx
	movq	%r15, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %r12d
	vmovd	40(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	andl	%r11d, %r12d
	leaq	expand87.tail.173(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r14, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r14, %rdi
	leaq	1088(%rsp), %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$52, %edx
	movl	$4, %ecx
	movq	%r15, %rdi
	movl	$1, %esi
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	entries87
	andl	%r12d, %eax
	andl	%ebx, %eax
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
	.hidden	baskingspot_fastpq_mldsa87_sign_avx512y # -- Begin function baskingspot_fastpq_mldsa87_sign_avx512y
	.globl	baskingspot_fastpq_mldsa87_sign_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa87_sign_avx512y,@function
baskingspot_fastpq_mldsa87_sign_avx512y: # @baskingspot_fastpq_mldsa87_sign_avx512y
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
	.size	baskingspot_fastpq_mldsa87_sign_avx512y, .Lfunc_end77-baskingspot_fastpq_mldsa87_sign_avx512y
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
	subq	$135168, %r11                   # imm = 0x21000
.LBB78_1:                               # =>This Inner Loop Header: Depth=1
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LBB78_1
# %bb.2:
	subq	$896, %rsp                      # imm = 0x380
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%r9, 64(%rsp)                   # 8-byte Spill
	movq	%r8, 152(%rsp)                  # 8-byte Spill
	movq	%rcx, 144(%rsp)                 # 8-byte Spill
	movq	%rdx, 160(%rsp)                 # 8-byte Spill
	movq	%rsi, %r15
	movq	%rdi, 168(%rsp)                 # 8-byte Spill
	vmovq	24(%rbp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	52544(%rsp), %rdx
	leaq	65728(%rsp), %rdi
	callq	open87
	movl	%eax, 124(%rsp)                 # 4-byte Spill
	leaq	32(%r15), %rsi
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%xmm0, 65616(%rsp)
	movq	$0, 65632(%rsp)
	movq	$5, 65648(%rsp)
	movq	$1, 65656(%rsp)
	movq	$1, 65664(%rsp)
	leaq	62528(%rsp), %rdi
	movl	$32, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	62560(%rsp), %rdi
	movl	$32, %edx
	movq	%rbx, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movabsq	$-9223372036854775777, %rax     # imm = 0x800000000000001F
	movq	%rax, 62656(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 65216(%rsp)
	vmovaps	%ymm0, 65248(%rsp)
	movq	$0, 65280(%rsp)
	movb	$31, 65216(%rsp)
	movb	$-128, 65287(%rsp)
	leaq	64(%r15), %rax
	movq	%rax, 136(%rsp)                 # 8-byte Spill
	leaq	sign87.tail(%rip), %rcx
	leaq	384(%rsp), %r12
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r12, %rdi
	movq	%r15, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1408(%rsp), %r13
	leaq	zeros(%rip), %rbx
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	78208(%rsp), %r14
	movl	$4, %ecx
	movq	%r14, %rdi
	movl	$1, %esi
	xorl	%edx, %edx
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 120(%rsp)                 # 4-byte Spill
	leaq	sign87.tail.174(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r12, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$4, %edx
	movl	$4, %ecx
	movq	%r14, %rdi
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 116(%rsp)                 # 4-byte Spill
	leaq	sign87.tail.175(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r12, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$8, %edx
	movl	$4, %ecx
	movq	%r14, %rdi
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 112(%rsp)                 # 4-byte Spill
	leaq	sign87.tail.176(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r12, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$12, %edx
	movl	$4, %ecx
	movq	%r14, %rdi
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 108(%rsp)                 # 4-byte Spill
	leaq	sign87.tail.177(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r12, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$16, %edx
	movl	$4, %ecx
	movq	%r14, %rdi
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 104(%rsp)                 # 4-byte Spill
	leaq	sign87.tail.178(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r12, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$20, %edx
	movl	$4, %ecx
	movq	%r14, %rdi
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 100(%rsp)                 # 4-byte Spill
	leaq	sign87.tail.179(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r12, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$24, %edx
	movl	$4, %ecx
	movq	%r14, %rdi
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 96(%rsp)                  # 4-byte Spill
	leaq	sign87.tail.180(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r12, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$28, %edx
	movl	$4, %ecx
	movq	%r14, %rdi
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 92(%rsp)                  # 4-byte Spill
	leaq	sign87.tail.181(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r12, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$32, %edx
	movl	$4, %ecx
	movq	%r14, %rdi
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 88(%rsp)                  # 4-byte Spill
	leaq	sign87.tail.182(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r12, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$36, %edx
	movl	$4, %ecx
	movq	%r14, %rdi
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 84(%rsp)                  # 4-byte Spill
	leaq	sign87.tail.183(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r12, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$40, %edx
	movl	$4, %ecx
	movq	%r14, %rdi
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 80(%rsp)                  # 4-byte Spill
	leaq	sign87.tail.184(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r12, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$44, %edx
	movl	$4, %ecx
	movq	%r14, %rdi
	movq	%r14, %r13
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 72(%rsp)                  # 4-byte Spill
	leaq	sign87.tail.185(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r12, %rdi
	movq	%r15, %rdx
	movq	%r15, 128(%rsp)                 # 8-byte Spill
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	leaq	1408(%rsp), %rsi
	movq	%rsi, %r14
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$48, %edx
	movl	$4, %ecx
	movq	%r13, %rdi
	movl	$1, %esi
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 76(%rsp)                  # 4-byte Spill
	leaq	sign87.tail.186(%rip), %rcx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%r12, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	vmovq	144(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, (%rsp)
	leaq	176(%rsp), %rdi
	vmovq	136(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	xorl	%edx, %edx
	vmovq	152(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %r8
	vmovq	160(%rsp), %xmm15
	vmovq	%xmm15, %r9
	callq	message_state
	vmovq	176(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovq	184(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rax, 384(%rsp)
	movq	%rcx, 416(%rsp)
	vmovq	192(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 448(%rsp)
	vmovq	200(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 480(%rsp)
	vmovq	208(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 512(%rsp)
	vmovq	216(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 544(%rsp)
	vmovq	224(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 576(%rsp)
	vmovq	232(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 608(%rsp)
	vmovq	240(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 640(%rsp)
	vmovq	248(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 672(%rsp)
	vmovq	256(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovq	264(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rax, 704(%rsp)
	movq	%rcx, 736(%rsp)
	vmovq	272(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 768(%rsp)
	vmovq	280(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 800(%rsp)
	vmovq	288(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 832(%rsp)
	vmovq	296(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 864(%rsp)
	vmovq	304(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 896(%rsp)
	vmovq	312(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 928(%rsp)
	vmovq	320(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 960(%rsp)
	vmovq	328(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovq	336(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rax, 992(%rsp)
	movq	%rcx, 1024(%rsp)
	vmovq	344(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1056(%rsp)
	vmovq	352(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1088(%rsp)
	vmovq	360(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1120(%rsp)
	vmovq	368(%rsp), %xmm15
	vmovq	%xmm15, %rax
	movq	%rax, 1152(%rsp)
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r14, %rbx
	movq	%r14, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	movq	%rcx, %r14
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %rax
	testq	%rax, %rax
	cmoveq	%rbx, %rax
	vmovups	(%rax), %ymm0
	vmovups	32(%rax), %ymm1
	vmovaps	%ymm1, 62624(%rsp)
	vmovaps	%ymm0, 62592(%rsp)
	leaq	nothing(%rip), %rcx
	movl	$1, %r13d
	movl	$1, %esi
	movq	%r12, %rdi
	movq	%rcx, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1576(%rsp), %r15
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r15, %rsi
	leaq	62528(%rsp), %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	62720(%rsp), %rbx
	movl	$64, %edx
	movq	%rbx, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	65624(%rsp), %xmm15
	vmovq	%xmm15, %rax
	vmovq	65656(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	leaq	-7(%rcx), %rdx
	cmpq	$-9, %rdx
	cmovaeq	%rcx, %r13
	imulq	$3584, %r13, %rcx               # imm = 0xE00
	addq	%rsp, %rcx
	addq	$5888, %rcx                     # imm = 0x1700
	movq	%rcx, 65672(%rsp)
	addq	$2, %r13
	movq	%r13, 65656(%rsp)
	vmovq	65664(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	cmpq	%rdx, %r13
	cmovbeq	%rdx, %r13
	movq	%r13, 65664(%rsp)
	movq	%rcx, 65416(%rsp,%rax,8)
	movl	$896, %ecx                      # imm = 0x380
	vmovq	65672(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 65424(%rsp,%rax,8)
	movl	$1792, %ecx                     # imm = 0x700
	vmovq	65672(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 65432(%rsp,%rax,8)
	movl	$2688, %ecx                     # imm = 0xA80
	vmovq	65672(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 65440(%rsp,%rax,8)
	movl	$3584, %ecx                     # imm = 0xE00
	vmovq	65672(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 65448(%rsp,%rax,8)
	movl	$4480, %ecx                     # imm = 0x1180
	vmovq	65672(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 65456(%rsp,%rax,8)
	movl	$5376, %ecx                     # imm = 0x1500
	vmovq	65672(%rsp), %xmm15
	vmovq	%xmm15, %r10
	addq	%r10, %rcx
	movq	%rcx, 65464(%rsp,%rax,8)
	addq	$7, %rax
	movq	%rax, 65624(%rsp)
	movq	$7, 65632(%rsp)
	leaq	1744(%rsp), %r14
	movl	$771, %r8d                      # imm = 0x303
	movl	$168, %r9d
	movq	%r12, %rdi
	movq	%r14, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	movq	%rcx, %r13
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$52, %edx
	movl	$3, %ecx
	movl	$1, %r9d
	leaq	78208(%rsp), %rdi
	movl	$1, %esi
	movq	%r12, %r8
	callq	entries87
	movl	%eax, 64(%rsp)                  # 4-byte Spill
	leaq	sign87.tail.188(%rip), %rcx
	movl	$983055, %esi                   # imm = 0xF000F
	movq	%r12, %rdi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	leaq	1408(%rsp), %r15
	movq	%r15, %rsi
	movq	%r13, %rbx
	movq	%r13, %rdx
	movq	%r13, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovq	65672(%rsp), %xmm15
	vmovq	%xmm15, %r13
	movl	$136, %edx
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	136(%r13), %rdi
	movl	$136, %edx
	leaq	1576(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	272(%r13), %rdi
	movl	$136, %edx
	movq	%r14, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	408(%r13), %rdi
	leaq	1912(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$544, %r13                      # imm = 0x220
	leaq	2080(%rsp), %rsi
	movl	$136, %edx
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	65672(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	896(%r13), %rdi
	leaq	2304(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1032(%r13), %rdi
	leaq	2472(%rsp), %r15
	movl	$136, %edx
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1168(%r13), %rdi
	leaq	2640(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1304(%r13), %rdi
	leaq	2808(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$1440, %r13                     # imm = 0x5A0
	leaq	2976(%rsp), %rsi
	movl	$136, %edx
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	65672(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	1792(%r13), %rdi
	leaq	3200(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	1928(%r13), %rdi
	leaq	3368(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2064(%r13), %rdi
	leaq	3536(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2200(%r13), %rdi
	leaq	3704(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$2336, %r13                     # imm = 0x920
	leaq	3872(%rsp), %rsi
	movl	$136, %edx
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	65672(%rsp), %xmm15
	vmovq	%xmm15, %r13
	leaq	2688(%r13), %rdi
	leaq	4096(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2824(%r13), %rdi
	leaq	4264(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	2960(%r13), %rdi
	leaq	4432(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3096(%r13), %rdi
	leaq	4600(%rsp), %rsi
	movl	$136, %edx
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$3232, %r13                     # imm = 0xCA0
	leaq	4768(%rsp), %rsi
	movl	$136, %edx
	movq	%r13, %rdi
	movq	%rsi, %r13
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	sign87.tail.189(%rip), %rcx
	movl	$16777217, %esi                 # imm = 0x1000001
	movq	%r12, %rdi
	vmovq	128(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	sign87.tail.190(%rip), %rcx
	movl	$917518, %esi                   # imm = 0xE000E
	movq	%r12, %rdi
	leaq	62720(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r12, %rdi
	leaq	1408(%rsp), %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovq	65672(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	3584(%rbx), %rdi
	movl	$136, %edx
	leaq	2304(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3720(%rbx), %rdi
	movl	$136, %edx
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3856(%rbx), %rdi
	movl	$136, %edx
	leaq	2640(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	3992(%rbx), %rdi
	movl	$136, %edx
	leaq	2808(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$4128, %rbx                     # imm = 0x1020
	movl	$136, %edx
	movq	%rbx, %rdi
	leaq	2976(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	65672(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	4480(%rbx), %rdi
	movl	$136, %edx
	leaq	3200(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	4616(%rbx), %rdi
	movl	$136, %edx
	leaq	3368(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	4752(%rbx), %rdi
	movl	$136, %edx
	leaq	3536(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	4888(%rbx), %rdi
	movl	$136, %edx
	leaq	3704(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$5024, %rbx                     # imm = 0x13A0
	movl	$136, %edx
	movq	%rbx, %rdi
	leaq	3872(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovq	65672(%rsp), %xmm15
	vmovq	%xmm15, %rbx
	leaq	5376(%rbx), %rdi
	movl	$136, %edx
	leaq	4096(%rsp), %r15
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	5512(%rbx), %rdi
	movl	$136, %edx
	leaq	4264(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	5648(%rbx), %rdi
	movl	$136, %edx
	leaq	4432(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	5784(%rbx), %rdi
	movl	$136, %edx
	leaq	4600(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	addq	$5920, %rbx                     # imm = 0x1720
	movl	$136, %edx
	movq	%rbx, %rdi
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	vmovd	120(%rsp), %xmm15
	vmovd	%xmm15, %eax
	vmovd	124(%rsp), %xmm15
	vmovd	%xmm15, %r10d
	andl	%r10d, %eax
	vmovd	112(%rsp), %xmm15
	vmovd	%xmm15, %ecx
	vmovd	116(%rsp), %xmm15
	vmovd	%xmm15, %r10d
	andl	%r10d, %ecx
	andl	%eax, %ecx
	vmovd	104(%rsp), %xmm15
	vmovd	%xmm15, %eax
	vmovd	108(%rsp), %xmm15
	vmovd	%xmm15, %r10d
	andl	%r10d, %eax
	vmovd	100(%rsp), %xmm15
	vmovd	%xmm15, %r10d
	andl	%r10d, %eax
	andl	%ecx, %eax
	vmovd	92(%rsp), %xmm15
	vmovd	%xmm15, %ecx
	vmovd	96(%rsp), %xmm15
	vmovd	%xmm15, %r10d
	andl	%r10d, %ecx
	vmovd	88(%rsp), %xmm15
	vmovd	%xmm15, %r10d
	andl	%r10d, %ecx
	vmovd	84(%rsp), %xmm15
	vmovd	%xmm15, %r10d
	andl	%r10d, %ecx
	andl	%eax, %ecx
	movl	%ecx, %ebx
	vmovd	72(%rsp), %xmm15
	vmovd	%xmm15, %r14d
	vmovd	80(%rsp), %xmm15
	vmovd	%xmm15, %r10d
	andl	%r10d, %r14d
	vmovd	76(%rsp), %xmm15
	vmovd	%xmm15, %r10d
	andl	%r10d, %r14d
	vmovd	64(%rsp), %xmm15
	vmovd	%xmm15, %r10d
	andl	%r10d, %r14d
	movl	$55, %edx
	movl	$1, %ecx
	leaq	78208(%rsp), %r12
	movq	%r12, %rdi
	movl	$1, %esi
	leaq	384(%rsp), %r13
	movq	%r13, %r8
	xorl	%r9d, %r9d
	callq	entries87
	andl	%eax, %r14d
	andl	%ebx, %r14d
	movl	$896, %esi                      # imm = 0x380
	leaq	1408(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$896, %esi                      # imm = 0x380
	leaq	2304(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$896, %esi                      # imm = 0x380
	leaq	3200(%rsp), %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$896, %esi                      # imm = 0x380
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$1024, %esi                     # imm = 0x400
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	vmovaps	62592(%rsp), %ymm0
	vmovaps	62624(%rsp), %ymm1
	vmovaps	%ymm0, 61184(%rsp)
	vmovaps	%ymm1, 61216(%rsp)
	leaq	50944(%rsp), %r9
	vmovq	128(%rsp), %xmm15
	vmovq	%xmm15, %rax
	addq	$1568, %rax                     # imm = 0x620
	movq	%rax, (%rsp)
	leaq	5888(%rsp), %rsi
	vmovq	168(%rsp), %xmm15
	vmovq	%xmm15, %rdi
	movl	%r14d, %edx
	movq	%r12, %rcx
	leaq	65728(%rsp), %r14
	movq	%r14, %r8
	vzeroupper
	callq	finish87
	movl	%eax, %ebx
	movl	$12480, %esi                    # imm = 0x30C0
	movq	%r14, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	.hidden	baskingspot_fastpq_mldsa87_sign_mu_avx512y # -- Begin function baskingspot_fastpq_mldsa87_sign_mu_avx512y
	.globl	baskingspot_fastpq_mldsa87_sign_mu_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa87_sign_mu_avx512y,@function
baskingspot_fastpq_mldsa87_sign_mu_avx512y: # @baskingspot_fastpq_mldsa87_sign_mu_avx512y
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
	.size	baskingspot_fastpq_mldsa87_sign_mu_avx512y, .Lfunc_end79-baskingspot_fastpq_mldsa87_sign_mu_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa87_sign_prepared_mu_avx512y # -- Begin function baskingspot_fastpq_mldsa87_sign_prepared_mu_avx512y
	.globl	baskingspot_fastpq_mldsa87_sign_prepared_mu_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa87_sign_prepared_mu_avx512y,@function
baskingspot_fastpq_mldsa87_sign_prepared_mu_avx512y: # @baskingspot_fastpq_mldsa87_sign_prepared_mu_avx512y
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
	subq	$57344, %r11                    # imm = 0xE000
.LBB80_1:                               # =>This Inner Loop Header: Depth=1
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LBB80_1
# %bb.2:
	subq	$2560, %rsp                     # imm = 0xA00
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
	vmovaps	%xmm0, 59792(%rsp)
	movq	$0, 59808(%rsp)
	movq	$5, 59824(%rsp)
	movq	$1, 59832(%rsp)
	movq	$1, 59840(%rsp)
	leaq	56704(%rsp), %r15
	movl	$32, %edx
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	56736(%rsp), %rdi
	movl	$32, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movabsq	$-9223372036854775777, %rax     # imm = 0x800000000000001F
	movq	%rax, 56832(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 59392(%rsp)
	vmovaps	%ymm0, 59424(%rsp)
	movq	$0, 59456(%rsp)
	movb	$31, 59392(%rsp)
	movb	$-128, 59463(%rsp)
	vmovups	(%r12), %ymm0
	vmovups	32(%r12), %ymm1
	vmovaps	%ymm0, 56768(%rsp)
	vmovaps	%ymm1, 56800(%rsp)
	vmovups	(%r12), %ymm0
	vmovups	32(%r12), %ymm1
	vmovaps	%ymm0, 55360(%rsp)
	vmovaps	%ymm1, 55392(%rsp)
	leaq	28736(%rsp), %r12
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r12, %rdi
	movq	%rcx, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	64(%rsp), %r13
	movl	$1, %ecx
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	leaq	56896(%rsp), %rdi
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
	.size	baskingspot_fastpq_mldsa87_sign_prepared_mu_avx512y, .Lfunc_end80-baskingspot_fastpq_mldsa87_sign_prepared_mu_avx512y
	.cfi_endproc
                                        # -- End function
	.section	.rodata.cst32,"aM",@progbits,32
	.p2align	5, 0x0                          # -- Begin function finish87
.LCPI81_0:
	.quad	2                               # 0x2
	.quad	3                               # 0x3
	.zero	8
	.zero	8
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0
.LCPI81_1:
	.quad	2031616                         # 0x1f0000
	.section	.rodata.cst16,"aM",@progbits,16
	.p2align	4, 0x0
.LCPI81_2:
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
	subq	$320, %rsp                      # imm = 0x140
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
	leaq	28672(%rbx), %r13
	vpbroadcastq	.LCPI81_1(%rip), %ymm0  # ymm0 = [2031616,2031616,2031616,2031616]
	vmovdqa	%ymm0, 224(%rsp)                # 32-byte Spill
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
	vmovq	59744(%rbx), %xmm15
	vmovq	%xmm15, %r12
	xorl	%r15d, %r15d
	leaq	zeros(%rip), %r14
	jmp	.LBB81_3
	.p2align	4
.LBB81_30:                              #   in Loop: Header=BB81_3 Depth=1
	addq	$1, %r15
	cmpq	$1024, %r15                     # imm = 0x400
	je	.LBB81_32
.LBB81_3:                               # =>This Loop Header: Depth=1
                                        #     Child Loop BB81_6 Depth 2
                                        #     Child Loop BB81_24 Depth 2
	movq	%r15, 184(%rsp)                 # 8-byte Spill
	cmpq	$6, %r12
	leaq	46656(%rbx), %r15
	ja	.LBB81_7
# %bb.4:                                #   in Loop: Header=BB81_3 Depth=1
	vmovq	59760(%rbx), %xmm15
	vmovq	%xmm15, %rax
	cmpq	$4, %rax
	ja	.LBB81_6
# %bb.5:                                #   in Loop: Header=BB81_3 Depth=1
	movq	%rax, %rcx
	shlq	$7, %rcx
	leaq	(%rcx,%rax,8), %rsi
	vmovq	59784(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rsi
	movl	$773, %r8d                      # imm = 0x305
	subq	%rax, %r8
	movl	$136, %r9d
	movq	%r13, %rdi
	movq	%r14, %rdx
	movq	%r14, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovq	59736(%rbx), %xmm15
	vmovq	%xmm15, %r12
	movq	%r12, 59744(%rbx)
	movq	$5, 59760(%rbx)
	cmpq	$6, %r12
	ja	.LBB81_7
	.p2align	4
.LBB81_6:                               #   Parent Loop BB81_3 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	cmpq	$2, %r12
	vmovq	59736(%rbx), %xmm15
	vmovq	%xmm15, %rax
	vmovq	59728(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rax
	leal	1(%rax), %ecx
	vmovd	%ecx, %xmm0
	vmovq	%rax, %xmm1
	vpbroadcastq	%xmm1, %xmm1
	vpunpcklqdq	%xmm0, %xmm1, %xmm0     # xmm0 = xmm1[0],xmm0[0]
	vpaddq	.LCPI81_0(%rip), %xmm1, %xmm1
	vinserti128	$1, %xmm1, %ymm0, %ymm0
	vpxor	%xmm1, %xmm1, %xmm1
	vpblendw	$17, %ymm0, %ymm1, %ymm0        # ymm0 = ymm0[0],ymm1[1,2,3],ymm0[4],ymm1[5,6,7],ymm0[8],ymm1[9,10,11],ymm0[12],ymm1[13,14,15]
	vpor	224(%rsp), %ymm0, %ymm0         # 32-byte Folded Reload
	vmovdqa	%ymm0, 192(%rsp)
	movl	$983055, %esi                   # imm = 0xF000F
	movq	%r13, %rdi
	leaq	56832(%rbx), %rdx
	leaq	192(%rsp), %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	vmovq	59736(%rbx), %xmm15
	vmovq	%xmm15, %rax
	vmovq	59768(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	leaq	-8(%rcx), %rdx
	cmpq	$-9, %rdx
	movl	$1, %edx
	cmovbq	%rdx, %rcx
	imulq	$3584, %rcx, %rdx               # imm = 0xE00
	addq	%rbx, %rdx
	movq	%rdx, 59784(%rbx)
	addq	$1, %rcx
	movq	%rcx, 59768(%rbx)
	vmovq	59776(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	cmpq	%rsi, %rcx
	cmovbeq	%rsi, %rcx
	movq	%rdx, 59528(%rbx,%rax,8)
	vmovq	59784(%rbx), %xmm15
	vmovq	%xmm15, %rdx
	movl	$896, %esi                      # imm = 0x380
	addq	%rsi, %rdx
	movq	%rdx, 59536(%rbx,%rax,8)
	vmovq	59784(%rbx), %xmm15
	vmovq	%xmm15, %rdx
	movl	$1792, %esi                     # imm = 0x700
	addq	%rsi, %rdx
	movq	%rdx, 59544(%rbx,%rax,8)
	vmovq	59784(%rbx), %xmm15
	vmovq	%xmm15, %rdx
	movl	$2688, %esi                     # imm = 0xA80
	addq	%rsi, %rdx
	movq	%rdx, 59552(%rbx,%rax,8)
	movq	%rcx, 59776(%rbx)
	addq	$4, %rax
	movq	%rax, 59736(%rbx)
	vmovq	59784(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$773, %r8d                      # imm = 0x305
	movl	$136, %r9d
	movq	%r13, %rdi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovq	59736(%rbx), %xmm15
	vmovq	%xmm15, %r12
	movq	%r12, 59744(%rbx)
	cmpq	$7, %r12
	jb	.LBB81_6
.LBB81_7:                               #   in Loop: Header=BB81_3 Depth=1
	vmovq	59528(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	29696(%rbx), %r12
	movq	%r12, %rdi
	movq	%r15, %rdx
	vzeroupper
	callq	baskingspot_fastpq_dsa_mask_ntt19_avx512y@PLT
	vmovq	59536(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	30720(%rbx), %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt19_avx512y@PLT
	vmovq	59544(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	31744(%rbx), %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt19_avx512y@PLT
	vmovq	59552(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	32768(%rbx), %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt19_avx512y@PLT
	vmovq	59560(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	33792(%rbx), %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt19_avx512y@PLT
	vmovq	59568(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	34816(%rbx), %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt19_avx512y@PLT
	vmovq	59576(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	leaq	35840(%rbx), %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_mask_ntt19_avx512y@PLT
	leaq	55360(%rbx), %rdi
	leaq	36864(%rbx), %rsi
	vmovq	168(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r12, %rcx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_commit_row87_avx512y@PLT
	leaq	55488(%rbx), %rdi
	leaq	37888(%rbx), %rsi
	vmovq	160(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r12, %rcx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_commit_row87_avx512y@PLT
	leaq	55616(%rbx), %rdi
	leaq	38912(%rbx), %rsi
	vmovq	152(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r12, %rcx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_commit_row87_avx512y@PLT
	leaq	55744(%rbx), %rdi
	leaq	39936(%rbx), %rsi
	vmovq	144(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r12, %rcx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_commit_row87_avx512y@PLT
	leaq	55872(%rbx), %rdi
	leaq	40960(%rbx), %rsi
	vmovq	136(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r12, %rcx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_commit_row87_avx512y@PLT
	leaq	56000(%rbx), %rdi
	leaq	41984(%rbx), %rsi
	vmovq	128(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r12, %rcx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_commit_row87_avx512y@PLT
	leaq	56128(%rbx), %rdi
	leaq	43008(%rbx), %rsi
	vmovq	120(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r12, %rcx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_commit_row87_avx512y@PLT
	leaq	56256(%rbx), %rdi
	leaq	44032(%rbx), %rsi
	vmovq	112(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r12, %rcx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_commit_row87_avx512y@PLT
	vpxor	%xmm0, %xmm0, %xmm0
	leaq	56385(%rbx), %rax
	vmovdqu	%ymm0, 96(%rax)
	vmovdqu	%ymm0, 64(%rax)
	vmovdqu	%ymm0, 32(%rax)
	vmovdqu	%ymm0, (%rax)
	movq	$0, 126(%rax)
	movb	$31, 56384(%rbx)
	movb	$-128, 56519(%rbx)
	movl	$1, %esi
	movq	%r13, %rdi
	movq	%r15, %r14
	leaq	nothing(%rip), %r15
	movq	%r15, %rdx
	movq	%r15, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$9, %edx
	movq	%rbx, %rdi
	leaq	55296(%rbx), %rsi
	callq	ride87
	movl	$64, %edx
	leaq	59264(%rbx), %r12
	movq	%r12, %rdi
	movq	%rax, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$1, %esi
	movq	%r13, %rdi
	movq	%r15, %rdx
	movq	%r15, %rcx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$1, %edx
	movq	%rbx, %rdi
	movq	%r12, %rsi
	callq	ride87
	movl	$0, 60(%rsp)                    # 4-byte Folded Spill
	movl	$60, %r8d
	leaq	59400(%rbx), %r12
	movq	%r12, %rdi
	movq	%rax, %rsi
	movq	%r13, %rdx
	xorl	%ecx, %ecx
	callq	challenge
	testl	%eax, %eax
	je	.LBB81_32
# %bb.8:                                #   in Loop: Header=BB81_3 Depth=1
	leaq	58752(%rbx), %rdi
	movq	%r12, %rsi
	movq	%rdi, %r12
	vmovq	176(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	callq	baskingspot_fastpq_dsa_aim87_avx512y@PLT
	leaq	59528(%rbx), %rax
	vmovq	(%rax), %xmm15
	vmovq	%xmm15, %rsi
	leaq	50752(%rbx), %rdi
	movq	%r12, %rdx
	xorl	%ecx, %ecx
	movq	%r14, %r8
	callq	baskingspot_fastpq_dsa_z_87_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB81_28
# %bb.9:                                #   in Loop: Header=BB81_3 Depth=1
	movq	%r14, %r15
	vmovq	59536(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$832, %ecx                      # imm = 0x340
	leaq	51392(%rbx), %rdi
	movq	%r12, %rdx
	movq	%r14, %r8
	callq	baskingspot_fastpq_dsa_z_87_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB81_28
# %bb.10:                               #   in Loop: Header=BB81_3 Depth=1
	vmovq	59544(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$1664, %ecx                     # imm = 0x680
	leaq	52032(%rbx), %rdi
	movq	%r12, %rdx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_z_87_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB81_28
# %bb.11:                               #   in Loop: Header=BB81_3 Depth=1
	vmovq	59552(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$2496, %ecx                     # imm = 0x9C0
	leaq	52672(%rbx), %rdi
	movq	%r12, %rdx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_z_87_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB81_28
# %bb.12:                               #   in Loop: Header=BB81_3 Depth=1
	vmovq	59560(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$3328, %ecx                     # imm = 0xD00
	leaq	53312(%rbx), %rdi
	movq	%r12, %rdx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_z_87_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB81_28
# %bb.13:                               #   in Loop: Header=BB81_3 Depth=1
	vmovq	59568(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$4160, %ecx                     # imm = 0x1040
	leaq	53952(%rbx), %rdi
	movq	%r12, %rdx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_z_87_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB81_28
# %bb.14:                               #   in Loop: Header=BB81_3 Depth=1
	vmovq	59576(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	movl	$4992, %ecx                     # imm = 0x1380
	leaq	54592(%rbx), %rdi
	movq	%r12, %rdx
	movq	%r15, %r8
	callq	baskingspot_fastpq_dsa_z_87_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB81_28
# %bb.15:                               #   in Loop: Header=BB81_3 Depth=1
	movl	$5824, %edx                     # imm = 0x16C0
	leaq	36864(%rbx), %rdi
	movq	%r12, %rsi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_dsa_r0_87_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB81_28
# %bb.16:                               #   in Loop: Header=BB81_3 Depth=1
	movl	$6656, %edx                     # imm = 0x1A00
	leaq	37888(%rbx), %rdi
	movq	%r12, %rsi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_dsa_r0_87_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB81_28
# %bb.17:                               #   in Loop: Header=BB81_3 Depth=1
	movl	$7488, %edx                     # imm = 0x1D40
	leaq	38912(%rbx), %rdi
	movq	%r12, %rsi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_dsa_r0_87_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB81_28
# %bb.18:                               #   in Loop: Header=BB81_3 Depth=1
	movl	$8320, %edx                     # imm = 0x2080
	leaq	39936(%rbx), %rdi
	movq	%r12, %rsi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_dsa_r0_87_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB81_28
# %bb.19:                               #   in Loop: Header=BB81_3 Depth=1
	movl	$9152, %edx                     # imm = 0x23C0
	leaq	40960(%rbx), %rdi
	movq	%r12, %rsi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_dsa_r0_87_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB81_28
# %bb.20:                               #   in Loop: Header=BB81_3 Depth=1
	movl	$9984, %edx                     # imm = 0x2700
	leaq	41984(%rbx), %rdi
	movq	%r12, %rsi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_dsa_r0_87_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB81_28
# %bb.21:                               #   in Loop: Header=BB81_3 Depth=1
	movl	$10816, %edx                    # imm = 0x2A40
	leaq	43008(%rbx), %rdi
	movq	%r12, %rsi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_dsa_r0_87_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB81_28
# %bb.22:                               #   in Loop: Header=BB81_3 Depth=1
	movl	$11648, %edx                    # imm = 0x2D80
	leaq	44032(%rbx), %rdi
	movq	%r12, %rsi
	movq	%r15, %rcx
	callq	baskingspot_fastpq_dsa_r0_87_avx512y@PLT
	testq	%rax, %rax
	jne	.LBB81_28
# %bb.23:                               #   in Loop: Header=BB81_3 Depth=1
	leaq	57152(%rbx), %rdi
	leaq	59400(%rbx), %rsi
	vmovq	104(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	movq	%r15, %rcx
	callq	baskingspot_fastpq_dsa_hint_c87_avx512y@PLT
	movq	$0, 59752(%rbx)
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %r14
	movq	%r14, 64(%rsp)                  # 8-byte Spill
	leaq	56896(%rbx), %rsi
	leaq	36864(%rbx), %r14
	leaq	55360(%rbx), %r13
	xorl	%r12d, %r12d
	jmp	.LBB81_24
.LBB81_26:                              #   in Loop: Header=BB81_24 Depth=2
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
	leaq	57152(%rbx), %r8
	movq	%r15, %r9
	callq	baskingspot_fastpq_dsa_hint87_avx512y@PLT
	vmovq	59752(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rax
	movq	%rax, 59752(%rbx)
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
	je	.LBB81_27
.LBB81_24:                              #   Parent Loop BB81_3 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	movq	%r13, 80(%rsp)                  # 8-byte Spill
	movq	%r14, 88(%rsp)                  # 8-byte Spill
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %r11
	cmpq	$0, %r11
	movq	%rsi, %r14
	je	.LBB81_26
# %bb.25:                               #   in Loop: Header=BB81_24 Depth=2
	leaq	45056(%rbx), %rdi
	vmovq	64(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t0_avx512y@PLT
	jmp	.LBB81_26
.LBB81_27:                              #   in Loop: Header=BB81_3 Depth=1
	cmpq	$76, %rax
	jb	.LBB81_31
	.p2align	4
.LBB81_28:                              #   in Loop: Header=BB81_3 Depth=1
	vmovq	59736(%rbx), %xmm15
	vmovq	%xmm15, %rax
	vmovdqa	.LCPI81_2(%rip), %xmm0          # xmm0 = [7,18446744073709551609]
	vpaddq	59728(%rbx), %xmm0, %xmm0
	vmovdqa	%xmm0, 59728(%rbx)
	vmovq	59744(%rbx), %xmm15
	vmovq	%xmm15, %r12
	addq	$-7, %r12
	movq	%r12, 59744(%rbx)
	cmpq	$7, %rax
	vmovq	184(%rsp), %xmm15
	vmovq	%xmm15, %r15
	leaq	28672(%rbx), %r13
	leaq	zeros(%rip), %r14
	je	.LBB81_30
# %bb.29:                               #   in Loop: Header=BB81_3 Depth=1
	leaq	-56(,%rax,8), %rdx
	leaq	59528(%rbx), %rdi
	leaq	59584(%rbx), %rsi
	callq	baskingspot_fastpq_memmove@PLT
	jmp	.LBB81_30
.LBB81_1:
	movl	$0, 60(%rsp)                    # 4-byte Folded Spill
.LBB81_32:
	vmovq	59776(%rbx), %xmm15
	vmovq	%xmm15, %r11
	imulq	$3584, %r11, %rsi
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	addq	$28672, %rbx                    # imm = 0x7000
	movl	$31168, %esi                    # imm = 0x79C0
	movq	%rbx, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
.LBB81_31:
	.cfi_def_cfa %rbp, 16
	leaq	59264(%rbx), %rax
	vmovups	(%rax), %ymm0
	vmovups	32(%rax), %ymm1
	vmovq	96(%rsp), %xmm15
	vmovq	%xmm15, %r14
	vmovups	%ymm1, 32(%r14)
	vmovups	%ymm0, (%r14)
	leaq	64(%r14), %rdi
	movl	$4480, %edx                     # imm = 0x1180
	leaq	50752(%rbx), %rsi
	vzeroupper
	callq	baskingspot_fastpq_memcpy@PLT
	addq	$4544, %r14                     # imm = 0x11C0
	movl	$8, %edx
	movl	$75, %ecx
	movq	%r14, %rdi
	leaq	56896(%rbx), %rsi
	callq	pack_hints
	movl	$1, 60(%rsp)                    # 4-byte Folded Spill
	jmp	.LBB81_32
.Lfunc_end81:
	.size	finish87, .Lfunc_end81-finish87
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa87_sign_prepared_avx512y # -- Begin function baskingspot_fastpq_mldsa87_sign_prepared_avx512y
	.globl	baskingspot_fastpq_mldsa87_sign_prepared_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa87_sign_prepared_avx512y,@function
baskingspot_fastpq_mldsa87_sign_prepared_avx512y: # @baskingspot_fastpq_mldsa87_sign_prepared_avx512y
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
	subq	$57344, %r11                    # imm = 0xE000
.LBB82_3:                               # =>This Inner Loop Header: Depth=1
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LBB82_3
# %bb.4:
	subq	$2624, %rsp                     # imm = 0xA40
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
	callq	baskingspot_fastpq_keccak_one136_avx512y@PLT
	leaq	64(%rsp), %rdi
	movl	$64, %edx
	movq	%r13, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	32(%rbx), %rsi
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%xmm0, 59856(%rsp)
	movq	$0, 59872(%rsp)
	movq	$5, 59888(%rsp)
	movq	$1, 59896(%rsp)
	movq	$1, 59904(%rsp)
	leaq	56768(%rsp), %r13
	movl	$32, %edx
	movq	%r13, %rdi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	56800(%rsp), %rdi
	movl	$32, %edx
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movabsq	$-9223372036854775777, %rax     # imm = 0x800000000000001F
	movq	%rax, 56896(%rsp)
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 59456(%rsp)
	vmovaps	%ymm0, 59488(%rsp)
	movq	$0, 59520(%rsp)
	movb	$31, 59456(%rsp)
	movb	$-128, 59527(%rsp)
	vmovups	64(%rsp), %ymm0
	vmovups	96(%rsp), %ymm1
	vmovaps	%ymm0, 56832(%rsp)
	vmovaps	%ymm1, 56864(%rsp)
	vmovaps	%ymm0, 55424(%rsp)
	vmovaps	%ymm1, 55456(%rsp)
	leaq	28800(%rsp), %r12
	movl	$1, %esi
	movq	%r12, %rdi
	movq	%r15, %rdx
	movq	%r15, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	128(%rsp), %r15
	movl	$1, %ecx
	movq	%r12, %rdi
	movq	%r15, %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	leaq	56960(%rsp), %rdi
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
	.size	baskingspot_fastpq_mldsa87_sign_prepared_avx512y, .Lfunc_end82-baskingspot_fastpq_mldsa87_sign_prepared_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa87_verify_avx512y # -- Begin function baskingspot_fastpq_mldsa87_verify_avx512y
	.globl	baskingspot_fastpq_mldsa87_verify_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa87_verify_avx512y,@function
baskingspot_fastpq_mldsa87_verify_avx512y: # @baskingspot_fastpq_mldsa87_verify_avx512y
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
	.size	baskingspot_fastpq_mldsa87_verify_avx512y, .Lfunc_end83-baskingspot_fastpq_mldsa87_verify_avx512y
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
	subq	$40960, %r11                    # imm = 0xA000
.LBB84_1:                               # =>This Inner Loop Header: Depth=1
	subq	$4096, %rsp                     # imm = 0x1000
	movq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LBB84_1
# %bb.2:
	subq	$3520, %rsp                     # imm = 0xDC0
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%r9, %rbx
	movq	%r8, %r12
	movq	%rcx, %r13
	movq	%rdx, %r14
	movq	%rdi, %r15
	leaq	6080(%rsp), %rdi
	movq	%rsi, 152(%rsp)                 # 8-byte Spill
	callq	read87
	testl	%eax, %eax
	je	.LBB84_3
# %bb.4:
	movq	%r13, 120(%rsp)                 # 8-byte Spill
	movq	%r12, 128(%rsp)                 # 8-byte Spill
	movq	%r14, 136(%rsp)                 # 8-byte Spill
	movq	%rbx, 144(%rsp)                 # 8-byte Spill
	movq	2584(%r15), %rax
	movq	%rax, 368(%rsp)
	vpxor	%xmm0, %xmm0, %xmm0
	vmovdqu	%ymm0, 376(%rsp)
	vmovdqu	%ymm0, 472(%rsp)
	vmovdqu	%ymm0, 408(%rsp)
	vmovdqu	%ymm0, 440(%rsp)
	movb	$31, 376(%rsp)
	movb	$-128, 503(%rsp)
	leaq	verify87.tail(%rip), %rcx
	leaq	576(%rsp), %rbx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%rbx, %rdi
	movq	%r15, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1600(%rsp), %r13
	leaq	zeros(%rip), %r14
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	22784(%rsp), %r12
	movl	$4, %ecx
	movq	%r12, %rdi
	xorl	%esi, %esi
	xorl	%edx, %edx
	movq	%rbx, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 108(%rsp)                 # 4-byte Spill
	leaq	verify87.tail.191(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movq	%r14, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$4, %edx
	movl	$4, %ecx
	movq	%r12, %rdi
	xorl	%esi, %esi
	movq	%rbx, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 104(%rsp)                 # 4-byte Spill
	leaq	verify87.tail.192(%rip), %rcx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%rbx, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$517, %r8d                      # imm = 0x205
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movq	%r15, %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$8, %edx
	movl	$3, %ecx
	movl	$1, %r9d
	movq	%r12, %rdi
	xorl	%esi, %esi
	movq	%rbx, %r8
	callq	entries87
	movl	%eax, 100(%rsp)                 # 4-byte Spill
	leaq	verify87.tail.193(%rip), %rcx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	680(%r15), %rdx
	movl	$517, %r8d                      # imm = 0x205
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$11, %edx
	movl	$3, %ecx
	movl	$1, %r9d
	movq	%r12, %rdi
	xorl	%esi, %esi
	movq	%rbx, %r8
	callq	entries87
	movl	%eax, 96(%rsp)                  # 4-byte Spill
	leaq	verify87.tail.194(%rip), %rcx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	1360(%r15), %rdx
	movl	$517, %r8d                      # imm = 0x205
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$14, %edx
	movl	$3, %ecx
	movl	$1, %r9d
	movq	%r12, %rdi
	xorl	%esi, %esi
	movq	%rbx, %r8
	callq	entries87
	movl	%eax, 92(%rsp)                  # 4-byte Spill
	leaq	verify87.tail.195(%rip), %rcx
	movl	$100663302, %esi                # imm = 0x6000006
	movq	%rbx, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movq	22400(%rsp), %rax
	movq	22408(%rsp), %rcx
	movq	%rax, 600(%rsp)
	movq	%rcx, 632(%rsp)
	movq	22416(%rsp), %rax
	movq	%rax, 664(%rsp)
	movq	22424(%rsp), %rax
	movq	%rax, 696(%rsp)
	movq	22432(%rsp), %rax
	movq	%rax, 728(%rsp)
	movq	22440(%rsp), %rax
	movq	%rax, 760(%rsp)
	movq	22448(%rsp), %rax
	movq	%rax, 792(%rsp)
	movq	22456(%rsp), %rax
	movq	%rax, 824(%rsp)
	movq	22464(%rsp), %rax
	movq	%rax, 856(%rsp)
	movq	22472(%rsp), %rax
	movq	%rax, 888(%rsp)
	movq	22480(%rsp), %rax
	movq	22488(%rsp), %rcx
	movq	%rax, 920(%rsp)
	movq	%rcx, 952(%rsp)
	movq	22496(%rsp), %rax
	movq	%rax, 984(%rsp)
	movq	22504(%rsp), %rax
	movq	%rax, 1016(%rsp)
	movq	22512(%rsp), %rax
	movq	%rax, 1048(%rsp)
	movq	22520(%rsp), %rax
	movq	%rax, 1080(%rsp)
	movq	22528(%rsp), %rax
	movq	%rax, 1112(%rsp)
	movq	22536(%rsp), %rax
	movq	%rax, 1144(%rsp)
	movq	22544(%rsp), %rax
	movq	%rax, 1176(%rsp)
	movq	22552(%rsp), %rax
	movq	22560(%rsp), %rcx
	movq	%rax, 1208(%rsp)
	movq	%rcx, 1240(%rsp)
	movq	22568(%rsp), %rax
	movq	%rax, 1272(%rsp)
	movq	22576(%rsp), %rax
	movq	%rax, 1304(%rsp)
	movq	22584(%rsp), %rax
	movq	%rax, 1336(%rsp)
	movq	22592(%rsp), %rax
	movq	%rax, 1368(%rsp)
	leaq	2040(%r15), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	22600(%rsp), %r14
	leaq	4288(%rsp), %rsi
	movl	$60, %r8d
	movq	%r14, %rdi
	movq	%rbx, %rdx
	movl	$3, %ecx
	callq	challenge
	xorl	%ecx, %ecx
	testl	%eax, %eax
	je	.LBB84_9
# %bb.5:
	leaq	14848(%rsp), %rdx
	leaq	32(%r15), %rbx
	leaq	22144(%rsp), %r8
	vpxor	%xmm0, %xmm0, %xmm0
	vmovdqa	%ymm0, 22368(%rsp)
	vmovdqa	%ymm0, 22336(%rsp)
	vmovdqa	%ymm0, 22304(%rsp)
	vmovdqa	%ymm0, 22272(%rsp)
	vmovdqa	%ymm0, 22240(%rsp)
	vmovdqa	%ymm0, 22208(%rsp)
	vmovdqa	%ymm0, 22176(%rsp)
	vmovdqa	%ymm0, 22144(%rsp)
	movl	$8261, %eax                     # imm = 0x2045
	.p2align	4
.LBB84_6:                               # =>This Inner Loop Header: Depth=1
	movzwl	6078(%rsp,%rax,2), %ecx
	cmpl	$257, %ecx                      # imm = 0x101
	movl	$0, %esi
	adcb	$-1, %sil
	orb	$1, %sil
	negl	%ecx
	movzbl	%cl, %ecx
	movb	%sil, 22144(%rsp,%rcx)
	movzwl	6080(%rsp,%rax,2), %ecx
	cmpl	$257, %ecx                      # imm = 0x101
	movl	$0, %esi
	adcb	$-1, %sil
	orb	$1, %sil
	negl	%ecx
	movzbl	%cl, %ecx
	movb	%sil, 22144(%rsp,%rcx)
	addq	$2, %rax
	cmpq	$8321, %rax                     # imm = 0x2081
	jne	.LBB84_6
# %bb.7:
	leaq	13248(%rsp), %rdi
	leaq	16448(%rsp), %rcx
	movq	%r14, %rsi
	vzeroupper
	callq	baskingspot_fastpq_dsa_verify_c87_avx512y@PLT
	leaq	6080(%rsp), %r14
	leaq	22784(%rsp), %r12
	movq	%r14, %rdi
	xorl	%esi, %esi
	movq	%r12, %rdx
	movq	%rbx, %rcx
	callq	row_of_w187
	leaq	30016(%rsp), %rdx
	movl	$1, %esi
	movq	%r14, %rdi
	movq	%rbx, %rcx
	callq	row_of_w187
	leaq	1768(%rsp), %rsi
	leaq	2176(%r15), %rdx
	leaq	zeros(%rip), %rbx
	leaq	576(%rsp), %r13
	movl	$515, %r8d                      # imm = 0x203
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	2272(%rsp), %rsi
	leaq	368(%rsp), %rdx
	movl	$513, %r8d                      # imm = 0x201
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$17, %edx
	movl	$2, %ecx
	movl	$1, %r9d
	movq	%r12, %rdi
	xorl	%esi, %esi
	movq	%r13, %r8
	callq	entries87
	movl	%eax, 88(%rsp)                  # 4-byte Spill
	vmovaps	2272(%rsp), %ymm0
	vmovaps	2304(%rsp), %ymm1
	vmovaps	%ymm0, 512(%rsp)
	vmovaps	%ymm1, 544(%rsp)
	leaq	verify87.tail.197(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r13, %rdi
	movq	%r15, %rdx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r13, %rdi
	leaq	1600(%rsp), %r14
	movq	%r14, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$19, %edx
	movl	$4, %ecx
	movq	%r12, %rdi
	xorl	%esi, %esi
	movq	%r13, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 84(%rsp)                  # 4-byte Spill
	leaq	37248(%rsp), %rdx
	movl	$2, %esi
	leaq	6080(%rsp), %rdi
	leaq	32(%r15), %rcx
	callq	row_of_w187
	leaq	verify87.tail.198(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r13, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r14, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$23, %edx
	movl	$4, %ecx
	movq	%r12, %rdi
	xorl	%esi, %esi
	movq	%r13, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 80(%rsp)                  # 4-byte Spill
	leaq	verify87.tail.199(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r13, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r14, %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$27, %edx
	movl	$4, %ecx
	movq	%r12, %rdi
	xorl	%esi, %esi
	movq	%r13, %r8
	xorl	%r9d, %r9d
	callq	entries87
	leaq	32(%r15), %rcx
	movl	%eax, 76(%rsp)                  # 4-byte Spill
	movl	$3, %esi
	leaq	6080(%rsp), %r14
	movq	%r14, %rdi
	movq	%r12, %rdx
	callq	row_of_w187
	leaq	verify87.tail.200(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r13, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r13, %rdi
	leaq	1600(%rsp), %rbx
	movq	%rbx, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$31, %edx
	movl	$4, %ecx
	movq	%r12, %rdi
	xorl	%esi, %esi
	movq	%r13, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 72(%rsp)                  # 4-byte Spill
	movl	$4, %esi
	movq	%r14, %rdi
	leaq	30016(%rsp), %rdx
	leaq	32(%r15), %rcx
	leaq	32(%r15), %rax
	movq	%rax, 112(%rsp)                 # 8-byte Spill
	callq	row_of_w187
	leaq	verify87.tail.201(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r13, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%rbx, %rsi
	movq	%rbx, %r14
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	movq	%rcx, %rbx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$35, %edx
	movl	$4, %ecx
	movq	%r12, %rdi
	xorl	%esi, %esi
	movq	%r13, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 68(%rsp)                  # 4-byte Spill
	leaq	verify87.tail.202(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r13, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r14, %rsi
	movq	%rbx, %rcx
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$39, %edx
	movl	$4, %ecx
	movq	%r12, %rdi
	movq	%r12, %rbx
	xorl	%esi, %esi
	movq	%r13, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, %r12d
	movl	$5, %esi
	leaq	6080(%rsp), %rdi
	leaq	37248(%rsp), %rdx
	leaq	32(%r15), %rcx
	callq	row_of_w187
	leaq	verify87.tail.203(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r13, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r14, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$43, %edx
	movl	$4, %ecx
	movq	%rbx, %rdi
	xorl	%esi, %esi
	movq	%r13, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 64(%rsp)                  # 4-byte Spill
	leaq	verify87.tail.204(%rip), %rcx
	movl	$251658255, %esi                # imm = 0xF00000F
	movq	%r13, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$773, %r8d                      # imm = 0x305
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r14, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$47, %edx
	movl	$4, %ecx
	movq	%rbx, %rdi
	xorl	%esi, %esi
	movq	%r13, %r8
	xorl	%r9d, %r9d
	callq	entries87
	movl	%eax, 60(%rsp)                  # 4-byte Spill
	movl	$6, %esi
	leaq	6080(%rsp), %rdi
	movq	%rbx, %rdx
	leaq	32(%r15), %rcx
	callq	row_of_w187
	leaq	verify87.tail.205(%rip), %rcx
	movl	$234881038, %esi                # imm = 0xE00000E
	movq	%r13, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movq	120(%rsp), %rax                 # 8-byte Reload
	movq	%rax, (%rsp)
	leaq	160(%rsp), %rdi
	leaq	512(%rsp), %rsi
	xorl	%edx, %edx
	movq	128(%rsp), %rcx                 # 8-byte Reload
	movq	144(%rsp), %r8                  # 8-byte Reload
	movq	136(%rsp), %r9                  # 8-byte Reload
	callq	message_state
	movq	160(%rsp), %rax
	movq	%rax, 576(%rsp)
	movq	168(%rsp), %rax
	movq	%rax, 608(%rsp)
	movq	176(%rsp), %rax
	movq	%rax, 640(%rsp)
	movq	184(%rsp), %rax
	movq	%rax, 672(%rsp)
	movq	192(%rsp), %rax
	movq	%rax, 704(%rsp)
	movq	200(%rsp), %rax
	movq	%rax, 736(%rsp)
	movq	208(%rsp), %rax
	movq	%rax, 768(%rsp)
	movq	216(%rsp), %rax
	movq	%rax, 800(%rsp)
	movq	224(%rsp), %rax
	movq	%rax, 832(%rsp)
	movq	232(%rsp), %rax
	movq	%rax, 864(%rsp)
	movq	240(%rsp), %rax
	movq	%rax, 896(%rsp)
	movq	248(%rsp), %rax
	movq	%rax, 928(%rsp)
	movq	256(%rsp), %rax
	movq	%rax, 960(%rsp)
	movq	264(%rsp), %rax
	movq	%rax, 992(%rsp)
	movq	272(%rsp), %rax
	movq	%rax, 1024(%rsp)
	movq	280(%rsp), %rax
	movq	%rax, 1056(%rsp)
	movq	288(%rsp), %rax
	movq	%rax, 1088(%rsp)
	movq	296(%rsp), %rax
	movq	%rax, 1120(%rsp)
	movq	304(%rsp), %rax
	movq	%rax, 1152(%rsp)
	movq	312(%rsp), %rax
	movq	%rax, 1184(%rsp)
	movq	320(%rsp), %rax
	movq	%rax, 1216(%rsp)
	movq	328(%rsp), %rax
	movq	%rax, 1248(%rsp)
	movq	336(%rsp), %rax
	movq	%rax, 1280(%rsp)
	movq	344(%rsp), %rax
	movq	%rax, 1312(%rsp)
	movq	352(%rsp), %rax
	movq	%rax, 1344(%rsp)
	movl	104(%rsp), %eax                 # 4-byte Reload
	andl	108(%rsp), %eax                 # 4-byte Folded Reload
	movl	100(%rsp), %ecx                 # 4-byte Reload
	andl	96(%rsp), %ecx                  # 4-byte Folded Reload
	andl	%eax, %ecx
	andl	92(%rsp), %ecx                  # 4-byte Folded Reload
	movl	84(%rsp), %eax                  # 4-byte Reload
	andl	88(%rsp), %eax                  # 4-byte Folded Reload
	andl	%ecx, %eax
	movl	76(%rsp), %ecx                  # 4-byte Reload
	andl	80(%rsp), %ecx                  # 4-byte Folded Reload
	andl	72(%rsp), %ecx                  # 4-byte Folded Reload
	andl	%eax, %ecx
	andl	68(%rsp), %r12d                 # 4-byte Folded Reload
	andl	64(%rsp), %r12d                 # 4-byte Folded Reload
	andl	60(%rsp), %r12d                 # 4-byte Folded Reload
	andl	%ecx, %r12d
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r14, %rbx
	movq	%r14, %rsi
	leaq	zeros(%rip), %rcx
	movq	%rcx, %rdx
	movq	%rcx, %r14
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movq	16(%rbp), %rax
	testq	%rax, %rax
	cmoveq	%rbx, %rax
	vmovdqu	(%rax), %ymm0
	vmovdqu	32(%rax), %ymm1
	vmovdqa	%ymm1, 20576(%rsp)
	vmovdqa	%ymm0, 20544(%rsp)
	movl	$770, %r8d                      # imm = 0x302
	movl	$168, %r9d
	movq	%r13, %rdi
	leaq	1768(%rsp), %rsi
	movq	%r14, %rdx
	movq	%r14, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	nothing(%rip), %rcx
	movl	$1, %esi
	movq	%r13, %rdi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	2104(%rsp), %rsi
	movl	$514, %r8d                      # imm = 0x202
	movl	$168, %r9d
	movq	%r13, %rdi
	leaq	20544(%rsp), %rdx
	movq	%r14, %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$51, %edx
	movl	$3, %ecx
	movl	$1, %r9d
	leaq	22784(%rsp), %r14
	movq	%r14, %rdi
	xorl	%esi, %esi
	movq	%r13, %r8
	callq	entries87
	movl	%eax, %ebx
	andl	%r12d, %ebx
	leaq	verify87.tail.207(%rip), %rcx
	movl	$100663302, %esi                # imm = 0x6000006
	movq	%r13, %rdi
	movq	%r15, %rdx
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	leaq	20816(%rsp), %rdx
	movl	$517, %r8d                      # imm = 0x205
	movl	$168, %r9d
	movq	%r13, %rdi
	leaq	1600(%rsp), %r15
	movq	%r15, %rsi
	leaq	zeros(%rip), %rcx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	movl	$54, %edx
	movl	$2, %ecx
	movl	$1, %r9d
	movq	%r14, %rdi
	xorl	%esi, %esi
	movq	%r13, %r8
	callq	entries87
	movl	%eax, %r14d
	movl	$7, %esi
	leaq	6080(%rsp), %rdi
	leaq	30016(%rsp), %rdx
	movq	112(%rsp), %rcx                 # 8-byte Reload
	callq	row_of_w187
	leaq	21496(%rsp), %rdx
	movl	$2, %ecx
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	xorl	%ecx, %ecx
	testl	%r14d, %ebx
	movq	152(%rsp), %rax                 # 8-byte Reload
	je	.LBB84_9
# %bb.8:
	vmovdqa	1632(%rsp), %ymm0
	vpxor	32(%rax), %ymm0, %ymm0
	vmovdqa	1600(%rsp), %ymm1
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
	.hidden	baskingspot_fastpq_mldsa87_verify_mu_avx512y # -- Begin function baskingspot_fastpq_mldsa87_verify_mu_avx512y
	.globl	baskingspot_fastpq_mldsa87_verify_mu_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa87_verify_mu_avx512y,@function
baskingspot_fastpq_mldsa87_verify_mu_avx512y: # @baskingspot_fastpq_mldsa87_verify_mu_avx512y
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
	.size	baskingspot_fastpq_mldsa87_verify_mu_avx512y, .Lfunc_end85-baskingspot_fastpq_mldsa87_verify_mu_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa87_verify_prepared_avx512y # -- Begin function baskingspot_fastpq_mldsa87_verify_prepared_avx512y
	.globl	baskingspot_fastpq_mldsa87_verify_prepared_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa87_verify_prepared_avx512y,@function
baskingspot_fastpq_mldsa87_verify_prepared_avx512y: # @baskingspot_fastpq_mldsa87_verify_prepared_avx512y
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
	.size	baskingspot_fastpq_mldsa87_verify_prepared_avx512y, .Lfunc_end86-baskingspot_fastpq_mldsa87_verify_prepared_avx512y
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
	subq	$2112, %rsp                     # imm = 0x840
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
	leaq	5760(%rsp), %rdi
	movq	%rsi, 40(%rsp)                  # 8-byte Spill
	callq	read87
	testl	%eax, %eax
	je	.LBB87_1
# %bb.2:
	movq	22080(%rsp), %rax
	movq	22088(%rsp), %rcx
	movq	%rax, 256(%rsp)
	movq	%rcx, 288(%rsp)
	movq	22096(%rsp), %rax
	movq	%rax, 320(%rsp)
	movq	22104(%rsp), %rax
	movq	%rax, 352(%rsp)
	movq	22112(%rsp), %rax
	movq	%rax, 384(%rsp)
	movq	22120(%rsp), %rax
	movq	%rax, 416(%rsp)
	movq	22128(%rsp), %rax
	movq	%rax, 448(%rsp)
	movq	22136(%rsp), %rax
	movq	%rax, 480(%rsp)
	movq	22144(%rsp), %rax
	movq	%rax, 512(%rsp)
	movq	22152(%rsp), %rax
	movq	%rax, 544(%rsp)
	movq	22160(%rsp), %rax
	movq	22168(%rsp), %rcx
	movq	%rax, 576(%rsp)
	movq	%rcx, 608(%rsp)
	movq	22176(%rsp), %rax
	movq	%rax, 640(%rsp)
	movq	22184(%rsp), %rax
	movq	%rax, 672(%rsp)
	movq	22192(%rsp), %rax
	movq	%rax, 704(%rsp)
	movq	22200(%rsp), %rax
	movq	%rax, 736(%rsp)
	movq	22208(%rsp), %rax
	movq	%rax, 768(%rsp)
	movq	22216(%rsp), %rax
	movq	%rax, 800(%rsp)
	movq	22224(%rsp), %rax
	movq	%rax, 832(%rsp)
	movq	22232(%rsp), %rax
	movq	22240(%rsp), %rcx
	movq	%rax, 864(%rsp)
	movq	%rcx, 896(%rsp)
	movq	22248(%rsp), %rax
	movq	%rax, 928(%rsp)
	movq	22256(%rsp), %rax
	movq	%rax, 960(%rsp)
	movq	22264(%rsp), %rax
	movq	%rax, 992(%rsp)
	movq	22272(%rsp), %rax
	movq	%rax, 1024(%rsp)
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
	movq	%rcx, 296(%rsp)
	movq	64(%rsp), %rax
	movq	%rax, 328(%rsp)
	movq	72(%rsp), %rax
	movq	%rax, 360(%rsp)
	movq	80(%rsp), %rax
	movq	%rax, 392(%rsp)
	movq	88(%rsp), %rax
	movq	%rax, 424(%rsp)
	movq	96(%rsp), %rax
	movq	%rax, 456(%rsp)
	movq	104(%rsp), %rax
	movq	%rax, 488(%rsp)
	movq	112(%rsp), %rax
	movq	%rax, 520(%rsp)
	movq	120(%rsp), %rax
	movq	%rax, 552(%rsp)
	movq	128(%rsp), %rax
	movq	136(%rsp), %rcx
	movq	%rax, 584(%rsp)
	movq	%rcx, 616(%rsp)
	movq	144(%rsp), %rax
	movq	%rax, 648(%rsp)
	movq	152(%rsp), %rax
	movq	%rax, 680(%rsp)
	movq	160(%rsp), %rax
	movq	%rax, 712(%rsp)
	movq	168(%rsp), %rax
	movq	%rax, 744(%rsp)
	movq	176(%rsp), %rax
	movq	%rax, 776(%rsp)
	movq	184(%rsp), %rax
	movq	%rax, 808(%rsp)
	movq	192(%rsp), %rax
	movq	%rax, 840(%rsp)
	movq	200(%rsp), %rax
	movq	208(%rsp), %rcx
	movq	%rax, 872(%rsp)
	movq	%rcx, 904(%rsp)
	movq	216(%rsp), %rax
	movq	%rax, 936(%rsp)
	movq	224(%rsp), %rax
	movq	%rax, 968(%rsp)
	movq	232(%rsp), %rax
	movq	%rax, 1000(%rsp)
	movq	240(%rsp), %rax
	movq	%rax, 1032(%rsp)
	leaq	1280(%rsp), %r15
	leaq	zeros(%rip), %rcx
	leaq	256(%rsp), %r13
	movl	$769, %r8d                      # imm = 0x301
	movl	$168, %r9d
	movq	%r13, %rdi
	movq	%r15, %rsi
	movq	%rcx, %rdx
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	leaq	22280(%rsp), %rbx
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
	leaq	21824(%rsp), %r8
	vxorps	%xmm0, %xmm0, %xmm0
	vmovaps	%ymm0, 22048(%rsp)
	vmovaps	%ymm0, 22016(%rsp)
	vmovaps	%ymm0, 21984(%rsp)
	vmovaps	%ymm0, 21952(%rsp)
	vmovaps	%ymm0, 21920(%rsp)
	vmovaps	%ymm0, 21888(%rsp)
	vmovaps	%ymm0, 21856(%rsp)
	vmovaps	%ymm0, 21824(%rsp)
	movl	$8261, %eax                     # imm = 0x2045
	.p2align	4
.LBB87_4:                               # =>This Inner Loop Header: Depth=1
	movzwl	5758(%rsp,%rax,2), %ecx
	cmpl	$257, %ecx                      # imm = 0x101
	movl	$0, %esi
	adcb	$-1, %sil
	orb	$1, %sil
	negl	%ecx
	movzbl	%cl, %ecx
	movb	%sil, 21824(%rsp,%rcx)
	movzwl	5760(%rsp,%rax,2), %ecx
	cmpl	$257, %ecx                      # imm = 0x101
	movl	$0, %esi
	adcb	$-1, %sil
	orb	$1, %sil
	negl	%ecx
	movzbl	%cl, %ecx
	movb	%sil, 21824(%rsp,%rcx)
	addq	$2, %rax
	cmpq	$8321, %rax                     # imm = 0x2081
	jne	.LBB87_4
# %bb.5:
	leaq	12928(%rsp), %rdi
	leaq	16128(%rsp), %rcx
	movq	%rbx, %rsi
	vzeroupper
	callq	baskingspot_fastpq_dsa_verify_c87_avx512y@PLT
	testq	%r12, %r12
	leaq	2176(%rsp), %rax
	cmovneq	%r12, %rax
	vmovups	(%rax), %ymm0
	vmovups	32(%rax), %ymm1
	vmovaps	%ymm1, 20256(%rsp)
	vmovaps	%ymm0, 20224(%rsp)
	leaq	5760(%rsp), %rbx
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
	callq	baskingspot_fastpq_keccak_seed4_avx512y@PLT
	movl	$9, %ecx
	movq	%rbx, %rdi
	movq	%r15, %rsi
	leaq	20224(%rsp), %rdx
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
	vmovdqa	1312(%rsp), %ymm0
	movq	40(%rsp), %rax                  # 8-byte Reload
	vpxor	32(%rax), %ymm0, %ymm0
	vmovdqa	1280(%rsp), %ymm1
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
	.hidden	baskingspot_fastpq_mldsa87_verify_prepared_mu_avx512y # -- Begin function baskingspot_fastpq_mldsa87_verify_prepared_mu_avx512y
	.globl	baskingspot_fastpq_mldsa87_verify_prepared_mu_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa87_verify_prepared_mu_avx512y,@function
baskingspot_fastpq_mldsa87_verify_prepared_mu_avx512y: # @baskingspot_fastpq_mldsa87_verify_prepared_mu_avx512y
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
	.size	baskingspot_fastpq_mldsa87_verify_prepared_mu_avx512y, .Lfunc_end88-baskingspot_fastpq_mldsa87_verify_prepared_mu_avx512y
	.cfi_endproc
                                        # -- End function
	.hidden	baskingspot_fastpq_mldsa87_prepare_pk_avx512y # -- Begin function baskingspot_fastpq_mldsa87_prepare_pk_avx512y
	.globl	baskingspot_fastpq_mldsa87_prepare_pk_avx512y
	.p2align	4
	.type	baskingspot_fastpq_mldsa87_prepare_pk_avx512y,@function
baskingspot_fastpq_mldsa87_prepare_pk_avx512y: # @baskingspot_fastpq_mldsa87_prepare_pk_avx512y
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
	callq	baskingspot_fastpq_keccak_one136_avx512y@PLT
	leaq	1632(%rbx), %r15
	movl	$7, %edx
	movq	%r12, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_keccak_one136_avx512y@PLT
	leaq	48(%rsp), %rsi
	movl	$1, %edx
	movq	%r12, %rdi
	callq	baskingspot_fastpq_keccak_one136_avx512y@PLT
	leaq	64(%r14), %rdi
	movl	$64, %edx
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	leaq	57984(%r14), %rdi
	leaq	32(%rbx), %rsi
	leaq	448(%rsp), %r12
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512y@PLT
	leaq	59584(%r14), %rdi
	leaq	352(%rbx), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512y@PLT
	leaq	61184(%r14), %rdi
	leaq	672(%rbx), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512y@PLT
	leaq	62784(%r14), %rdi
	leaq	992(%rbx), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512y@PLT
	leaq	64384(%r14), %rdi
	leaq	1312(%rbx), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512y@PLT
	leaq	65984(%r14), %rdi
	movq	%r15, %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512y@PLT
	leaq	67584(%r14), %rdi
	leaq	1952(%rbx), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512y@PLT
	leaq	69184(%r14), %rdi
	leaq	2272(%rbx), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512y@PLT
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
	.size	baskingspot_fastpq_mldsa87_prepare_pk_avx512y, .Lfunc_end89-baskingspot_fastpq_mldsa87_prepare_pk_avx512y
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
	callq	baskingspot_fastpq_keccak_one136_avx512y@PLT
	movl	$168, %edx
	movq	%r13, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$1, %edx
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movq	%r14, %rcx
	callq	baskingspot_fastpq_kem_sample_avx512y@PLT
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
	cmpl	$2147483552, %edx               # imm = 0x7FFFFFA0
	jge	.LBB91_1
# %bb.3:
	leaq	200(%rdi), %rcx
	leaq	(%rsi,%rax,8), %rdx
	leaq	(%rsi,%rax,8), %r8
	addq	$776, %r8                       # imm = 0x308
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
	addl	$4, %eax
	movl	$2, %ecx
	.p2align	4
.LBB91_2:                               # =>This Inner Loop Header: Depth=1
	cltq
	vmovq	(%rsi,%rax,8), %xmm15
	vmovq	%xmm15, %rdx
	movq	%rdx, -8(%rdi,%rcx,8)
	leal	4(%rax), %edx
	movslq	%edx, %rdx
	vmovq	(%rsi,%rdx,8), %xmm15
	vmovq	%xmm15, %rdx
	movq	%rdx, (%rdi,%rcx,8)
	addq	$2, %rcx
	addl	$8, %eax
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
	leal	16(%rax), %ecx
	movslq	%ecx, %rcx
	vmovsd	96(%rsi,%rax,8), %xmm0          # xmm0 = mem[0],zero
	vmovups	(%rsi,%rax,8), %xmm1
	vmovups	64(%rsi,%rax,8), %xmm2
	vmovlhps	%xmm0, %xmm2, %xmm0             # xmm0 = xmm2[0],xmm0[0]
	vunpcklpd	32(%rsi,%rax,8), %xmm1, %xmm1 # xmm1 = xmm1[0],mem[0]
	vmovsd	96(%rsi,%rcx,8), %xmm2          # xmm2 = mem[0],zero
	vmovups	(%rsi,%rcx,8), %xmm3
	vmovups	64(%rsi,%rcx,8), %xmm4
	vmovlhps	%xmm2, %xmm4, %xmm2             # xmm2 = xmm4[0],xmm2[0]
	vunpcklpd	32(%rsi,%rcx,8), %xmm3, %xmm3 # xmm3 = xmm3[0],mem[0]
	vmovups	%xmm0, 16(%rdi)
	vmovups	%xmm1, (%rdi)
	vmovups	%xmm3, 32(%rdi)
	vmovups	%xmm2, 48(%rdi)
	leal	32(%rax), %ecx
	leal	48(%rax), %edx
	movslq	%ecx, %rcx
	movslq	%edx, %rdx
	vmovsd	96(%rsi,%rcx,8), %xmm0          # xmm0 = mem[0],zero
	vmovups	(%rsi,%rcx,8), %xmm1
	vmovups	64(%rsi,%rcx,8), %xmm2
	vmovlhps	%xmm0, %xmm2, %xmm0             # xmm0 = xmm2[0],xmm0[0]
	vunpcklpd	32(%rsi,%rcx,8), %xmm1, %xmm1 # xmm1 = xmm1[0],mem[0]
	vmovsd	96(%rsi,%rdx,8), %xmm2          # xmm2 = mem[0],zero
	vmovups	(%rsi,%rdx,8), %xmm3
	vmovups	64(%rsi,%rdx,8), %xmm4
	vmovlhps	%xmm2, %xmm4, %xmm2             # xmm2 = xmm4[0],xmm2[0]
	vunpcklpd	32(%rsi,%rdx,8), %xmm3, %xmm3 # xmm3 = xmm3[0],mem[0]
	vmovups	%xmm1, 64(%rdi)
	vmovups	%xmm0, 80(%rdi)
	vmovups	%xmm2, 112(%rdi)
	vmovups	%xmm3, 96(%rdi)
	leal	64(%rax), %ecx
	leal	80(%rax), %edx
	movslq	%ecx, %rcx
	movslq	%edx, %rdx
	vmovsd	96(%rsi,%rcx,8), %xmm0          # xmm0 = mem[0],zero
	vmovups	(%rsi,%rcx,8), %xmm1
	vmovups	64(%rsi,%rcx,8), %xmm2
	vmovlhps	%xmm0, %xmm2, %xmm0             # xmm0 = xmm2[0],xmm0[0]
	vunpcklpd	32(%rsi,%rcx,8), %xmm1, %xmm1 # xmm1 = xmm1[0],mem[0]
	vmovsd	96(%rsi,%rdx,8), %xmm2          # xmm2 = mem[0],zero
	vmovups	(%rsi,%rdx,8), %xmm3
	vmovups	64(%rsi,%rdx,8), %xmm4
	vmovlhps	%xmm2, %xmm4, %xmm2             # xmm2 = xmm4[0],xmm2[0]
	vunpcklpd	32(%rsi,%rdx,8), %xmm3, %xmm3 # xmm3 = xmm3[0],mem[0]
	vmovups	%xmm1, 128(%rdi)
	vmovups	%xmm0, 144(%rdi)
	vmovups	%xmm2, 176(%rdi)
	vmovups	%xmm3, 160(%rdi)
	addl	$96, %eax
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
	addq	$1024, %r14                     # imm = 0x400
	movl	$1, %r15d
	jmp	.LBB92_1
	.p2align	4
.LBB92_7:                               #   in Loop: Header=BB92_1 Depth=1
	cmpq	$256, %rbx                      # imm = 0x100
	movl	$0, %eax
	cmovnel	%eax, %r15d
	addq	$1, %r13
	addq	$896, %r14                      # imm = 0x380
	addl	$1, %r9d
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %r11
	cmpq	%r11, %r13
	jae	.LBB92_8
.LBB92_1:                               # =>This Inner Loop Header: Depth=1
	movq	%r9, 8(%rsp)                    # 8-byte Spill
	movq	%r13, %rdx
	shrq	$2, %rdx
	vmovd	20(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	cmpl	$0, %r11d
	jne	.LBB92_3
# %bb.2:                                #   in Loop: Header=BB92_1 Depth=1
	movabsq	$6148914691236517206, %rax      # imm = 0x5555555555555556
	mulxq	%rax, %rax, %rax
	leaq	(%rax,%rax,2), %rax
	subq	%rax, %rdx
.LBB92_3:                               #   in Loop: Header=BB92_1 Depth=1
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
	callq	baskingspot_fastpq_dsa_sample_avx512y@PLT
	movq	%rax, %rbx
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %rdx
	testq	%rdx, %rdx
	je	.LBB92_5
# %bb.4:                                #   in Loop: Header=BB92_1 Depth=1
	movq	%r12, %rdi
	movq	%r14, %rsi
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_dsa_sample_avx512y@PLT
	movq	%rax, %rbx
.LBB92_5:                               #   in Loop: Header=BB92_1 Depth=1
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r9
	cmpq	$255, %rbx
	ja	.LBB92_7
# %bb.6:                                #   in Loop: Header=BB92_1 Depth=1
	leaq	64(%rsp), %rdi
	vmovq	24(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	movl	%r9d, %edx
	callq	slot_out
	movl	$1, %edx
	leaq	64(%rsp), %rdi
	leaq	nothing(%rip), %rsi
	callq	baskingspot_fastpq_keccak_one136_avx512y@PLT
	movl	$168, %edx
	leaq	320(%rsp), %rdi
	leaq	64(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$1, %edx
	movq	%r12, %rdi
	leaq	320(%rsp), %rsi
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_dsa_sample_avx512y@PLT
	vmovq	8(%rsp), %xmm15
	vmovq	%xmm15, %r9
	movq	%rax, %rbx
	jmp	.LBB92_7
.LBB92_8:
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
.Lfunc_end92:
	.size	entries44, .Lfunc_end92-entries44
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
	callq	baskingspot_fastpq_dsa_eta2_avx2@PLT
	movq	%rax, %r13
	cmpq	$255, %rax
	ja	.LBB93_6
# %bb.1:
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %rsi
	movq	%r15, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_eta2_avx2@PLT
	movq	%rax, %r13
	cmpq	$255, %rax
	ja	.LBB93_6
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
.LBB93_3:                               # =>This Inner Loop Header: Depth=1
	movl	$1, %edx
	movq	%r12, %rdi
	leaq	nothing(%rip), %rsi
	callq	baskingspot_fastpq_keccak_one136_avx512y@PLT
	movl	$168, %edx
	movq	%r14, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	%r15, %rdi
	movq	%r14, %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_eta2_avx2@PLT
	movq	%rax, %r13
	cmpl	$2, %ebx
	ja	.LBB93_5
# %bb.4:                                #   in Loop: Header=BB93_3 Depth=1
	addl	$1, %ebx
	cmpq	$256, %r13                      # imm = 0x100
	jb	.LBB93_3
.LBB93_5:
	leaq	64(%rsp), %rdi
	movl	$512, %esi                      # imm = 0x200
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	vmovq	40(%rsp), %xmm15
	vmovq	%xmm15, %r12
.LBB93_6:
	leaq	(%r12,%r12,2), %rax
	shlq	$5, %rax
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	leaq	(%rcx,%rax), %rdi
	addq	$128, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_dsa_pack_eta2_avx2@PLT
	cmpq	$3, %r12
	ja	.LBB93_8
# %bb.7:
	shlq	$10, %r12
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %rdx
	addq	%rdx, %r12
	addq	$5696, %rdx                     # imm = 0x1640
	movq	%r12, %rdi
	movq	%r15, %rsi
	callq	baskingspot_fastpq_dsa_ntt_small_avx512y@PLT
.LBB93_8:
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
.Lfunc_end93:
	.size	small44, .Lfunc_end93-small44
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
	callq	baskingspot_fastpq_dsa_windows2_avx512y@PLT
	movq	%rax, %r12
	leaq	832(%r15), %rdi
	leaq	224(%r14), %rsi
	movq	%rbx, %rdx
	movq	%rbx, -56(%rbp)                 # 8-byte Spill
	callq	baskingspot_fastpq_dsa_windows2_avx512y@PLT
	movq	%rax, %r13
	orq	%r12, %r13
	leaq	1664(%r15), %rdi
	leaq	320(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512y@PLT
	movq	%rax, -48(%rbp)                 # 8-byte Spill
	leaq	2496(%r15), %rdi
	leaq	416(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512y@PLT
	movq	%rax, %r12
	vmovq	-48(%rbp), %xmm15
	vmovq	%xmm15, %r11
	orq	%r11, %r12
	orq	%r13, %r12
	leaq	3328(%r15), %rdi
	leaq	512(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512y@PLT
	movq	%rax, -48(%rbp)                 # 8-byte Spill
	leaq	4160(%r15), %rdi
	leaq	608(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512y@PLT
	movq	%rax, %r13
	vmovq	-48(%rbp), %xmm15
	vmovq	%xmm15, %r11
	orq	%r11, %r13
	leaq	4992(%r15), %rdi
	leaq	704(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512y@PLT
	movq	%rax, %rbx
	orq	%r13, %rbx
	orq	%r12, %rbx
	addq	$5824, %r15                     # imm = 0x16C0
	addq	$800, %r14                      # imm = 0x320
	movq	%r15, %rdi
	movq	%r14, %rsi
	vmovq	-56(%rbp), %xmm15
	vmovq	%xmm15, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512y@PLT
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
	callq	baskingspot_fastpq_keccak_one136_avx512y@PLT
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
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
	movl	$384, %esi                      # imm = 0x180
	movq	%r15, %rdi
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	subq	$128, %rsp
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r12
	movq	%rsi, %r14
	movq	%rdi, %rbx
	leaq	21504(%rdi), %r15
	vmovq	42728(%rdi), %xmm15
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
	vmovq	42704(%rbx), %xmm15
	vmovq	%xmm15, %rax
	cmpq	$10, %rax
	jae	.LBB97_3
# %bb.6:                                #   in Loop: Header=BB97_1 Depth=1
	vmovq	42696(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	addq	%rcx, %rax
	addq	$65535, %rax                    # imm = 0xFFFF
	leal	1(%rax), %ecx
	vmovd	%ecx, %xmm0
	vmovq	%rax, %xmm1
	vpbroadcastq	%xmm1, %xmm1
	vpunpcklqdq	%xmm0, %xmm1, %xmm0     # xmm0 = xmm1[0],xmm0[0]
	vpaddq	.LCPI97_0(%rip), %xmm1, %xmm1
	vinserti128	$1, %xmm1, %ymm0, %ymm0
	vpxor	%xmm1, %xmm1, %xmm1
	vpblendw	$17, %ymm0, %ymm1, %ymm0        # ymm0 = ymm0[0],ymm1[1,2,3],ymm0[4],ymm1[5,6,7],ymm0[8],ymm1[9,10,11],ymm0[12],ymm1[13,14,15]
	vpor	32(%rsp), %ymm0, %ymm0          # 32-byte Folded Reload
	vmovdqa	%ymm0, (%rsp)
	movl	$917518, %esi                   # imm = 0xE000E
	movq	%r15, %rdi
	leaq	40000(%rbx), %rdx
	movq	%rsp, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	vmovq	42736(%rbx), %xmm15
	vmovq	%xmm15, %rax
	leaq	-6(%rax), %rcx
	cmpq	$-7, %rcx
	movl	$1, %ecx
	cmovbq	%rcx, %rax
	vmovq	42704(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	imulq	$3584, %rax, %rdx               # imm = 0xE00
	leaq	(%rbx,%rdx), %rsi
	movq	%rsi, 42752(%rbx)
	addq	$1, %rax
	movq	%rax, 42736(%rbx)
	vmovq	42744(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	cmpq	%rsi, %rax
	cmovbeq	%rsi, %rax
	movq	%rax, 42744(%rbx)
	leaq	(%rbx,%rdx), %rax
	addq	$896, %rax                      # imm = 0x380
	movq	%rax, 42568(%rbx,%rcx,8)
	vmovq	42752(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movl	$1792, %edx                     # imm = 0x700
	addq	%rdx, %rax
	movq	%rax, 42576(%rbx,%rcx,8)
	vmovq	42752(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movl	$2688, %edx                     # imm = 0xA80
	addq	%rdx, %rax
	movq	%rax, 42584(%rbx,%rcx,8)
	addq	$3, %rcx
	movq	%rcx, 42704(%rbx)
	movq	$0, 42728(%rbx)
	xorl	%eax, %eax
.LBB97_7:                               #   in Loop: Header=BB97_1 Depth=1
	movl	$5, %r13d
	subq	%rax, %r13
	cmpq	%r13, %r12
	cmovbq	%r12, %r13
	movq	%rax, %rcx
	shlq	$7, %rcx
	leaq	(%rcx,%rax,8), %rsi
	vmovq	42752(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rsi
	movq	%r13, %r8
	orq	$512, %r8                       # imm = 0x200
	movl	$136, %r9d
	movq	%r15, %rdi
	movq	%r14, %rdx
	leaq	zeros(%rip), %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovq	42728(%rbx), %xmm15
	vmovq	%xmm15, %rax
	addq	%r13, %rax
	movq	%rax, 42728(%rbx)
	cmpq	$5, %rax
	jne	.LBB97_9
# %bb.8:                                #   in Loop: Header=BB97_1 Depth=1
	vmovq	42704(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rcx, 42712(%rbx)
	jmp	.LBB97_9
.LBB97_10:
	vmovq	42752(%rbx), %xmm15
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
	callq	baskingspot_fastpq_keccak_run1_avx512y@PLT
	jmp	.LBB97_11
.LBB97_5:
	movq	%r15, %rdi
	movq	%rbx, %rsi
	movq	%r14, %rdx
	movq	%r12, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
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
	callq	baskingspot_fastpq_dsa_z_ntt44_avx512y@PLT
	movq	%rax, -48(%rbp)                 # 8-byte Spill
	leaq	1024(%rbx), %rdi
	leaq	608(%r14), %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt44_avx512y@PLT
	movq	%rax, %r15
	leaq	2048(%rbx), %rdi
	leaq	1184(%r14), %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt44_avx512y@PLT
	movq	%rax, %r12
	leaq	3072(%rbx), %rdi
	leaq	1760(%r14), %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt44_avx512y@PLT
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
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512y@PLT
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
	callq	baskingspot_fastpq_dsa_verify_row44_avx512y@PLT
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
	movl	%esi, 44(%rsp)                  # 4-byte Spill
	addq	%rdx, %rcx
	movq	%rcx, 56(%rsp)                  # 8-byte Spill
	movq	%rdx, %r13
	shlq	$10, %r13
	addq	%rdi, %r13
	imulq	$896, %r9, %rax                 # imm = 0x380
	movq	%r8, 48(%rsp)                   # 8-byte Spill
	leaq	(%rax,%r8), %r14
	addq	$1024, %r14                     # imm = 0x400
	movl	$1, %eax
	jmp	.LBB100_1
	.p2align	4
.LBB100_5:                              #   in Loop: Header=BB100_1 Depth=1
	leaq	64(%rsp), %rdi
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %rdx
                                        # kill: def $edx killed $edx killed $rdx
	callq	slot_out
	movl	$1, %edx
	leaq	64(%rsp), %rdi
	leaq	nothing(%rip), %rsi
	callq	baskingspot_fastpq_keccak_one136_avx512y@PLT
	movl	$168, %edx
	leaq	320(%rsp), %rdi
	leaq	64(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$1, %edx
	movq	%r15, %rdi
	leaq	320(%rsp), %rsi
	movq	%rbx, %rcx
	callq	baskingspot_fastpq_dsa_sample_avx512y@PLT
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %r9
	movq	%rax, %rbx
.LBB100_6:                              #   in Loop: Header=BB100_1 Depth=1
	vmovd	28(%rsp), %xmm15
	vmovd	%xmm15, %eax
	cmpq	$256, %rbx                      # imm = 0x100
	movl	$0, %ecx
	cmovnel	%ecx, %eax
	addq	$1, %r12
	addq	$1024, %r13                     # imm = 0x400
	addq	$896, %r14                      # imm = 0x380
	addl	$1, %r9d
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %r11
	cmpq	%r11, %r12
	jae	.LBB100_7
.LBB100_1:                              # =>This Inner Loop Header: Depth=1
	movl	%eax, 28(%rsp)                  # 4-byte Spill
	movq	%r9, 32(%rsp)                   # 8-byte Spill
	movq	%r12, %rdx
	movabsq	$-3689348814741910323, %rax     # imm = 0xCCCCCCCCCCCCCCCD
	mulxq	%rax, %rdx, %rdx
	shrq	$2, %rdx
	movq	%rdx, %rax
	vmovd	44(%rsp), %xmm15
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
	movq	%r13, %rdx
	subq	%rcx, %rdx
	imulq	$5184, %rax, %r15               # imm = 0x1440
	addq	%rdx, %r15
	movl	$5, %edx
	movq	%r15, %rdi
	movq	%r14, %rsi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_dsa_sample_avx512y@PLT
	movq	%rax, %rbx
	cmpq	$255, %rax
	jbe	.LBB100_5
# %bb.4:                                #   in Loop: Header=BB100_1 Depth=1
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %r9
	jmp	.LBB100_6
.LBB100_7:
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
	callq	baskingspot_fastpq_dsa_eta4_avx2@PLT
	movq	%rax, %r13
	cmpq	$255, %rax
	ja	.LBB101_6
# %bb.1:
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %rsi
	movq	%r15, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_eta4_avx2@PLT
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
	callq	baskingspot_fastpq_keccak_one136_avx512y@PLT
	movl	$168, %edx
	movq	%r14, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	%r15, %rdi
	movq	%r14, %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_eta4_avx2@PLT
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
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	callq	baskingspot_fastpq_dsa_pack_eta4_avx2@PLT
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
	callq	baskingspot_fastpq_dsa_ntt_small_avx512y@PLT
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
	callq	baskingspot_fastpq_dsa_windows4_avx512y@PLT
	movq	%rax, %r12
	leaq	832(%r15), %rdi
	leaq	256(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows4_avx512y@PLT
	movq	%rax, %r13
	orq	%r12, %r13
	leaq	1664(%r15), %rdi
	leaq	384(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows4_avx512y@PLT
	movq	%rax, -48(%rbp)                 # 8-byte Spill
	leaq	2496(%r15), %rdi
	leaq	512(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows4_avx512y@PLT
	movq	%rax, %r12
	vmovq	-48(%rbp), %xmm15
	vmovq	%xmm15, %r11
	orq	%r11, %r12
	orq	%r13, %r12
	leaq	3328(%r15), %rdi
	leaq	640(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows4_avx512y@PLT
	movq	%rax, -48(%rbp)                 # 8-byte Spill
	leaq	4160(%r15), %rdi
	leaq	768(%r14), %rsi
	movq	%rbx, %rdx
	movq	%rbx, %r13
	movq	%rbx, -56(%rbp)                 # 8-byte Spill
	callq	baskingspot_fastpq_dsa_windows4_avx512y@PLT
	movq	%rax, %rbx
	vmovq	-48(%rbp), %xmm15
	vmovq	%xmm15, %r11
	orq	%r11, %rbx
	leaq	4992(%r15), %rdi
	leaq	896(%r14), %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_windows4_avx512y@PLT
	movq	%rax, %r13
	orq	%rbx, %r13
	orq	%r12, %r13
	leaq	5824(%r15), %rdi
	leaq	1024(%r14), %rsi
	vmovq	-56(%rbp), %xmm15
	vmovq	%xmm15, %rbx
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows4_avx512y@PLT
	movq	%rax, -48(%rbp)                 # 8-byte Spill
	leaq	6656(%r15), %rdi
	leaq	1152(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows4_avx512y@PLT
	movq	%rax, %r12
	vmovq	-48(%rbp), %xmm15
	vmovq	%xmm15, %r11
	orq	%r11, %r12
	leaq	7488(%r15), %rdi
	leaq	1280(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows4_avx512y@PLT
	movq	%rax, %rbx
	orq	%r12, %rbx
	orq	%r13, %rbx
	addq	$8320, %r15                     # imm = 0x2080
	addq	$1408, %r14                     # imm = 0x580
	movq	%r15, %rdi
	movq	%r14, %rsi
	vmovq	-56(%rbp), %xmm15
	vmovq	%xmm15, %rdx
	callq	baskingspot_fastpq_dsa_windows4_avx512y@PLT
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
	subq	$128, %rsp
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r12
	movq	%rsi, %r14
	movq	%rdi, %rbx
	leaq	25088(%rdi), %r15
	vmovq	50368(%rdi), %xmm15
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
	vmovq	50344(%rbx), %xmm15
	vmovq	%xmm15, %rax
	cmpq	$12, %rax
	jae	.LBB103_3
# %bb.6:                                #   in Loop: Header=BB103_1 Depth=1
	vmovq	50336(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	addq	%rcx, %rax
	addq	$65535, %rax                    # imm = 0xFFFF
	leal	1(%rax), %ecx
	vmovd	%ecx, %xmm0
	vmovq	%rax, %xmm1
	vpbroadcastq	%xmm1, %xmm1
	vpunpcklqdq	%xmm0, %xmm1, %xmm0     # xmm0 = xmm1[0],xmm0[0]
	vpaddq	.LCPI103_0(%rip), %xmm1, %xmm1
	vinserti128	$1, %xmm1, %ymm0, %ymm0
	vpxor	%xmm1, %xmm1, %xmm1
	vpblendw	$17, %ymm0, %ymm1, %ymm0        # ymm0 = ymm0[0],ymm1[1,2,3],ymm0[4],ymm1[5,6,7],ymm0[8],ymm1[9,10,11],ymm0[12],ymm1[13,14,15]
	vpor	32(%rsp), %ymm0, %ymm0          # 32-byte Folded Reload
	vmovdqa	%ymm0, (%rsp)
	movl	$917518, %esi                   # imm = 0xE000E
	movq	%r15, %rdi
	leaq	47552(%rbx), %rdx
	movq	%rsp, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	vmovq	50376(%rbx), %xmm15
	vmovq	%xmm15, %rax
	leaq	-7(%rax), %rcx
	cmpq	$-8, %rcx
	movl	$1, %ecx
	cmovbq	%rcx, %rax
	vmovq	50344(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	imulq	$3584, %rax, %rdx               # imm = 0xE00
	leaq	(%rbx,%rdx), %rsi
	movq	%rsi, 50392(%rbx)
	addq	$1, %rax
	movq	%rax, 50376(%rbx)
	vmovq	50384(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	cmpq	%rsi, %rax
	cmovbeq	%rsi, %rax
	movq	%rax, 50384(%rbx)
	leaq	(%rbx,%rdx), %rax
	addq	$896, %rax                      # imm = 0x380
	movq	%rax, 50184(%rbx,%rcx,8)
	vmovq	50392(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movl	$1792, %edx                     # imm = 0x700
	addq	%rdx, %rax
	movq	%rax, 50192(%rbx,%rcx,8)
	vmovq	50392(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movl	$2688, %edx                     # imm = 0xA80
	addq	%rdx, %rax
	movq	%rax, 50200(%rbx,%rcx,8)
	addq	$3, %rcx
	movq	%rcx, 50344(%rbx)
	movq	$0, 50368(%rbx)
	xorl	%eax, %eax
.LBB103_7:                              #   in Loop: Header=BB103_1 Depth=1
	movl	$5, %r13d
	subq	%rax, %r13
	cmpq	%r13, %r12
	cmovbq	%r12, %r13
	movq	%rax, %rcx
	shlq	$7, %rcx
	leaq	(%rcx,%rax,8), %rsi
	vmovq	50392(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rsi
	movq	%r13, %r8
	orq	$512, %r8                       # imm = 0x200
	movl	$136, %r9d
	movq	%r15, %rdi
	movq	%r14, %rdx
	leaq	zeros(%rip), %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovq	50368(%rbx), %xmm15
	vmovq	%xmm15, %rax
	addq	%r13, %rax
	movq	%rax, 50368(%rbx)
	cmpq	$5, %rax
	jne	.LBB103_9
# %bb.8:                                #   in Loop: Header=BB103_1 Depth=1
	vmovq	50344(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rcx, 50352(%rbx)
	jmp	.LBB103_9
.LBB103_10:
	vmovq	50392(%rbx), %xmm15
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
	callq	baskingspot_fastpq_keccak_run1_avx512y@PLT
	jmp	.LBB103_11
.LBB103_5:
	movq	%r15, %rdi
	movq	%rbx, %rsi
	movq	%r14, %rdx
	movq	%r12, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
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
	callq	baskingspot_fastpq_dsa_z_ntt65_avx512y@PLT
	movq	%rax, -56(%rbp)                 # 8-byte Spill
	leaq	1024(%rbx), %rdi
	leaq	688(%r12), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt65_avx512y@PLT
	movq	%rax, %r15
	leaq	2048(%rbx), %rdi
	leaq	1328(%r12), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt65_avx512y@PLT
	movq	%rax, -48(%rbp)                 # 8-byte Spill
	leaq	3072(%rbx), %rdi
	leaq	1968(%r12), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt65_avx512y@PLT
	movq	%rax, %r13
	leaq	4096(%rbx), %rdi
	leaq	2608(%r12), %rsi
	movq	%r14, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt65_avx512y@PLT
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
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512y@PLT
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
	callq	baskingspot_fastpq_dsa_verify_row65_avx512y@PLT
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
	movq	%r8, 48(%rsp)                   # 8-byte Spill
	movq	%rcx, %r8
	movl	%esi, 44(%rsp)                  # 4-byte Spill
	addq	%rdx, %rcx
	movl	$1, %eax
	cmpq	%rcx, %rdx
	jae	.LBB106_8
# %bb.1:
	movq	%rdx, %r12
	movq	%rdi, %r14
	movq	%rdx, %rax
	shlq	$10, %rax
	addq	%rax, %r14
	imulq	$896, %r9, %rax                 # imm = 0x380
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %rcx
	leaq	(%rax,%rcx), %r15
	addq	$1024, %r15                     # imm = 0x400
	movl	$1, %eax
	jmp	.LBB106_2
	.p2align	4
.LBB106_6:                              #   in Loop: Header=BB106_2 Depth=1
	leaq	64(%rsp), %rdi
	vmovq	48(%rsp), %xmm15
	vmovq	%xmm15, %rsi
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %rdx
                                        # kill: def $edx killed $edx killed $rdx
	callq	slot_out
	movl	$1, %edx
	leaq	64(%rsp), %rdi
	leaq	nothing(%rip), %rsi
	callq	baskingspot_fastpq_keccak_one136_avx512y@PLT
	movl	$168, %edx
	leaq	320(%rsp), %rdi
	leaq	64(%rsp), %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movl	$1, %edx
	movq	%rbx, %rdi
	leaq	320(%rsp), %rsi
	movq	%r13, %rcx
	callq	baskingspot_fastpq_dsa_sample_avx512y@PLT
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %r9
	movq	%rax, %r13
.LBB106_7:                              #   in Loop: Header=BB106_2 Depth=1
	vmovq	56(%rsp), %xmm15
	vmovq	%xmm15, %r8
	vmovd	28(%rsp), %xmm15
	vmovd	%xmm15, %eax
	cmpq	$256, %r13                      # imm = 0x100
	movl	$0, %ecx
	cmovnel	%ecx, %eax
	addq	$1, %r12
	addq	$1024, %r14                     # imm = 0x400
	addq	$896, %r15                      # imm = 0x380
	addl	$1, %r9d
	addq	$-1, %r8
	je	.LBB106_8
.LBB106_2:                              # =>This Inner Loop Header: Depth=1
	movl	%eax, 28(%rsp)                  # 4-byte Spill
	movq	%r8, 56(%rsp)                   # 8-byte Spill
	movq	%r9, 32(%rsp)                   # 8-byte Spill
	movq	%r12, %rdx
	movabsq	$2635249153387078803, %rax      # imm = 0x2492492492492493
	mulxq	%rax, %rax, %rax
	subq	%rax, %rdx
	shrq	%rdx
	addq	%rax, %rdx
	shrq	$2, %rdx
	movq	%rdx, %rax
	vmovd	44(%rsp), %xmm15
	vmovd	%xmm15, %r11d
	cmpl	$0, %r11d
	jne	.LBB106_4
# %bb.3:                                #   in Loop: Header=BB106_2 Depth=1
	movabsq	$6148914691236517206, %rax      # imm = 0x5555555555555556
	mulxq	%rax, %rax, %rax
	leaq	(%rax,%rax,2), %rcx
	movq	%rdx, %rax
	subq	%rcx, %rax
.LBB106_4:                              #   in Loop: Header=BB106_2 Depth=1
	imulq	$-7168, %rdx, %rcx              # imm = 0xE400
	addq	%r14, %rcx
	imulq	$7232, %rax, %rbx               # imm = 0x1C40
	addq	%rcx, %rbx
	movl	$5, %edx
	movq	%rbx, %rdi
	movq	%r15, %rsi
	xorl	%ecx, %ecx
	callq	baskingspot_fastpq_dsa_sample_avx512y@PLT
	movq	%rax, %r13
	cmpq	$255, %rax
	jbe	.LBB106_6
# %bb.5:                                #   in Loop: Header=BB106_2 Depth=1
	vmovq	32(%rsp), %xmm15
	vmovq	%xmm15, %r9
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
	callq	baskingspot_fastpq_dsa_eta2_avx2@PLT
	movq	%rax, %r13
	cmpq	$255, %rax
	ja	.LBB107_6
# %bb.1:
	vmovq	16(%rbp), %xmm15
	vmovq	%xmm15, %rsi
	movq	%r15, %rdi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_eta2_avx2@PLT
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
	callq	baskingspot_fastpq_keccak_one136_avx512y@PLT
	movl	$168, %edx
	movq	%r14, %rdi
	movq	%r12, %rsi
	callq	baskingspot_fastpq_edge_copy_avx2@PLT
	movq	%r15, %rdi
	movq	%r14, %rsi
	movq	%r13, %rdx
	callq	baskingspot_fastpq_dsa_eta2_avx2@PLT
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
	callq	baskingspot_fastpq_edge_wipe_avx2@PLT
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
	callq	baskingspot_fastpq_dsa_pack_eta2_avx2@PLT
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
	callq	baskingspot_fastpq_dsa_ntt_small_avx512y@PLT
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
	callq	baskingspot_fastpq_dsa_windows2_avx512y@PLT
	movq	%rax, %r13
	leaq	832(%r15), %rdi
	leaq	224(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512y@PLT
	movq	%rax, %r12
	orq	%r13, %r12
	leaq	1664(%r15), %rdi
	leaq	320(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512y@PLT
	movq	%rax, -48(%rbp)                 # 8-byte Spill
	leaq	2496(%r15), %rdi
	leaq	416(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512y@PLT
	movq	%rax, %r13
	vmovq	-48(%rbp), %xmm15
	vmovq	%xmm15, %r11
	orq	%r11, %r13
	orq	%r12, %r13
	leaq	3328(%r15), %rdi
	leaq	512(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512y@PLT
	movq	%rax, -48(%rbp)                 # 8-byte Spill
	leaq	4160(%r15), %rdi
	leaq	608(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512y@PLT
	movq	%rax, %r12
	vmovq	-48(%rbp), %xmm15
	vmovq	%xmm15, %r11
	orq	%r11, %r12
	leaq	4992(%r15), %rdi
	leaq	704(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512y@PLT
	orq	%r12, %rax
	orq	%r13, %rax
	movq	%rax, -48(%rbp)                 # 8-byte Spill
	leaq	5824(%r15), %rdi
	leaq	800(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512y@PLT
	movq	%rax, %r12
	leaq	6656(%r15), %rdi
	leaq	896(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512y@PLT
	movq	%rax, %r13
	orq	%r12, %r13
	leaq	7488(%r15), %rdi
	leaq	992(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512y@PLT
	movq	%rax, %r12
	orq	%r13, %r12
	leaq	8320(%r15), %rdi
	leaq	1088(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512y@PLT
	movq	%rax, %r13
	orq	%r12, %r13
	vmovq	-48(%rbp), %xmm15
	vmovq	%xmm15, %r11
	orq	%r11, %r13
	leaq	9152(%r15), %rdi
	leaq	1184(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512y@PLT
	movq	%rax, -48(%rbp)                 # 8-byte Spill
	leaq	9984(%r15), %rdi
	leaq	1280(%r14), %rsi
	movq	%rbx, %rdx
	movq	%rbx, -56(%rbp)                 # 8-byte Spill
	callq	baskingspot_fastpq_dsa_windows2_avx512y@PLT
	movq	%rax, %r12
	vmovq	-48(%rbp), %xmm15
	vmovq	%xmm15, %r11
	orq	%r11, %r12
	leaq	10816(%r15), %rdi
	leaq	1376(%r14), %rsi
	movq	%rbx, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512y@PLT
	movq	%rax, %rbx
	orq	%r12, %rbx
	orq	%r13, %rbx
	addq	$11648, %r15                    # imm = 0x2D80
	addq	$1472, %r14                     # imm = 0x5C0
	movq	%r15, %rdi
	movq	%r14, %rsi
	vmovq	-56(%rbp), %xmm15
	vmovq	%xmm15, %rdx
	callq	baskingspot_fastpq_dsa_windows2_avx512y@PLT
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
	subq	$128, %rsp
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdx, %r12
	movq	%rsi, %r14
	movq	%rdi, %rbx
	leaq	28672(%rdi), %r15
	vmovq	59760(%rdi), %xmm15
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
	vmovq	59736(%rbx), %xmm15
	vmovq	%xmm15, %rax
	cmpq	$16, %rax
	jae	.LBB109_3
# %bb.6:                                #   in Loop: Header=BB109_1 Depth=1
	vmovq	59728(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	addq	%rcx, %rax
	addq	$65535, %rax                    # imm = 0xFFFF
	leal	1(%rax), %ecx
	vmovd	%ecx, %xmm0
	vmovq	%rax, %xmm1
	vpbroadcastq	%xmm1, %xmm1
	vpunpcklqdq	%xmm0, %xmm1, %xmm0     # xmm0 = xmm1[0],xmm0[0]
	vpaddq	.LCPI109_0(%rip), %xmm1, %xmm1
	vinserti128	$1, %xmm1, %ymm0, %ymm0
	vpxor	%xmm1, %xmm1, %xmm1
	vpblendw	$17, %ymm0, %ymm1, %ymm0        # ymm0 = ymm0[0],ymm1[1,2,3],ymm0[4],ymm1[5,6,7],ymm0[8],ymm1[9,10,11],ymm0[12],ymm1[13,14,15]
	vpor	32(%rsp), %ymm0, %ymm0          # 32-byte Folded Reload
	vmovdqa	%ymm0, (%rsp)
	movl	$917518, %esi                   # imm = 0xE000E
	movq	%r15, %rdi
	leaq	56832(%rbx), %rdx
	movq	%rsp, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_seed8_avx512y@PLT
	vmovq	59768(%rbx), %xmm15
	vmovq	%xmm15, %rax
	leaq	-8(%rax), %rcx
	cmpq	$-9, %rcx
	movl	$1, %ecx
	cmovbq	%rcx, %rax
	vmovq	59736(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	imulq	$3584, %rax, %rdx               # imm = 0xE00
	leaq	(%rbx,%rdx), %rsi
	movq	%rsi, 59784(%rbx)
	addq	$1, %rax
	movq	%rax, 59768(%rbx)
	vmovq	59776(%rbx), %xmm15
	vmovq	%xmm15, %rsi
	cmpq	%rsi, %rax
	cmovbeq	%rsi, %rax
	movq	%rax, 59776(%rbx)
	leaq	(%rbx,%rdx), %rax
	addq	$896, %rax                      # imm = 0x380
	movq	%rax, 59528(%rbx,%rcx,8)
	vmovq	59784(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movl	$1792, %edx                     # imm = 0x700
	addq	%rdx, %rax
	movq	%rax, 59536(%rbx,%rcx,8)
	vmovq	59784(%rbx), %xmm15
	vmovq	%xmm15, %rax
	movl	$2688, %edx                     # imm = 0xA80
	addq	%rdx, %rax
	movq	%rax, 59544(%rbx,%rcx,8)
	addq	$3, %rcx
	movq	%rcx, 59736(%rbx)
	movq	$0, 59760(%rbx)
	xorl	%eax, %eax
.LBB109_7:                              #   in Loop: Header=BB109_1 Depth=1
	movl	$5, %r13d
	subq	%rax, %r13
	cmpq	%r13, %r12
	cmovbq	%r12, %r13
	movq	%rax, %rcx
	shlq	$7, %rcx
	leaq	(%rcx,%rax,8), %rsi
	vmovq	59784(%rbx), %xmm15
	vmovq	%xmm15, %r11
	addq	%r11, %rsi
	movq	%r13, %r8
	orq	$512, %r8                       # imm = 0x200
	movl	$136, %r9d
	movq	%r15, %rdi
	movq	%r14, %rdx
	leaq	zeros(%rip), %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_run4_avx512y@PLT
	vmovq	59760(%rbx), %xmm15
	vmovq	%xmm15, %rax
	addq	%r13, %rax
	movq	%rax, 59760(%rbx)
	cmpq	$5, %rax
	jne	.LBB109_9
# %bb.8:                                #   in Loop: Header=BB109_1 Depth=1
	vmovq	59736(%rbx), %xmm15
	vmovq	%xmm15, %rcx
	movq	%rcx, 59744(%rbx)
	jmp	.LBB109_9
.LBB109_10:
	vmovq	59784(%rbx), %xmm15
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
	callq	baskingspot_fastpq_keccak_run1_avx512y@PLT
	jmp	.LBB109_11
.LBB109_5:
	movq	%r15, %rdi
	movq	%rbx, %rsi
	movq	%r14, %rdx
	movq	%r12, %rcx
	vzeroupper
	callq	baskingspot_fastpq_keccak_chain1_avx512y@PLT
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
	callq	baskingspot_fastpq_dsa_z_ntt87_avx512y@PLT
	movq	%rax, -72(%rbp)                 # 8-byte Spill
	leaq	1024(%rbx), %rdi
	leaq	704(%r15), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt87_avx512y@PLT
	movq	%rax, -64(%rbp)                 # 8-byte Spill
	leaq	2048(%rbx), %rdi
	leaq	1344(%r15), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt87_avx512y@PLT
	movq	%rax, -56(%rbp)                 # 8-byte Spill
	leaq	3072(%rbx), %rdi
	leaq	1984(%r15), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt87_avx512y@PLT
	movq	%rax, %r13
	leaq	4096(%rbx), %rdi
	leaq	2624(%r15), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt87_avx512y@PLT
	movq	%rax, -48(%rbp)                 # 8-byte Spill
	leaq	5120(%rbx), %rdi
	leaq	3264(%r15), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt87_avx512y@PLT
	movq	%rax, %r14
	leaq	6144(%rbx), %rdi
	leaq	3904(%r15), %rsi
	movq	%r12, %rdx
	callq	baskingspot_fastpq_dsa_z_ntt87_avx512y@PLT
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
	callq	baskingspot_fastpq_dsa_prepare_t1_avx512y@PLT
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
	callq	baskingspot_fastpq_dsa_verify_row87_avx512y@PLT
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
	.type	baskingspot_fastpq_mlkem512_encaps_avx512y.tail,@object # @baskingspot_fastpq_mlkem512_encaps_avx512y.tail
	.section	.rodata,"a",@progbits
	.p2align	5, 0x0
baskingspot_fastpq_mlkem512_encaps_avx512y.tail:
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.quad	2031872                         # 0x1f0100
	.quad	2031617                         # 0x1f0001
	.size	baskingspot_fastpq_mlkem512_encaps_avx512y.tail, 32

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

	.type	baskingspot_fastpq_mlkem512_encaps_avx512y.tail.1,@object # @baskingspot_fastpq_mlkem512_encaps_avx512y.tail.1
	.p2align	5, 0x0
baskingspot_fastpq_mlkem512_encaps_avx512y.tail.1:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031873                         # 0x1f0101
	.size	baskingspot_fastpq_mlkem512_encaps_avx512y.tail.1, 32

	.type	baskingspot_fastpq_mlkem512_encaps_avx512y.tail.2,@object # @baskingspot_fastpq_mlkem512_encaps_avx512y.tail.2
	.p2align	5, 0x0
baskingspot_fastpq_mlkem512_encaps_avx512y.tail.2:
	.quad	6                               # 0x6
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem512_encaps_avx512y.tail.2, 32

	.type	baskingspot_fastpq_mlkem512_encaps_avx512y.tail.3,@object # @baskingspot_fastpq_mlkem512_encaps_avx512y.tail.3
	.p2align	5, 0x0
baskingspot_fastpq_mlkem512_encaps_avx512y.tail.3:
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.quad	7938                            # 0x1f02
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem512_encaps_avx512y.tail.3, 32

	.type	baskingspot_fastpq_mlkem512_encaps_avx512y.tail.4,@object # @baskingspot_fastpq_mlkem512_encaps_avx512y.tail.4
	.p2align	5, 0x0
baskingspot_fastpq_mlkem512_encaps_avx512y.tail.4:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	7939                            # 0x1f03
	.quad	7940                            # 0x1f04
	.size	baskingspot_fastpq_mlkem512_encaps_avx512y.tail.4, 32

	.type	baskingspot_fastpq_mlkem512_encaps_prepared_avx512y.tail,@object # @baskingspot_fastpq_mlkem512_encaps_prepared_avx512y.tail
	.p2align	5, 0x0
baskingspot_fastpq_mlkem512_encaps_prepared_avx512y.tail:
	.quad	6                               # 0x6
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem512_encaps_prepared_avx512y.tail, 32

	.type	baskingspot_fastpq_mlkem512_encaps_prepared_avx512y.tail.5,@object # @baskingspot_fastpq_mlkem512_encaps_prepared_avx512y.tail.5
	.p2align	5, 0x0
baskingspot_fastpq_mlkem512_encaps_prepared_avx512y.tail.5:
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.quad	7938                            # 0x1f02
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem512_encaps_prepared_avx512y.tail.5, 32

	.type	baskingspot_fastpq_mlkem512_encaps_prepared_avx512y.tail.6,@object # @baskingspot_fastpq_mlkem512_encaps_prepared_avx512y.tail.6
	.p2align	5, 0x0
baskingspot_fastpq_mlkem512_encaps_prepared_avx512y.tail.6:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	7939                            # 0x1f03
	.quad	7940                            # 0x1f04
	.size	baskingspot_fastpq_mlkem512_encaps_prepared_avx512y.tail.6, 32

	.type	baskingspot_fastpq_mlkem512_decaps_avx512y.tail,@object # @baskingspot_fastpq_mlkem512_decaps_avx512y.tail
	.p2align	5, 0x0
baskingspot_fastpq_mlkem512_decaps_avx512y.tail:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.quad	2031872                         # 0x1f0100
	.size	baskingspot_fastpq_mlkem512_decaps_avx512y.tail, 32

	.type	baskingspot_fastpq_mlkem512_decaps_avx512y.tail.7,@object # @baskingspot_fastpq_mlkem512_decaps_avx512y.tail.7
	.p2align	5, 0x0
baskingspot_fastpq_mlkem512_decaps_avx512y.tail.7:
	.quad	6                               # 0x6
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem512_decaps_avx512y.tail.7, 32

	.type	baskingspot_fastpq_mlkem512_decaps_avx512y.tail.8,@object # @baskingspot_fastpq_mlkem512_decaps_avx512y.tail.8
	.p2align	5, 0x0
baskingspot_fastpq_mlkem512_decaps_avx512y.tail.8:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031617                         # 0x1f0001
	.quad	2031873                         # 0x1f0101
	.size	baskingspot_fastpq_mlkem512_decaps_avx512y.tail.8, 32

	.type	baskingspot_fastpq_mlkem512_decaps_avx512y.tail.9,@object # @baskingspot_fastpq_mlkem512_decaps_avx512y.tail.9
	.p2align	5, 0x0
baskingspot_fastpq_mlkem512_decaps_avx512y.tail.9:
	.quad	0                               # 0x0
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.quad	7938                            # 0x1f02
	.size	baskingspot_fastpq_mlkem512_decaps_avx512y.tail.9, 32

	.type	baskingspot_fastpq_mlkem512_decaps_avx512y.tail.10,@object # @baskingspot_fastpq_mlkem512_decaps_avx512y.tail.10
	.p2align	5, 0x0
baskingspot_fastpq_mlkem512_decaps_avx512y.tail.10:
	.quad	7939                            # 0x1f03
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	7940                            # 0x1f04
	.size	baskingspot_fastpq_mlkem512_decaps_avx512y.tail.10, 32

	.type	baskingspot_fastpq_mlkem512_decaps_prepared_avx512y.tail,@object # @baskingspot_fastpq_mlkem512_decaps_prepared_avx512y.tail
	.p2align	5, 0x0
baskingspot_fastpq_mlkem512_decaps_prepared_avx512y.tail:
	.quad	0                               # 0x0
	.quad	6                               # 0x6
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem512_decaps_prepared_avx512y.tail, 32

	.type	baskingspot_fastpq_mlkem512_decaps_prepared_avx512y.tail.11,@object # @baskingspot_fastpq_mlkem512_decaps_prepared_avx512y.tail.11
	.p2align	5, 0x0
baskingspot_fastpq_mlkem512_decaps_prepared_avx512y.tail.11:
	.quad	0                               # 0x0
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem512_decaps_prepared_avx512y.tail.11, 32

	.type	baskingspot_fastpq_mlkem512_decaps_prepared_avx512y.tail.12,@object # @baskingspot_fastpq_mlkem512_decaps_prepared_avx512y.tail.12
	.p2align	5, 0x0
baskingspot_fastpq_mlkem512_decaps_prepared_avx512y.tail.12:
	.quad	0                               # 0x0
	.quad	7938                            # 0x1f02
	.quad	7939                            # 0x1f03
	.quad	7940                            # 0x1f04
	.size	baskingspot_fastpq_mlkem512_decaps_prepared_avx512y.tail.12, 32

	.type	baskingspot_fastpq_mlkem768_encaps_avx512y.tail,@object # @baskingspot_fastpq_mlkem768_encaps_avx512y.tail
	.p2align	5, 0x0
baskingspot_fastpq_mlkem768_encaps_avx512y.tail:
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.quad	2031872                         # 0x1f0100
	.quad	2032128                         # 0x1f0200
	.size	baskingspot_fastpq_mlkem768_encaps_avx512y.tail, 32

	.type	baskingspot_fastpq_mlkem768_encaps_avx512y.tail.13,@object # @baskingspot_fastpq_mlkem768_encaps_avx512y.tail.13
	.p2align	5, 0x0
baskingspot_fastpq_mlkem768_encaps_avx512y.tail.13:
	.quad	0                               # 0x0
	.quad	2031617                         # 0x1f0001
	.quad	2031873                         # 0x1f0101
	.quad	2032129                         # 0x1f0201
	.size	baskingspot_fastpq_mlkem768_encaps_avx512y.tail.13, 32

	.type	baskingspot_fastpq_mlkem768_encaps_avx512y.tail.14,@object # @baskingspot_fastpq_mlkem768_encaps_avx512y.tail.14
	.p2align	5, 0x0
baskingspot_fastpq_mlkem768_encaps_avx512y.tail.14:
	.quad	0                               # 0x0
	.quad	2031618                         # 0x1f0002
	.quad	2031874                         # 0x1f0102
	.quad	2032130                         # 0x1f0202
	.size	baskingspot_fastpq_mlkem768_encaps_avx512y.tail.14, 32

	.type	baskingspot_fastpq_mlkem768_encaps_avx512y.tail.15,@object # @baskingspot_fastpq_mlkem768_encaps_avx512y.tail.15
	.p2align	5, 0x0
baskingspot_fastpq_mlkem768_encaps_avx512y.tail.15:
	.quad	6                               # 0x6
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem768_encaps_avx512y.tail.15, 32

	.type	baskingspot_fastpq_mlkem768_encaps_avx512y.tail.16,@object # @baskingspot_fastpq_mlkem768_encaps_avx512y.tail.16
	.p2align	5, 0x0
baskingspot_fastpq_mlkem768_encaps_avx512y.tail.16:
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.quad	7938                            # 0x1f02
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem768_encaps_avx512y.tail.16, 32

	.type	baskingspot_fastpq_mlkem768_encaps_avx512y.tail.17,@object # @baskingspot_fastpq_mlkem768_encaps_avx512y.tail.17
	.p2align	5, 0x0
baskingspot_fastpq_mlkem768_encaps_avx512y.tail.17:
	.quad	7939                            # 0x1f03
	.quad	7940                            # 0x1f04
	.quad	7941                            # 0x1f05
	.quad	7942                            # 0x1f06
	.size	baskingspot_fastpq_mlkem768_encaps_avx512y.tail.17, 32

	.type	baskingspot_fastpq_mlkem768_encaps_prepared_avx512y.tail,@object # @baskingspot_fastpq_mlkem768_encaps_prepared_avx512y.tail
	.p2align	5, 0x0
baskingspot_fastpq_mlkem768_encaps_prepared_avx512y.tail:
	.quad	6                               # 0x6
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem768_encaps_prepared_avx512y.tail, 32

	.type	baskingspot_fastpq_mlkem768_encaps_prepared_avx512y.tail.18,@object # @baskingspot_fastpq_mlkem768_encaps_prepared_avx512y.tail.18
	.p2align	5, 0x0
baskingspot_fastpq_mlkem768_encaps_prepared_avx512y.tail.18:
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.quad	7938                            # 0x1f02
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem768_encaps_prepared_avx512y.tail.18, 32

	.type	baskingspot_fastpq_mlkem768_encaps_prepared_avx512y.tail.19,@object # @baskingspot_fastpq_mlkem768_encaps_prepared_avx512y.tail.19
	.p2align	5, 0x0
baskingspot_fastpq_mlkem768_encaps_prepared_avx512y.tail.19:
	.quad	7939                            # 0x1f03
	.quad	7940                            # 0x1f04
	.quad	7941                            # 0x1f05
	.quad	7942                            # 0x1f06
	.size	baskingspot_fastpq_mlkem768_encaps_prepared_avx512y.tail.19, 32

	.type	baskingspot_fastpq_mlkem768_decaps_avx512y.tail,@object # @baskingspot_fastpq_mlkem768_decaps_avx512y.tail
	.p2align	5, 0x0
baskingspot_fastpq_mlkem768_decaps_avx512y.tail:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.quad	2031872                         # 0x1f0100
	.size	baskingspot_fastpq_mlkem768_decaps_avx512y.tail, 32

	.type	baskingspot_fastpq_mlkem768_decaps_avx512y.tail.20,@object # @baskingspot_fastpq_mlkem768_decaps_avx512y.tail.20
	.p2align	5, 0x0
baskingspot_fastpq_mlkem768_decaps_avx512y.tail.20:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2032128                         # 0x1f0200
	.quad	2031617                         # 0x1f0001
	.size	baskingspot_fastpq_mlkem768_decaps_avx512y.tail.20, 32

	.type	baskingspot_fastpq_mlkem768_decaps_avx512y.tail.21,@object # @baskingspot_fastpq_mlkem768_decaps_avx512y.tail.21
	.p2align	5, 0x0
baskingspot_fastpq_mlkem768_decaps_avx512y.tail.21:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031873                         # 0x1f0101
	.size	baskingspot_fastpq_mlkem768_decaps_avx512y.tail.21, 32

	.type	baskingspot_fastpq_mlkem768_decaps_avx512y.tail.22,@object # @baskingspot_fastpq_mlkem768_decaps_avx512y.tail.22
	.p2align	5, 0x0
baskingspot_fastpq_mlkem768_decaps_avx512y.tail.22:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	6                               # 0x6
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem768_decaps_avx512y.tail.22, 32

	.type	baskingspot_fastpq_mlkem768_decaps_avx512y.tail.23,@object # @baskingspot_fastpq_mlkem768_decaps_avx512y.tail.23
	.p2align	5, 0x0
baskingspot_fastpq_mlkem768_decaps_avx512y.tail.23:
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.quad	7938                            # 0x1f02
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem768_decaps_avx512y.tail.23, 32

	.type	baskingspot_fastpq_mlkem768_decaps_avx512y.tail.24,@object # @baskingspot_fastpq_mlkem768_decaps_avx512y.tail.24
	.p2align	5, 0x0
baskingspot_fastpq_mlkem768_decaps_avx512y.tail.24:
	.quad	7939                            # 0x1f03
	.quad	7940                            # 0x1f04
	.quad	7941                            # 0x1f05
	.quad	7942                            # 0x1f06
	.size	baskingspot_fastpq_mlkem768_decaps_avx512y.tail.24, 32

	.type	baskingspot_fastpq_mlkem768_decaps_avx512y.tail.25,@object # @baskingspot_fastpq_mlkem768_decaps_avx512y.tail.25
	.p2align	5, 0x0
baskingspot_fastpq_mlkem768_decaps_avx512y.tail.25:
	.quad	2032129                         # 0x1f0201
	.quad	2031618                         # 0x1f0002
	.quad	2031874                         # 0x1f0102
	.quad	2032130                         # 0x1f0202
	.size	baskingspot_fastpq_mlkem768_decaps_avx512y.tail.25, 32

	.type	baskingspot_fastpq_mlkem768_decaps_prepared_avx512y.tail,@object # @baskingspot_fastpq_mlkem768_decaps_prepared_avx512y.tail
	.p2align	5, 0x0
baskingspot_fastpq_mlkem768_decaps_prepared_avx512y.tail:
	.quad	0                               # 0x0
	.quad	6                               # 0x6
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem768_decaps_prepared_avx512y.tail, 32

	.type	baskingspot_fastpq_mlkem768_decaps_prepared_avx512y.tail.26,@object # @baskingspot_fastpq_mlkem768_decaps_prepared_avx512y.tail.26
	.p2align	5, 0x0
baskingspot_fastpq_mlkem768_decaps_prepared_avx512y.tail.26:
	.quad	0                               # 0x0
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.quad	7938                            # 0x1f02
	.size	baskingspot_fastpq_mlkem768_decaps_prepared_avx512y.tail.26, 32

	.type	baskingspot_fastpq_mlkem768_decaps_prepared_avx512y.tail.27,@object # @baskingspot_fastpq_mlkem768_decaps_prepared_avx512y.tail.27
	.p2align	5, 0x0
baskingspot_fastpq_mlkem768_decaps_prepared_avx512y.tail.27:
	.quad	0                               # 0x0
	.quad	7939                            # 0x1f03
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem768_decaps_prepared_avx512y.tail.27, 32

	.type	baskingspot_fastpq_mlkem768_decaps_prepared_avx512y.tail.28,@object # @baskingspot_fastpq_mlkem768_decaps_prepared_avx512y.tail.28
	.p2align	5, 0x0
baskingspot_fastpq_mlkem768_decaps_prepared_avx512y.tail.28:
	.quad	0                               # 0x0
	.quad	7940                            # 0x1f04
	.quad	7941                            # 0x1f05
	.quad	7942                            # 0x1f06
	.size	baskingspot_fastpq_mlkem768_decaps_prepared_avx512y.tail.28, 32

	.type	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail,@object # @baskingspot_fastpq_mlkem1024_encaps_avx512y.tail
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_encaps_avx512y.tail:
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.quad	2031872                         # 0x1f0100
	.quad	2032128                         # 0x1f0200
	.size	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail, 32

	.type	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.29,@object # @baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.29
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.29:
	.quad	0                               # 0x0
	.quad	2032384                         # 0x1f0300
	.quad	2031617                         # 0x1f0001
	.quad	2031873                         # 0x1f0101
	.size	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.29, 32

	.type	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.30,@object # @baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.30
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.30:
	.quad	0                               # 0x0
	.quad	2032129                         # 0x1f0201
	.quad	2032385                         # 0x1f0301
	.quad	2031618                         # 0x1f0002
	.size	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.30, 32

	.type	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.31,@object # @baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.31
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.31:
	.quad	0                               # 0x0
	.quad	2031874                         # 0x1f0102
	.quad	2032130                         # 0x1f0202
	.quad	2032386                         # 0x1f0302
	.size	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.31, 32

	.type	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.32,@object # @baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.32
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.32:
	.quad	0                               # 0x0
	.quad	2031619                         # 0x1f0003
	.quad	2031875                         # 0x1f0103
	.quad	2032131                         # 0x1f0203
	.size	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.32, 32

	.type	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.33,@object # @baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.33
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.33:
	.quad	6                               # 0x6
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.33, 32

	.type	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.34,@object # @baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.34
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.34:
	.quad	0                               # 0x0
	.quad	7938                            # 0x1f02
	.quad	7937                            # 0x1f01
	.quad	7936                            # 0x1f00
	.size	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.34, 32

	.type	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.35,@object # @baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.35
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.35:
	.quad	2032387                         # 0x1f0303
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.35, 32

	.type	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.36,@object # @baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.36
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.36:
	.quad	0                               # 0x0
	.quad	7939                            # 0x1f03
	.quad	7940                            # 0x1f04
	.quad	7941                            # 0x1f05
	.size	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.36, 32

	.type	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.37,@object # @baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.37
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.37:
	.quad	0                               # 0x0
	.quad	7942                            # 0x1f06
	.quad	7943                            # 0x1f07
	.quad	7944                            # 0x1f08
	.size	baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.37, 32

	.type	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y.tail,@object # @baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y.tail
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y.tail:
	.quad	6                               # 0x6
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y.tail, 32

	.type	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y.tail.38,@object # @baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y.tail.38
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y.tail.38:
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.quad	7938                            # 0x1f02
	.quad	7939                            # 0x1f03
	.size	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y.tail.38, 32

	.type	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y.tail.39,@object # @baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y.tail.39
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y.tail.39:
	.quad	7940                            # 0x1f04
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y.tail.39, 32

	.type	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y.tail.40,@object # @baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y.tail.40
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y.tail.40:
	.quad	7941                            # 0x1f05
	.quad	7942                            # 0x1f06
	.quad	7943                            # 0x1f07
	.quad	7944                            # 0x1f08
	.size	baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y.tail.40, 32

	.type	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail,@object # @baskingspot_fastpq_mlkem1024_decaps_avx512y.tail
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_decaps_avx512y.tail:
	.quad	2031616                         # 0x1f0000
	.quad	2031872                         # 0x1f0100
	.quad	2032128                         # 0x1f0200
	.quad	2032384                         # 0x1f0300
	.size	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail, 32

	.type	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.41,@object # @baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.41
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.41:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031617                         # 0x1f0001
	.quad	2031873                         # 0x1f0101
	.size	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.41, 32

	.type	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.42,@object # @baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.42
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.42:
	.quad	0                               # 0x0
	.quad	6                               # 0x6
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.42, 32

	.type	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.43,@object # @baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.43
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.43:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2032129                         # 0x1f0201
	.quad	2032385                         # 0x1f0301
	.size	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.43, 32

	.type	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.44,@object # @baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.44
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.44:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031618                         # 0x1f0002
	.quad	2031874                         # 0x1f0102
	.size	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.44, 32

	.type	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.45,@object # @baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.45
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.45:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2032130                         # 0x1f0202
	.quad	2032386                         # 0x1f0302
	.size	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.45, 32

	.type	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.46,@object # @baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.46
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.46:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.size	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.46, 32

	.type	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.47,@object # @baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.47
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.47:
	.quad	7938                            # 0x1f02
	.quad	7939                            # 0x1f03
	.quad	7940                            # 0x1f04
	.quad	7941                            # 0x1f05
	.size	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.47, 32

	.type	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.48,@object # @baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.48
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.48:
	.quad	7942                            # 0x1f06
	.quad	7943                            # 0x1f07
	.quad	7944                            # 0x1f08
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.48, 32

	.type	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.49,@object # @baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.49
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.49:
	.quad	2031619                         # 0x1f0003
	.quad	2031875                         # 0x1f0103
	.quad	2032131                         # 0x1f0203
	.quad	2032387                         # 0x1f0303
	.size	baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.49, 32

	.type	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y.tail,@object # @baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y.tail
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y.tail:
	.quad	0                               # 0x0
	.quad	6                               # 0x6
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y.tail, 32

	.type	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y.tail.50,@object # @baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y.tail.50
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y.tail.50:
	.quad	0                               # 0x0
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.quad	7938                            # 0x1f02
	.size	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y.tail.50, 32

	.type	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y.tail.51,@object # @baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y.tail.51
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y.tail.51:
	.quad	0                               # 0x0
	.quad	7939                            # 0x1f03
	.quad	7940                            # 0x1f04
	.quad	7941                            # 0x1f05
	.size	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y.tail.51, 32

	.type	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y.tail.52,@object # @baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y.tail.52
	.p2align	5, 0x0
baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y.tail.52:
	.quad	0                               # 0x0
	.quad	7942                            # 0x1f06
	.quad	7943                            # 0x1f07
	.quad	7944                            # 0x1f08
	.size	baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y.tail.52, 32

	.type	generate2.tail,@object          # @generate2.tail
	.p2align	5, 0x0
generate2.tail:
	.quad	1538                            # 0x602
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate2.tail, 32

	.type	generate2.tail.53,@object       # @generate2.tail.53
	.p2align	5, 0x0
generate2.tail.53:
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.quad	7938                            # 0x1f02
	.quad	7939                            # 0x1f03
	.size	generate2.tail.53, 32

	.type	generate2.tail.54,@object       # @generate2.tail.54
	.p2align	5, 0x0
generate2.tail.54:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031872                         # 0x1f0100
	.quad	2031873                         # 0x1f0101
	.size	generate2.tail.54, 32

	.type	prepare2.tail,@object           # @prepare2.tail
	.p2align	5, 0x0
prepare2.tail:
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	prepare2.tail, 32

	.type	prepare2.tail.55,@object        # @prepare2.tail.55
	.p2align	5, 0x0
prepare2.tail.55:
	.quad	0                               # 0x0
	.quad	2031872                         # 0x1f0100
	.quad	2031617                         # 0x1f0001
	.quad	2031873                         # 0x1f0101
	.size	prepare2.tail.55, 32

	.type	generate3.tail,@object          # @generate3.tail
	.p2align	5, 0x0
generate3.tail:
	.quad	1539                            # 0x603
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate3.tail, 32

	.type	generate3.tail.56,@object       # @generate3.tail.56
	.p2align	5, 0x0
generate3.tail.56:
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.quad	7938                            # 0x1f02
	.quad	7939                            # 0x1f03
	.size	generate3.tail.56, 32

	.type	generate3.tail.57,@object       # @generate3.tail.57
	.p2align	5, 0x0
generate3.tail.57:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031872                         # 0x1f0100
	.size	generate3.tail.57, 32

	.type	generate3.tail.58,@object       # @generate3.tail.58
	.p2align	5, 0x0
generate3.tail.58:
	.quad	7940                            # 0x1f04
	.quad	7941                            # 0x1f05
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate3.tail.58, 32

	.type	generate3.tail.59,@object       # @generate3.tail.59
	.p2align	5, 0x0
generate3.tail.59:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.size	generate3.tail.59, 32

	.type	generate3.tail.60,@object       # @generate3.tail.60
	.p2align	5, 0x0
generate3.tail.60:
	.quad	0                               # 0x0
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.quad	2032130                         # 0x1f0202
	.size	generate3.tail.60, 32

	.type	prepare3.tail,@object           # @prepare3.tail
	.p2align	5, 0x0
prepare3.tail:
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.quad	2031872                         # 0x1f0100
	.quad	2032128                         # 0x1f0200
	.size	prepare3.tail, 32

	.type	prepare3.tail.61,@object        # @prepare3.tail.61
	.p2align	5, 0x0
prepare3.tail.61:
	.quad	0                               # 0x0
	.quad	2031617                         # 0x1f0001
	.quad	2031873                         # 0x1f0101
	.quad	2032129                         # 0x1f0201
	.size	prepare3.tail.61, 32

	.type	prepare3.tail.62,@object        # @prepare3.tail.62
	.p2align	5, 0x0
prepare3.tail.62:
	.quad	0                               # 0x0
	.quad	2031618                         # 0x1f0002
	.quad	2031874                         # 0x1f0102
	.quad	2032130                         # 0x1f0202
	.size	prepare3.tail.62, 32

	.type	generate4.tail,@object          # @generate4.tail
	.p2align	5, 0x0
generate4.tail:
	.quad	1540                            # 0x604
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate4.tail, 32

	.type	generate4.tail.63,@object       # @generate4.tail.63
	.p2align	5, 0x0
generate4.tail.63:
	.quad	7936                            # 0x1f00
	.quad	7937                            # 0x1f01
	.quad	7938                            # 0x1f02
	.quad	7939                            # 0x1f03
	.size	generate4.tail.63, 32

	.type	generate4.tail.64,@object       # @generate4.tail.64
	.p2align	5, 0x0
generate4.tail.64:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.size	generate4.tail.64, 32

	.type	generate4.tail.65,@object       # @generate4.tail.65
	.p2align	5, 0x0
generate4.tail.65:
	.quad	2031872                         # 0x1f0100
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.quad	2031875                         # 0x1f0103
	.size	generate4.tail.65, 32

	.type	generate4.tail.66,@object       # @generate4.tail.66
	.p2align	5, 0x0
generate4.tail.66:
	.quad	7940                            # 0x1f04
	.quad	7941                            # 0x1f05
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate4.tail.66, 32

	.type	generate4.tail.67,@object       # @generate4.tail.67
	.p2align	5, 0x0
generate4.tail.67:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.size	generate4.tail.67, 32

	.type	generate4.tail.68,@object       # @generate4.tail.68
	.p2align	5, 0x0
generate4.tail.68:
	.quad	0                               # 0x0
	.quad	7942                            # 0x1f06
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate4.tail.68, 32

	.type	generate4.tail.69,@object       # @generate4.tail.69
	.p2align	5, 0x0
generate4.tail.69:
	.quad	0                               # 0x0
	.quad	7943                            # 0x1f07
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate4.tail.69, 32

	.type	generate4.tail.70,@object       # @generate4.tail.70
	.p2align	5, 0x0
generate4.tail.70:
	.quad	0                               # 0x0
	.quad	2032130                         # 0x1f0202
	.quad	2032131                         # 0x1f0203
	.quad	2032384                         # 0x1f0300
	.size	generate4.tail.70, 32

	.type	generate4.tail.71,@object       # @generate4.tail.71
	.p2align	5, 0x0
generate4.tail.71:
	.quad	0                               # 0x0
	.quad	2032385                         # 0x1f0301
	.quad	2032386                         # 0x1f0302
	.quad	2032387                         # 0x1f0303
	.size	generate4.tail.71, 32

	.type	prepare4.tail,@object           # @prepare4.tail
	.p2align	5, 0x0
prepare4.tail:
	.quad	2031616                         # 0x1f0000
	.quad	2031872                         # 0x1f0100
	.quad	2032128                         # 0x1f0200
	.quad	2032384                         # 0x1f0300
	.size	prepare4.tail, 32

	.type	prepare4.tail.72,@object        # @prepare4.tail.72
	.p2align	5, 0x0
prepare4.tail.72:
	.quad	0                               # 0x0
	.quad	2031617                         # 0x1f0001
	.quad	2031873                         # 0x1f0101
	.quad	2032129                         # 0x1f0201
	.size	prepare4.tail.72, 32

	.type	prepare4.tail.73,@object        # @prepare4.tail.73
	.p2align	5, 0x0
prepare4.tail.73:
	.quad	0                               # 0x0
	.quad	2032385                         # 0x1f0301
	.quad	2031618                         # 0x1f0002
	.quad	2031874                         # 0x1f0102
	.size	prepare4.tail.73, 32

	.type	prepare4.tail.74,@object        # @prepare4.tail.74
	.p2align	5, 0x0
prepare4.tail.74:
	.quad	0                               # 0x0
	.quad	2032130                         # 0x1f0202
	.quad	2032386                         # 0x1f0302
	.quad	2031619                         # 0x1f0003
	.size	prepare4.tail.74, 32

	.type	prepare4.tail.75,@object        # @prepare4.tail.75
	.p2align	5, 0x0
prepare4.tail.75:
	.quad	0                               # 0x0
	.quad	2031875                         # 0x1f0103
	.quad	2032131                         # 0x1f0203
	.quad	2032387                         # 0x1f0303
	.size	prepare4.tail.75, 32

	.type	generate44.tail,@object         # @generate44.tail
	.p2align	5, 0x0
generate44.tail:
	.quad	2032644                         # 0x1f0404
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate44.tail, 32

	.type	generate44.tail.76,@object      # @generate44.tail.76
	.p2align	5, 0x0
generate44.tail.76:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.size	generate44.tail.76, 32

	.type	generate44.tail.77,@object      # @generate44.tail.77
	.p2align	5, 0x0
generate44.tail.77:
	.quad	2031872                         # 0x1f0100
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.quad	2031875                         # 0x1f0103
	.size	generate44.tail.77, 32

	.type	generate44.tail.78,@object      # @generate44.tail.78
	.p2align	5, 0x0
generate44.tail.78:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2032128                         # 0x1f0200
	.size	generate44.tail.78, 32

	.type	generate44.tail.79,@object      # @generate44.tail.79
	.p2align	5, 0x0
generate44.tail.79:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	0                               # 0x0
	.size	generate44.tail.79, 32

	.type	generate44.tail.80,@object      # @generate44.tail.80
	.p2align	5, 0x0
generate44.tail.80:
	.quad	2031619                         # 0x1f0003
	.quad	2031620                         # 0x1f0004
	.quad	2031621                         # 0x1f0005
	.quad	0                               # 0x0
	.size	generate44.tail.80, 32

	.type	generate44.tail.81,@object      # @generate44.tail.81
	.p2align	5, 0x0
generate44.tail.81:
	.quad	2032129                         # 0x1f0201
	.quad	2032130                         # 0x1f0202
	.quad	2032131                         # 0x1f0203
	.quad	0                               # 0x0
	.size	generate44.tail.81, 32

	.type	generate44.tail.82,@object      # @generate44.tail.82
	.p2align	5, 0x0
generate44.tail.82:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2032384                         # 0x1f0300
	.size	generate44.tail.82, 32

	.type	generate44.tail.83,@object      # @generate44.tail.83
	.p2align	5, 0x0
generate44.tail.83:
	.quad	0                               # 0x0
	.quad	2031622                         # 0x1f0006
	.quad	2031623                         # 0x1f0007
	.quad	0                               # 0x0
	.size	generate44.tail.83, 32

	.type	generate44.tail.84,@object      # @generate44.tail.84
	.p2align	5, 0x0
generate44.tail.84:
	.quad	0                               # 0x0
	.quad	2032385                         # 0x1f0301
	.quad	2032386                         # 0x1f0302
	.quad	2032387                         # 0x1f0303
	.size	generate44.tail.84, 32

	.type	expand44.tail,@object           # @expand44.tail
	.p2align	5, 0x0
expand44.tail:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.size	expand44.tail, 32

	.type	expand44.tail.85,@object        # @expand44.tail.85
	.p2align	5, 0x0
expand44.tail.85:
	.quad	2031872                         # 0x1f0100
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.quad	2031875                         # 0x1f0103
	.size	expand44.tail.85, 32

	.type	expand44.tail.86,@object        # @expand44.tail.86
	.p2align	5, 0x0
expand44.tail.86:
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.quad	2032130                         # 0x1f0202
	.quad	2032131                         # 0x1f0203
	.size	expand44.tail.86, 32

	.type	expand44.tail.87,@object        # @expand44.tail.87
	.p2align	5, 0x0
expand44.tail.87:
	.quad	2032384                         # 0x1f0300
	.quad	2032385                         # 0x1f0301
	.quad	2032386                         # 0x1f0302
	.quad	2032387                         # 0x1f0303
	.size	expand44.tail.87, 32

	.type	sign44.tail,@object             # @sign44.tail
	.p2align	5, 0x0
sign44.tail:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.size	sign44.tail, 32

	.type	sign44.tail.88,@object          # @sign44.tail.88
	.p2align	5, 0x0
sign44.tail.88:
	.quad	2031872                         # 0x1f0100
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.quad	2031875                         # 0x1f0103
	.size	sign44.tail.88, 32

	.type	sign44.tail.89,@object          # @sign44.tail.89
	.p2align	5, 0x0
sign44.tail.89:
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.quad	2032130                         # 0x1f0202
	.quad	2032131                         # 0x1f0203
	.size	sign44.tail.89, 32

	.type	sign44.tail.90,@object          # @sign44.tail.90
	.p2align	5, 0x0
sign44.tail.90:
	.quad	2032384                         # 0x1f0300
	.quad	2032385                         # 0x1f0301
	.quad	2032386                         # 0x1f0302
	.quad	0                               # 0x0
	.size	sign44.tail.90, 32

	.type	sign44.tail.92,@object          # @sign44.tail.92
	.p2align	5, 0x0
sign44.tail.92:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2032387                         # 0x1f0303
	.size	sign44.tail.92, 32

	.type	sign44.tail.93,@object          # @sign44.tail.93
	.p2align	5, 0x0
sign44.tail.93:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.size	sign44.tail.93, 32

	.type	verify44.tail,@object           # @verify44.tail
	.p2align	5, 0x0
verify44.tail:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.size	verify44.tail, 32

	.type	verify44.tail.94,@object        # @verify44.tail.94
	.p2align	5, 0x0
verify44.tail.94:
	.quad	0                               # 0x0
	.quad	2031872                         # 0x1f0100
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.size	verify44.tail.94, 32

	.type	verify44.tail.95,@object        # @verify44.tail.95
	.p2align	5, 0x0
verify44.tail.95:
	.quad	0                               # 0x0
	.quad	2031875                         # 0x1f0103
	.quad	2032128                         # 0x1f0200
	.quad	0                               # 0x0
	.size	verify44.tail.95, 32

	.type	verify44.tail.97,@object        # @verify44.tail.97
	.p2align	5, 0x0
verify44.tail.97:
	.quad	2032129                         # 0x1f0201
	.quad	2032130                         # 0x1f0202
	.quad	2032131                         # 0x1f0203
	.quad	2032384                         # 0x1f0300
	.size	verify44.tail.97, 32

	.type	verify44.tail.98,@object        # @verify44.tail.98
	.p2align	5, 0x0
verify44.tail.98:
	.quad	0                               # 0x0
	.quad	2032385                         # 0x1f0301
	.quad	2032386                         # 0x1f0302
	.quad	2032387                         # 0x1f0303
	.size	verify44.tail.98, 32

	.type	generate65.tail,@object         # @generate65.tail
	.p2align	5, 0x0
generate65.tail:
	.quad	2032902                         # 0x1f0506
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate65.tail, 32

	.type	generate65.tail.101,@object     # @generate65.tail.101
	.p2align	5, 0x0
generate65.tail.101:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.size	generate65.tail.101, 32

	.type	generate65.tail.102,@object     # @generate65.tail.102
	.p2align	5, 0x0
generate65.tail.102:
	.quad	2031620                         # 0x1f0004
	.quad	2031872                         # 0x1f0100
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.size	generate65.tail.102, 32

	.type	generate65.tail.103,@object     # @generate65.tail.103
	.p2align	5, 0x0
generate65.tail.103:
	.quad	2031875                         # 0x1f0103
	.quad	2031876                         # 0x1f0104
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.size	generate65.tail.103, 32

	.type	generate65.tail.104,@object     # @generate65.tail.104
	.p2align	5, 0x0
generate65.tail.104:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.size	generate65.tail.104, 32

	.type	generate65.tail.105,@object     # @generate65.tail.105
	.p2align	5, 0x0
generate65.tail.105:
	.quad	2031620                         # 0x1f0004
	.quad	2031621                         # 0x1f0005
	.quad	2031622                         # 0x1f0006
	.quad	2031623                         # 0x1f0007
	.size	generate65.tail.105, 32

	.type	generate65.tail.106,@object     # @generate65.tail.106
	.p2align	5, 0x0
generate65.tail.106:
	.quad	2032130                         # 0x1f0202
	.quad	2032131                         # 0x1f0203
	.quad	2032132                         # 0x1f0204
	.quad	2032384                         # 0x1f0300
	.size	generate65.tail.106, 32

	.type	generate65.tail.107,@object     # @generate65.tail.107
	.p2align	5, 0x0
generate65.tail.107:
	.quad	2032385                         # 0x1f0301
	.quad	2032386                         # 0x1f0302
	.quad	2032387                         # 0x1f0303
	.quad	2032388                         # 0x1f0304
	.size	generate65.tail.107, 32

	.type	generate65.tail.108,@object     # @generate65.tail.108
	.p2align	5, 0x0
generate65.tail.108:
	.quad	2032640                         # 0x1f0400
	.quad	2032641                         # 0x1f0401
	.quad	2032642                         # 0x1f0402
	.quad	2032643                         # 0x1f0403
	.size	generate65.tail.108, 32

	.type	generate65.tail.109,@object     # @generate65.tail.109
	.p2align	5, 0x0
generate65.tail.109:
	.quad	0                               # 0x0
	.quad	2032644                         # 0x1f0404
	.quad	2032896                         # 0x1f0500
	.quad	2032897                         # 0x1f0501
	.size	generate65.tail.109, 32

	.type	generate65.tail.110,@object     # @generate65.tail.110
	.p2align	5, 0x0
generate65.tail.110:
	.quad	0                               # 0x0
	.quad	2031624                         # 0x1f0008
	.quad	2031625                         # 0x1f0009
	.quad	2031626                         # 0x1f000a
	.size	generate65.tail.110, 32

	.type	generate65.tail.111,@object     # @generate65.tail.111
	.p2align	5, 0x0
generate65.tail.111:
	.quad	0                               # 0x0
	.quad	2032898                         # 0x1f0502
	.quad	2032899                         # 0x1f0503
	.quad	2032900                         # 0x1f0504
	.size	generate65.tail.111, 32

	.type	expand65.tail,@object           # @expand65.tail
	.p2align	5, 0x0
expand65.tail:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.size	expand65.tail, 32

	.type	expand65.tail.112,@object       # @expand65.tail.112
	.p2align	5, 0x0
expand65.tail.112:
	.quad	2031620                         # 0x1f0004
	.quad	2031872                         # 0x1f0100
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.size	expand65.tail.112, 32

	.type	expand65.tail.113,@object       # @expand65.tail.113
	.p2align	5, 0x0
expand65.tail.113:
	.quad	2031875                         # 0x1f0103
	.quad	2031876                         # 0x1f0104
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.size	expand65.tail.113, 32

	.type	expand65.tail.114,@object       # @expand65.tail.114
	.p2align	5, 0x0
expand65.tail.114:
	.quad	2032130                         # 0x1f0202
	.quad	2032131                         # 0x1f0203
	.quad	2032132                         # 0x1f0204
	.quad	2032384                         # 0x1f0300
	.size	expand65.tail.114, 32

	.type	expand65.tail.115,@object       # @expand65.tail.115
	.p2align	5, 0x0
expand65.tail.115:
	.quad	2032385                         # 0x1f0301
	.quad	2032386                         # 0x1f0302
	.quad	2032387                         # 0x1f0303
	.quad	2032388                         # 0x1f0304
	.size	expand65.tail.115, 32

	.type	expand65.tail.116,@object       # @expand65.tail.116
	.p2align	5, 0x0
expand65.tail.116:
	.quad	2032640                         # 0x1f0400
	.quad	2032641                         # 0x1f0401
	.quad	2032642                         # 0x1f0402
	.quad	2032643                         # 0x1f0403
	.size	expand65.tail.116, 32

	.type	expand65.tail.117,@object       # @expand65.tail.117
	.p2align	5, 0x0
expand65.tail.117:
	.quad	2032644                         # 0x1f0404
	.quad	2032896                         # 0x1f0500
	.quad	2032897                         # 0x1f0501
	.quad	2032898                         # 0x1f0502
	.size	expand65.tail.117, 32

	.type	expand65.tail.118,@object       # @expand65.tail.118
	.p2align	5, 0x0
expand65.tail.118:
	.quad	2032899                         # 0x1f0503
	.quad	2032900                         # 0x1f0504
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	expand65.tail.118, 32

	.type	sign65.tail,@object             # @sign65.tail
	.p2align	5, 0x0
sign65.tail:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.size	sign65.tail, 32

	.type	sign65.tail.119,@object         # @sign65.tail.119
	.p2align	5, 0x0
sign65.tail.119:
	.quad	2031620                         # 0x1f0004
	.quad	2031872                         # 0x1f0100
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.size	sign65.tail.119, 32

	.type	sign65.tail.120,@object         # @sign65.tail.120
	.p2align	5, 0x0
sign65.tail.120:
	.quad	2031875                         # 0x1f0103
	.quad	2031876                         # 0x1f0104
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.size	sign65.tail.120, 32

	.type	sign65.tail.121,@object         # @sign65.tail.121
	.p2align	5, 0x0
sign65.tail.121:
	.quad	2032130                         # 0x1f0202
	.quad	2032131                         # 0x1f0203
	.quad	2032132                         # 0x1f0204
	.quad	2032384                         # 0x1f0300
	.size	sign65.tail.121, 32

	.type	sign65.tail.122,@object         # @sign65.tail.122
	.p2align	5, 0x0
sign65.tail.122:
	.quad	2032385                         # 0x1f0301
	.quad	2032386                         # 0x1f0302
	.quad	2032387                         # 0x1f0303
	.quad	2032388                         # 0x1f0304
	.size	sign65.tail.122, 32

	.type	sign65.tail.123,@object         # @sign65.tail.123
	.p2align	5, 0x0
sign65.tail.123:
	.quad	2032640                         # 0x1f0400
	.quad	2032641                         # 0x1f0401
	.quad	2032642                         # 0x1f0402
	.quad	2032643                         # 0x1f0403
	.size	sign65.tail.123, 32

	.type	sign65.tail.124,@object         # @sign65.tail.124
	.p2align	5, 0x0
sign65.tail.124:
	.quad	0                               # 0x0
	.quad	2032644                         # 0x1f0404
	.quad	2032896                         # 0x1f0500
	.quad	2032897                         # 0x1f0501
	.size	sign65.tail.124, 32

	.type	sign65.tail.126,@object         # @sign65.tail.126
	.p2align	5, 0x0
sign65.tail.126:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.size	sign65.tail.126, 32

	.type	sign65.tail.127,@object         # @sign65.tail.127
	.p2align	5, 0x0
sign65.tail.127:
	.quad	2032898                         # 0x1f0502
	.quad	2032899                         # 0x1f0503
	.quad	2032900                         # 0x1f0504
	.quad	0                               # 0x0
	.size	sign65.tail.127, 32

	.type	sign65.tail.128,@object         # @sign65.tail.128
	.p2align	5, 0x0
sign65.tail.128:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031620                         # 0x1f0004
	.size	sign65.tail.128, 32

	.type	verify65.tail,@object           # @verify65.tail
	.p2align	5, 0x0
verify65.tail:
	.quad	0                               # 0x0
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.size	verify65.tail, 32

	.type	verify65.tail.129,@object       # @verify65.tail.129
	.p2align	5, 0x0
verify65.tail.129:
	.quad	0                               # 0x0
	.quad	2031619                         # 0x1f0003
	.quad	2031620                         # 0x1f0004
	.quad	2031872                         # 0x1f0100
	.size	verify65.tail.129, 32

	.type	verify65.tail.130,@object       # @verify65.tail.130
	.p2align	5, 0x0
verify65.tail.130:
	.quad	0                               # 0x0
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.quad	2031875                         # 0x1f0103
	.size	verify65.tail.130, 32

	.type	verify65.tail.131,@object       # @verify65.tail.131
	.p2align	5, 0x0
verify65.tail.131:
	.quad	2031876                         # 0x1f0104
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.quad	0                               # 0x0
	.size	verify65.tail.131, 32

	.type	verify65.tail.134,@object       # @verify65.tail.134
	.p2align	5, 0x0
verify65.tail.134:
	.quad	2032130                         # 0x1f0202
	.quad	2032131                         # 0x1f0203
	.quad	2032132                         # 0x1f0204
	.quad	2032384                         # 0x1f0300
	.size	verify65.tail.134, 32

	.type	verify65.tail.135,@object       # @verify65.tail.135
	.p2align	5, 0x0
verify65.tail.135:
	.quad	2032385                         # 0x1f0301
	.quad	2032386                         # 0x1f0302
	.quad	2032387                         # 0x1f0303
	.quad	2032388                         # 0x1f0304
	.size	verify65.tail.135, 32

	.type	verify65.tail.136,@object       # @verify65.tail.136
	.p2align	5, 0x0
verify65.tail.136:
	.quad	2032640                         # 0x1f0400
	.quad	2032641                         # 0x1f0401
	.quad	2032642                         # 0x1f0402
	.quad	2032643                         # 0x1f0403
	.size	verify65.tail.136, 32

	.type	verify65.tail.137,@object       # @verify65.tail.137
	.p2align	5, 0x0
verify65.tail.137:
	.quad	2032644                         # 0x1f0404
	.quad	2032896                         # 0x1f0500
	.quad	2032897                         # 0x1f0501
	.quad	2032898                         # 0x1f0502
	.size	verify65.tail.137, 32

	.type	verify65.tail.138,@object       # @verify65.tail.138
	.p2align	5, 0x0
verify65.tail.138:
	.quad	0                               # 0x0
	.quad	2032899                         # 0x1f0503
	.quad	2032900                         # 0x1f0504
	.quad	0                               # 0x0
	.size	verify65.tail.138, 32

	.type	generate87.tail,@object         # @generate87.tail
	.p2align	5, 0x0
generate87.tail:
	.quad	2033416                         # 0x1f0708
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	generate87.tail, 32

	.type	generate87.tail.140,@object     # @generate87.tail.140
	.p2align	5, 0x0
generate87.tail.140:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.size	generate87.tail.140, 32

	.type	generate87.tail.141,@object     # @generate87.tail.141
	.p2align	5, 0x0
generate87.tail.141:
	.quad	2031620                         # 0x1f0004
	.quad	2031621                         # 0x1f0005
	.quad	2031622                         # 0x1f0006
	.quad	2031872                         # 0x1f0100
	.size	generate87.tail.141, 32

	.type	generate87.tail.142,@object     # @generate87.tail.142
	.p2align	5, 0x0
generate87.tail.142:
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.quad	2031875                         # 0x1f0103
	.quad	2031876                         # 0x1f0104
	.size	generate87.tail.142, 32

	.type	generate87.tail.143,@object     # @generate87.tail.143
	.p2align	5, 0x0
generate87.tail.143:
	.quad	2031877                         # 0x1f0105
	.quad	2031878                         # 0x1f0106
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.size	generate87.tail.143, 32

	.type	generate87.tail.144,@object     # @generate87.tail.144
	.p2align	5, 0x0
generate87.tail.144:
	.quad	2032130                         # 0x1f0202
	.quad	2032131                         # 0x1f0203
	.quad	2032132                         # 0x1f0204
	.quad	2032133                         # 0x1f0205
	.size	generate87.tail.144, 32

	.type	generate87.tail.145,@object     # @generate87.tail.145
	.p2align	5, 0x0
generate87.tail.145:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.size	generate87.tail.145, 32

	.type	generate87.tail.146,@object     # @generate87.tail.146
	.p2align	5, 0x0
generate87.tail.146:
	.quad	2031620                         # 0x1f0004
	.quad	2031621                         # 0x1f0005
	.quad	2031622                         # 0x1f0006
	.quad	2031623                         # 0x1f0007
	.size	generate87.tail.146, 32

	.type	generate87.tail.147,@object     # @generate87.tail.147
	.p2align	5, 0x0
generate87.tail.147:
	.quad	2032134                         # 0x1f0206
	.quad	2032384                         # 0x1f0300
	.quad	2032385                         # 0x1f0301
	.quad	2032386                         # 0x1f0302
	.size	generate87.tail.147, 32

	.type	generate87.tail.148,@object     # @generate87.tail.148
	.p2align	5, 0x0
generate87.tail.148:
	.quad	2032387                         # 0x1f0303
	.quad	2032388                         # 0x1f0304
	.quad	2032389                         # 0x1f0305
	.quad	2032390                         # 0x1f0306
	.size	generate87.tail.148, 32

	.type	generate87.tail.149,@object     # @generate87.tail.149
	.p2align	5, 0x0
generate87.tail.149:
	.quad	2031624                         # 0x1f0008
	.quad	2031625                         # 0x1f0009
	.quad	2031626                         # 0x1f000a
	.quad	2031627                         # 0x1f000b
	.size	generate87.tail.149, 32

	.type	generate87.tail.150,@object     # @generate87.tail.150
	.p2align	5, 0x0
generate87.tail.150:
	.quad	2032640                         # 0x1f0400
	.quad	2032641                         # 0x1f0401
	.quad	2032642                         # 0x1f0402
	.quad	2032643                         # 0x1f0403
	.size	generate87.tail.150, 32

	.type	generate87.tail.151,@object     # @generate87.tail.151
	.p2align	5, 0x0
generate87.tail.151:
	.quad	2032644                         # 0x1f0404
	.quad	2032645                         # 0x1f0405
	.quad	2032646                         # 0x1f0406
	.quad	2032896                         # 0x1f0500
	.size	generate87.tail.151, 32

	.type	generate87.tail.152,@object     # @generate87.tail.152
	.p2align	5, 0x0
generate87.tail.152:
	.quad	2032897                         # 0x1f0501
	.quad	2032898                         # 0x1f0502
	.quad	2032899                         # 0x1f0503
	.quad	2032900                         # 0x1f0504
	.size	generate87.tail.152, 32

	.type	generate87.tail.153,@object     # @generate87.tail.153
	.p2align	5, 0x0
generate87.tail.153:
	.quad	2032901                         # 0x1f0505
	.quad	2032902                         # 0x1f0506
	.quad	2033152                         # 0x1f0600
	.quad	2033153                         # 0x1f0601
	.size	generate87.tail.153, 32

	.type	generate87.tail.154,@object     # @generate87.tail.154
	.p2align	5, 0x0
generate87.tail.154:
	.quad	2033154                         # 0x1f0602
	.quad	2033155                         # 0x1f0603
	.quad	2033156                         # 0x1f0604
	.quad	2033157                         # 0x1f0605
	.size	generate87.tail.154, 32

	.type	generate87.tail.155,@object     # @generate87.tail.155
	.p2align	5, 0x0
generate87.tail.155:
	.quad	0                               # 0x0
	.quad	2033158                         # 0x1f0606
	.quad	2033408                         # 0x1f0700
	.quad	2033409                         # 0x1f0701
	.size	generate87.tail.155, 32

	.type	generate87.tail.156,@object     # @generate87.tail.156
	.p2align	5, 0x0
generate87.tail.156:
	.quad	0                               # 0x0
	.quad	2033410                         # 0x1f0702
	.quad	2033411                         # 0x1f0703
	.quad	2033412                         # 0x1f0704
	.size	generate87.tail.156, 32

	.type	generate87.tail.157,@object     # @generate87.tail.157
	.p2align	5, 0x0
generate87.tail.157:
	.quad	0                               # 0x0
	.quad	2033413                         # 0x1f0705
	.quad	2033414                         # 0x1f0706
	.quad	0                               # 0x0
	.size	generate87.tail.157, 32

	.type	generate87.tail.158,@object     # @generate87.tail.158
	.p2align	5, 0x0
generate87.tail.158:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031628                         # 0x1f000c
	.size	generate87.tail.158, 32

	.type	generate87.tail.159,@object     # @generate87.tail.159
	.p2align	5, 0x0
generate87.tail.159:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031629                         # 0x1f000d
	.size	generate87.tail.159, 32

	.type	generate87.tail.160,@object     # @generate87.tail.160
	.p2align	5, 0x0
generate87.tail.160:
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	2031630                         # 0x1f000e
	.size	generate87.tail.160, 32

	.type	expand87.tail,@object           # @expand87.tail
	.p2align	5, 0x0
expand87.tail:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.size	expand87.tail, 32

	.type	expand87.tail.161,@object       # @expand87.tail.161
	.p2align	5, 0x0
expand87.tail.161:
	.quad	2031620                         # 0x1f0004
	.quad	2031621                         # 0x1f0005
	.quad	2031622                         # 0x1f0006
	.quad	2031872                         # 0x1f0100
	.size	expand87.tail.161, 32

	.type	expand87.tail.162,@object       # @expand87.tail.162
	.p2align	5, 0x0
expand87.tail.162:
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.quad	2031875                         # 0x1f0103
	.quad	2031876                         # 0x1f0104
	.size	expand87.tail.162, 32

	.type	expand87.tail.163,@object       # @expand87.tail.163
	.p2align	5, 0x0
expand87.tail.163:
	.quad	2031877                         # 0x1f0105
	.quad	2031878                         # 0x1f0106
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.size	expand87.tail.163, 32

	.type	expand87.tail.164,@object       # @expand87.tail.164
	.p2align	5, 0x0
expand87.tail.164:
	.quad	2032130                         # 0x1f0202
	.quad	2032131                         # 0x1f0203
	.quad	2032132                         # 0x1f0204
	.quad	2032133                         # 0x1f0205
	.size	expand87.tail.164, 32

	.type	expand87.tail.165,@object       # @expand87.tail.165
	.p2align	5, 0x0
expand87.tail.165:
	.quad	2032134                         # 0x1f0206
	.quad	2032384                         # 0x1f0300
	.quad	2032385                         # 0x1f0301
	.quad	2032386                         # 0x1f0302
	.size	expand87.tail.165, 32

	.type	expand87.tail.166,@object       # @expand87.tail.166
	.p2align	5, 0x0
expand87.tail.166:
	.quad	2032387                         # 0x1f0303
	.quad	2032388                         # 0x1f0304
	.quad	2032389                         # 0x1f0305
	.quad	2032390                         # 0x1f0306
	.size	expand87.tail.166, 32

	.type	expand87.tail.167,@object       # @expand87.tail.167
	.p2align	5, 0x0
expand87.tail.167:
	.quad	2032640                         # 0x1f0400
	.quad	2032641                         # 0x1f0401
	.quad	2032642                         # 0x1f0402
	.quad	2032643                         # 0x1f0403
	.size	expand87.tail.167, 32

	.type	expand87.tail.168,@object       # @expand87.tail.168
	.p2align	5, 0x0
expand87.tail.168:
	.quad	2032644                         # 0x1f0404
	.quad	2032645                         # 0x1f0405
	.quad	2032646                         # 0x1f0406
	.quad	2032896                         # 0x1f0500
	.size	expand87.tail.168, 32

	.type	expand87.tail.169,@object       # @expand87.tail.169
	.p2align	5, 0x0
expand87.tail.169:
	.quad	2032897                         # 0x1f0501
	.quad	2032898                         # 0x1f0502
	.quad	2032899                         # 0x1f0503
	.quad	2032900                         # 0x1f0504
	.size	expand87.tail.169, 32

	.type	expand87.tail.170,@object       # @expand87.tail.170
	.p2align	5, 0x0
expand87.tail.170:
	.quad	2032901                         # 0x1f0505
	.quad	2032902                         # 0x1f0506
	.quad	2033152                         # 0x1f0600
	.quad	2033153                         # 0x1f0601
	.size	expand87.tail.170, 32

	.type	expand87.tail.171,@object       # @expand87.tail.171
	.p2align	5, 0x0
expand87.tail.171:
	.quad	2033154                         # 0x1f0602
	.quad	2033155                         # 0x1f0603
	.quad	2033156                         # 0x1f0604
	.quad	2033157                         # 0x1f0605
	.size	expand87.tail.171, 32

	.type	expand87.tail.172,@object       # @expand87.tail.172
	.p2align	5, 0x0
expand87.tail.172:
	.quad	2033158                         # 0x1f0606
	.quad	2033408                         # 0x1f0700
	.quad	2033409                         # 0x1f0701
	.quad	2033410                         # 0x1f0702
	.size	expand87.tail.172, 32

	.type	expand87.tail.173,@object       # @expand87.tail.173
	.p2align	5, 0x0
expand87.tail.173:
	.quad	2033411                         # 0x1f0703
	.quad	2033412                         # 0x1f0704
	.quad	2033413                         # 0x1f0705
	.quad	2033414                         # 0x1f0706
	.size	expand87.tail.173, 32

	.type	sign87.tail,@object             # @sign87.tail
	.p2align	5, 0x0
sign87.tail:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.size	sign87.tail, 32

	.type	sign87.tail.174,@object         # @sign87.tail.174
	.p2align	5, 0x0
sign87.tail.174:
	.quad	2031620                         # 0x1f0004
	.quad	2031621                         # 0x1f0005
	.quad	2031622                         # 0x1f0006
	.quad	2031872                         # 0x1f0100
	.size	sign87.tail.174, 32

	.type	sign87.tail.175,@object         # @sign87.tail.175
	.p2align	5, 0x0
sign87.tail.175:
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.quad	2031875                         # 0x1f0103
	.quad	2031876                         # 0x1f0104
	.size	sign87.tail.175, 32

	.type	sign87.tail.176,@object         # @sign87.tail.176
	.p2align	5, 0x0
sign87.tail.176:
	.quad	2031877                         # 0x1f0105
	.quad	2031878                         # 0x1f0106
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.size	sign87.tail.176, 32

	.type	sign87.tail.177,@object         # @sign87.tail.177
	.p2align	5, 0x0
sign87.tail.177:
	.quad	2032130                         # 0x1f0202
	.quad	2032131                         # 0x1f0203
	.quad	2032132                         # 0x1f0204
	.quad	2032133                         # 0x1f0205
	.size	sign87.tail.177, 32

	.type	sign87.tail.178,@object         # @sign87.tail.178
	.p2align	5, 0x0
sign87.tail.178:
	.quad	2032134                         # 0x1f0206
	.quad	2032384                         # 0x1f0300
	.quad	2032385                         # 0x1f0301
	.quad	2032386                         # 0x1f0302
	.size	sign87.tail.178, 32

	.type	sign87.tail.179,@object         # @sign87.tail.179
	.p2align	5, 0x0
sign87.tail.179:
	.quad	2032387                         # 0x1f0303
	.quad	2032388                         # 0x1f0304
	.quad	2032389                         # 0x1f0305
	.quad	2032390                         # 0x1f0306
	.size	sign87.tail.179, 32

	.type	sign87.tail.180,@object         # @sign87.tail.180
	.p2align	5, 0x0
sign87.tail.180:
	.quad	2032640                         # 0x1f0400
	.quad	2032641                         # 0x1f0401
	.quad	2032642                         # 0x1f0402
	.quad	2032643                         # 0x1f0403
	.size	sign87.tail.180, 32

	.type	sign87.tail.181,@object         # @sign87.tail.181
	.p2align	5, 0x0
sign87.tail.181:
	.quad	2032644                         # 0x1f0404
	.quad	2032645                         # 0x1f0405
	.quad	2032646                         # 0x1f0406
	.quad	2032896                         # 0x1f0500
	.size	sign87.tail.181, 32

	.type	sign87.tail.182,@object         # @sign87.tail.182
	.p2align	5, 0x0
sign87.tail.182:
	.quad	2032897                         # 0x1f0501
	.quad	2032898                         # 0x1f0502
	.quad	2032899                         # 0x1f0503
	.quad	2032900                         # 0x1f0504
	.size	sign87.tail.182, 32

	.type	sign87.tail.183,@object         # @sign87.tail.183
	.p2align	5, 0x0
sign87.tail.183:
	.quad	2032901                         # 0x1f0505
	.quad	2032902                         # 0x1f0506
	.quad	2033152                         # 0x1f0600
	.quad	2033153                         # 0x1f0601
	.size	sign87.tail.183, 32

	.type	sign87.tail.184,@object         # @sign87.tail.184
	.p2align	5, 0x0
sign87.tail.184:
	.quad	2033154                         # 0x1f0602
	.quad	2033155                         # 0x1f0603
	.quad	2033156                         # 0x1f0604
	.quad	2033157                         # 0x1f0605
	.size	sign87.tail.184, 32

	.type	sign87.tail.185,@object         # @sign87.tail.185
	.p2align	5, 0x0
sign87.tail.185:
	.quad	2033158                         # 0x1f0606
	.quad	2033408                         # 0x1f0700
	.quad	2033409                         # 0x1f0701
	.quad	2033410                         # 0x1f0702
	.size	sign87.tail.185, 32

	.type	sign87.tail.186,@object         # @sign87.tail.186
	.p2align	5, 0x0
sign87.tail.186:
	.quad	0                               # 0x0
	.quad	2033411                         # 0x1f0703
	.quad	2033412                         # 0x1f0704
	.quad	2033413                         # 0x1f0705
	.size	sign87.tail.186, 32

	.type	sign87.tail.188,@object         # @sign87.tail.188
	.p2align	5, 0x0
sign87.tail.188:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.size	sign87.tail.188, 32

	.type	sign87.tail.189,@object         # @sign87.tail.189
	.p2align	5, 0x0
sign87.tail.189:
	.quad	2033414                         # 0x1f0706
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.quad	0                               # 0x0
	.size	sign87.tail.189, 32

	.type	sign87.tail.190,@object         # @sign87.tail.190
	.p2align	5, 0x0
sign87.tail.190:
	.quad	0                               # 0x0
	.quad	2031620                         # 0x1f0004
	.quad	2031621                         # 0x1f0005
	.quad	2031622                         # 0x1f0006
	.size	sign87.tail.190, 32

	.type	verify87.tail,@object           # @verify87.tail
	.p2align	5, 0x0
verify87.tail:
	.quad	2031616                         # 0x1f0000
	.quad	2031617                         # 0x1f0001
	.quad	2031618                         # 0x1f0002
	.quad	2031619                         # 0x1f0003
	.size	verify87.tail, 32

	.type	verify87.tail.191,@object       # @verify87.tail.191
	.p2align	5, 0x0
verify87.tail.191:
	.quad	2031620                         # 0x1f0004
	.quad	2031621                         # 0x1f0005
	.quad	2031622                         # 0x1f0006
	.quad	2031872                         # 0x1f0100
	.size	verify87.tail.191, 32

	.type	verify87.tail.192,@object       # @verify87.tail.192
	.p2align	5, 0x0
verify87.tail.192:
	.quad	0                               # 0x0
	.quad	2031873                         # 0x1f0101
	.quad	2031874                         # 0x1f0102
	.quad	2031875                         # 0x1f0103
	.size	verify87.tail.192, 32

	.type	verify87.tail.193,@object       # @verify87.tail.193
	.p2align	5, 0x0
verify87.tail.193:
	.quad	0                               # 0x0
	.quad	2031876                         # 0x1f0104
	.quad	2031877                         # 0x1f0105
	.quad	2031878                         # 0x1f0106
	.size	verify87.tail.193, 32

	.type	verify87.tail.194,@object       # @verify87.tail.194
	.p2align	5, 0x0
verify87.tail.194:
	.quad	0                               # 0x0
	.quad	2032128                         # 0x1f0200
	.quad	2032129                         # 0x1f0201
	.quad	2032130                         # 0x1f0202
	.size	verify87.tail.194, 32

	.type	verify87.tail.195,@object       # @verify87.tail.195
	.p2align	5, 0x0
verify87.tail.195:
	.quad	0                               # 0x0
	.quad	2032131                         # 0x1f0203
	.quad	2032132                         # 0x1f0204
	.quad	0                               # 0x0
	.size	verify87.tail.195, 32

	.type	verify87.tail.197,@object       # @verify87.tail.197
	.p2align	5, 0x0
verify87.tail.197:
	.quad	2032133                         # 0x1f0205
	.quad	2032134                         # 0x1f0206
	.quad	2032384                         # 0x1f0300
	.quad	2032385                         # 0x1f0301
	.size	verify87.tail.197, 32

	.type	verify87.tail.198,@object       # @verify87.tail.198
	.p2align	5, 0x0
verify87.tail.198:
	.quad	2032386                         # 0x1f0302
	.quad	2032387                         # 0x1f0303
	.quad	2032388                         # 0x1f0304
	.quad	2032389                         # 0x1f0305
	.size	verify87.tail.198, 32

	.type	verify87.tail.199,@object       # @verify87.tail.199
	.p2align	5, 0x0
verify87.tail.199:
	.quad	2032390                         # 0x1f0306
	.quad	2032640                         # 0x1f0400
	.quad	2032641                         # 0x1f0401
	.quad	2032642                         # 0x1f0402
	.size	verify87.tail.199, 32

	.type	verify87.tail.200,@object       # @verify87.tail.200
	.p2align	5, 0x0
verify87.tail.200:
	.quad	2032643                         # 0x1f0403
	.quad	2032644                         # 0x1f0404
	.quad	2032645                         # 0x1f0405
	.quad	2032646                         # 0x1f0406
	.size	verify87.tail.200, 32

	.type	verify87.tail.201,@object       # @verify87.tail.201
	.p2align	5, 0x0
verify87.tail.201:
	.quad	2032896                         # 0x1f0500
	.quad	2032897                         # 0x1f0501
	.quad	2032898                         # 0x1f0502
	.quad	2032899                         # 0x1f0503
	.size	verify87.tail.201, 32

	.type	verify87.tail.202,@object       # @verify87.tail.202
	.p2align	5, 0x0
verify87.tail.202:
	.quad	2032900                         # 0x1f0504
	.quad	2032901                         # 0x1f0505
	.quad	2032902                         # 0x1f0506
	.quad	2033152                         # 0x1f0600
	.size	verify87.tail.202, 32

	.type	verify87.tail.203,@object       # @verify87.tail.203
	.p2align	5, 0x0
verify87.tail.203:
	.quad	2033153                         # 0x1f0601
	.quad	2033154                         # 0x1f0602
	.quad	2033155                         # 0x1f0603
	.quad	2033156                         # 0x1f0604
	.size	verify87.tail.203, 32

	.type	verify87.tail.204,@object       # @verify87.tail.204
	.p2align	5, 0x0
verify87.tail.204:
	.quad	2033157                         # 0x1f0605
	.quad	2033158                         # 0x1f0606
	.quad	2033408                         # 0x1f0700
	.quad	2033409                         # 0x1f0701
	.size	verify87.tail.204, 32

	.type	verify87.tail.205,@object       # @verify87.tail.205
	.p2align	5, 0x0
verify87.tail.205:
	.quad	0                               # 0x0
	.quad	2033410                         # 0x1f0702
	.quad	2033411                         # 0x1f0703
	.quad	2033412                         # 0x1f0704
	.size	verify87.tail.205, 32

	.type	verify87.tail.207,@object       # @verify87.tail.207
	.p2align	5, 0x0
verify87.tail.207:
	.quad	0                               # 0x0
	.quad	2033413                         # 0x1f0705
	.quad	2033414                         # 0x1f0706
	.quad	0                               # 0x0
	.size	verify87.tail.207, 32

	.section	".note.GNU-stack","",@progbits
	.addrsig
	.addrsig_sym baskingspot_fastpq_mlkem512_encaps_avx512y.tail
	.addrsig_sym nothing
	.addrsig_sym zeros
	.addrsig_sym baskingspot_fastpq_mlkem512_encaps_avx512y.tail.1
	.addrsig_sym baskingspot_fastpq_mlkem512_encaps_avx512y.tail.2
	.addrsig_sym baskingspot_fastpq_mlkem512_encaps_avx512y.tail.3
	.addrsig_sym baskingspot_fastpq_mlkem512_encaps_avx512y.tail.4
	.addrsig_sym baskingspot_fastpq_mlkem512_encaps_prepared_avx512y.tail
	.addrsig_sym baskingspot_fastpq_mlkem512_encaps_prepared_avx512y.tail.5
	.addrsig_sym baskingspot_fastpq_mlkem512_encaps_prepared_avx512y.tail.6
	.addrsig_sym baskingspot_fastpq_mlkem512_decaps_avx512y.tail
	.addrsig_sym baskingspot_fastpq_mlkem512_decaps_avx512y.tail.7
	.addrsig_sym baskingspot_fastpq_mlkem512_decaps_avx512y.tail.8
	.addrsig_sym baskingspot_fastpq_mlkem512_decaps_avx512y.tail.9
	.addrsig_sym baskingspot_fastpq_mlkem512_decaps_avx512y.tail.10
	.addrsig_sym baskingspot_fastpq_mlkem512_decaps_prepared_avx512y.tail
	.addrsig_sym baskingspot_fastpq_mlkem512_decaps_prepared_avx512y.tail.11
	.addrsig_sym baskingspot_fastpq_mlkem512_decaps_prepared_avx512y.tail.12
	.addrsig_sym baskingspot_fastpq_mlkem768_encaps_avx512y.tail
	.addrsig_sym baskingspot_fastpq_mlkem768_encaps_avx512y.tail.13
	.addrsig_sym baskingspot_fastpq_mlkem768_encaps_avx512y.tail.14
	.addrsig_sym baskingspot_fastpq_mlkem768_encaps_avx512y.tail.15
	.addrsig_sym baskingspot_fastpq_mlkem768_encaps_avx512y.tail.16
	.addrsig_sym baskingspot_fastpq_mlkem768_encaps_avx512y.tail.17
	.addrsig_sym baskingspot_fastpq_mlkem768_encaps_prepared_avx512y.tail
	.addrsig_sym baskingspot_fastpq_mlkem768_encaps_prepared_avx512y.tail.18
	.addrsig_sym baskingspot_fastpq_mlkem768_encaps_prepared_avx512y.tail.19
	.addrsig_sym baskingspot_fastpq_mlkem768_decaps_avx512y.tail
	.addrsig_sym baskingspot_fastpq_mlkem768_decaps_avx512y.tail.20
	.addrsig_sym baskingspot_fastpq_mlkem768_decaps_avx512y.tail.21
	.addrsig_sym baskingspot_fastpq_mlkem768_decaps_avx512y.tail.22
	.addrsig_sym baskingspot_fastpq_mlkem768_decaps_avx512y.tail.23
	.addrsig_sym baskingspot_fastpq_mlkem768_decaps_avx512y.tail.24
	.addrsig_sym baskingspot_fastpq_mlkem768_decaps_avx512y.tail.25
	.addrsig_sym baskingspot_fastpq_mlkem768_decaps_prepared_avx512y.tail
	.addrsig_sym baskingspot_fastpq_mlkem768_decaps_prepared_avx512y.tail.26
	.addrsig_sym baskingspot_fastpq_mlkem768_decaps_prepared_avx512y.tail.27
	.addrsig_sym baskingspot_fastpq_mlkem768_decaps_prepared_avx512y.tail.28
	.addrsig_sym baskingspot_fastpq_mlkem1024_encaps_avx512y.tail
	.addrsig_sym baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.29
	.addrsig_sym baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.30
	.addrsig_sym baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.31
	.addrsig_sym baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.32
	.addrsig_sym baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.33
	.addrsig_sym baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.34
	.addrsig_sym baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.35
	.addrsig_sym baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.36
	.addrsig_sym baskingspot_fastpq_mlkem1024_encaps_avx512y.tail.37
	.addrsig_sym baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y.tail
	.addrsig_sym baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y.tail.38
	.addrsig_sym baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y.tail.39
	.addrsig_sym baskingspot_fastpq_mlkem1024_encaps_prepared_avx512y.tail.40
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_avx512y.tail
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.41
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.42
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.43
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.44
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.45
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.46
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.47
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.48
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_avx512y.tail.49
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y.tail
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y.tail.50
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y.tail.51
	.addrsig_sym baskingspot_fastpq_mlkem1024_decaps_prepared_avx512y.tail.52
	.addrsig_sym generate2.tail
	.addrsig_sym generate2.tail.53
	.addrsig_sym generate2.tail.54
	.addrsig_sym prepare2.tail
	.addrsig_sym prepare2.tail.55
	.addrsig_sym generate3.tail
	.addrsig_sym generate3.tail.56
	.addrsig_sym generate3.tail.57
	.addrsig_sym generate3.tail.58
	.addrsig_sym generate3.tail.59
	.addrsig_sym generate3.tail.60
	.addrsig_sym prepare3.tail
	.addrsig_sym prepare3.tail.61
	.addrsig_sym prepare3.tail.62
	.addrsig_sym generate4.tail
	.addrsig_sym generate4.tail.63
	.addrsig_sym generate4.tail.64
	.addrsig_sym generate4.tail.65
	.addrsig_sym generate4.tail.66
	.addrsig_sym generate4.tail.67
	.addrsig_sym generate4.tail.68
	.addrsig_sym generate4.tail.69
	.addrsig_sym generate4.tail.70
	.addrsig_sym generate4.tail.71
	.addrsig_sym prepare4.tail
	.addrsig_sym prepare4.tail.72
	.addrsig_sym prepare4.tail.73
	.addrsig_sym prepare4.tail.74
	.addrsig_sym prepare4.tail.75
	.addrsig_sym generate44.tail
	.addrsig_sym generate44.tail.76
	.addrsig_sym generate44.tail.77
	.addrsig_sym generate44.tail.78
	.addrsig_sym generate44.tail.79
	.addrsig_sym generate44.tail.80
	.addrsig_sym generate44.tail.81
	.addrsig_sym generate44.tail.82
	.addrsig_sym generate44.tail.83
	.addrsig_sym generate44.tail.84
	.addrsig_sym expand44.tail
	.addrsig_sym expand44.tail.85
	.addrsig_sym expand44.tail.86
	.addrsig_sym expand44.tail.87
	.addrsig_sym sign44.tail
	.addrsig_sym sign44.tail.88
	.addrsig_sym sign44.tail.89
	.addrsig_sym sign44.tail.90
	.addrsig_sym sign44.tail.92
	.addrsig_sym sign44.tail.93
	.addrsig_sym verify44.tail
	.addrsig_sym verify44.tail.94
	.addrsig_sym verify44.tail.95
	.addrsig_sym verify44.tail.97
	.addrsig_sym verify44.tail.98
	.addrsig_sym generate65.tail
	.addrsig_sym generate65.tail.101
	.addrsig_sym generate65.tail.102
	.addrsig_sym generate65.tail.103
	.addrsig_sym generate65.tail.104
	.addrsig_sym generate65.tail.105
	.addrsig_sym generate65.tail.106
	.addrsig_sym generate65.tail.107
	.addrsig_sym generate65.tail.108
	.addrsig_sym generate65.tail.109
	.addrsig_sym generate65.tail.110
	.addrsig_sym generate65.tail.111
	.addrsig_sym expand65.tail
	.addrsig_sym expand65.tail.112
	.addrsig_sym expand65.tail.113
	.addrsig_sym expand65.tail.114
	.addrsig_sym expand65.tail.115
	.addrsig_sym expand65.tail.116
	.addrsig_sym expand65.tail.117
	.addrsig_sym expand65.tail.118
	.addrsig_sym sign65.tail
	.addrsig_sym sign65.tail.119
	.addrsig_sym sign65.tail.120
	.addrsig_sym sign65.tail.121
	.addrsig_sym sign65.tail.122
	.addrsig_sym sign65.tail.123
	.addrsig_sym sign65.tail.124
	.addrsig_sym sign65.tail.126
	.addrsig_sym sign65.tail.127
	.addrsig_sym sign65.tail.128
	.addrsig_sym verify65.tail
	.addrsig_sym verify65.tail.129
	.addrsig_sym verify65.tail.130
	.addrsig_sym verify65.tail.131
	.addrsig_sym verify65.tail.134
	.addrsig_sym verify65.tail.135
	.addrsig_sym verify65.tail.136
	.addrsig_sym verify65.tail.137
	.addrsig_sym verify65.tail.138
	.addrsig_sym generate87.tail
	.addrsig_sym generate87.tail.140
	.addrsig_sym generate87.tail.141
	.addrsig_sym generate87.tail.142
	.addrsig_sym generate87.tail.143
	.addrsig_sym generate87.tail.144
	.addrsig_sym generate87.tail.145
	.addrsig_sym generate87.tail.146
	.addrsig_sym generate87.tail.147
	.addrsig_sym generate87.tail.148
	.addrsig_sym generate87.tail.149
	.addrsig_sym generate87.tail.150
	.addrsig_sym generate87.tail.151
	.addrsig_sym generate87.tail.152
	.addrsig_sym generate87.tail.153
	.addrsig_sym generate87.tail.154
	.addrsig_sym generate87.tail.155
	.addrsig_sym generate87.tail.156
	.addrsig_sym generate87.tail.157
	.addrsig_sym generate87.tail.158
	.addrsig_sym generate87.tail.159
	.addrsig_sym generate87.tail.160
	.addrsig_sym expand87.tail
	.addrsig_sym expand87.tail.161
	.addrsig_sym expand87.tail.162
	.addrsig_sym expand87.tail.163
	.addrsig_sym expand87.tail.164
	.addrsig_sym expand87.tail.165
	.addrsig_sym expand87.tail.166
	.addrsig_sym expand87.tail.167
	.addrsig_sym expand87.tail.168
	.addrsig_sym expand87.tail.169
	.addrsig_sym expand87.tail.170
	.addrsig_sym expand87.tail.171
	.addrsig_sym expand87.tail.172
	.addrsig_sym expand87.tail.173
	.addrsig_sym sign87.tail
	.addrsig_sym sign87.tail.174
	.addrsig_sym sign87.tail.175
	.addrsig_sym sign87.tail.176
	.addrsig_sym sign87.tail.177
	.addrsig_sym sign87.tail.178
	.addrsig_sym sign87.tail.179
	.addrsig_sym sign87.tail.180
	.addrsig_sym sign87.tail.181
	.addrsig_sym sign87.tail.182
	.addrsig_sym sign87.tail.183
	.addrsig_sym sign87.tail.184
	.addrsig_sym sign87.tail.185
	.addrsig_sym sign87.tail.186
	.addrsig_sym sign87.tail.188
	.addrsig_sym sign87.tail.189
	.addrsig_sym sign87.tail.190
	.addrsig_sym verify87.tail
	.addrsig_sym verify87.tail.191
	.addrsig_sym verify87.tail.192
	.addrsig_sym verify87.tail.193
	.addrsig_sym verify87.tail.194
	.addrsig_sym verify87.tail.195
	.addrsig_sym verify87.tail.197
	.addrsig_sym verify87.tail.198
	.addrsig_sym verify87.tail.199
	.addrsig_sym verify87.tail.200
	.addrsig_sym verify87.tail.201
	.addrsig_sym verify87.tail.202
	.addrsig_sym verify87.tail.203
	.addrsig_sym verify87.tail.204
	.addrsig_sym verify87.tail.205
	.addrsig_sym verify87.tail.207
