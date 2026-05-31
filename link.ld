/* Linker script for N205 minimal firmware - QEMU virt machine */
/* RISC-V 32-bit, RV32IMAC */

OUTPUT_ARCH(riscv)
ENTRY(_start)

MEMORY
{
    /* QEMU virt: DRAM at 0x80000000, 128MB */
    DRAM (rwx) : ORIGIN = 0x80000000, LENGTH = 128M
}

_stack_size = 4K;

SECTIONS
{
    . = ORIGIN(DRAM);

    .text : ALIGN(4) {
        KEEP(*(.init))
        *(.text*)
    } > DRAM

    .rodata : ALIGN(4) {
        *(.rodata*)
    } > DRAM

    .data : ALIGN(4) {
        *(.data*)
    } > DRAM

    .bss : ALIGN(4) {
        __bss_start = .;
        *(.bss*)
        *(COMMON)
        . = ALIGN(4);
        __bss_end = .;
    } > DRAM

    .stack (NOLOAD) : ALIGN(16) {
        . += _stack_size;
        . = ALIGN(16);
        _stack_end = .;
    } > DRAM

    _end = .;
}
