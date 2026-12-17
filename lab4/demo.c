#include "../lab3/mmio.h"

static void putc_uart(unsigned character)
{
    /* A detached JTAG terminal must never block the LED result. */
    if (read_io(UART + 4) >> 16)
        write_io(UART, character);
}

static void print_hex(unsigned value)
{
    static const char digits[] = "0123456789ABCDEF";
    unsigned shift;
    for (shift = 32; shift != 0; ) {
        shift -= 4;
        putc_uart(digits[(value >> shift) & 15u]);
    }
}

int main(void)
{
    static const unsigned words[] = {
        12u, 0x17122026u, 0x4C45534Eu, 0x564C4144u
    };
    unsigned index, pass = 1;
    for (index = 0; index != 4; ++index)
        write_io(APB + 4 * index, words[index]);

    for (index = 0; index != 4; ++index) {
        unsigned actual = read_io(APB + 4 * index);
        pass &= actual == words[index];
        print_hex(actual);
        putc_uart('\n');
    }
    putc_uart(pass ? 'P' : 'F');
    putc_uart('\n');
    for (;;) {
        unsigned index = read_io(SWITCHES) & 3u;
        unsigned value = read_io(APB + 4 * index);
        write_io(LEDS, (pass ? 0x80u : 0u) | (value & 0x7fu));
    }
}
