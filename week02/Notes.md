# Week2 12/13-12/19
# Reading Assignment

## GNU linker script
### Basic Concept

*Source*:

https://sourceware.org/binutils/docs/ld/Basic-Script-Concepts.html

The input of a linker is object files.
The output of a linker is an executable, which is also an object file.
Each object file has a list of sections.
Eash section has a name and a size. Some section has section content or data.

* Type of Section.
  1. loadable - the contents should be loaded into memory when the output file is run.
  2. allocatable - a section with no contents AND set aside in the memory.
  3. debug info

* VMA - virtual memory address - the address the section will have when output file is run.
* LMA - load memory address - the address at which the section will be loaded.

* Use 'objdump -h' to see the sections.

* Every object file has a Symbol Table (a list of symbols).
* Every symbol has a name.
* Every defined symbol has an address.
* Every defined function, global or static variables become a defined symbol.
* Every undefined function or global variable which is referenced in the output file become an undefined symbol.

* Use 'objdump -t' to see the symbols.

### Section Command 

*Source:*
https://sourceware.org/binutils/docs/ld/SECTIONS.html

Example
```
SECTIONS
{
  sections-command
  sections-command
  ...
}
```

* ENTRY command - a symbol assignment

* An output section description 

*Source:* 

https://sourceware.org/binutils/docs/ld/Output-Section-Description.html

* An overlay description - An overlay description provides an easy way to describe sections which are to be loaded as part of a single memory image but are to be run at the same memory address. 

### Output Section 
Every section has a 
* VMA - specified by output section address
* LMA - specified by AT or AT> keyword - specify the exact load address of the section.

### Memory Command
* Use to override the allocation of Memory.
* Describe the location and size of blocks of memory in the target.
* Describe which memory regions may be used by the linker, and which memory regions it must avoid.

#### Example 1

```
MEMORY
  {
    name [(attr)] : ORIGIN = origin, LENGTH = len
    ...
  }
```
Here below is the example of a memory command.
```
MEMORY
  {
    rom (rx)  : ORIGIN = 0, LENGTH = 256K
    ram (!rx) : org = 0x40000000, l = 4M
  }
```

The first word (rom, ram) is the name of the memory block. The letter in the parathese is the attribute:
  - rx means readable, executable
  - !rx means not readable, not executable
  - ORIGIN or org is the address
  - LENGTH or l is the length of the region

#### Example 2

```
SECTIONS
  {
  .text 0x1000 : { *(.text) _etext = . ; }
  .mdata 0x2000 :
    AT ( ADDR (.text) + SIZEOF (.text) )
    { _data = . ; *(.data); _edata = . ;  }
  .bss 0x3000 :
    { _bstart = . ;  *(.bss) *(COMMON) ; _bend = . ;}
}
```
Explaination:
* Each line start with "." is a section command.
* In the example above, it has 3 output command.
* The first word of an output command is the output secion name.
* The second word is the output address. It is a VMA (virtual memory address)
* If there is and AT keyword, then the address followed by it is the LMA
* In inside the bracket, it is the output-section-command. It can be one of the following.
  1. a symbol assignment
  2. an input section description
  3. data values to include directly
  4. a special output section keyword
* In the first command, it is an input section description(2, wild card pattern) and assignment(1)
* In the second command, it is an assignment, the .mdata output section has the VMA 0x2000.
It is loaded to a LMA address right after the .text region because it has the attribute AT.
And the address right after .text is ADDR(.text) + SIZEOF(.text).
The variable _data, _edata is assigned to the beginning and the end of the section.
* In the third command, the output section .bss is loaded at VMA 0x3000.
The variable _bstart, _bend is assigned to the beginning and the end of the section.
_data, _edata, _bstart, bend are an extern variables. They can be reference by the program.

#### Example 3:
 
```
*(.text .rdata)
*(.text) *(.rdata)
```
Explaination:
* The first one has the order of (.text)(.data)(.text)(.data)...., where text and data section is alternating.
* The second one has the order of all text region first, and then all data region.

#### Example 4
```
SECTIONS {
  outputa 0x10000 :
    {
    all.o
    foo.o (.input1)
    }
  outputb :
    {
    foo.o (.input2)
    foo1.o (.input1)
    }
  outputc :
    {
    *(.input1)
    *(.input2)
    }
}
```

Explaination:
* There are 3 output sections.
* The first output section has the VMA 0x10000 and it gets its input from all.o and the input section .input1 from foo.o
* The second output section get the .input2 section from foo.o and .input1 section from foo1.o.
* The third output section get the reset of the .input1 and .input2 from the other object files.

