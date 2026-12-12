# Homework 1: Bare-Metal Bring-Up on QEMU (macOS)

## Reading Assignment: Virtual Board Topology & Base ISA

*Goal: Understand what hardware QEMU emulates when you pass -machine virt, how RISC-V registers and basic instructions work, and how the GNU assembler turns .s files into machine code.*

### Reading 1: QEMU’s virt Machine Architecture (~25 mins)
* Source: QEMU ‘virt’ Generic Virtual Platform Documentation — provides an instructional guide detailing boot options, flash configurations, and commands for running Linux and U-Boot on QEMU's RISC-V virt board, plus the QEMU RISC-V System Emulator Overview for executables and board models.

* What to Focus On:
    * Supported CPU models and default extensions (RV64GC).
	* How -bios none vs. -bios default (OpenSBI) changes what runs at reset.
	* How the virt board exposes memory and devices (CLINT, PLIC, NS16550 UART, VirtIO).

* Reading Check Questions:
    1. Why is QEMU’s virt board called a "generic virtual platform" rather than an emulation of a physical development board (like sifive_u)?
	2. What does QEMU load by default if you omit -bios none?

### Reading 2: RISC-V Registers & Base Integer Instructions (~40 mins)
* Source: The RISC-V Instruction Set Manual, Volume I: Unprivileged Architecture (PDF) — contains the official specifications for the unprivileged RISC-V instruction set architecture, including base integer, floating-point, vector, and cryptography extensions. Read Chapter 1 (Introduction) and Chapter 2 (RV32I Base Integer Instruction Set, Sections 2.1–2.5).
* What to Focus On:
	* Section 1.2 & 1.3: What a hart (hardware thread) and an Execution Environment Interface (EEI) are.
	* Section 2.1 (Programmers' Model): The 32 integer registers (x0–x31) and the Program Counter (pc).
	* Section 2.4 & 2.5 (Integer Computational & Control Transfer Instructions): How addi, add, lui, auipc, jal, and jalr encode immediates and jump targets.
* Reading Check Questions:
	1. What makes register x0 different from x1–x31 at the hardware level?
	2. Does RISC-V have dedicated subi (subtract immediate) or mov instructions? How does the ISA accomplish those operations using addi?
	3. How does RISC-V handle arithmetic overflow on add and addi—does it raise a hardware trap or wrap around?

### Reading 3: ABI Register Names & Assembler Pseudo-Instructions (~25 mins)

* Source: RISC-V Assembly Programmer's Manual (https://www.google.com/search?kgmid=%2Fhkb%2FCg4KCGxhbmd1YWdlEgJlbgoMCgR0eXBlEgRCT09LCjIKC2VudGl0eV9uYW1lEiNyaXNjLXYgYXNzZW1ibHkgcHJvZ3JhbW1lcidzIG1hbnVhbA%3D%3D&q=RISC-V+Assembly+Programmer%27s+Manual+Documentation) — details registers, addressing, and standard pseudoinstructions for GNU and LLVM assemblers (alongside the RISC-V ABIs Specification (PDF) for calling conventions and ELF standards). Read Section 2.1 (General Registers) and Section 5.2 (Pseudo Ops).
* What to Focus On:
	* Mapping hardware names (x0–x31) to ABI names (zero, ra, sp, t0–t6, s0–s11, a0–a7).
	* How assembler pseudo-instructions like li (load immediate), mv (move), nop, and j (jump) expand into real hardware instructions.
* Reading Check Questions:
	1. When you write j . in start.s, what actual base RV32I/RV64I instruction does riscv64-elf-gcc assemble it into? (Verify this using riscv64-elf-objdump -d boot.elf!)
	2. Why do assembly programmers write t0 and a0 instead of x5 and x10, even though the CPU treats them identically?

### Reading 4 (Optional Hands-On Reference): Bare-Metal Walkthrough (~15 mins)

* Source: RISC-V Bare Metal Programming Chapter 1: The Setup — a step-by-step tutorial detailing bare-metal programming and assembly for RISC-V 64-bit architecture using QEMU and the GNU toolchain.
* What to Focus On:
	* Compare how .text and .global _start directives are structured before writing your own start.s.

### Suggested Reading Workflow
1. Read Reading 1 and Reading 2 before writing start.s (takes ~1 hour).
2. Complete the Coding Task (start.s + Makefile).
3. Use Reading 3 alongside riscv64-elf-objdump -d boot.elf to inspect the exact machine instructions your assembler generated.

## Project Assignment
*Objective: Set up a RISC-V cross-compilation and emulation environment on macOS, assemble a minimal RISC-V program, boot it on QEMU's virt board without a BIOS, and inspect CPU state using GDB.*

## Part 1: Environment Setup (Estimated time: 30 mins)
Using Homebrew on macOS, install QEMU and the RISC-V embedded toolchain:
```
bash
brew install qemu riscv64-elf-gcc riscv64-elf-gdb
```
Use code with caution.
(Note: On macOS, Homebrew packages the bare-metal toolchain as riscv64-elf-* rather than riscv64-unknown-elf-*.)
Deliverable 1: Run qemu-system-riscv64 --version and riscv64-elf-gcc --version to verify both tools are in your $PATH.

## Part 2: Required Reading (Estimated time: 1.5 hours)
Before writing code, read the following sections to understand the hardware you are emulating:
1. RISC-V Unprivileged ISA Specification (Chapter 2: RV32I Base Integer Instruction Set): Focus on the 32 general-purpose registers (x0–x31), their ABI names (zero, ra, sp, t0–t6, a0–a7), and basic arithmetic/jump instructions (addi, add, j).
2. QEMU RISC-V virt Platform Documentation: Look up the memory map for the virt machine—specifically where DRAM begins (0x80000000) and where QEMU jumps upon reset when -bios none is passed.

## Part 3: Coding Task (Estimated time: 1.5 hours)
Create a directory named week01-boot and complete the following files:
1. start.s: Write a RISC-V assembly file that:
	* Defines a global _start symbol in the .text section.
	* Loads the immediate value 15 into register t0 (addi t0, zero, 15).
	* Loads the immediate value 27 into register t1 (addi t1, zero, 27).
	* Adds t0 and t1 together, storing the result (42) in a0 (add a0, t0, t1).
	* Enters an infinite loop (j .) so the CPU does not execute garbage memory.
2. Makefile: Write a Makefile with three targets:
	* all: Assembles and links start.s into boot.elf placed at base address 0x80000000 (hint: use -nostdlib -Wl,-Ttext=0x80000000).
	* debug: Launches QEMU paused at the first instruction, waiting for GDB on port 1234:bash
qemu-system-riscv64 -machine virt -nographic -bios none -kernel boot.elf -S -s
Use code with caution.
	* clean: Removes build artifacts (*.elf, *.o).


# Ah-hi
The address need to be 0x80000000
The command that I use is 
qemu-system-riscv64 -M virt -serial /dev/null -nographic -bios none -kernel boot.elf

virtual machine is selected.
serial is piped to 
bios is none as if it start from reset

## Part 4: Verification & Lab Questions (Estimated time: 45 mins)
1. Open Terminal Window 1 and run make debug.
2. Open Terminal Window 2 and connect GDB:bash
riscv64-elf-gdb boot.elf -ex "target remote :1234"
Use code with caution.
3. Single-step through your instructions using stepi (si) and inspect registers using info registers (i r).
Lab Questions (Write answers in a README.md):
* Q1: What is the exact value of the Program Counter (pc) right before your first instruction executes?
* Q2: What happens if you try to write a value into register x0 (zero)? Verify this in GDB.
* Q3: How do you exit QEMU cleanly when running with -nographic? (Hint: Ctrl-A followed by X).