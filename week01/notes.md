# Week 1 RISC-V Bare-metal bring up on QEMU
# 12/7/2026 - 12/13/2026

The first part of the project is about a bare-metal RISC-V system and QEMU.
Bare-metal system is a system with no operating system, and no peripheral.
The purpose of getting this run is to learn about the RISC-V instruction set and the basic QEMU function.
QEMU is a virtualization software which emulates the execution of hardware in software. 

The reading assignment covers two parts.
The first part is about how to run the qemu bare-metal emulation, and its execution options, and its system boot flow.
The second part is to about the RISC-V instruction set, the RISC-V assembly program structure, and its debug flow.

# Reading 
---------------------
 *M-Mode*
The first stage is Boot-ROM in M-mode. It load the U-boot SPL to the SRAM. 
The second stage is the U-Boot SPL in M-mode. It sets up the DRAM, FIT image and load the OpenSPI. 
The third stage is the OpenSPI in M-Mode - setup run time SPI service, delegate trap and interrupt to S-Mode, drop CPU to S-Mode
----------------------
*S-Mode*
The forth stage is U-boot proper in S-Mode - the first stage of S-Mode, provide interactive CLI, read device tree and ACPI table, load Linux kernal and boot it.
The fifthe stage is the linux kernl - It boots and manage user application in S-mode

RV64GC - G is a generate extension with IMAFD (integer,Multiplication/Division,Atomic,FloatingPoint,Double ) C for compressed instruction 16bit

When -bios is not specific. The default OpenSPI BIOS is used.

Reading
https://www.qemu.org/docs/master/system/riscv/virt.html

boot options
flash configurations 
commands for running Linux and U-Boot on QEMU's RISC-V virt board
QEMU RISC-V System Emulator Overview for executables and board models.

virt - general virtual platform - does not corresponding to any real hardware

# Hardware 
-dtb - option generate device tree blob to the guest if not specificed
-smp - number of cpu node (should match the device tree blob)
-m - ram_size (should match the device tree blob)
need the line "riscv,clint0" - to locate the memory-mapped registers for M-mode timers and inter-processor interrupts(IPI)

# BootOption
- standard kernel (Linux) (Start at Stage 5, use default for earlier stage)
- S-mode U-boot bootloader with default OpenSBI firmware (Start at Stage 4, use default for earlier stage)
- U-boot SPL (M-mode) loads OpenSBI fw_dynamic (Start at Stage 3)
- U-boot proper (S-Mode) (Start at Stage 4)

pflash0(Read-only) -> pflash1(rw-store configuration data)

riscv-iommu-pci - iommu - pci
riscv-iommu-sys - iommu system platform device

# Boot Flow 
Boot ROM (M-mode) U-boot SPL -> U-Boot SPL (M-mode) -> OpenSBI(M-mode) -> U-Boot Proper (S-mode) -> Linux Kernel

