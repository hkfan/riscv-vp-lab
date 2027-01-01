OUTPUT_ARCH("riscv")
ENTRY(_start)

MEMORY 
  {
    ram (rwx) : ORIGIN = 0x80000000, LENGTH = 128M
  }

SECTIONS
  {
    .text : ALIGN(4) {
      *(.text.init) *(.text .text.*) 
    } > ram
    
    .rodata : ALIGN(8) {
      *(.rodata .rodata.*) *(.srodata .srodata.*)
    } > ram

    .data : ALIGN(8) {
      *(.data .data.*) *(.sdata .sdata.*)
    } > ram

    .bss : ALIGN(8) {
      _bss_start = . ; 
      *(.bss .bss.*) *(COMMON) *(.sbss .sbss.*)
      _bss_end = . ;
      . += 0x4000 ;
      _stack_top = ALIGN(16);
    } > ram
  }