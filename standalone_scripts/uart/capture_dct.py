import serial
import sys
import numpy as np
import matplotlib.pyplot as plt
from scipy.fftpack import idct

PORT = '/dev/ttyUSB1'  
BAUD = 576000
WIDTH = 512
HEIGHT = 512
TOTAL_COEFFS = WIDTH * HEIGHT

def idct2(block):
    return idct(idct(block.T, norm='ortho').T, norm='ortho')

try:
    ser = serial.Serial(PORT, BAUD, timeout=5)
except Exception as e:
    print(f"Hardware Port Fault: {e}")
    sys.exit(1)

print("Awaiting FPGA synchronization sequence...")
while True:
    line = ser.readline().decode('utf-8', errors='ignore').strip()
    if "BEGIN COEFFICIENT DATA" in line:
        break

print("Sync acquired. Initiating data transfer.")
coeffs_1d = np.zeros(TOTAL_COEFFS, dtype=np.float32)
received = 0

while received < TOTAL_COEFFS:
    raw_bytes = ser.readline()
    if not raw_bytes:
        print(f"\n[FATAL] Hardware stream truncated. Received {received}/{TOTAL_COEFFS}")
        break
        
    line = raw_bytes.decode('utf-8', errors='ignore').strip()
    
    # Explicit hardware termination check
    if "END COEFFICIENT DATA" in line:
        print(f"\n[INFO] FPGA signaled transmission end sequence at index {received}.")
        break

    if not line:
        continue

    try:
        coeffs_1d[received] = float(line)
        received += 1
        
        if received % 2621 == 0:
            pct = int((received / TOTAL_COEFFS) * 100)
            bar = '#' * (pct // 2) + '-' * (50 - (pct // 2))
            sys.stdout.write(f"\r[{bar}] {pct}% ({received}/{TOTAL_COEFFS})")
            sys.stdout.flush()
    except ValueError:
        print(f"\n[WARNING] Corrupted payload omitted at index {received}: {repr(line)}")
        continue

ser.close()

if received < TOTAL_COEFFS:
    print(f"\n[ERROR] Missing {TOTAL_COEFFS - received} coefficients. Matrix reconstruction halted.")
    sys.exit(1)

print("\nLink terminated. Reconstructing 8x8 spatial matrices...")
coeffs_2d = coeffs_1d.reshape((HEIGHT, WIDTH))
image_matrix = np.zeros((HEIGHT, WIDTH), dtype=np.float32)

for y in range(0, HEIGHT, 8):
    for x in range(0, WIDTH, 8):
        hardware_block = coeffs_2d[y:y+8, x:x+8]
        image_matrix[y:y+8, x:x+8] = idct2(hardware_block)

image_matrix = np.round(image_matrix).astype(np.int8).view(np.uint8)

plt.imshow(image_matrix, cmap='gray')
plt.title("FPGA Hardware DCT Reconstruction")
plt.axis('off')
plt.imsave('reconstructed_lena.png', image_matrix, cmap='gray')
plt.show()