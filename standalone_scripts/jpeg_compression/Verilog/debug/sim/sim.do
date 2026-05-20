vlib work
vmap work work

vlog  ../../hdl/dct_top.v
vlog  ../../hdl/dct_processor.v
vlog  ../../hdl/dct_rom.v
vlog  ../hdl/tb_dct_top_axis.v

# --- Select which testbench to simulate ---
vsim -gui work.tb_dct_top_axis

transcript file dct_history.benchmark

do wave.do

run -all
