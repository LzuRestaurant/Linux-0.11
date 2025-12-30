#ifndef _ASM_PTRACE_H
#define _ASM_PTRACE_H

struct pt_regs {
    long ra;
    long sp;
    long gp;
    long tp;
    long t0;
    long t1;
    long t2;
    long s0;
    long s1;
    long a0;
    long a1;
    long a2;
    long a3;
    long a4;
    long a5;
    long a6;
    long a7;
    long s2;
    long s3;
    long s4;
    long s5;
    long s6;
    long s7;
    long s8;
    long s9;
    long s10;
    long s11;
    long t3;
    long t4;
    long t5;
    long t6;
    long sepc;
    long sstatus;
    long stval;
    long scause;
    long orig_a0;
};

#endif
