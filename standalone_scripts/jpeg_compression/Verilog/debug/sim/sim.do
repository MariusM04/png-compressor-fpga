vlib work
vmap work work

vlog  ../../hdl/image_block_cropper.v
vlog  ../../hdl/dct_top.v
vlog  ../../hdl/dct_processor.v
vlog  ../../hdl/dct_ram.v
vlog  ../../hdl/dct_rom.v
vlog  ../hdl/tb.v
vlog  ../hdl/checker_full_hd.v
vlog  ../hdl/tb_full_hd.v
vlog  ../hdl/tb_dct_ram.v

# --- Select which testbench to simulate ---
# 8x8 Block Testbench:
#vsim -gui work.tb_processor

# Full HD Testbench:
vsim -gui work.tb_full_hd
# ------------------------------------------

transcript file dct_history.benchmark

do wave.do

run -all

