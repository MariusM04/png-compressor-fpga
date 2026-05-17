import subprocess
import os
from PIL import Image

# Configuration
XSCT_PATH = "/opt/Vivado20252/2025.2/Vitis/bin/xsct"
IN_IMAGE = "test_image.jpg"
RAW_IN = "input.raw"
RAW_OUT = "output.raw"
FINAL_IMAGE = "inverted_result.png"
TCL_SCRIPT = "transfer.tcl"

# Memory Map (Must match C code)
ADDR_CTRL = "0x80F00000"
ADDR_ISIZE = "0x80F00004"
ADDR_OSIZE = "0x80F00008"
ADDR_IDATA = "0x81000000"
ADDR_ODATA = "0x82000000"

# 1. Prepare Raw Data
img = Image.open(IN_IMAGE).convert('RGB')
width, height = img.size
raw_pixels = img.tobytes()
with open(RAW_IN, "wb") as f:
    f.write(raw_pixels)

file_size = os.path.getsize(RAW_IN)
word_count = (file_size + 3) // 4

# 2. Generate JTAG Script
tcl_content = f"""
connect
targets 3
stop
mwr {ADDR_CTRL} 0
mwr {ADDR_ISIZE} {file_size}
puts "Uploading {file_size} bytes to {ADDR_IDATA}..."
dow -data {RAW_IN} {ADDR_IDATA}
con
mwr {ADDR_CTRL} 1
puts "Processing..."
while {{ [mrd -value {ADDR_CTRL}] != 3 }} {{ after 200 }}
puts "Complete. Downloading result..."
mrd -bin -file {RAW_OUT} {ADDR_ODATA} {word_count}
exit
"""

with open(TCL_SCRIPT, "w") as f:
    f.write(tcl_content)

# 3. Execution
subprocess.run([XSCT_PATH, TCL_SCRIPT])

# 4. Reconstruction
if os.path.exists(RAW_OUT):
    with open(RAW_OUT, "rb") as f:
        processed_data = f.read(file_size)
        out_img = Image.frombytes('RGB', (width, height), processed_data)
        out_img.save(FINAL_IMAGE)
    print(f"Success: {FINAL_IMAGE} generated.")
else:
    print("Error: Readback failed.")

if os.path.exists(TCL_SCRIPT): os.remove(TCL_SCRIPT)
if os.path.exists(RAW_IN): os.remove(RAW_IN)