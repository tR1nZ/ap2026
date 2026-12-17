ENTRY(_start)
MEMORY { ram (rwx) : ORIGIN = 0x0, LENGTH = 4096 }
SECTIONS
{
    .reset 0x0 : { KEEP(*(.reset)) } > ram
    .exceptions 0x20 : { KEEP(*(.exceptions)) } > ram
    .text 0x40 : { *(.text*) *(.rodata*) } > ram
    .data : { *(.data*) *(.sdata*) } > ram
    .bss (NOLOAD) : { *(.bss*) *(.sbss*) *(COMMON) } > ram
    _stack_top = ORIGIN(ram) + LENGTH(ram);
    ASSERT(SIZEOF(.bss) == 0, "Startup has no BSS initialization")
    ASSERT(. <= _stack_top - 256, "Firmware leaves less than 256 B for stack")
}
