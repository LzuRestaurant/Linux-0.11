.section .text
.global system_call
.global timer_interrupt
.global trap_handler
.global ret_from_sys_call

.align 4
trap_handler:
    # Save context
    addi sp, sp, -256
    sd ra, 0(sp)
    sd sp, 8(sp)
    sd gp, 16(sp)
    sd tp, 24(sp)
    sd t0, 32(sp)
    sd t1, 40(sp)
    sd t2, 48(sp)
    sd s0, 56(sp)
    sd s1, 64(sp)
    sd a0, 72(sp)
    sd a1, 80(sp)
    sd a2, 88(sp)
    sd a3, 96(sp)
    sd a4, 104(sp)
    sd a5, 112(sp)
    sd a6, 120(sp)
    sd a7, 128(sp)
    sd s2, 136(sp)
    sd s3, 144(sp)
    sd s4, 152(sp)
    sd s5, 160(sp)
    sd s6, 168(sp)
    sd s7, 176(sp)
    sd s8, 184(sp)
    sd s9, 192(sp)
    sd s10, 200(sp)
    sd s11, 208(sp)
    sd t3, 216(sp)
    sd t4, 224(sp)
    sd t5, 232(sp)
    sd t6, 240(sp)

    # Check scause
    csrr t0, scause
    blt t0, zero, is_interrupt

    # Exception (Syscall is 8)
    li t1, 8
    beq t0, t1, handle_syscall
    
    # Other exceptions
    j handle_exception

is_interrupt:
    # Check for timer (bit 63 set, cause 5 for S-mode timer)
    # We just check the lower bits
    slli t0, t0, 1
    srli t0, t0, 1
    li t1, 5
    beq t0, t1, handle_timer
    j handle_other_interrupt

handle_syscall:
    # Syscall number in a7
    # Arguments in a0-a5
    # Call sys_call_table[a7]
    
    # Advance sepc by 4 (instruction size)
    csrr t0, sepc
    addi t0, t0, 4
    csrw sepc, t0

    la t0, sys_call_table
    slli t1, a7, 3 # index * 8
    add t0, t0, t1
    ld t0, 0(t0)
    jalr t0
    
    # Save return value a0
    sd a0, 72(sp)
    
    j ret_from_trap

handle_timer:
    csrr t0, sstatus
    andi t0, t0, 0x100 # SPP bit
    bnez t0, 1f
    li a0, 3 # User
    j 2f
1:
    li a0, 0 # Kernel
2:
    call do_timer
    j ret_from_trap

handle_exception:
    # Infinite loop for now
    j handle_exception

handle_other_interrupt:
    j ret_from_trap

ret_from_trap:
ret_from_sys_call:
    # Restore context
    ld ra, 0(sp)
    # sp is restored last
    ld gp, 16(sp)
    ld tp, 24(sp)
    ld t0, 32(sp)
    ld t1, 40(sp)
    ld t2, 48(sp)
    ld s0, 56(sp)
    ld s1, 64(sp)
    ld a0, 72(sp)
    ld a1, 80(sp)
    ld a2, 88(sp)
    ld a3, 96(sp)
    ld a4, 104(sp)
    ld a5, 112(sp)
    ld a6, 120(sp)
    ld a7, 128(sp)
    ld s2, 136(sp)
    ld s3, 144(sp)
    ld s4, 152(sp)
    ld s5, 160(sp)
    ld s6, 168(sp)
    ld s7, 176(sp)
    ld s8, 184(sp)
    ld s9, 192(sp)
    ld s10, 200(sp)
    ld s11, 208(sp)
    ld t3, 216(sp)
    ld t4, 224(sp)
    ld t5, 232(sp)
    ld t6, 240(sp)
    
    addi sp, sp, 256
    sret

# Dummy symbols for now
system_call:
timer_interrupt:
    j trap_handler

.global sys_fork
sys_fork:
    addi sp, sp, -16
    sd ra, 0(sp)
    call find_empty_process
    blt a0, zero, 1f
    mv a1, sp
    addi a1, a1, 16
    call copy_process
1:
    ld ra, 0(sp)
    addi sp, sp, 16
    ret

.global sys_execve
sys_execve:
    mv a3, sp
    call do_execve
    ret
