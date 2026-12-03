package require -exact qsys 13.0

create_system nios_system
set_project_property DEVICE_FAMILY "Cyclone II"
set_project_property DEVICE EP2C20F484C7

add_instance clk_0 clock_source
set_instance_parameter_value clk_0 clockFrequency 50000000
set_instance_parameter_value clk_0 clockFrequencyKnown true
add_instance cpu_0 altera_nios2_qsys
set_instance_parameter_value cpu_0 impl Tiny
set_instance_parameter_value cpu_0 resetSlave onchip_memory2_0.s1
set_instance_parameter_value cpu_0 resetOffset 0
set_instance_parameter_value cpu_0 exceptionSlave onchip_memory2_0.s1
set_instance_parameter_value cpu_0 exceptionOffset 32
set_instance_parameter_value cpu_0 setting_activateTrace false

add_instance onchip_memory2_0 altera_avalon_onchip_memory2
set_instance_parameter_value onchip_memory2_0 memorySize 4096
set_instance_parameter_value onchip_memory2_0 dataWidth 32
set_instance_parameter_value onchip_memory2_0 writable true
set_instance_parameter_value onchip_memory2_0 initMemContent true

add_instance switches altera_avalon_pio
set_instance_parameter_value switches width 8
set_instance_parameter_value switches direction Input
add_instance leds altera_avalon_pio
set_instance_parameter_value leds width 8
set_instance_parameter_value leds direction Output
set_instance_parameter_value leds resetValue 9
add_instance jtag_uart_0 altera_avalon_jtag_uart
add_instance timer_0 altera_avalon_timer
set_instance_parameter_value timer_0 counterSize 32
set_instance_parameter_value timer_0 fixedPeriod false
set_instance_parameter_value timer_0 alwaysRun false
set_instance_parameter_value timer_0 period 1
set_instance_parameter_value timer_0 periodUnits MSEC

foreach instance {switches leds jtag_uart_0 timer_0} {
    add_connection clk_0.clk $instance.clk
    add_connection clk_0.clk_reset $instance.reset
}
add_connection clk_0.clk cpu_0.clk
add_connection clk_0.clk_reset cpu_0.reset_n
add_connection clk_0.clk onchip_memory2_0.clk1
add_connection clk_0.clk_reset onchip_memory2_0.reset1
foreach reset {onchip_memory2_0.reset1 switches.reset leds.reset jtag_uart_0.reset timer_0.reset cpu_0.reset_n} {
    add_connection cpu_0.jtag_debug_module_reset $reset
}

add_connection cpu_0.instruction_master onchip_memory2_0.s1
add_connection cpu_0.instruction_master cpu_0.jtag_debug_module
foreach peripheral {onchip_memory2_0.s1 cpu_0.jtag_debug_module switches.s1 leds.s1 timer_0.s1 jtag_uart_0.avalon_jtag_slave} {
    add_connection cpu_0.data_master $peripheral
}
foreach master {instruction_master data_master} {
    set_connection_parameter_value cpu_0.$master/onchip_memory2_0.s1 baseAddress 0x00002000
    set_connection_parameter_value cpu_0.$master/cpu_0.jtag_debug_module baseAddress 0x00003800
}
foreach {peripheral address} {switches.s1 0x3000 leds.s1 0x3010 timer_0.s1 0x3020 jtag_uart_0.avalon_jtag_slave 0x3040} {
    set_connection_parameter_value cpu_0.data_master/$peripheral baseAddress $address
}
add_connection cpu_0.d_irq jtag_uart_0.irq
set_connection_parameter_value cpu_0.d_irq/jtag_uart_0.irq irqNumber 0
add_connection cpu_0.d_irq timer_0.irq
set_connection_parameter_value cpu_0.d_irq/timer_0.irq irqNumber 1

add_interface clk clock sink
set_interface_property clk EXPORT_OF clk_0.clk_in
add_interface reset reset sink
set_interface_property reset EXPORT_OF clk_0.clk_in_reset
add_interface switches conduit end
set_interface_property switches EXPORT_OF switches.external_connection
add_interface leds conduit end
set_interface_property leds EXPORT_OF leds.external_connection

save_system nios_system.qsys
