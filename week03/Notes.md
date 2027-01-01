# Week 3
12/20/2026 - 12/26/2026

## Reading Assignment
### RISC-V ELF psABI Specification (Procedure Calling Convention): 
* Official register roles

It is from Table 1. Integer register convention
| Name | ABI Mnemonic |	Meaning	| Preserved across calls? |
| --- | --- | --- | --- |
| x0 | zero | Zero | — (Immutable) |
| x1 | ra | Return address | No |
| x2 | sp  | Stack pointer | Yes |
| x3 | gp | Global pointer | — (Unallocatable) |
| x4 | tp | Thread pointer | — (Unallocatable) |
| x5 - x7 | t0 - t2 | Temporary registers | No |
| x8 - x9 | s0 - s1 | Callee-saved registers | Yes |
| x10 - x17 | a0 - a7 | Argument registers | No |
| x18 - x27 | s2 - s11 | Callee-saved registers | Yes |
| x28 - x31 | t3 - t6 | Temporary registers | No |

* Procedures should not modify the integer registers tp and gp (They need to be saved)
* Frame pointer is optional. If a frame pointer exists, it must reside in x8 (s0); the register remains callee-saved.

TBD - Floating point register roles
TBD - vector register roles

* caller/callee-saved rules

* frame conventions.

### Cornell CS 3410 — Calling Conventions: 
* Clear breakdown of a0–a7, - argument registers
* ra, - return address
* s0–s11, 
* call/ret pseudo-instructions.

Calling a function is a multi-step process, and it requires collaboration between both the caller code and the callee code (the function being called). At a high level, every function call needs to follow these steps:

1. The caller puts arguments in a place where the callee function can access them. (a0-a7)
2. The caller transfers control to the callee (i.e., it jumps to the first instruction in the function).
3. The function(callee) creates a stack frame to hold its own local variables.
*How to Create a Stack Frame*
4. The function(callee) actually does stuff: i.e., the function body.
5. The function puts the return value in a place where caller can access it(a0-a1). It also restores any registers it used to the state the caller expects(Registers s0 through s11 (a.k.a. x8, x9, and x18 through x27) are callee-saved registers.). And finally, it releases the stack frame that holds its local variables.
*How to release the stack frame*
6. The callee returns control to the caller (i.e., jumps to the next instruction in the caller right after the function call). (ra - return address)

Example
```
i = mult(i, k);
m = mult(i, i);
```

Assembly
```
mv a0, <register containing i>;
mv a1, <register containing k>;
call mult;
mv <register containing i>, a0;

mv a0, <register containing i>;
mv a1, <register containing i>;
call mult;
mv <register containing m>, a0;
```

```
call is the pseudo code of
jal ra, <label> with auipc instruction to support large pc jump

ret is the pseudo code of
jr ra
```

Register sp (a.k.a. x2) contains the address of the bottom (the smallest address) of the current stack frame
* At the beginning of the function, it will move sp downward to make space for its own stack frame. Remember, this stack frame will contain the function’s local variables.
* During the execution of the function, it will use (positive) offsets on sp to locate each of its local variables. So you’ll see stuff like ld a7, 16(sp) and sd a9, 40(sp) to load and store local variables using offsets from sp.
* At the end of the function, before it returns, it will move sp back up to wherever it used to be, “destroying” its stack frame. No memory literally gets destroyed, of course, but adjusting sp back to its pre-call value indicates that we’re done using all our local variables, and it lets the caller locate its own stack frame.
* More than eight arguments. Arguments that do not fit in registers go on the stack in 8-byte slots. The caller stores them at the bottom of its own frame, so that on entry to the callee the ninth argument is at 0(sp), the tenth at 8(sp), and so on upwards. The last section shows GCC doing exactly this.

Example :
```
func_label:
  addi sp, sp, -8
  ...
  addi sp, sp, 8
  ret
```

### SFU CS 295 — Understanding RISC-V Calling Convention:
* Walkthrough of prologue/epilogue mechanics 
```
def prologue() :
  decrement sp by num s registers + local var space
  Store any saved registers used
  Store ra if a function call is made
```

```
def epilogue() :
Reload any saved registers used
Reload ra (if necessary)
Increment sp back to previous value
Jump back to return address
```

