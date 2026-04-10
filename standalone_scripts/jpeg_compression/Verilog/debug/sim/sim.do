vlib work
vmap work work

vlog  ../../hdl/counter.v
vlog  ../../hdl/dct_ram.v
vlog  ../../hdl/dct_rom.v
vlog  ../hdl/tb.v
vlog  ../hdl/tb_dct_ram.v

vsim -gui work.tb_counter

transcript file dct_history.benchmark

do wave.do

run -all

