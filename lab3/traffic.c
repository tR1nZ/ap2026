#include "mmio.h"

/* A and B are equivalent roads, each with three lanes. */
enum {
    A_RED = 1u << 0, A_YELLOW = 1u << 1, A_GREEN = 1u << 2,
    B_RED = 1u << 3, B_YELLOW = 1u << 4, B_GREEN = 1u << 5,
    FAST = 1u << 6, MIRROR = 1u << 7
};

struct phase { unsigned short milliseconds; unsigned char lights, fast_ticks; };
static const struct phase phases[] = {
    {1000, A_RED | B_RED,    1},
    {6000, A_GREEN | B_RED,  3},
    {2000, A_YELLOW | B_RED, 2},
    {1000, A_RED | B_RED,    1},
    {6000, A_RED | B_GREEN,  3},
    {2000, A_RED | B_YELLOW, 2}
};

static void start_timer(unsigned fast)
{
    write_io(TIMER + 4, 8); /* STOP */
    write_io(TIMER + 8, fast ? 1023 : 49999);
    write_io(TIMER + 12, 0);
    write_io(TIMER, 0);
    write_io(TIMER + 4, 6); /* START + CONT; poll the timeout flag. */
}

int main(void)
{
    unsigned phase = 0, elapsed = 0, mirroring = 1, previous_fast = 0;
    for (;;) {
        unsigned sw = read_io(SWITCHES);
        unsigned fast = sw & FAST;
        if (sw & MIRROR) {
            write_io(LEDS, sw);
            phase = elapsed = 0;
            mirroring = 1;
            continue;
        }
        write_io(LEDS, phases[phase].lights);
        if (mirroring || fast != previous_fast) {
            start_timer(fast);
            elapsed = 0;
            mirroring = 0;
            previous_fast = fast;
        }
        if (read_io(TIMER) & 1u) {
            unsigned duration = fast ? phases[phase].fast_ticks : phases[phase].milliseconds;
            write_io(TIMER, 0);
            if (++elapsed >= duration) {
                elapsed = 0;
                if (++phase == sizeof(phases) / sizeof(phases[0]))
                    phase = 0;
            }
        }
    }
}
