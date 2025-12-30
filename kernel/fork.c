#include <errno.h>
#include <linux/sched.h>
#include <linux/kernel.h>
#include <asm/system.h>
#include <linux/mm.h>
#include <asm/ptrace.h>

long last_pid=0;

extern void write_verify(unsigned long address);

void verify_area(void * addr,int size)
{
    // Stub
}

int copy_mem(int nr,struct task_struct * p)
{
    // Stub for RISC-V VM
    return 0;
}



int find_empty_process(void)
{
	int i;

	repeat:
		if ((++last_pid)<0) last_pid=1;
		for(i=0 ; i<NR_TASKS ; i++)
			if (task[i] && task[i]->pid == last_pid) goto repeat;
	for(i=1 ; i<NR_TASKS ; i++)
		if (!task[i])
			return i;
	return -EAGAIN;
}

int copy_process(int nr, long *regs_ptr)
{
    struct pt_regs *regs = (struct pt_regs *)regs_ptr;
    struct task_struct *p;
    int i;
    struct file *f;

    p = (struct task_struct *) get_free_page();
    if (!p)
        return -EAGAIN;
    task[nr] = p;
    *p = *current;
    p->state = TASK_UNINTERRUPTIBLE;
    p->pid = last_pid;
    p->father = current->pid;
    p->counter = p->priority;
    p->signal = 0;
    p->alarm = 0;
    p->leader = 0;
    p->utime = p->stime = 0;
    p->cutime = p->cstime = 0;
    p->start_time = jiffies;

    long *new_stack = (long *)(PAGE_SIZE + (long)p);
    new_stack -= sizeof(struct pt_regs) / sizeof(long);
    struct pt_regs *child_regs = (struct pt_regs *)new_stack;
    *child_regs = *regs;
    child_regs->a0 = 0; // Child returns 0

    p->tss.sp = (long)child_regs;
    extern void ret_from_sys_call(void);
    p->tss.ra = (long)ret_from_sys_call;

    if (copy_mem(nr,p)) {
        task[nr] = NULL;
        free_page((long) p);
        return -EAGAIN;
    }

    for (i=0; i<NR_OPEN;i++)
        if ((f=p->filp[i]))
            f->f_count++;
    if (current->pwd)
        current->pwd->i_count++;
    if (current->root)
        current->root->i_count++;
    if (current->executable)
        current->executable->i_count++;

    p->state = TASK_RUNNING;
    return last_pid;
}