* Why t vs. s registers behave differently across calls.
All s registers will have the same value exiting the function that they did
entering.
* t registers hold temporary values that do not persist after function calls

### Bare-Metal Startup & crt0 Concepts: 

This is valuable source of reference. Many of the project is copy from the site.

* Practical examples of stack setup, .bss clearing, and C/C++ runtime handoff.

Stack Setup 
- Add the following in the linker script
- The size of the stack is 0x10000 align with 16 bits
```
    .bss : {
        . = ALIGN(8);
        __bss_start = .;
        *(.sbss .sbss.*) *(.bss .bss.*) *(COMMON)
        . = ALIGN(8);
        __bss_end = .;
    } > RAM
    . = ALIGN(16);
    __stack_top = . + 0x10000;
```

.bss clearing - 
Add the following in the start code to clear the .bss region
```
        la   t0, __bss_start     # C expects zeroed globals
        la   t1, __bss_end
label1:      bgeu t0, t1, label2
        sd   zero, 0(t0)
        addi t0, t0, 8
        j    label1
label2:      call main`
```
C++
Using Call main

```
call main
```

### Modern C++ for Bare-Metal RISC-V — Startup
* RISC-V does not define a standard entry point or reset vector. 
* For SiFive’s core we can locate the entry code in the linker section .text.metal.init.enter, but this will change for other RISC-V cores.
* The stack pointer sp needs to be initialized manually with a move to the register.
* Global pointer gp to be configured with a location,_global_pointer$, from the
linker script.

Step:
Enter -> setup SP and GP -> Start -> Can use some C to initalize BSS and Data -> move code to SRAM to improve performance


## Coding

The coding task is similar to week02

### New thing learned
Command to shutdown QEMU in GDB
```
(gdb) monitor quite
(gdb) monitor system_powerdown
```

Command to display variables 
```
(gdb) print /x g_counter
```

Command to dump the assembly code
```
riscv64-elf-objdump -d firmware.elf
```

C Code Walk Through 
```
#include <stdint.h>

// Initialized global
// Placed in .data
uint32_t g_seed = 0xA5A55A5A;

// Uninitialized globals
// Placed in .bss (must be zeroed by start.s)
uint32_t g_counter;
uint8_t g_scratch[128];

void accumulate(uint32_t x) {
    g_counter += x ;
}

int main(void) {
    for (int i = 0 ; i < 128 ; i++) {
        g_scratch[i] = i ;
    }
    for (int i = 0 ; i < 128 ; i++) {
        accumulate(g_scratch[i]) ;
    }
    return 0;
}
```

### Assembly Code Walk Through
Set Up Stack Pointer and load Global Data value to t0
```
80000000 <_start>:
80000000:	00004117          	auipc	sp,0x4
80000004:	1b010113          	addi	sp,sp,432 # 800041b0 <_stack_top>
80000008:	00000297          	auipc	t0,0x0
8000000c:	11828293          	addi	t0,t0,280 # 80000120 <g_scratch>
80000010:	00000317          	auipc	t1,0x0
80000014:	19430313          	addi	t1,t1,404 # 800001a4 <_bss_end>
```
Clear BSS region to 0
```
80000018 <bss_clear_loop>:
80000018:	0062f863          	bgeu	t0,t1,80000028 <bss_clear_done>
8000001c:	00028023          	sb	zero,0(t0)
80000020:	00128293          	addi	t0,t0,1
80000024:	ff5ff06f          	j	80000018 <bss_clear_loop>
```

Jump to Main. Halt after return from Main
```
80000028 <bss_clear_done>:
80000028:	04c000ef          	jal	80000074 <main>

