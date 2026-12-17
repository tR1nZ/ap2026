#include "mmio.h"

/* A and B are equivalent roads, each with three lanes. */
enum {
    A_RED = 1u << 0, A_YELLOW = 1u << 1, A_GREEN = 1u << 2,
    B_RED = 1u << 3, B_YELLOW = 1u << 4, B_GREEN = 1u << 5,
    FAST = 1u << 6, MIRROR = 1u << 7
};

struct phase { unsigned short milliseconds; unsigned char lights, fast_ms; };
static const struct phase phases[] = {
    {1000, A_RED | B_RED,    1},
    {6000, A_GREEN | B_RED,  3},
    {2000, A_YELLOW | B_RED, 2},
    {1000, A_RED | B_RED,    1},
    {6000, A_RED | B_GREEN,  3},
    {2000, A_RED | B_YELLOW, 2}
};

int main(void)
{
    unsigned phase = 0, elapsed = 0, mirroring = 0;
    write_io(TIMER + 4, 6); /* START + CONT; use the timeout flag by polling. */
    for (;;) {
        unsigned sw = read_io(SWITCHES);
        if (sw & MIRROR) {
            write_io(LEDS, sw);
            phase = elapsed = 0;
            mirroring = 1;
            continue;
        }
        write_io(LEDS, phases[phase].lights);
        if (mirroring) {
            write_io(TIMER, 0);
            mirroring = 0;
        }
        if (read_io(TIMER) & 1u) {
            unsigned duration = sw & FAST ? phases[phase].fast_ms :
                                           phases[phase].milliseconds;
            write_io(TIMER, 0);
            if (++elapsed >= duration) {
                elapsed = 0;
                if (++phase == sizeof(phases) / sizeof(phases[0]))
                    phase = 0;
            }
        }
    }
}
