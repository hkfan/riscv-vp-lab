# riscv-vp-lab

*riscv-vp-lab* is a 1 year project for beginners to learn about RISC-V and its virtual platform.
The project is divided into quarters and weeks, and it will be presented like a homework assignment. 

## Quarter 1 (Months 1–3): Foundations & Bare-Metal Execution

*Focus: How a CPU boots, talks to memory-mapped peripherals, and handles interrupts.*

* Tooling Setup: Install QEMU (qemu-system-riscv64 / 32), Spike, and a RISC-V cross-compiler toolchain (riscv64-unknown-elf-gcc + GDB).
* Memory Maps & Linking: Write a custom linker script (.ld) and startup assembly (crt0.s) to initialize the stack pointer and .bss section on QEMU's generic virt machine.
* Basic Peripherals: Write bare-metal C code to print text over an emulated NS16550 UART using memory-mapped I/O (MMIO).
* Traps & Interrupts: Configure RISC-V Control and Status Registers (CSRs like mtvec, mie, mstatus) and handle timer interrupts via the CLINT (Core-Local Interruptor).

*Milestone: Build a bare-metal binary that boots from reset, prints via UART, handles a periodic timer interrupt, and can be single-stepped in GDB.*

## Quarter 2 (Months 4–6): Privilege Modes, Firmware & Full OS Bring-Up

*Focus: Moving from Machine mode (M-mode) into Supervisor (S-mode) and User (U-mode) with an operating system.*

* Boot Flow & OpenSBI: Study how RISC-V separates hardware initialization (M-mode) from the OS kernel (S-mode) using OpenSBI (Supervisor Binary Interface).
* Device Trees (DTS/DTB): Learn how virtual platforms pass hardware topology (CPU cores, RAM size, peripheral addresses) to the kernel via Flattened Device Trees.
* RTOS & Linux Bring-Up:
    * Boot an RTOS (like Zephyr or FreeRTOS) on QEMU.
    * Use Buildroot or Yocto to compile a minimal Linux kernel and root filesystem, and boot it on QEMU virt.
* External Interrupts: Explore how the PLIC (Platform-Level Interrupt Controller) routes peripheral interrupts (e.g., VirtIO block/network devices) to CPU harts.

*Milestone: Boot a custom-built Linux image with networking and storage enabled on QEMU, and debug a kernel module or driver using GDB.*

## Quarter 3 (Months 7–9): Modeling Peripherals & Multi-Board Systems

*Focus: Shifting from using virtual platforms to building and extending virtual hardware.*

* Custom Board Prototyping with Renode: Install Renode and learn its .repl (Renode Platform) syntax to assemble custom SoCs from existing IP blocks.
* Peripheral Modeling:
    * Write a custom peripheral model (e.g., a custom SPI sensor, crypto accelerator, or DMA engine) in C# or Python for Renode.
    * Dive into QEMU's device model architecture (QOM) and implement a simple custom MMIO device in C inside QEMU.
* Multi-Node & Deterministic Testing: Use Renode's Robot Framework integration to automate firmware tests, inject faults, and simulate multiple interconnected RISC-V boards (e.g., UART or wireless mesh communication).

*Milestone: Create a virtual board with a custom peripheral and write a Linux or Zephyr driver that interacts with your modeled hardware.*

## Quarter 4 (Months 10–12): Architecture Verification, Custom ISAs & Performance

*Focus: Instruction-level accuracy, custom extensions, and industry standards.*

* ISA Verification & Co-Simulation: Use Spike (or a simulator generated from a formal Sail ISA model) alongside RISCOF (RISC-V Architectural Test Framework) to verify compliance and run instruction trace comparisons (spike vs. RTL or custom models).
* Custom RISC-V Extensions: Add a custom instruction to QEMU or Spike (and its corresponding assembler macro/intrinsic) to prototype hardware acceleration.
* Industry Standards (SystemC / TLM-2.0): Explore how commercial SoC virtual platforms (like Synopsys Virtualizer / Imperas) use SystemC and TLM-2.0 (Transaction-Level Modeling) for loosely-timed and approximately-timed hardware-software co-design.
* Timing & Microarchitecture (Optional): Experiment with gem5 if you want to explore cycle-approximate pipeline, cache, and memory hierarchy modeling.

*Milestone: Implement a custom RISC-V instruction in a simulator, verify its behavior against architectural tests, and benchmark a workload using it.*

## Suggested Weekly Rhythm
* 1–2 hours: Reading specifications (RISC-V Unprivileged/Privileged Specs, QEMU/Renode docs, or Linux Device Tree bindings).
* 3–4 hours: Hands-on coding, debugging with GDB, inspecting execution traces, and breaking/fixing things in your virtual environment.