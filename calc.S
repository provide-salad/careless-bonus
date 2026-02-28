// A simple program that calculates the sum of two nonnegative integers, modulo 340282366920938463463374607431768211456.

#include <sys/syscall.h>

.global _start
_start:
	movl	$SYS_write,%eax
	movl	$2,%edi			// STDERR_FILENO
	movl	$str0,%esi
	movl	$.L.str0,%edx
	syscall
	xorq	%r12,%r12
	movl	$10,%r8d
	movq	%r12,%r13
	xorl	%edi,%edi		// STDIN_FILENO
	movl	$.bss,%esi
1:
	movl	$1,%edx
	movl	%edi,%eax		// SYS_read
	syscall
	cmpl	%edx,%eax
	jl	err
	movzbl	(%esi),%ecx
	cmpb	$'\n,%cl
	je	1f
	subb	$'0,%cl
	movq	%r12,%rax
	mulq	%r8
	movq	%rax,%r12
	imulq	%r8,%r13
	addq	%rcx,%r12
	adcq	%rdx,%r13
	jmp	1b
1:
	movl	$SYS_write,%eax
	movl	$2,%edi			// STDERR_FILENO
	movl	$str1,%esi
	movl	$.L.str1,%edx
	syscall
	xorq	%r14,%r14
	xorl	%edi,%edi		// STDIN_FILENO
	movq	%r15,%r15
	movl	$.bss,%esi
1:
	movl	$1,%edx
	movl	%edi,%eax		// SYS_read
	syscall
	cmpl	%edi,%eax
	jl	err
	movzbl	(%esi),%ecx
	cmpb	$'\n,%cl
	je	1f
	subb	$'0,%cl
	movq	%r14,%rax
	mulq	%r8
	movq	%rax,%r14
	imulq	%r8,%r15
	addq	%rcx,%r14
	adcq	%rdx,%r15
	jmp	1b
1:
	addq	%r14,%r12
	adcq	%r15,%r13
	movabsq	$0xcccccccccccccccd,%r8	// Magic number stolen from GCC and credit goes to them
	xorl	%r9d,%r9d
1:
br:
	// I should put comments here so I don't forget what this was supposed to do
	movq	%r13,%rax		// "The best way to divide
	mulq	%r8			// is to multiply...
	shrq	$3,%rdx			// and shift" --ChatGPT
	imulq	$-10,%rdx,%rdi
	leal	(%r13,%rdi,1),%ecx	// High remainder goes in %ecx
	movq	%rdx,%r13		// High quotient goes in %r13
	movq	%r12,%rax
	mulq	%r8			// Multiply
	shrq	$3,%rdx			// Shift
	imulq	$-10,%rdx,%rsi
	addq	%r12,%rsi		// "Low remainder" goes in %rsi
	movzbl	(rtab + 80)(%ecx),%edi	// Correction remainder goes in %edi
	addq	rtab(,%ecx,8),%rdx	// Correction quotient added to %r12
	movzbl	(rtab + 90)(%esi,%edi,1),%eax	// Correction quotient goes in %eax
	leaq	(%rdx,%rax,1),%r12	// Low quotient goes in %r12
	movzbw	(rtab + 110)(%esi,%edi,1),%cx	// Corrected remainder goes in %dx
	addb	$'0,%cl
	pushw	%cx
	incl	%r9d
	testq	%r12,%r12
	setzb	%cl
	testq	%r13,%r13
	setzb	%ch
	testb	%cl,%ch
	jz	1b
	movl	$1,%edi			// STDOUT_FILENO
	movl	$.bss,%esi
	movl	%edi,%edx
1:
	movl	$SYS_write,%eax
	popw	%cx
	movb	%cl,(%esi)
	syscall
	decl	%r9d
	jnz	1b
	movl	$SYS_write,%eax
	movl	$nl,%esi
	syscall
err:
	movl	$SYS_exit,%eax
	syscall

str0:
	.ascii "FIRST NUMBER"
	.set .L.str0,. - str0
str1:
	.ascii "SECOND NUMBER"
	.set .L.str1,. - str1
nl:
	.byte '\n

rtab:
	.quad 0x0000000000000000
	.quad 0x1999999999999999
	.quad 0x3333333333333333
	.quad 0x4ccccccccccccccc
	.quad 0x6666666666666666
	.quad 0x8000000000000000
	.quad 0x9999999999999999
	.quad 0xb333333333333333
	.quad 0xcccccccccccccccc
	.quad 0xe666666666666666
	.byte 0,6,2,8,4,0,6,2,8,4
.rept 10
	.byte 0
.endr
.rept 10
	.byte 1
.endr
.rept 2
.irpc	c,0123456789
	.byte \c
.endr
.endr

.bss
	.zero 1
