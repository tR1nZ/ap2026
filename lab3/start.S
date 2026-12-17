    .section .reset, "ax"
    .global _start
_start:
    movia sp, _stack_top
    call main
1:  br 1b

    .section .exceptions, "ax"
2:  br 2b
