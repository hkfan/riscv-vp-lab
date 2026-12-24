# Week 3 Lab Assignment: RISC-V Startup Code (`crt0`) & Jumping to C

## 1. Objective

In Week 2 you mapped sections in `linker.ld` and verified them with `objdump`. In Week 3 you will turn those linker symbols into a working C runtime handoff:

1. Apply the RISC-V calling convention (register preservation rules, argument/return registers, and 16-byte stack alignment).
2. Expand `start.s` to set `sp` to `_stack_top`, optionally initialize `gp` (if using linker relaxation), zero `[ _bss_start, _bss_end )`, and transfer control to `main()`.
3. Prove in GDB that uninitialized C globals in `.bss` start as non-zero garbage (or pre-seed memory) before `crt0`, and evaluate to `0` when `main()` begins.

---

## 2. Reading & Reference Links

* **RISC-V ELF psABI Specification (Procedure Calling Convention):** Official register roles, caller/callee-saved rules, and frame conventions.
* [RISC-V ELF psABI Document (GitHub Pages)](https://riscv-non-isa.github.io/riscv-elf-psabi-doc/)


* **Cornell CS 3410 — Calling Conventions:** Clear breakdown of `a0–a7`, `ra`, `s0–s11`, and `call`/`ret` pseudo-instructions.
* [Cornell CS 3410 — Assembly Calling Conventions](https://www.cs.cornell.edu/courses/cs3410/2024fa/notes/asm-call.html)


* **SFU CS 295 — Understanding RISC-V Calling Convention:** Walkthrough of prologue/epilogue mechanics and why `t` vs. `s` registers behave differently across calls.
* [SFU CS 295 — RISC-V Calling Convention Notes (PDF)](https://www2.cs.sfu.ca/~ashriram/Courses/CS295/assets/notebooks/RISCV/RISCV_CALL.pdf)


* **Bare-Metal Startup & `crt0` Concepts:** Practical examples of stack setup, `.bss` clearing, and C/C++ runtime handoff.
* [RISC-V Bare-Metal Labs I (Boot, `.bss`, and `start.S`)](https://blog.jyotiprakash.org/riscv-bare-metal-labs-1/)
* [Modern C++ for Bare-Metal RISC-V — Startup](https://philmulholland.medium.com/modern-c-for-bare-metal-risc-v-zero-to-blink-part-3-startup-bbdb288be681)



---

## 3. Core Concepts Cheat Sheet

| Register / ABI | Role | Preserved Across Calls? | Why It Matters in `crt0` |
| --- | --- | --- | --- |
| `zero` (`x0`) | Hardwired `0` | N/A | Fast source for clearing `.bss` (`sw`/`sd`/`sb zero`). |
| `ra` (`x1`) | Return address | No | Updated by `call` / `jal` when jumping to `main()`. |
| `sp` (`x2`) | Stack pointer | Yes | Must point to 16-byte-aligned `_stack_top` before calling C. |
| `gp` (`x3`) | Global pointer | Unallocatable | Used by linker relaxation for small data; avoid clobbering in `crt0`. |
| `t0–t6` (`x5–x7`, `x28–x31`) | Temporaries | No | Safe scratch registers for loop pointers/bounds in `start.s`. |
| `s0–s11` (`x8–x9`, `x18–x27`) | Callee-saved | Yes (`s0`/`fp`) | C functions save/restore these in their prologue/epilogue. |
| `a0–a7` (`x10–x17`) | Args / return values | No | `a0` carries `main()`'s return code back to caller. |

---

## 4. Assignment Tasks

### Task 1: Expand `start.s` (`crt0`)

Reuse your Week 2 `linker.ld` symbols (`_stack_top`, `_bss_start`, `_bss_end`). Implement `_start` in `start.s` so that it:

1. Initializes `sp` from `_stack_top`.
2. Clears `[ _bss_start, _bss_end )` to `0` using a byte or word/doubleword loop (handle the case where `_bss_start == _bss_end`).
3. Calls `main` (and if your `linker.ld` defines `__global_pointer$`, optionally sets `gp` before `call main`—or keep `.option norelax` in mind if you omit `gp` init).
4. Handles return from `main` cleanly (e.g., spin in a `wfi` loop, or capture `a0` in a register/halt trap for GDB inspection).

### Task 2: C Test Program (`main.c`)

Write a `main.c` with:

* At least two uninitialized globals (`uint32_t g_counter;`, `uint8_t g_scratch[128];`) so they land in `.bss`.
* At least one initialized global (`uint32_t g_seed = 0xA5A55A5A;`) so `.data` is visibly separate.
* A small helper function called from `main()` (e.g., `accumulate(uint32_t x)`) so you can also observe `ra`, `sp`, and `a0` in a real stack frame.

### Task 3: Build with Debug Symbols

Compile with `-g` and `-O0` (matching your Week 2 flags) so GDB maps instructions to `start.s` and `main.c` accurately:

```bash
riscv64-unknown-elf-gcc \
    -march=rv32i -mabi=ilp32 \
    -ffreestanding -nostdlib -nostartfiles \
    -O0 -g \
    -T linker.ld \
    start.s main.c -o firmware.elf

```

### Task 4: GDB Verification of `.bss` Zeroing & Stack Setup

1. Launch QEMU paused for GDB:
```bash
qemu-system-riscv32 -machine virt -bios none -nographic -kernel firmware.elf -S -s

```

2. In GDB (`riscv64-unknown-elf-gdb firmware.elf`):
* Connect: `target remote :1234`
* Break at `_start` and `main`: `b _start` and `b main`, then `continue`.
* At `_start`, inspect `&_bss_start`, `&_bss_end`, and `$sp` before and after the `sp` init instruction.
* **Pre-clear check (optional/recommended):** Before stepping past `bss_clear_loop`, use GDB's `set {unsigned int}&g_counter = 0xDEADBEEF` (or inspect raw RAM words) to prove the loop actually overwrites non-zero contents.
* Continue to `main` and verify:
* `print /x g_counter` -> `0x0`
* `print /x g_scratch[0]` and `print /x g_scratch[127]` -> `0x0`
* `info registers sp ra a0` and `backtrace`

---

## 5. Deliverables & Reflection Questions

Submit `week3_submission.zip` with:

1. `start.s` and `main.c`
2. `gdb_session.log` (captured commands and outputs showing `sp`, `_bss_start`/`_bss_end`, pre/post `.bss` values, and `main` entry)
3. Short answers to:
* **Word vs. byte `.bss` loop:** If you optimize the clear loop from `sb` to `sw` (or `sd`), what alignment assumptions must hold for `_bss_start` and `_bss_end`, and how do you handle trailing bytes?
* **Calling convention check:** When `main()` calls a helper function, which registers is the helper allowed to overwrite without saving, and which must it restore?
* **Stack growth direction:** Why does `sp` start at `_stack_top` (the high address of the stack region) rather than `_bss_end`?


### Rubric (100 Points)

| Criterion | Points | Details |
| --- | --- | --- |
| **`crt0` correctness (`start.s`)** | 35 | `sp` set to `_stack_top`, empty-`.bss` safe loop, valid call to `main`, clean halt. |
| **GDB `.bss` proof** | 30 | Demonstrates non-zero values before loop completion and `0` at `main` entry. |
| **ABI & stack inspection** | 20 | Accurate `sp`, `ra`, `a0`, and frame checks in GDB log. |
| **Reflection questions** | 15 | Clear alignment, preservation, and stack-growth reasoning. |
