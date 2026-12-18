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

Type of Section.
loadable - the contents should be loaded into memory when the output file is run.
allocatable - a section with no contents AND set aside in the memory.
debug info

VMA - virtual memory address - the address the section will have when output file is run.
LMA - load memory address - the address at which the section will be loaded.

use 'objdump -h' to see the sections.

Every object file has a Symbol Table (a list of symbols).
Every symbol has a name.
Every defined symbol has an address.
Every defined function, global or static variables become a defined symbol.
Every undefined function or global variable which is referenced in the output file become an undefined symbol.

use 'objdump -t' to see the symbols.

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

ENTRY command
a symbol assignment
an output section description -  https://sourceware.org/binutils/docs/ld/Output-Section-Description.html
an overlay description - An overlay description provides an easy way to describe sections which are to be loaded as part of a single memory image but are to be run at the same memory address. 

### Output section 
Every section has a 
VMA - specified by output section address
LMA - specified by AT or AT> keyword - specify the exact load address of the section.

### Memory Command

### To be Understood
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

```
MEMORY
  {
    rom (rx)  : ORIGIN = 0, LENGTH = 256K
    ram (!rx) : org = 0x40000000, l = 4M
  }
```
