# Week 1 RISC-V Bare-metal bring up on QEMU
12/7/2026 - 12/13/2026

The first part of the project is about a bare-metal RISC-V system and QEMU.
Bare-metal system is a system with no operating system, and no peripheral.
The purpose of getting this run is to learn about the RISC-V instruction set and the basic QEMU function.
QEMU is a virtualization software which emulates the execution of hardware in software. 

The project contains a reading assigment and a coding assignment.
The reading assignment covers two parts.
The first part is about how to run the qemu bare-metal emulation, its execution options, and its system boot flow.
The second part is about the RISC-V instruction set, its assembly program structure, and its debug flow.

# Reading Assignment
## QEMU's 'virt' Machine Architecture
The first reading assignment is the menu document of the QEMU RISC-V virtual platform.

*Source*:

https://www.qemu.org/docs/master/system/riscv/virt.html

*Notes*:

A typical RISC-V boot flow has 5 stages.
Here below is the description of each of the stages.

| Mode | Boot Stage | Description | 
| --- | --- | --- |
| M-Mode | Boot-ROM | It load the U-boot SPL to the SRAM. |
| M-Mode | U-Boot SPL | It sets up the DRAM, FIT image and load the OpenSPI. |
| M-Mode | OpenSPI | It sets up run time SPI service, delegates trap and interrupt to S-Mode, drops CPU to S-Mode. |
| S-Mode | U-boot proper | It is the first stage of S-Mode, provide interactive CLI, read device tree and ACPI table, load Linux kernal and boot it.
| S-Mode | linux kernl | It boots and manage user application in S-mode |

*Checkpoint Answer* :
1. Using 'virt' option means QEMU runs with a generic virtual platform of a RISC-V system. It does not corresponding to any real hardware.
2. When -bios is not specific, the default OpenSPI BIOS is used.

In addition to understanding the boot flow, knowing different run options of a 'virt' RISC-V system is also vital. The qemu command has the following run options.

### Flash configurations 
* The RISC-V system may start with a pflash0 boot ROM and the configuration is stored in pflash1.
pflash0(Read-only) -> pflash1(rw-store configuration data).
The other option is to have only one read-only pflash0 and no pflash1.

### Instruction Set
* RV64GC(qemu-system-riscv64) - It is the name of the RISC-V 64-bit instruction set.
    G means it is the general extension with IMAFD (integer, Multiplication/Division, Atomic, Floating Point, Double).
    C means compressed instruction 16-bit.
* RV32GC(qemu-system-riscv32) - It is the name of the 32-bit instruction set.

### Hardware 
* -dtb - option generate device tree blob to the guest if not specificed
* -smp - number of cpu node (should match the device tree blob)
* -m - ram_size (should match the device tree blob)

*Note:* The device tree file needs the line "riscv,clint0" to locate the memory-mapped registers for M-mode timers and inter-processor interrupts(IPI)

### BootOption
- standard kernel (Linux) (Start at Stage 5, use default for earlier stage)
- S-mode U-boot bootloader with default OpenSBI firmware (Start at Stage 4, use default for earlier stage)
- U-boot SPL (M-mode) loads OpenSBI fw_dynamic (Start at Stage 3)
- U-boot proper (S-Mode) (Start at Stage 4)


### IOMMU
* riscv-iommu-pci - System with PCI iommu
* riscv-iommu-sys - System with platform device iommu

*Note:* When running QEMU's virt machine directly with -bios default or -kernel, QEMU skips the Boot ROM and SPL stages because simulated RAM is already ready at startup.

### TPM (Trusted Platform Module)
* -tpm - Whether Trusted Platform Module is used.
When it is specified, a guest OS or firmware can use cryptographic keys, secure storage, and measured boot features.

## RISC-V Instruction Set
The second reading assignment is the about RISC-V instruction set.

*Source:* 
https://docs.riscv.org/reference/isa/_attachments/riscv-unprivileged.pdf

*Key Concept*

* Core - A component is termed a core if it contains an independent instruction fetch unit.
* Hart - Hardware Thread.
A single core can support multiple hardware threads.
* Coprocessor - refer to a unit that is attached to a RISC-V core and is mostly sequenced by a
RISC-V instruction stream.
It uses RISC-V instruction stream.
* Accelerator - refer to either a non-programmable fixed-function unit or a core that can operate autonomously but is specialized for certain tasks. 
It does not use RISC-V instruction stream.
* EEI (Execution environment interface)
    - define initial state of the program
    - the number and type of harts
    - accessability and attribute of memory and IO region
    - behaviour of all legal instruction (ISA)
    - handling and interrupt and exeception
    - Example :
        Bare-metal, ABI, SBI, RISC-V operating system, RISC-V hyperviser, RISC-V emulation.

* XLEN - refer to the width of an integer register in bits
* The four base ISAs in RISC-V are treated as distinct base ISAs.
* The main advantage of explicitly separating base ISAs is that each base ISA can be optimized for its needs without requiring to support all the operations needed for other base ISAs.

