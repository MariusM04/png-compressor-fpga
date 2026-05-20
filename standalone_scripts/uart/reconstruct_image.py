import numpy as np
import matplotlib.pyplot as plt
from scipy.fftpack import idct
import os

WIDTH = 512
HEIGHT = 512
TOTAL_BLOCKS = (WIDTH // 8) * (HEIGHT // 8)

Q_TABLE = np.array([
    16, 11, 10, 16, 24, 40, 51, 61,
    12, 12, 14, 19, 26, 58, 60, 55,
    14, 13, 16, 24, 40, 57, 69, 56,
    14, 17, 22, 29, 51, 87, 80, 62,
    18, 22, 37, 56, 68, 109, 103, 77,
    24, 35, 55, 64, 81, 104, 113, 92,
    49, 64, 78, 87, 103, 121, 120, 101,
    72, 92, 95, 98, 112, 100, 103, 99
], dtype=np.float32)

ZIGZAG = np.array([
    0, 1, 8, 16, 9, 2, 3, 10,
    17, 24, 32, 25, 18, 11, 4, 5,
    12, 19, 26, 33, 40, 48, 41, 34,
    27, 20, 13, 6, 7, 14, 21, 28,
    35, 42, 49, 56, 57, 50, 43, 36,
    29, 22, 15, 23, 30, 37, 44, 51,
    58, 59, 52, 45, 38, 31, 39, 46,
    53, 60, 61, 54, 47, 55, 62, 63
])

def idct2(block):
    return idct(idct(block.T, norm='ortho').T, norm='ortho')

# Invert Zig-Zag mapping matrix
INV_ZIGZAG = np.zeros(64, dtype=int)
for i in range(64):
    INV_ZIGZAG[ZIGZAG[i]] = i

file_path = "debug_output.jpg"
file_size = os.path.getsize(file_path)
expected_payload = TOTAL_BLOCKS * 128

# Extract terminal binary payload (bypassing any residual JFIF headers)
with open(file_path, "rb") as f:
    f.seek(file_size - expected_payload)
    raw_data = f.read(expected_payload)

# Map raw little-endian bytes to signed 16-bit integer array
coeffs_1d = np.frombuffer(raw_data, dtype=np.int16)
image_matrix = np.zeros((HEIGHT, WIDTH), dtype=np.float32)

block_idx = 0
for y in range(0, HEIGHT, 8):
    for x in range(0, WIDTH, 8):
        # Extract 64-coefficient macroblock
        block_flat = coeffs_1d[block_idx:block_idx+64]
        block_idx += 64
        
        # 1. Reverse Zig-Zag Routing
        block_dezz = np.zeros(64, dtype=np.float32)
        for i in range(64):
            block_dezz[i] = block_flat[INV_ZIGZAG[i]]
            
        # 2. De-Quantization (Multiply by standard matrix)
        block_dequant = block_dezz * Q_TABLE
        block_dequant = block_dequant.reshape((8, 8))
        
        # 3. Inverse 2D DCT
        spatial_block = idct2(block_dequant)
        
        # 4. DC Level Shift Restoration (Add 128)
        spatial_block += 128
        
        image_matrix[y:y+8, x:x+8] = spatial_block

image_matrix = np.clip(image_matrix, 0, 255).astype(np.uint8)

plt.imshow(image_matrix, cmap='gray')
plt.title("Hardware Quantized Pipeline Reconstruction")
plt.axis('off')
plt.show()