// Shared ELF / Mach-O assembly macros for aarch64 kernels.
#ifndef BASKINGSPOT_ARMV8_PLATFORM_H
#define BASKINGSPOT_ARMV8_PLATFORM_H

#if defined(__APPLE__)
#define ASM_SYM(name) _##name
#define ASM_LOCAL(name) L##name
#define ASM_RODATA .section __TEXT,__const
#define ASM_FUNC_GLOBAL(name) \
	.globl	_##name %% \
	.private_extern	_##name
#define ASM_FUNC_TYPE(name)
#define ASM_FUNC_SIZE(name)
#define ASM_OBJ_TYPE(name)
#define ASM_OBJ_SIZE(name)
#define ASM_ADRP(reg, sym) adrp reg, sym@PAGE
#define ASM_ADD_LO12(reg, sym) add reg, reg, sym@PAGEOFF
#define ASM_GNU_STACK
#else
#define ASM_SYM(name) name
#define ASM_LOCAL(name) .L##name
#define ASM_RODATA .section .rodata
#define ASM_FUNC_GLOBAL(name) \
	.globl	name ; \
	.hidden	name ; \
	.type	name,%function
#define ASM_FUNC_TYPE(name) .type name,%function
#define ASM_FUNC_SIZE(name) .size name,.-name
#define ASM_OBJ_TYPE(name) .type name,%object
#define ASM_OBJ_SIZE(name) .size name,.-name
#define ASM_ADRP(reg, sym) adrp reg, sym
#define ASM_ADD_LO12(reg, sym) add reg, reg, :lo12:sym
#define ASM_GNU_STACK .section .note.GNU-stack,"",%progbits
#endif

#endif
