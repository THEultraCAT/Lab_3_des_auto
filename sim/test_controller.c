#include <assert.h>
#include <stdio.h>
#include "../software/intersection.h"

static void check_cycle(uint8_t switches, const unsigned durations[6]) {
    const uint8_t expected[] = {0x09, 0x0C, 0x0A, 0x09, 0x21, 0x11};
    struct controller state = {0, 0, 0};
    for (unsigned repeat = 0; repeat < 2; ++repeat) {
        unsigned cycle_ms = 0;
        for (unsigned i = 0; i < 6; ++i) {
            for (unsigned t = 0; t < durations[i]; ++t) {
                uint8_t lamps = controller_tick(&state, switches);
                assert(lamps == expected[i]);
                assert((lamps & 0x24u) != 0x24u);
            }
            cycle_ms += durations[i];
        }
        assert(state.phase == 0 && state.elapsed_ms == 0);
        printf("PASS: switches=0x%02x cycle=%u total=%u ms\n", switches, repeat + 1, cycle_ms);
    }
}

int main(void) {
    const unsigned normal[] = {1000, 10000, 2000, 1000, 10000, 2000};
    const unsigned fast[] = {250, 2500, 500, 250, 2500, 500};
    check_cycle(0, normal);
    check_cycle(FAST_SWITCH, fast);
    for (unsigned i = 0; i < 6; ++i) {
        struct controller state = {(uint8_t)i, 0, 12};
        assert(controller_tick(&state, HOLD_RED_SWITCH) == ALL_RED);
        assert(state.phase == 0 && state.elapsed_ms == 0);
        for (unsigned t = 0; t < fast[0]; ++t)
            assert(controller_tick(&state, FAST_SWITCH) == ALL_RED);
        assert(controller_tick(&state, FAST_SWITCH) == 0x0C);
    }
    puts("PASS: all six emergency entries and return through clearance");
    struct controller state = {0, 0, 0};
    assert(controller_tick(&state, 0) == ALL_RED);
    for (unsigned t = 1; t < normal[0]; ++t)
        assert(controller_tick(&state, FAST_SWITCH) == ALL_RED);
    for (unsigned t = 0; t < fast[1]; ++t)
        assert(controller_tick(&state, FAST_SWITCH) == 0x0C);
    assert(controller_tick(&state, 0) == 0x0A);
    puts("PASS: speed switch takes effect at the next phase boundary");
}
