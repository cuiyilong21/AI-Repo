/*
 * Minimal startup for Nuclei N205 (RV32IMAC)
 * - Sets up the stack pointer
 * - Clears .bss
 * - Jumps to main
 */

    .section .init, "ax"
    .globl _start
    .type _start, @function

_start:
    /* Initialize stack pointer */
    la      sp, _stack_end

    /* Clear .bss section */
    la      t0, __bss_start
    la      t1, __bss_end
1:
    bgeu    t0, t1, 2f
    sw      zero, 0(t0)
    addi    t0, t0, 4
    j       1b
2:

    /* Jump to main */
    call    main

    /* If main returns, loop forever */
dead_loop:
    wfi
    j       dead_loop

    .size _start, . - _start
    .end
