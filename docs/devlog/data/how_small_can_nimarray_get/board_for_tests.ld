/* The same board for the tests, whose numbers from NumPy do not fit in the 4 MB beside the program: they go in the large memory. */
MEMORY { code (rx): ORIGIN = 0, LENGTH = 4M  fast (rwx): ORIGIN = 0x20000000, LENGTH = 4M  ram (rwx): ORIGIN = 0x60000000, LENGTH = 16M }
ENTRY(reset)
SECTIONS {
  .text : { KEEP(*(.vectors)) *(.text*) *(.init) *(.fini) . = ALIGN(8); } > code
  .ARM.extab : { *(.ARM.extab*) } > code
  .ARM.exidx : { *(.ARM.exidx*) } > code
  .init_array : { __preinit_array_start = .; __preinit_array_end = .; __init_array_start = .; KEEP(*(.init_array*)) __init_array_end = .; __fini_array_start = .; __fini_array_end = .; } > code
  .rodata : { *(.rodata*) } > ram
  .data : { *(.data*) } > fast
  .bss : { *(.bss*) *(COMMON) } > fast
  .stack (NOLOAD) : { . = ALIGN(8); __stack_low = .; . = . + 61800; __stack_top = .; end = .; } > fast
  .heap (NOLOAD) : { . = ALIGN(8); __heap_low = .; } > ram
  __heap_top = ORIGIN(ram) + LENGTH(ram);
}
