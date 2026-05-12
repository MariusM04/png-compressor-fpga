# 2026-05-12T22:56:50.334811513
import vitis

client = vitis.create_client()
client.set_workspace(path="workspace")

platform = client.get_component(name="platform")
status = platform.build()

comp = client.get_component(name="DDR3_read_test")
comp.build()

comp = client.get_component(name="hello_world")
comp.build()

comp.build()

platform = client.get_component(name="platform_2")
status = platform.build()

comp.build()

status = platform.build()

status = comp.clean()

comp.build()

