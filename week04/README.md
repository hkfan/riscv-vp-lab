# Week 4 Lab Assignment: RISC-V Memory-Mapped I/O (MMIO) & UART Driver

*(Quick note: Your prompt pasted the **Week 4** plan—MMIO & UART Driver—so this homework assignment covers Week 4. If you also want a standalone Week 3 doc or a revision of your earlier Week 3 draft, let me know.)*

## 1. Objective

By the end of this assignment, you will connect your bare-metal C runtime (`crt0` + `main`) to a real emulated peripheral on QEMU `virt`:

1. Map the NS16550A UART registers at base address `0x10000000` using `volatile` pointers.
2. Explain why `volatile` is mandatory for hardware register polling and what `volatile` does **not** guarantee (cacheability, bus barriers, atomicity).
3. Implement a polling UART driver (`uart_putc`, `uart_puts`, `uart_getc`) and run an interactive echo loop starting with `"Hello, Virtual RISC-V!"`.

---

## 2. Reading & Reference Links

* **NS16550A UART Datasheet:** Focus on the register map (`THR`/`RBR` at offset `0x00`, `LSR` at offset `0x05`) and polled TX/RX behavior.
* [National Semiconductor — NS16550A Datasheet (PDF)](https://courses.grainger.illinois.edu/ece391/su2025/docs/NS16550A.pdf)
* [Open SoC Debug — 16550 UART Register Summary](https://opensocdebug.readthedocs.io/en/latest/02_spec/07_modules/dem_uart/uartspec.html)


* **QEMU RISC-V `virt` Platform Docs:** Confirms the `virt` machine's NS16550-compatible UART device and serial console options.
* [QEMU Documentation — RISC-V `'virt'` Platform](https://www.qemu.org/docs/master/system/riscv/virt.html)


* **C `volatile` & MMIO Semantics:** Covers compiler elision/caching, `volatile` pointer casts, and why memory barriers matter alongside `volatile`.
* [OSDev Wiki — Memory Mapped Registers in C/C++](https://wiki.osdev.org/Memory_mapped_registers_in_C/C++)
* [EmbeddedRelated — Memory Mapped I/O in C](https://www.embeddedrelated.com/showarticle/1683.php)



---

## 3. Hardware Register Quick Reference (`0x10000000`)

| Offset | Address | Register | Direction | Key Bits for Polling |
| --- | --- | --- | --- | --- |
| `0x00` | `0x10000000` | `THR` (Transmitter Holding) | Write | Byte to transmit over TX |
| `0x00` | `0x10000000` | `RBR` (Receiver Buffer) | Read | Received byte from RX |
| `0x05` | `0x10000005` | `LSR` (Line Status) | Read | Bit 0 (`DR`): Data Ready; Bit 5 (`THRE`): TX holding empty |

---

## 4. Assignment Tasks

### Task 1: Implement `uart.h` and `uart.c`

Create a minimal polling driver using `volatile uint8_t *` pointers anchored at `UART0_BASE = 0x10000000UL`:

* `void uart_init(void)` — Optional hook (QEMU's emulated UART works out of the box without baud programming, though you can document `LCR`/`FCR` if targeting real silicon).
* `void uart_putc(char c)` — Spin until `LSR` indicates `THRE` (bit 5) is set, then write `c` to `THR` (`+0x00`).
* `void uart_puts(const char *s)` — Transmit each character via `uart_putc` (handle `\n` -> `\r\n` if your terminal expects CRLF).
* `char uart_getc(void)` — Spin until `LSR` indicates `DR` (bit 0) is set, then read and return `RBR` (`+0x00`).

### Task 2: Echo Application (`main.c`)

1. Call `uart_puts("Hello, Virtual RISC-V!\r\n");`
2. Enter an infinite polling loop: read a character with `uart_getc()`, echo it back with `uart_putc(ch)`, and optionally map `'\r'` to `"\r\n"` so interactive typing stays readable.

### Task 3: Compile, Link, and Run on QEMU `virt`

Reuse your `linker.ld` and `start.s` from Weeks 2–3, compile with `-O2` (important so you actually observe what happens if `volatile` is removed during your experiment):

```bash
riscv64-unknown-elf-gcc \
    -march=rv32i -mabi=ilp32 \
    -ffreestanding -nostdlib -nostartfiles \
    -O2 -g \
    -T linker.ld \
    start.s uart.c main.c -o uart_echo.elf

qemu-system-riscv32 -machine virt -bios none -nographic -kernel uart_echo.elf

```

*(Exit QEMU with `Ctrl-A`, then `x`.)*

### Task 4: Compiler Optimization Experiment

Temporarily strip `volatile` from your `LSR` polling pointer, recompile at `-O2`, and inspect the generated assembly with `riscv64-unknown-elf-objdump -d uart_echo.elf`. Note whether the compiler hoists or eliminates the status-register read.

---

## 5. Deliverables & Reflection Questions

Submit `week4_submission.zip` containing:

1. `uart.h`, `uart.c`, and `main.c`
2. `terminal_capture.txt` — Output showing `"Hello, Virtual RISC-V!"` and typed echo characters
3. `README.md` — Answers to:
* **Read-side effects:** Why is reading `RBR` (`0x10000000`) destructive to hardware status/FIFO state, and why would a debugger inspecting that address also affect it?
* **`volatile` limits:** At `-O2`, what does `volatile` prevent the compiler from doing in `uart_putc`, and why isn't `volatile` alone enough on a cached/out-of-order SoC with DMA or MMIO fences?
* **Polling vs. interrupts:** Where does a busy-wait `uart_getc()` waste cycles, and what QEMU `virt` interrupt controller would you wire up next?



### Rubric (100 Points)

| Criterion | Points | Details |
| --- | --- | --- |
| **MMIO register mapping & `volatile`** | 30 | Exact `0x10000000` base and `+0x00`/`+0x05` offsets; proper `volatile` usage. |
| **Driver API (`putc`, `puts`, `getc`)** | 30 | Safe `THRE`/`DR` polling, clean CRLF handling, zero compiler warnings. |
| **QEMU echo verification** | 25 | Prints `"Hello, Virtual RISC-V!"` and echoes interactive input cleanly. |
| **Reflection & `-O2` experiment** | 15 | Accurate disassembly observation and `volatile` boundary analysis. |
