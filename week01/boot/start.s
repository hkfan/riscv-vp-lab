        .text
        .global _start
_start:
        addi    t1, zero, 15
        addi    t2, zero, 27
        add     a0, t1, t2      # a0 = t1 + t2
        li      a1, 42          # check if the sum is 42
        beq     a0, a1, pass    # if t0 == t1 then target
stop:   j       stop
pass:
        li      a1, 0x100000    # SiFive test finisher MMIO address
        li      a2, 0x5555      # FINISHER_PASS (use 0x3333 for FAIL)
        sw      a2, 0(a1)       # Triggers immediate QEMU exit with code 0
