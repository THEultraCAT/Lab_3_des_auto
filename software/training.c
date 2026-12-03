#include "system.h"
#include "altera_avalon_pio_regs.h"

int main(void) {
    for (;;) {
        IOWR_ALTERA_AVALON_PIO_DATA(LEDS_BASE, IORD_ALTERA_AVALON_PIO_DATA(SWITCHES_BASE));
    }
}
