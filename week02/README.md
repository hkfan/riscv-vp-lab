# Week 2 Lab Assignment: RISC-V Bare-Metal Linker Scripts & Memory Layout

## 1. Objective

By the end of this assignment, you will understand how a bare-metal RISC-V executable is structured in memory without an operating system or bootloader to relocate sections. Specifically, you will:

1. Map the physical address layout of the QEMU `virt` machine and explain why DRAM begins at `0x80000000`.
2. Write a custom GNU `ld` linker script (`linker.ld`) that places `.text`, `.rodata`, `.data`, and `.bss` into RAM and exports boundary symbols (`_bss_start`, `_bss_end`, `_stack_top`).
3. Write a minimal startup assembly file (`start.s`) and C test program (`main.c`) that initialize `.bss` and the stack pointer (`sp`) using the symbols exported by your linker script.
4. Inspect the compiled ELF binary using `riscv64-unknown-elf-objdump` to verify section addresses, sizes, and alignment.

---

## 2. Background & Pre-Lab Reading
Here are the links and references organized by each reading topic in your Week 2 plan:

### 2.0.1. GNU `ld` Documentation (`MEMORY`, `SECTIONS`, and VMA/LMA)

* **GNU `ld` Manual — `MEMORY` Command:** Defines target memory regions, `ORIGIN`, `LENGTH`, and region attributes (`r`, `w`, `x`).
* [Sourceware GNU `ld` — `MEMORY` Command](https://sourceware.org/binutils/docs/ld/MEMORY.html)


* **GNU `ld` Manual — `SECTIONS` Command:** Maps input sections into output sections, assigns addresses/location counter `.`, and exports linker symbols.
* [Sourceware GNU `ld` — `SECTIONS` Command](https://sourceware.org/binutils/docs/ld/SECTIONS.html)


* **GNU `ld` Manual — Basic Linker Script Concepts & Output Section LMA:** Explains VMA vs. LMA and `AT` / `AT>` load address placement.
* [Sourceware GNU `ld` — Basic Linker Script Concepts](https://sourceware.org/binutils/docs/ld/Basic-Script-Concepts.html)
* [Sourceware GNU `ld` — Output Section LMA](https://sourceware.org/binutils/docs/ld/Output-Section-LMA.html)



### 2.0.2. ELF Sections (`.text`, `.rodata`, `.data`, `.bss`)

* **OSDev Wiki — ELF Format:** Covers ELF headers, program segments (`PT_LOAD`), section types (`SHT_PROGBITS`, `SHT_NOBITS`), and how `.bss` differs in file size vs. memory size.
* [OSDev Wiki — ELF](https://wiki.osdev.org/ELF)


* **System V Application Binary Interface (gABI):** The formal specification defining ELF object files, sections, and segments.
* Search reference: *"System V Application Binary Interface (gABI) — Object Files"* (SCO / x86-64 / RISC-V psABI specifications).


* **Under the Hood of Executables — Understanding ELF Sections:** Practical walkthrough of `.text`, `.rodata`, `.data`, and `.bss` permissions and `readelf` / `objdump` inspection.
* [GitHub — Understanding ELF Sections](https://github.com/mohitmishra786/underTheHoodOfExecutables/blob/main/src/Ch-3-Sections-Organizing-Code-And-Data/Understanding-ELF-Sections.md)



### 2.0.3. QEMU RISC-V `virt` Platform & Why RAM Starts at `0x80000000`

* **QEMU Documentation — `'virt'` Generic Virtual Platform:** Official platform documentation covering supported devices, boot flow (`-bios`, `-kernel`), and device tree (`DTB`) layout.
* [QEMU Documentation — RISC-V `'virt'` Platform](https://www.qemu.org/docs/master/system/riscv/virt.html)


* **MIT 6.1810 / 6.828 `xv6` RISC-V Book (Chapter 3 / Address Spaces & QEMU `virt` Memory Map):** Explains the physical address map on QEMU `virt`, why MMIO peripherals occupy lower addresses, and why DRAM starts at `0x80000000` (`KERNBASE`).
* [MIT PDOS — *xv6: a simple, Unix-like teaching operating system* (RISC-V edition PDF)](https://pdos.csail.mit.edu/6.828/2022/xv6/book-riscv-rev3.pdf)


* **RISC-V Unprivileged & Privileged Specifications (Platform / Machine Mode Conventions):** Explains standard machine-mode entry (`0x80000000` on `virt` / SiFive-style platforms) and ABI register/alignment conventions.
* Search reference: *"RISC-V Privileged Specification"* and *"RISC-V ELF psABI Specification"* (riscv.org).


### 2.1 Why QEMU `virt` RAM Starts at `0x80000000`

On the QEMU RISC-V `virt` platform (modeled after SiFive's standard memory map), physical addresses below `0x80000000` (the lower 2 GiB) are reserved for memory-mapped I/O (MMIO) peripherals, boot ROM, and interrupt controllers:

| Address Range | Size | Region / Peripheral |
| --- | --- | --- |
| `0x00001000` – `0x00011FFF` | 64 KiB | MROM (Mask ROM / Reset Vector at `0x1000`) |
| `0x02000000` – `0x0200FFFF` | 64 KiB | CLINT (Core-Local Interruptor: `mtime`, `mtimecmp`, MSIP) |
| `0x0C000000` – `0x0FFFFFFF` | 64 MiB | PLIC (Platform-Level Interrupt Controller) |
| `0x10000000` – `0x100000FF` | 256 B | UART0 (16550A serial console) |
| `0x10001000` – `0x10008FFF` | 32 KiB | VirtIO MMIO device slots |
| `0x80000000` – *(RAM End)* | Configurable | **Main DRAM** (Default entry point for `-bios none` / `-kernel`) |

* **Reset Flow:** When QEMU boots with `-bios none`, the CPU starts in Machine mode (`M-mode`) at the reset vector `0x00001000` in MROM, which executes a short stub that jumps directly to `0x80000000`. Therefore, your `.text` entry point must be placed at `0x80000000`.

### 2.2 Standard ELF Sections in Bare-Metal

* **`.text`**: Executable machine instructions (Read + Execute).
* **`.rodata`**: Read-only constants such as string literals and `const` globals (Read-only).
* **`.data`**: Initialized global and static variables with non-zero initial values (Read + Write).
* **`.bss`**: Uninitialized or zero-initialized global and static variables (Read + Write). `.bss` occupies **zero bytes** in the binary file on disk (`NOBITS`), so your startup code must explicitly zero-fill `[ _bss_start, _bss_end )` before calling `main()`.

---

## 3. Provided Starter Files

Create a working directory `week2_linker/` and save the following two source files.

### 3.1 `start.s` (Startup Assembly)

This startup routine loads `sp` from `_stack_top`, zeroes `.bss` between `_bss_start` and `_bss_end`, and jumps to `main`.

```asm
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

```

### 3.2 `main.c` (Section Verification Workload)

This file intentionally declares variables across `.rodata`, `.data`, and `.bss` so you can verify that each lands in the exact section and address range defined by your linker script.

```c
#include <stdint.h>

/* Placed in .rodata */
const uint32_t kMagicConstant = 0xCAFEBABE;

/* Placed in .data */
uint32_t g_initialized_var = 0x12345678;

/* Placed in .bss (must be zeroed by start.s) */
uint32_t g_uninitialized_var;
uint8_t  g_buffer[64];

int main(void) {
    if (g_uninitialized_var != 0 || g_buffer[63] != 0) {
        return -1;  /* .bss was not properly cleared */
    }

    g_uninitialized_var = kMagicConstant + g_initialized_var;
    g_buffer[0] = (uint8_t)(g_uninitialized_var & 0xFF);

    while (1) {
        /* Spin cleanly for debugger / QEMU inspection */
    }
    return 0;
}

```

---

## 4. Assignment Tasks

### Task 1: Implement `linker.ld`

Create a file named `linker.ld` that satisfies all of the following requirements:

1. **Target Architecture & Entry:**
* Set `OUTPUT_ARCH("riscv")` and `ENTRY(_start)`.


2. **`MEMORY` Command:**
* Define a single memory region named `RAM` with `rxw` attributes starting at `ORIGIN = 0x80000000` with `LENGTH = 128M` (matching QEMU `virt`'s default 128 MiB RAM).


3. **`SECTIONS` Command:**
* **`.text`:** Must begin at `0x80000000`. Place `*(.text.init)` first so `_start` is guaranteed to sit at `0x80000000`, followed by `*(.text .text.*)`. Align to 4 bytes.
* **`.rodata`:** Place `*(.rodata .rodata.*)` and `*(.srodata .srodata.*)` in `RAM`, aligned to 8 bytes.
* **`.data`:** Place `*(.data .data.*)` and `*(.sdata .sdata.*)` in `RAM`, aligned to 8 bytes.
* **`.bss`:** Align the location counter (`.`) to 8 bytes, export `_bss_start = .;`, include `*(.bss .bss.*) *(COMMON) *(.sbss .sbss.*)`, align to 8 bytes, and export `_bss_end = .;`.


4. **Stack Allocation:**
* Reserve 16 KiB (`0x4000` bytes) after `.bss` (aligned to 16 bytes per the RISC-V calling convention) and export `_stack_top = .;`.



> **Hint on Linker Symbols:** Remember that in GNU `ld`, a symbol such as `_bss_start = .;` represents an **address** in the symbol table, not a variable holding a value. In assembly, `la t0, _bss_start` loads that address directly into `t0`.

---

### Task 2: Compile & Link Bare-Metal ELF

Build the bare-metal executable for **RV32I** (or **RV64I** if using a 64-bit toolchain—adjust `-march` and `-mabi` consistently):

```bash
# RV32I bare-metal build
riscv64-unknown-elf-gcc \
    -march=rv32i -mabi=ilp32 \
    -ffreestanding -nostdlib -nostartfiles \
    -O0 -g \
    -T linker.ld \
    start.s main.c -o firmware.elf

```

*(Note: If your `riscv64-unknown-elf-gcc` multilib only includes RV64, use `-march=rv64imac -mabi=lp64` instead.)*

---

### Task 3: Inspect Sections & Symbols with `objdump`

Run the following commands to verify your memory layout:

```bash
# 1. Dump section headers and disassembly
riscv64-unknown-elf-objdump -d -h firmware.elf

# 2. Dump symbol table to verify _start, _bss_start, _bss_end, and _stack_top
riscv64-unknown-elf-objdump -t firmware.elf | grep -E "(_start|_bss_|_stack_top|kMagicConstant|g_)"

```

Verify the following checkpoints in your output:

* [ ] `.text` has `VMA` (Virtual Memory Address) and `LMA` (Load Memory Address) equal to `0x80000000`.
* [ ] Disassembly confirms `_start` is the very first instruction at `0x80000000`.
* [ ] `.rodata`, `.data`, and `.bss` follow sequentially above `0x80000000` with no overlapping ranges.
* [ ] `.bss` has the `ALLOC` flag set and `CONTENTS` flag **absent** (`NOBITS`).
* [ ] `_stack_top - _bss_end == 0x4000` (16 KiB, 16-byte aligned).

---

### Task 4: Runtime Verification on QEMU `virt` (Bonus / Optional)

Boot your ELF image on QEMU and inspect the registers to prove `start.s` executed using your linker symbols:

```bash
qemu-system-riscv32 -machine virt -bios none -nographic -kernel firmware.elf -S -s

```

In a second terminal, connect GDB (or inspect via QEMU monitor `Ctrl-A C` -> `info registers`):

* Single-step past `la sp, _stack_top` and verify `sp` matches `_stack_top` from `objdump -t`.
* Verify `main` passes the `.bss` zero-check and reaches the `while (1)` loop rather than returning `-1`.

---

## 5. Deliverables & Grading Rubric

Submit a single archive (`week2_submission.zip`) containing:

1. `linker.ld` — Your commented custom linker script.
2. `objdump_output.txt` — Captured output of `riscv64-unknown-elf-objdump -d -h firmware.elf` and `riscv64-unknown-elf-objdump -t firmware.elf`.
3. `README.md` — Short answers to the three reflection questions below.

### Reflection Questions

1. **LMA vs. VMA:** In a system where firmware boots from Flash/ROM (`0x20000000`) instead of QEMU `-kernel` loading directly into RAM (`0x80000000`), how would your `linker.ld` `.data` directive change (using `AT>`), and what extra loop would `start.s` need?
2. **`.sbss` and `.sdata`:** Why do RISC-V linker scripts explicitly collect `.sdata` and `.sbss` alongside `.data` and `.bss`, and how do they relate to the `gp` (`x3`) global pointer register?
3. **Stack Alignment:** The RISC-V ABI mandates 16-byte stack alignment (`sp % 16 == 0`). What could happen if `_bss_end` ends on an 8-byte boundary and `_stack_top` is defined without aligning to 16 bytes?

### Rubric (100 Points)

| Criterion | Points | Details |
| --- | --- | --- |
| **`MEMORY` & `SECTIONS` structure** | 35 | `RAM` at `0x80000000`; `.text` (`*(.text.init)` first), `.rodata`, `.data`, `.bss` properly ordered and aligned. |
| **Exported Linker Symbols** | 25 | `_bss_start`, `_bss_end`, and `_stack_top` defined accurately with proper 16-byte stack alignment. |
| **`objdump` Verification** | 25 | Clean build with zero linker warnings; `objdump -d -h` confirms exact addresses and flags. |
| **Reflection Questions** | 15 | Accurate, concise answers covering Flash-to-RAM `.data` copy, `gp`-relative addressing, and ABI stack alignment. |