* Three Coding Space in the ISA
    1. Standard extensions and encodings are defined by RISC-V International; any extensions not defined by RISC-V International are non-standard.
    2. Reserved encodings are currently not defined but are saved for future standard extensions; once thus used, they become standard encodings
    3. Custom encodings shall never be used for standard extensions and are made available for vendor-specific non-standard extensions. 

## RISC-V Assembly Programmer's Manual 
The third reading assignmen is the *RISC-V assembly programmer's Manuel*

*Source:*
https://github.com/riscv-non-isa/riscv-asm-manual

*Reading Note:*

Here is the pseudo register name of each machine register.

| Machine Register | Pseudo Register |
| --- | --- |
| zero | x0 |
| ra | x1 |
| sp | x2 |
| gp | x3 |
| tp | x4 |
| t0-t2 | x5-x7 |
| s0-s1 | x8-x9 |
| a0-a7 | x10-x17 |
| s2-s11 | x18-x27 |
| t3-t6 | x28-x31 |

*Checkpoint Answers:*

1. x0 is different from x1-x31. Its value is always zero.
2. RISC-V does not have a 'subi' instruction.
The assembler will convert a 'subi' instruction to a 'addi' instruction with the negative value of the immediate instead.
3. RISC-V does not include special instruction-set support for overflow checks on integer arithmetic
operations in the base instruction set, as many overflow checks can be cheaply implemented
using RISC-V branches.

unsigned overflow checking
```
add t0, t1, t2
bltu t0, t1, overflow
```

signed overflow checking when one operand (the imm) sign is known
```
addi t0, t1, +imm;
blt t0, t1, overflow.
```

signed overflow checking when sign is unknown
```
add t0, t1, t2
slti t3, t2, 0      # Set t3 if t2 < 0
slt t4, t0, t1      # Set t4 if t0 < t1
bne t3, t4, overflow    # branch to overflow code if t3 and t4 is not equal
```

## RISC-V Bare Metal Walk Through

*Source:*
https://www.vociferousvoid.org/index.php/2019/11/01/risc-v-bare-metal-programming-chapter-1-the-setup/
https://www.vociferousvoid.org
http://www.bravegnu.org/gnu-eprog/index.html

*Checkpoint Answer:*

The global variable and .text is structure like the following. 
The variable '_start' needs to be exported for external reference.
That is why it need to be declared as global.
```
    .text
    .global _start
_start:
    {code}
```

## Glossary
| Name | Description |
| --- | --- |
| CLINT | Core Local Interrupt |
| PLIC | Platform-level Interrupt Controller |
| virtio-mmio | transport devices |
| fw_cfg | allows guest to obtain data from QEMU |
| TCG | tiny code generator -  emulate all RISC-V privilage levels M,S,U |
| ACPI | Advance Configuration and Power Interface |
| SPL | secondary program loader - stripped-down, non-interactive version of U-boot |
| OpenSPI | Open Superviser Binary Interface - fw_dynamic, fw_jump, fw_payload is the its stage. |
| FIT | Flat Image Tree - a single structure container bundle multiple boot component together. |

# Environment Setup Note
Here are commands used to download the RISC-V toolchain, and the QEMU.
```
brew install qemu riscv64-elf-gcc riscv64-elf-gdb
qemu-system-riscv64 --version 
riscv64-elf-gcc --version
```

*Output:*
```
week01 % qemu-system-riscv64 --version                        
QEMU emulator version 11.1.4
Copyright (c) 2003-2026 Fabrice Bellard and the QEMU Project developers
week01 % riscv64-elf-gcc --version    
riscv64-elf-gcc (GCC) 16.2.0
Copyright (C) 2026 Free Software Foundation, Inc.
This is free software; see the source for copying conditions.  There is NO
warranty; not even for MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
```

# Coding Assignment Note

## Creading the files
The following commands are used to generate the RISC-V assembly file.
The '-g' option is needed to generate the object code with debug feature.
The '-Ttext=0x80000000' option tells the linker to put the text segment in address 0x8000_0000
```
riscv64-unknown-elf-as -g -o start.o start.s
riscv64-unknown-elf-ld -o boot.elf -nostdlib -Ttext=0x80000000 start.o
```

## Loading the Program to QEMU and let it run
The assembly program can be run by two ways.
The first way is to let it run after loading, and it will hit the infinite loop.

```
qemu-system-riscv64 -machine virt -nographic -bios none -kernel boot.elf
```

Use the command 'info registers' to check the register value.

