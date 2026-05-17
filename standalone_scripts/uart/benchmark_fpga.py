import serial
import sys
import time
import struct
import argparse
import numpy as np
from PIL import Image

PORT = '/dev/ttyUSB1'
BAUD = 576000

def run_benchmark(input_path, save_image=None, quiet=False):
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
    
    # Send 4 bytes blocks count + 1 byte flag
    config_flag = 0
    if save_image:
        config_flag |= 0x01
    if quiet:
        config_flag |= 0x02
        
    header = struct.pack('>IB', total_blocks, config_flag)
    ser.write(header)
    
    # Send the actual raw data
    ser.write(all_blocks)

    print("Waiting for FPGA to acknowledge receipt...")
    start_wait = time.time()
    while True:
        line = ser.readline().decode('utf-8', errors='ignore').strip()
        if "RECEIVED" in line:
            break
        if time.time() - start_wait > 30:
            print("[ERROR] Timeout waiting for FPGA to receive image (Check UART connections or image size).")
            sys.exit(1)

    print("\n[FPGA Benchmark Started!]\n")
    
    start_pc_time = time.time()
    last_pc_time = start_pc_time
    last_blocks = 0
    
    returned_data = bytearray()

    while True:
        if save_image:
            # When save_image is true, we have a mix of binary bytes and ASCII printfs. 
            # We want to read byte by byte
            if ser.in_waiting > 0:
                chunk = ser.read(ser.in_waiting)
                returned_data.extend(chunk)
                
                # We need to detect "DONE:" in the stream occasionally by checking the end of the bytearray
                if b'DONE:' in returned_data:
                    break
        else:
            line = ser.readline().decode('utf-8', errors='ignore').strip()
            if not line:
                continue
                
            if line.startswith("R:"):
                if quiet: continue
                parts = line.split(":")
                if len(parts) >= 3:
                    blocks_done = int(parts[1])
                    total_b = int(parts[2])
                    blocks_left = total_b - blocks_done
                    
                    current_time = time.time()
                    dt = current_time - last_pc_time
                    db = blocks_done - last_blocks
                    
                    blocks_per_sec = db / dt if dt > 0 else 0
                    
                    pct = int((blocks_done / total_b) * 40)
                    bar = '#' * pct + '-' * (40 - pct)
                    
                    sys.stdout.write(f"\r[{bar}] {blocks_done:04d}/{total_b} Blocks | Left: {blocks_left:04d} | Speed: {blocks_per_sec:7.2f} blks/sec")
                    sys.stdout.flush()
                    
                    last_pc_time = current_time
                    last_blocks = blocks_done

            elif line.startswith("DONE:"):
                # Complete marker seen
                parts = line.split(":")
                total_bytes = int(parts[1])
                total_time = time.time() - start_pc_time
                
                if not quiet:
                    sys.stdout.write(f"\r[{'#'*40}] {total_blocks:04d}/{total_blocks} Blocks | Left: 0000 | Finished!                 \n")
                    sys.stdout.flush()
                break
            elif "ERROR" in line:
                print(f"\n[FPGA ERROR]: {line}")
                break

    total_time = time.time() - start_pc_time
    # Retrieve true byte sizes or rely on returned data
    if save_image:
        # Extract everything before '\nDONE:' from returned_data string
        done_idx = returned_data.rfind(b'\nDONE:')
        # if not found try just 'DONE:'
        if done_idx == -1: done_idx = returned_data.rfind(b'DONE:')
        
        file_bytes = returned_data[:done_idx]
        total_bytes = len(file_bytes)
        
        with open(save_image, "wb") as f:
            f.write(file_bytes)
        print(f"\n=> Compressed bitstream saved to {save_image}")
        
    print(f"\n==============================================")
    print(f" Compression Complete!")
    print(f"==============================================")
    print(f" Total Encoding Time : {total_time:.4f} sec")
    print(f" Average Velocity    : {total_blocks / total_time:.2f} blocks/sec")
    if not save_image:
        print(f" (File sizes parsed from final UART print)")
    else:
        print(f" Total Image Size    : {total_bytes} bytes")
    print(f"==============================================\n")

    ser.close()

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description='FPGA JPEG Compression Benchmark')
    parser.add_argument('input_image', type=str, help='Path to the input PNG image')
    parser.add_argument('--save-image', type=str, metavar='FILE', help='File to save the returned compressed byte stream (disables progress bars safely)')
    parser.add_argument('--quiet', action='store_true', help='Only ping when started and finished (tests if UART printing slows down execution)')

    args = parser.parse_args()
    
    run_benchmark(args.input_image, args.save_image, args.quiet)
