.section .text.init
.global _start

_start:
    /* 1. Initialize stack pointer from linker symbol */
    la      sp, _stack_top

    /* 2. Zero-initialize the .bss section */
    la      t0, _bss_start
    la      t1, _bss_end
bss_clear_loop:
    bgeu    t0, t1, bss_clear_done
    sb      zero, 0(t0)
    addi    t0, t0, 1
    j       bss_clear_loop
bss_clear_done:

    /* 3. Call C entry point */
    call    main

    /* 4. Trap if main ever returns */
halt:
    wfi
    j       halt