1. Boot ROM (M-mode): Loads U-Boot SPL into on-chip SRAM.
2. U-Boot SPL (M-mode): Initializes DRAM, loads the FIT image (u-boot.itb) containing OpenSBI and U-Boot proper into DRAM, and jumps to OpenSBI.
3. OpenSBI (M-mode): Sets up runtime SBI services, delegates traps/interrupts to S-mode, and drops the CPU into S-mode as it jumps to U-Boot proper.
4. U-Boot Proper (S-mode): Provides the interactive CLI, reads the Device Tree / ACPI tables, loads the Linux kernel into RAM, and boots it.
5. Linux Kernel (S-mode): Boots and manages user applications in U-mode.
(Note: When running QEMU's virt machine directly with -bios default or -kernel, QEMU skips the Boot ROM and SPL stages because simulated RAM is already ready at startup.)

# TPM 
Trace Memory

# Glossary
CLINT - Core Local Interrupt
PLIC - Platform-level Interrupt Controller
virtio-mmio - transport devices
fw_cfg - allows guest to obtain data from QEMU
TCG - tiny code generator -  emulate all RISC-V privilage levels M,S,U
ACPI - Advance Configuration and Power Interface
SPL - secondary program loader - stripped-down, non-interactive version of U-boot
OpenSPI - Open Superviser Binary Interface - fw_dynamic, fw_jump, fw_payload is the its stage.
FIT - Flat Image Tree - a single structure container bundle multiple boot component together.

# RISC-V Instruction Set
The second reading assignment is the about RISC-V instruction set. Here is the link of the documentat that I am going to read. 
https://docs.riscv.org/reference/isa/_attachments/riscv-unprivileged.pdf

Core 
A component is termed a core if it contains an independent instruction fetch unit. 
Hart - Hardware Thread
A single core can support multiple thread
* coprocessor to refer to a unit that is attached to a RISC-V core and is mostly sequenced by a
RISC-V instruction stream - use RISC-V instruction stream
* accelerator to refer to either a non-programmable fixed-function unit or a core that can
operate autonomously but is specialized for certain tasks. - do not use RISC-V instruction stream
* EEI (Execution environment interface)
    - define initial state of the program
    - the number and type of harts
    - accessability and attribute of memory and IO region
    - behaviour of all legal instruction (ISA)
    - handling and interrupt and exeception

Example :
Bare-metal
ABI
SBI
RISC-V operating system
RISC-V hyperviser 
RISC-V emulation

XLEN to refer to the width of an integer register in bits
The four base ISAs in RISC-V are treated as distinct base ISAs.
The main advantage of explicitly separating base ISAs is that each base ISA can be optimized
for its needs without requiring to support all the operations needed for other base ISAs.

Three Coding Space in the ISA
1. Standard extensions and encodings are defined by RISC-V International; any extensions not defined by RISC-V International are non-standard.
2. Reserved encodings are currently not defined but are saved for future standard extensions; once thus used, they become standard encodings
3. Custom encodings shall never be used for standard extensions and are made available for vendor-specific non-standard extensions. 

# RISC-V Assembly Programmer's Manual 
The next reading assignmen is the RISC-V assembly programmer's Manuel
https://github.com/riscv-non-isa/riscv-asm-manual
details registers
addressing
standard pseudoinstructions for GNU and LLVM assemblers
x0-x31
|zero|ra|sp|gp|tp| t0-t2| s0-s1| a0-a7| s2-s11| t3-t6 |
|x0|x1|x2|x3|x4| x5-x7| x8-x9| x10-x17| x18-x27| x28-x31 |

## Integer Operation
We did not include special instruction-set support for overflow checks on integer arithmetic
operations in the base instruction set, as many overflow checks can be cheaply implemented
using RISC-V branches.

unsigned overflow checking
add t0, t1, t2
bltu t0, t1, overflow

signed overflow checking when one operand (the imm) sign is known
addi t0, t1, +imm;
blt t0, t1, overflow.

signed overflow checking when sign is unknown
add t0, t1, t2
slti t3, t2, 0      // Set t3 if t2 < 0
slt t4, t0, t1      // Set t4 if t0 < t1
bne t3, t4, overflow    // branch to overflow code if t3 and t4 is not equal

--------------------------------
# Install asciinema
brew install asciinema
brew install qemu riscv64-elf-gcc riscv64-elf-gdb
qemu-system-riscv64 --version 
riscv64-elf-gcc --version

The Example is in the following web site
https://www.vociferousvoid.org/index.php/2019/11/01/risc-v-bare-metal-programming-chapter-1-the-setup/
https://www.vociferousvoid.org
http://www.bravegnu.org/gnu-eprog/index.html

__________
# QEMU RISC-V virt Platform Documentation:
# RISC-V Bare Metal Programming 

qemu-system-riscv64 -machine virt -nographic -bios none -kernel boot.elf -S -s
quit to exit the emulator
When '-S -s' is used. GDB debug is enabled
-s - listen to the debug port in 1234
-S - freeze the CPU at start up before the first instruction

_______________________________
# Command used in another terminal

riscv64-elf-gdb boot.elf
(gdb) target remote :1234
(gdb) layout asm
(gdb) layout regs
(gdb) break _start
(gdb) continue
(gdb) stepi

The first two command can be replaced by the following
riscv64-elf-gdb boot.elf -ex "target remote :1234"

The command 'stepi' can be replaced by 'si'
The command 'i r' can also be used to show the register information
_______