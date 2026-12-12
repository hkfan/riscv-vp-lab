# Quarter 1
## Month 1: Environment, Toolchain & Booting from Reset

### Week 1: Setting Up the Toolchain & Virtual Machine
* Reading:
    * QEMU RISC-V virt platform documentation (focus on the memory map).
    * RISC-V Unprivileged ISA Spec (Chapter 1 & 2: RV32I/RV64I Base Integer Instruction Set, registers x0–x31, and ABI names like sp, ra, a0–a7).
* Project Assignment:
    * Install qemu-system-riscv64, riscv64-unknown-elf-gcc, and riscv64-unknown-elf-gdb.
    * Write a 5-line RISC-V assembly file (start.s) that adds two numbers in registers and loops infinitely (j .).
    * Assemble, link, and boot it on QEMU (qemu-system-riscv64 -machine virt -bios none -kernel start.elf -S -s), then attach GDB to inspect register values as you single-step (si).

### Week 2: Linker Scripts & Memory Layout
* Reading:
    * GNU ld (Linker) documentation on MEMORY and SECTIONS commands.
    * Understand ELF sections (.text, .rodata, .data, .bss) and why RAM on QEMU virt starts at 0x80000000.
* Project Assignment:
    * Write a custom linker script (linker.ld) that places .text at 0x80000000 and defines symbols for stack top (_stack_top) and .bss boundaries (_bss_start, _bss_end).
    * Dump the compiled binary using riscv64-unknown-elf-objdump -d -h to verify every section lands at the exact memory address you specified.

### Week 3: Startup Code (crt0) & Jumping to C
* Reading:
    * RISC-V Calling Convention (how arguments, return values, and stack frames work).
    * C runtime initialization concepts (zeroing .bss, setting up the stack pointer sp).
* Project Assignment:
    * Expand start.s to initialize sp to _stack_top, write a loop in assembly to zero out .bss, and call a main() function written in C.
    * Verify in GDB that global uninitialized variables in C automatically evaluate to 0 when main()begins.

### Week 4: Memory-Mapped I/O (MMIO) & UART Driver
* Reading:
    * NS16550A UART datasheet (focus on the THR/RBR data register at offset 0x00 and LSR line status register at offset 0x05).
    * C volatile keyword semantics for hardware registers.
* Project Assignment:
    * Look up the UART base address on QEMU virt (0x10000000).
    * Write a polling UART driver in C (uart_putc, uart_puts, uart_getc) and build a "Hello, Virtual RISC-V!" program that echoes back characters you type into the terminal.