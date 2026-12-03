#include "intersection.h"
#include "system.h"
#include "io.h"
#include "altera_avalon_jtag_uart_regs.h"
#include "altera_avalon_pio_regs.h"
#include "altera_avalon_timer_regs.h"
#include <string.h>

#ifndef TIMER_CLOCKS_PER_TICK
#define TIMER_CLOCKS_PER_TICK (TIMER_0_FREQ / 1000u)
#endif

static void log_line(const char *line) {
    uint32_t control = IORD_ALTERA_AVALON_JTAG_UART_CONTROL(JTAG_UART_0_BASE);
    uint32_t space = (control & ALTERA_AVALON_JTAG_UART_CONTROL_WSPACE_MSK)
        >> ALTERA_AVALON_JTAG_UART_CONTROL_WSPACE_OFST;

    // Drop a complete line when the FIFO is full so signal timing keeps running.
    if (space < strlen(line)) {
        return;
    }
    for (; *line; ++line) {
        IOWR_ALTERA_AVALON_JTAG_UART_DATA(JTAG_UART_0_BASE, (uint8_t)*line);
    }
}

static void start_timer(void) {
    uint32_t reload = TIMER_CLOCKS_PER_TICK - 1u;
    IOWR_ALTERA_AVALON_TIMER_CONTROL(TIMER_0_BASE, ALTERA_AVALON_TIMER_CONTROL_STOP_MSK);
    IOWR_ALTERA_AVALON_TIMER_STATUS(TIMER_0_BASE, 0);
    IOWR_ALTERA_AVALON_TIMER_PERIODL(TIMER_0_BASE, reload & 0xFFFFu);
    IOWR_ALTERA_AVALON_TIMER_PERIODH(TIMER_0_BASE, reload >> 16);
    IOWR_ALTERA_AVALON_TIMER_CONTROL(TIMER_0_BASE,
        ALTERA_AVALON_TIMER_CONTROL_CONT_MSK | ALTERA_AVALON_TIMER_CONTROL_START_MSK);
}

int main(void) {
    struct controller state = {0, 0, 0};
    uint8_t was_holding = 0;
    IOWR_ALTERA_AVALON_PIO_DATA(LEDS_BASE, ALL_RED);
    log_line("Variant 4: two equal 4-lane roads\n");
    start_timer();
    for (;;) {
        while (!(IORD_ALTERA_AVALON_TIMER_STATUS(TIMER_0_BASE) & ALTERA_AVALON_TIMER_STATUS_TO_MSK)) {
        }
        IOWR_ALTERA_AVALON_TIMER_STATUS(TIMER_0_BASE, 0);
        uint8_t switches = IORD_ALTERA_AVALON_PIO_DATA(SWITCHES_BASE);
        uint8_t holding = switches & HOLD_RED_SWITCH;
        uint8_t phase = state.phase;
        uint8_t entering_phase = state.elapsed_ms == 0;
        IOWR_ALTERA_AVALON_PIO_DATA(LEDS_BASE, controller_tick(&state, switches));

        if (holding && !was_holding) {
            log_line("SW0 hold: A red, B red\n");
        } else if (!holding && entering_phase) {
            log_line(phases[phase].message);
        }
        was_holding = holding;
    }
}
