#ifndef _ASM_SYSTEM_H
#define _ASM_SYSTEM_H

#define move_to_user_mode() \
do { \
    unsigned long x; \
    asm volatile ( \
        "csrr %0, sstatus\n\t" \
        "li t0, ~0x100\n\t" \
        "and %0, %0, t0\n\t" \
        "ori %0, %0, 0x20\n\t" \
        "csrw sstatus, %0\n\t" \
        "la t0, 1f\n\t" \
        "csrw sepc, t0\n\t" \
        "sret\n\t" \
        "1:\n\t" \
        : "=&r" (x) : : "t0", "memory" ); \
} while (0)

#define sti() __asm__ volatile ("csrsi sstatus, 2")
#define cli() __asm__ volatile ("csrci sstatus, 2")
#define nop() __asm__ volatile ("nop")
#define iret() __asm__ volatile ("sret")

#define _set_gate(gate_addr,type,dpl,addr) 
#define set_intr_gate(n,addr) 
#define set_trap_gate(n,addr) 
#define set_system_gate(n,addr) 
#define _set_seg_desc(gate_addr,type,dpl,base,limit) 

#endif
