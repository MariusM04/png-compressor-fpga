# Additional clean files
cmake_minimum_required(VERSION 3.16)

if("${CONFIG}" STREQUAL "" OR "${CONFIG}" STREQUAL "")
  file(REMOVE_RECURSE
  "/home/george/Git-Projects/png-compressor-fpga/ArtyA7_MicroBlaze_Image_Inverter_with_ram/workspace/platform_2/microblaze_0/standalone_microblaze_0/bsp/include/sleep.h"
  "/home/george/Git-Projects/png-compressor-fpga/ArtyA7_MicroBlaze_Image_Inverter_with_ram/workspace/platform_2/microblaze_0/standalone_microblaze_0/bsp/include/xiltimer.h"
  "/home/george/Git-Projects/png-compressor-fpga/ArtyA7_MicroBlaze_Image_Inverter_with_ram/workspace/platform_2/microblaze_0/standalone_microblaze_0/bsp/include/xtimer_config.h"
  "/home/george/Git-Projects/png-compressor-fpga/ArtyA7_MicroBlaze_Image_Inverter_with_ram/workspace/platform_2/microblaze_0/standalone_microblaze_0/bsp/lib/libxiltimer.a"
  )
endif()
