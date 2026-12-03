onerror {quit -code 1 -f}
set root [pwd]
file mkdir [file join $root results]
set out [file join $root sim work_run]
file mkdir $out
cd $out
set source [file join $root nios_system simulation]
set memory [file join $root software traffic_sim mem_init nios_system_onchip_memory2_0.hex]
foreach init [glob -directory [file join $source submodules] *.hex *.dat *.mif] {
    file copy -force $init [file tail $init]
}
file copy -force $memory nios_system_onchip_memory2_0.hex
if {![file isdirectory work]} {vlib work}
set sources [glob -directory [file join $source submodules] *.v *.sv]
lappend sources [file join $source nios_system.v] [file join $root intersection_de1.v] [file join $root sim tb_intersection.sv]
eval [linsert $sources 0 vlog -sv -work work]
vsim -t 1ns -L altera_mf_ver -L altera_ver -L lpm_ver -L cycloneii_ver -L altera_lnsim_ver -wlf [file join $root results intersection.wlf] work.tb_intersection
log /tb_intersection/key_n /tb_intersection/sw /tb_intersection/lamps /tb_intersection/red /tb_intersection/green
add wave -radix binary /tb_intersection/key_n
add wave -radix hexadecimal /tb_intersection/sw /tb_intersection/lamps
add wave -radix binary /tb_intersection/red /tb_intersection/green
vcd file [file join $root results intersection.vcd]
vcd add /tb_intersection/key_n /tb_intersection/sw /tb_intersection/lamps /tb_intersection/red /tb_intersection/green
run -all