#### Example 5
You can assign a section to a previously defined region of memory by using ‘>region’. See MEMORY Command.

Here is a simple example:

```
MEMORY { rom : ORIGIN = 0x1000, LENGTH = 0x1000 }
SECTIONS { ROM : { *(.text) } >rom }
```

Explaination:
* Memory section "rom" is defined in the first command.
* The second command assign output section "ROM" to the memory region.

### Reading Focus
#### Output section syntax, input section wildcards 
```
(*(.text.init), *(.text .text.*), *(.rodata*), *(.data*), *(.bss*)), 
```
#### Alignment operators 
```
(ALIGN(4), ALIGN(8), ALIGN(16)), 
```
#### Assigning boundary symbols 
```
(_bss_start = .;, _bss_end = .;, _stack_top = .;).
```

#### ELF Selections
#### 1. OSDev Wiki — ELF Format
*Source:*
https://wiki.osdev.org/ELF

#### 2. System V Application Binary Interface
*Source:*
https://github.com/riscv-non-isa/riscv-elf-psabi-doc/blob/master/riscv-elf.adoc
https://github.com/riscv-non-isa/riscv-elf-psabi-doc

#### 3. Under the hood of executable
*Source:*
https://github.com/mohitmishra786/underTheHoodOfExecutables/blob/main/src/Ch-3-Sections-Organizing-Code-And-Data/Understanding-ELF-Sections.md

#### QEMU Virtual Platform
#### 1. QEMU Documentation
*Source:*
https://www.qemu.org/docs/master/system/riscv/virt.html

#### 2. RISC-V Unprivileged & Privileged Specifications
*Source*

## Coding
1. During the process "isl" is not installed.
I need to type
```
brew install isl
```
to resolve it.


2. When running the linker, there is an error about
relocation truncated to fit: R_RISCV_HI20 against symbol `g_uninitialized_var' defined in .sbss section in ccrh0uuU.o

The compiler flag
```
-mcmodel=medany
```
is added to solve this.

It is because the ram starts at 0x80000000, every symbol in .text, .rodata, .data, and .bss gets placed at 0x80000000 or higher.

* By default, GCC assumes -mcmodel=medlow, which only supports addresses from -0x80000000 up to 0x7FFFFFFF. 0x80000000 is 1 byte past that upper limit.

* Adding -mcmodel=medany to the CFLAGS switches GCC to PC-relative addressing (auipc), allowing the code to execute and access variables anywhere within ±2 GiB of its current location (including 0x80000000–0x88000000).

## Questions
1. LMA vs. VMA: In a system where firmware boots from Flash/ROM (0x20000000) instead of QEMU -kernel loading directly into RAM (0x80000000), how would your linker.ld .data directive change (using AT>), and what extra loop would start.s need?

#### Answer : 
In the output section of the .text region. Add the address AT>(0x20000000) right after the section name.

2. .sbss and .sdata: Why do RISC-V linker scripts explicitly collect .sdata and .sbss alongside .data and .bss, and how do they relate to the gp (x3) global pointer register?

#### Answer : 

.sbss/sdata vs. .bss/data (Sections)
| Feature	| .sbss/data (Small BSS/DATA)	| .bss/data (Standard BSS/DATA) |
| --- | --- | --- |
| Contents | Small zero-initialized global/static variables (e.g., int, char, pointers, small structs ≤ 8 bytes). |	Larger zero-initialized variables (e.g., large arrays, buffers, structs > 8 bytes). |
| Addressing Mode | GP-relative (Global Pointer): Accessed via a single instruction using a fixed offset from the gp register (in architectures like RISC-V and MIPS). | Standard / PC-relative: Often requires a multi-instruction sequence to load the full memory address. |
| Range Limit | Limited by the immediate offset size of the instruction (e.g., ±2 KB around gp in RISC-V). | Can be placed anywhere in the entire address space. |
| Why Separate Them? | Keeps small, frequently accessed variables packed tightly near the Global Pointer so large arrays don't push them out of single-instruction reach.	| Prevents large buffers from hogging the limited fast-access address window. |

sbss and sdata stands for short bss and short data.

3. Stack Alignment: The RISC-V ABI mandates 16-byte stack alignment (sp % 16 == 0). What could happen if _bss_end ends on an 8-byte boundary and _stack_top is defined without aligning to 16 bytes?

#### Answer :
If the top address of the stack is not aligned. The load or store instruction to that address will not be aligned. The content of the operations will not be deterministic.