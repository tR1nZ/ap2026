#ifndef MMIO_H
#define MMIO_H

enum {
    SWITCHES = 0x1000,
    LEDS = 0x1010,
    UART = 0x1020,
    TIMER = 0x1040,
    APB = 0x1080
};

static inline unsigned read_io(unsigned addr)
{
    return __builtin_ldwio((void *)addr);
}

static inline void write_io(unsigned addr, unsigned value)
{
    __builtin_stwio((void *)addr, value);
}

#endif
