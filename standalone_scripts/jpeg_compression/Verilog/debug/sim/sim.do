vlib work
vmap work work

vlog  ../../hdl/image_block_cropper.v
vlog  ../../hdl/dct_top.v
vlog  ../../hdl/dct_processor.v
vlog  ../../hdl/dct_ram.v
vlog  ../../hdl/dct_rom.v
vlog  ../hdl/tb.v
vlog  ../hdl/tb_dct_ram.v

vsim -gui work.tb_processor

transcript file dct_history.benchmark

do wave.do

run -all

