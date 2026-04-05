# Additional clean files
cmake_minimum_required(VERSION 3.16)

if("${CONFIG}" STREQUAL "" OR "${CONFIG}" STREQUAL "")
  file(REMOVE_RECURSE
  "/home/george/Git-projects/png-compressor-fpga/img_compressor/MB_Vitis_workspace/micro_v_plat/microblaze_riscv_0/standalone_microblaze_riscv_0/bsp/include/sleep.h"
  "/home/george/Git-projects/png-compressor-fpga/img_compressor/MB_Vitis_workspace/micro_v_plat/microblaze_riscv_0/standalone_microblaze_riscv_0/bsp/include/xiltimer.h"
  "/home/george/Git-projects/png-compressor-fpga/img_compressor/MB_Vitis_workspace/micro_v_plat/microblaze_riscv_0/standalone_microblaze_riscv_0/bsp/include/xtimer_config.h"
  "/home/george/Git-projects/png-compressor-fpga/img_compressor/MB_Vitis_workspace/micro_v_plat/microblaze_riscv_0/standalone_microblaze_riscv_0/bsp/lib/libxiltimer.a"
  )
endif()