*Output:*
t1 has the value 15(0xf).
t2 has the value 27(0x1b).
a0 has the value 42(0x2a) which is the sum of t1 and t2.
```
x0/zero  0000000000000000 x1/ra    0000000000000000 x2/sp    0000000000000000 x3/gp    0000000000000000
x4/tp    0000000000000000 x5/t0    0000000080000000 x6/t1    000000000000000f x7/t2    000000000000001b
x8/s0    0000000000000000 x9/s1    0000000000000000 x10/a0   000000000000002a x11/a1   0000000087e00000
x12/a2   0000000000001028 x13/a3   0000000000000000 x14/a4   0000000000000000 x15/a5   0000000000000000
x16/a6   0000000000000000 x17/a7   0000000000000000 x18/s2   0000000000000000 x19/s3   0000000000000000
x20/s4   0000000000000000 x21/s5   0000000000000000 x22/s6   0000000000000000 x23/s7   0000000000000000
x24/s8   0000000000000000 x25/s9   0000000000000000 x26/s10  0000000000000000 x27/s11  0000000000000000
x28/t3   0000000000000000 x29/t4   0000000000000000 x30/t5   0000000000000000 x31/t6   0000000000000000
```

Use the command 'quit' to exit the emulator.

## Loading the Program to QEMU without running
The second way is to load the program without running it.
Use the following command with option '-S -s'.
```
qemu-system-riscv64 -machine virt -nographic -bios none -kernel boot.elf -S -s
```
* -s - listen to the debug port in 1234
* -S - freeze the CPU at start up before the first instruction
The user needs to run or step the program with the GDB debugger.

## Debugging using GDB 
The GDB debugger is called by the following command.
```
riscv64-elf-gdb boot.elf
(gdb) target remote :1234
```
or
```
riscv64-elf-gdb boot.elf -ex "target remote :1234"
```

The command 'i r' can also be used to show the register information

```
(gdb) i r
ra             0x0	0x0
sp             0x0	0x0
gp             0x0	0x0
tp             0x0	0x0
t0             0x0	0
t1             0x0	0
t2             0x0	0
fp             0x0	0x0
s1             0x0	0
a0             0x0	0
a1             0x0	0
a2             0x0	0
a3             0x0	0
a4             0x0	0
a5             0x0	0
a6             0x0	0
a7             0x0	0
s2             0x0	0
s3             0x0	0
s4             0x0	0
s5             0x0	0
s6             0x0	0
s7             0x0	0
s8             0x0	0
s9             0x0	0
s10            0x0	0
s11            0x0	0
t3             0x0	0
t4             0x0	0
t5             0x0	0
t6             0x0	0
pc             0x1000	0x1000
```

The following commands can be used to set the break point at the '_start' location, and run until that point.
```
(gdb) break _start
(gdb) continue
```

After the program reached the '_start' address, which is 0x8000_0000 in this case, the command 'stepi' or 'si' can be used to single step the program, and the register content can be examinated after each step.

```
(gdb) break _start
Breakpoint 1 at 0x80000000: file start.s, line 4.
(gdb) continue
Continuing.

Breakpoint 1, _start () at start.s:4
4	        addi    t1, zero, 15
(gdb) i r
ra             0x0	0x0
sp             0x0	0x0
gp             0x0	0x0
tp             0x0	0x0
t0             0x80000000	2147483648
t1             0x0	0
t2             0x0	0
fp             0x0	0x0
s1             0x0	0
a0             0x0	0
a1             0x87e00000	2279604224
a2             0x1028	4136
a3             0x0	0
a4             0x0	0
a5             0x0	0
a6             0x0	0
a7             0x0	0
s2             0x0	0
s3             0x0	0
s4             0x0	0
s5             0x0	0
s6             0x0	0
s7             0x0	0
s8             0x0	0
s9             0x0	0
s10            0x0	0
s11            0x0	0
t3             0x0	0
t4             0x0	0
t5             0x0	0
t6             0x0	0
pc             0x80000000	0x80000000 <_start>
```

After several steps, register t1,t2 and a0 will change to a different value.
```
(gdb) si
5	        addi    t2, zero, 27
(gdb) si
6	        add     a0, t1, t2      # a0 = t1 + t2
(gdb) si
stop () at start.s:7
7	stop:   j       stop
(gdb) si
7	stop:   j       stop
(gdb) i r
ra             0x0	0x0
sp             0x0	0x0
gp             0x0	0x0
tp             0x0	0x0
t0             0x80000000	2147483648
t1             0xf	15
t2             0x1b	27
fp             0x0	0x0
s1             0x0	0
a0             0x2a	42
a1             0x87e00000	2279604224
a2             0x1028	4136
a3             0x0	0
a4             0x0	0
a5             0x0	0
a6             0x0	0
a7             0x0	0
s2             0x0	0
s3             0x0	0
s4             0x0	0
s5             0x0	0
s6             0x0	0
s7             0x0	0
s8             0x0	0
s9             0x0	0
s10            0x0	0
s11            0x0	0
t3             0x0	0
t4             0x0	0
t5             0x0	0
t6             0x0	0
pc             0x8000000c	0x8000000c <stop>
```

The program counter (PC) will advance to the infinite loop address (0x8000_000C)

In addition, the following command with add the assembly program and the register content in the GDB layout, so that the command 'i r' need not to be called each time.

```
(gdb) layout asm
(gdb) layout regs
```