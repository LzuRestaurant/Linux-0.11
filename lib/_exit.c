/*
 *  linux/lib/_exit.c
 *
 *  (C) 1991  Linus Torvalds
 */

#define __LIBRARY__
#include <unistd.h>

void _exit(int exit_code)
{
	register long __a7 __asm__("a7") = __NR_exit;
	register long __a0 __asm__("a0") = (long)exit_code;
	__asm__ volatile ("ecall" : : "r"(__a7), "r"(__a0) : "memory");
	while(1);
}
