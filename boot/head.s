.section .text
.global _start
_start:
    # Disable interrupts
    csrw sie, zero

    # Set up stack pointer
    la sp, stack_top

    # Jump to main
    call main

    # Loop forever if main returns
loop:
    j loop

.section .bss
.align 4
stack_bottom:
    .skip 4096
stack_top:
