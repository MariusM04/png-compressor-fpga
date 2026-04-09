vlib work
vmap work work

vlog  ../../hdl/counter.v
vlog  ../hdl/tb.v

vsim -gui work.tb_counter 

do wave.do

run -all

