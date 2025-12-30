OUTPUT_ARCH(riscv)
ENTRY(_start)

BASE_ADDRESS = 0x80200000;
_stack_size = 0x2000;

SECTIONS
{
    /* Load the kernel at this address: "." means the current address */
    . = BASE_ADDRESS;

    kernel_start = .;

    . = ALIGN(4K);

    text_start = .;
    .text : {
        PROVIDE( _text = ABSOLUTE(.) );
        /* Initialization code segment */
        KEEP( *(.text.start) )
        *(.text.unlikely .text.unlikely.*)
        *(.text.startup .text.startup.*)
        /* Normal code segment */
        *(.text .text.*)
        . = ALIGN(0x1000);
        _trampoline = .;
        . += 1;
        *(trampsec)
        . = ALIGN(0x1000);
        ASSERT(. - _trampoline == 0x1000, "error: trampoline larger than one page");
        PROVIDE(etext = .);
    }

    . = ALIGN(4K);
    rodata_start = .;
    .rodata : {
        srodata = .;
        *(.rodata .rodata.*)
        erodata = .;
    }

    . = ALIGN(4K);
    data_start = .;
    .data : {
        sdata = .;
        *(.data .data.*)
        /* Have _gp point to middle of sdata/sbss to maximize displacement range */
        . = ALIGN(8);
        PROVIDE( __global_pointer$ = ABSOLUTE(.) + 0x800);
        /* Read-only small data segment (.srodata segment) */
        . = ALIGN(8);
        edata = .;
    }

    . = ALIGN(4K);
    bss_start = .;
    .bss : {
	    *(.bss.stack)
        sbss_clear = .;
        *(.sbss .bss .bss.*)
        ebss_clear = .;
    }
    PROVIDE(end = .);

    . = ALIGN(4K);
    PROVIDE(kernel_end = .);

    /* Leave 2 holes for stack & TLS, the size can set in kconfig */
    . += 0x1000;

    PROVIDE(_buffer_start = .);
    PROVIDE(_buffer_end = _buffer_start + 100 * 1024);
    PROVIDE( _heap_start = _buffer_end);
    /* Heap end is at the end of memory, the memory size can set in kconfig */
    PROVIDE( _heap_end = _ram_end );
}
