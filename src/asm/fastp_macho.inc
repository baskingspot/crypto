.macro symbol name
	.globl _baskingspot_\name
	.private_extern _baskingspot_\name
	.p2align 5
_baskingspot_\name:
.endm
.macro endsymbol name
.endm
.macro late
	.text
.endm
.macro place name /* an entry of its own would let the linker part the text */
	.globl _baskingspot_\name
	.private_extern _baskingspot_\name
	.alt_entry _baskingspot_\name
0:	.set _baskingspot_\name, 0b
.endm
.macro rodata
	.section __TEXT, __const
.endm
/* Empty: LLVM before 17 cannot compute the distances of elf.inc here. */
.macro gap n
.endm
.macro address reg, name
	adrp \reg, \name@PAGE
	add \reg, \reg, \name@PAGEOFF
.endm
