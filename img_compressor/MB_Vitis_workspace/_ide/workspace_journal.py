# 2026-04-05T22:27:59.204864421
import vitis

client = vitis.create_client()
client.set_workspace(path="MB_Vitis_workspace")

status = client.add_platform_repos(platform=["/home/george/Git-projects/png-compressor-fpga/img_compressor/MB_Vitis_workspace"])

platform = client.create_platform_component(name = "micro_v_plat",hw_design = "$COMPONENT_LOCATION/../../Compressor_wrapper.xsa",os = "standalone",cpu = "microblaze_riscv_0",domain_name = "standalone_microblaze_riscv_0",compiler = "gcc")

platform = client.get_component(name="micro_v_plat")
status = platform.build()

comp = client.create_app_component(name="hello_world",platform = "$COMPONENT_LOCATION/../micro_v_plat/export/micro_v_plat/micro_v_plat.xpfm",domain = "standalone_microblaze_riscv_0",template = "hello_world")

status = platform.build()

comp = client.get_component(name="hello_world")
comp.build()

status = platform.build()

comp.build()

