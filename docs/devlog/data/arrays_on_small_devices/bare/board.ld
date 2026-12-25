/* Where the parts of a program go on the emulated board: code from 0, memory from 0x20000000. */
SECTIONS { . = 0; .text : { KEEP(*(.vec)) *(.text*) *(.rodata*) } .ARM.exidx : { *(.ARM.exidx*) } . = 0x20000000; .data : { *(.data*) } .bss : { _sbss = .; *(.bss*) *(COMMON) _ebss = .; end = .; } }
