/* The board mps2-an500 of QEMU: a Cortex-M7 with 4 MB for the program and 16 MB for the rest, as much as a Playdate has.
   The stack is as large as the one playdate-nim asks for: 61,800 bytes. */
MEMORY { code (rx): ORIGIN = 0, LENGTH = 4M  fast (rwx): ORIGIN = 0x20000000, LENGTH = 4M  ram (rwx): ORIGIN = 0x60000000, LENGTH = 16M }
ENTRY(reset)
SECTIONS {
  .text : { KEEP(*(.vectors)) *(.text*) *(.rodata*) *(.init) *(.fini) . = ALIGN(8); } > code
  .ARM.extab : { *(.ARM.extab*) } > code
  .ARM.exidx : { *(.ARM.exidx*) } > code
  .init_array : { __preinit_array_start = .; __preinit_array_end = .; __init_array_start = .; KEEP(*(.init_array*)) __init_array_end = .; __fini_array_start = .; __fini_array_end = .; } > code
  .data : { *(.data*) } > fast
  .bss : { *(.bss*) *(COMMON) } > fast
  .stack (NOLOAD) : { . = ALIGN(8); __stack_low = .; . = . + 61800; __stack_top = .; end = .; } > fast
  .heap (NOLOAD) : { __heap_low = .; . = . + 15M; __heap_top = .; } > ram
}
