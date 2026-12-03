#ifndef INTERSECTION_H
#define INTERSECTION_H

#include <stdint.h>

#define ALL_RED 0x09u
#define HOLD_RED_SWITCH 0x01u
#define FAST_SWITCH 0x02u

#ifndef PHASE_TIME_DIVISOR
#define PHASE_TIME_DIVISOR 1u
#endif

#define PHASE_TIMING(lamps, normal, fast, message) \
    {lamps, (normal) / PHASE_TIME_DIVISOR, (fast) / PHASE_TIME_DIVISOR, message}

struct phase {
    uint8_t lamps;
    uint16_t normal_ms;
    uint16_t fast_ms;
    const char *message;
};

static const struct phase phases[] = {
    PHASE_TIMING(ALL_RED, 1000, 250, "A: red, B: red\n"),
    PHASE_TIMING(0x0C, 10000, 2500, "A: green, B: red\n"),
    PHASE_TIMING(0x0A, 2000, 500, "A: yellow, B: red\n"),
    PHASE_TIMING(ALL_RED, 1000, 250, "A: red, B: red\n"),
    PHASE_TIMING(0x21, 10000, 2500, "A: red, B: green\n"),
    PHASE_TIMING(0x11, 2000, 500, "A: red, B: yellow\n")
};

#define PHASE_COUNT (sizeof phases / sizeof phases[0])

struct controller {
    uint8_t phase;
    uint8_t fast;
    uint16_t elapsed_ms;
};

/* Called once per millisecond. Timing mode is sampled at phase entry. */
static uint8_t controller_tick(struct controller *state, uint8_t switches) {
    if (switches & HOLD_RED_SWITCH) {
        state->phase = 0;
        state->elapsed_ms = 0;
        return ALL_RED;
    }

    if (state->elapsed_ms == 0) {
        state->fast = switches & FAST_SWITCH;
    }
    const struct phase *phase = &phases[state->phase];
    uint16_t duration = state->fast ? phase->fast_ms : phase->normal_ms;
    if (++state->elapsed_ms == duration) {
        state->phase++;
        if (state->phase == PHASE_COUNT) {
            state->phase = 0;
        }
        state->elapsed_ms = 0;
    }
    return phase->lamps;
}

#endif
