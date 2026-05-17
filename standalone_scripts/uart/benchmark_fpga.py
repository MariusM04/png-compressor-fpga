import serial
import sys
import time
import numpy as np
from PIL import Image

PORT = '/dev/ttyUSB1'
BAUD = 576000

def run_benchmark(input_path):
    # Load and pad image
    img = Image.open(input_path).convert('L')
    w, h = img.size
    w_pad = (w + 7) & ~7
    h_pad = (h + 7) & ~7
    padded_img = Image.new('L', (w_pad, h_pad))
    padded_img.paste(img, (0, 0))
    img_data = np.array(padded_img)

    try:
        ser = serial.Serial(PORT, BAUD, timeout=1)
        ser.reset_input_buffer()
        ser.reset_output_buffer()
    except Exception as e:
        print(f"UART Init Error: {e}")
        sys.exit(1)

    print(f"Streaming {w_pad}x{h_pad} image to FPGA for processing...")

    total_blocks = (w_pad // 8) * (h_pad // 8)
    blocks_sent = 0

    # Start listener thread or just interleaved read/write
    for y in range(0, h_pad, 8):
        for x in range(0, w_pad, 8):
            block = img_data[y:y+8, x:x+8].astype(np.uint8)
            
            # Send 64 bytes
            ser.write(block.tobytes())
            blocks_sent += 1
            
            # Read text coming back from xil_printf until we see the "Total JPEG Bytes" line which marks end of block
            # Or use a small timeout to harvest all available prints.
            while True:
                line = ser.readline().decode('utf-8', errors='ignore').strip()
                if line:
                    print(line)
                    if "Total JPEG Bytes" in line:
                        break # Block processing complete log is done

    ser.close()
    print(f"Successfully streamed {blocks_sent} blocks to FPGA!")

if __name__ == "__main__":
    if len(sys.argv) > 1:
        run_benchmark(sys.argv[1])
    else:
        run_benchmark("lena_gray.png")
