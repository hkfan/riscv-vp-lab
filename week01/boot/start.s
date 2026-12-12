        .text
        .global _start
_start:
        addi    t1, zero, 15
        addi    t2, zero, 27
        add     a0, t1, t2      # a0 = t1 + t2
stop:   j       stop

    
    
