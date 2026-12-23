#!/bin/sh
# Run the self-checking testbench with GHDL.
set -e
cd "$(dirname "$0")"
mkdir -p build
FLAGS="--std=93c -fsynopsys -fexplicit --workdir=build"
ghdl -a $FLAGS ../hdl/CPU_gen.vhd ../hdl/CacheController.vhd ../hdl/SRAM.vhd ../hdl/SDRAM.vhd cache_tb.vhd
ghdl --elab-run $FLAGS cache_tb --ieee-asserts=disable-at-0
