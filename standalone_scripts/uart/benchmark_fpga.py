import serial
import sys
import time
import struct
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
        ser = serial.Serial(PORT, BAUD, timeout=10)
        ser.reset_input_buffer()
        ser.reset_output_buffer()
        # Initial clear
        while ser.in_waiting:
            ser.read(ser.in_waiting)
    except Exception as e:
        print(f"UART Init Error: {e}")
        sys.exit(1)

    total_blocks = (w_pad // 8) * (h_pad // 8)
    
    # Pre-pack the ENTIRE image iteratively
    all_blocks = bytearray()
    for y in range(0, h_pad, 8):
        for x in range(0, w_pad, 8):
            block = img_data[y:y+8, x:x+8].astype(np.uint8)
            all_blocks.extend(block.tobytes())

    print("Waiting for FPGA to boot and become ready...")
    
    while True:
        line = ser.readline().decode('utf-8', errors='ignore').strip()
        if "READY" in line:
            break

    print(f"Transmitting full {w_pad}x{h_pad} image ({len(all_blocks)} bytes) to FPGA RAM...")
    
    # 1. Send the number of blocks as 4-byte packed uint32 (Big Endian)
    ser.write(struct.pack('>I', total_blocks))
    
    # 2. Send the actual raw data
    ser.write(all_blocks)

    print("Waiting for FPGA to acknowledge receipt...")
    start_wait = time.time()
    while True:
        line = ser.readline().decode('utf-8', errors='ignore').strip()
        if "RECEIVED" in line:
            break
        if time.time() - start_wait > 15:
            print("[ERROR] Timeout waiting for FPGA to receive image (Check UART connections or image size).")
            sys.exit(1)

    print("\n[FPGA Benchmark Started!]\n")
    
    start_pc_time = time.time()
    last_pc_time = start_pc_time
    last_blocks = 0

    while True:
        line = ser.readline().decode('utf-8', errors='ignore').strip()
        if not line:
            continue
            
        if line.startswith("R:"):
            parts = line.split(":")
            if len(parts) >= 3:
                blocks_done = int(parts[1])
                total_b = int(parts[2])
                blocks_left = total_b - blocks_done
                
                current_time = time.time()
                dt = current_time - last_pc_time
                db = blocks_done - last_blocks
                
                blocks_per_sec = db / dt if dt > 0 else 0
                
                # Dynamic UI Progress Bar via carriage return
                pct = int((blocks_done / total_b) * 40)
                bar = '#' * pct + '-' * (40 - pct)
                
                # Build progress string
                sys.stdout.write(f"\r[{bar}] {blocks_done:04d}/{total_b} Blocks | Left: {blocks_left:04d} | Speed: {blocks_per_sec:7.2f} blks/sec")
                sys.stdout.flush()
                
                last_pc_time = current_time
                last_blocks = blocks_done

        elif line.startswith("DONE:"):
            parts = line.split(":")
            total_bytes = int(parts[1])
            total_time = time.time() - start_pc_time
            
            # Print final 100% state
            sys.stdout.write(f"\r[{'#'*40}] {total_blocks:04d}/{total_blocks} Blocks | Left: 0000 | Finished!                 \n")
            sys.stdout.flush()
            
            print(f"\n==============================================")
            print(f" Compression Complete!")
            print(f"==============================================")
            print(f" Total Encoding Time : {total_time:.4f} sec")
            print(f" Average Velocity    : {total_blocks / total_time:.2f} blocks/sec")
            print(f" Total Image Size    : {total_bytes} bytes")
            print(f"==============================================\n")
            break
        elif "ERROR" in line:
            print(f"\n[FPGA ERROR]: {line}")
            break

    ser.close()

if __name__ == "__main__":
    if len(sys.argv) > 1:
        run_benchmark(sys.argv[1])
    else:
        run_benchmark("lena_gray.png")