8000002c <halt>:
8000002c:	10500073          	wfi
80000030:	ffdff06f          	j	8000002c <halt>
```

Accumulate Helper Function
* s0 Frame Pointer = Old Stack Pointer = sp + 32
* sp + 28 (s0 - 16) = Store the caller Frame Pointer
* sp + 12 (s0 - 20) = Local Variable x from the first argument x
* sp (Stack Pointer)
* Load g_counter to a4 first (0x8000004c)
* Then get the first argument and add it (0x80000054)
* Store is back to g_counter  (0x80000060)
```
80000034 <accumulate>:
80000034:	fe010113          	addi	sp,sp,-32
80000038:	00812e23          	sw	s0,28(sp)
8000003c:	02010413          	addi	s0,sp,32
80000040:	fea42623          	sw	a0,-20(s0)
80000044:	00000797          	auipc	a5,0x0
80000048:	15c78793          	addi	a5,a5,348 # 800001a0 <g_counter>
8000004c:	0007a703          	lw	a4,0(a5)
80000050:	fec42783          	lw	a5,-20(s0)
80000054:	00f70733          	add	a4,a4,a5
80000058:	00000797          	auipc	a5,0x0
8000005c:	14878793          	addi	a5,a5,328 # 800001a0 <g_counter>
80000060:	00e7a023          	sw	a4,0(a5)
80000064:	00000013          	nop
```

Retore the Old Frame Pointer and Stack Pointer
```
80000068:	01c12403          	lw	s0,28(sp)
8000006c:	02010113          	addi	sp,sp,32
80000070:	00008067          	ret
```

Main Function
* Subtrate 32 byte from stack (8 unint_32)
* s0 is pointed to the top of the stack = sp + 32
* sp + 28 (s0 - 4) = ra (The caller ra)
* sp + 24 (s0 - 8) = s0 (The caller s0)
* sp + 12 (s0 -20) - seems to be the local variable i of the first loop
* sp + 8 (s0 - 24) - seems to be the local variable i of the second loop
sp 
```
80000074 <main>:
80000074:	fe010113          	addi	sp,sp,-32
80000078:	00112e23          	sw	ra,28(sp)
8000007c:	00812c23          	sw	s0,24(sp)
80000080:	02010413          	addi	s0,sp,32
80000084:	fe042623          	sw	zero,-20(s0)
80000088:	02c0006f          	j	800000b4 <main+0x40>
8000008c:	fec42783          	lw	a5,-20(s0)
80000090:	0ff7f713          	zext.b	a4,a5
80000094:	00000697          	auipc	a3,0x0
80000098:	08c68693          	addi	a3,a3,140 # 80000120 <g_scratch>
8000009c:	fec42783          	lw	a5,-20(s0)
800000a0:	00f687b3          	add	a5,a3,a5
800000a4:	00e78023          	sb	a4,0(a5)
800000a8:	fec42783          	lw	a5,-20(s0)
800000ac:	00178793          	addi	a5,a5,1
800000b0:	fef42623          	sw	a5,-20(s0)
800000b4:	fec42703          	lw	a4,-20(s0)
800000b8:	07f00793          	li	a5,127
800000bc:	fce7d8e3          	bge	a5,a4,8000008c <main+0x18>
800000c0:	fe042423          	sw	zero,-24(s0)
800000c4:	02c0006f          	j	800000f0 <main+0x7c>
```

The second loop 

* The g_scratch and g_counter will *NOT* be modify in this loop.
It is modified in the accumulate function
```
800000c8:	00000717          	auipc	a4,0x0
800000cc:	05870713          	addi	a4,a4,88 # 80000120 <g_scratch>
800000d0:	fe842783          	lw	a5,-24(s0)
800000d4:	00f707b3          	add	a5,a4,a5
800000d8:	0007c783          	lbu	a5,0(a5)
800000dc:	00078513          	mv	a0,a5
800000e0:	f55ff0ef          	jal	80000034 <accumulate>
800000e4:	fe842783          	lw	a5,-24(s0)
800000e8:	00178793          	addi	a5,a5,1
800000ec:	fef42423          	sw	a5,-24(s0)
800000f0:	fe842703          	lw	a4,-24(s0)
800000f4:	07f00793          	li	a5,127
800000f8:	fce7d8e3          	bge	a5,a4,800000c8 <main+0x54>
```

* Add 32 Byte Back to the Stack Pointer
* Load to return value to a0
* Retore the old Frame Pointer
* Retore the old return Address
* Add the Stack Pointer

```
800000fc:	00000793          	li	a5,0
80000100:	00078513          	mv	a0,a5
80000104:	01c12083          	lw	ra,28(sp)
80000108:	01812403          	lw	s0,24(sp)
8000010c:	02010113          	addi	sp,sp,32
80000110:	00008067          	ret
```