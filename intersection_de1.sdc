create_clock -name CLOCK_50 -period 20.000 [get_ports CLOCK_50]
derive_clock_uncertainty
# Slide switches and the push button are asynchronous to CLOCK_50.
# The switches are synchronized by sw_meta and sw_sync before entering Qsys.
set_false_path -from [get_ports {SW[*] KEY0}]
# LEDs are visual indicators with no external clocked receiver.
set_false_path -to [get_ports {LEDR[*] LEDG[*]}]
