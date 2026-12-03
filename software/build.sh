#!/usr/bin/env bash
export -n SHELLOPTS
set -eo pipefail

nios2-bsp hal software/bsp nios_system.sopcinfo \
    --default_stdio jtag_uart_0 --default_sys_timer none \
    --set hal.enable_small_c_library true \
    --set hal.enable_reduced_device_drivers true \
    --set hal.enable_lightweight_device_driver_api true \
    --set hal.enable_exit false \
    --set hal.enable_clean_exit false \
    --set hal.enable_c_plus_plus false

build_app() {
    local name=$1
    local source=$2
    shift 2
    nios2-app-generate-makefile --app-dir "software/$name" --bsp-dir software/bsp \
        --elf-name "$name.elf" --src-files "software/$source" \
        --set APP_CFLAGS_OPTIMIZATION -Os --set APP_CFLAGS_USER_FLAGS "-std=gnu99 $*"
    env SHELLOPTS=igncr make -C "software/$name"
}

build_app traffic intersection.c
build_app training training.c
build_app traffic_sim intersection.c -DTIMER_CLOCKS_PER_TICK=5000u -DPHASE_TIME_DIVISOR=250u
# Cyclone II expects one 32-bit memory word per Intel HEX data record.
env SHELLOPTS=igncr make -C software/traffic -W traffic.elf mem_init_generate elf2hex_extra_args=--record=4
cp software/traffic/mem_init/nios_system_onchip_memory2_0.hex nios_system/synthesis/submodules/nios_system_onchip_memory2_0.hex
env SHELLOPTS=igncr make -C software/traffic_sim mem_init_generate
