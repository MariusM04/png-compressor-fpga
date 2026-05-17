import serial
import struct
import numpy as np
from PIL import Image
import sys

PORT = '/dev/ttyUSB1'
BAUD = 576000
DEBUG_ENABLE = True 

Q_LUM = np.array([
    [16, 11, 10, 16,  24,  40,  51,  61],
    [12, 12, 14, 19,  26,  58,  60,  55],
    [14, 13, 16, 24,  40,  57,  69,  56],
    [14, 17, 22, 29,  51,  87,  80,  62],
    [18, 22, 37, 56,  68, 109, 103,  77],
    [24, 35, 55, 64,  81, 104, 113,  92],
    [49, 64, 78, 87, 103, 121, 120, 101],
    [72, 92, 95, 98, 112, 100, 103,  99]
])

ZIGZAG = [
    0, 1, 8, 16, 9, 2, 3, 10, 17, 24, 32, 25, 18, 11, 4, 5, 12, 19, 26, 33, 40, 
    48, 41, 34, 27, 20, 13, 6, 7, 14, 21, 28, 35, 42, 49, 56, 57, 50, 43, 36, 
    29, 22, 15, 23, 30, 37, 44, 51, 58, 59, 52, 45, 38, 31, 39, 46, 53, 60, 61, 
    54, 47, 55, 62, 63
]

DC_LUM_CODES = {
    0: (0x00, 2), 1: (0x02, 3), 2: (0x03, 3), 3: (0x04, 3),
    4: (0x05, 3), 5: (0x06, 3), 6: (0x0E, 4), 7: (0x1E, 5),
    8: (0x3E, 6), 9: (0x7E, 7), 10: (0xFE, 8), 11: (0x1FE, 9)
}

AC_LUM_CODES = {
    (0,1): (0x00, 2),  # length 2, val 0x01
    (0,2): (0x01, 2),  # length 2, val 0x02
    (0,3): (0x04, 3),  # length 3, val 0x03
    (0,0): (0x0A, 4),  # length 4, val 0x00
    (0,4): (0x0B, 4),  # length 4, val 0x04
    (1,1): (0x0C, 4),  # length 4, val 0x11
    (0,5): (0x1A, 5),  # length 5, val 0x05
    (1,2): (0x1B, 5),  # length 5, val 0x12
    (2,1): (0x1C, 5),  # length 5, val 0x21
    (3,1): (0x3A, 6),  # length 6, val 0x31
    (4,1): (0x3B, 6),  # length 6, val 0x41
    (0,6): (0x78, 7),  # length 7, val 0x06
    (1,3): (0x79, 7),  # length 7, val 0x13
    (5,1): (0x7A, 7),  # length 7, val 0x51
    (6,1): (0x7B, 7),  # length 7, val 0x61
    (0,7): (0xF8, 8),  # length 8, val 0x07
    (2,2): (0xF9, 8),  # length 8, val 0x22
    (7,1): (0xFA, 8),  # length 8, val 0x71
    (1,4): (0x1F6, 9),  # length 9, val 0x14
    (3,2): (0x1F7, 9),  # length 9, val 0x32
    (8,1): (0x1F8, 9),  # length 9, val 0x81
    (9,1): (0x1F9, 9),  # length 9, val 0x91
    (10,1): (0x1FA, 9),  # length 9, val 0xA1
    (0,8): (0x3F6, 10),  # length 10, val 0x08
    (2,3): (0x3F7, 10),  # length 10, val 0x23
    (4,2): (0x3F8, 10),  # length 10, val 0x42
    (11,1): (0x3F9, 10),  # length 10, val 0xB1
    (12,1): (0x3FA, 10),  # length 10, val 0xC1
    (1,5): (0x7F6, 11),  # length 11, val 0x15
    (5,2): (0x7F7, 11),  # length 11, val 0x52
    (13,1): (0x7F8, 11),  # length 11, val 0xD1
    (15,0): (0x7F9, 11),  # length 11, val 0xF0
    (2,4): (0xFF4, 12),  # length 12, val 0x24
    (3,3): (0xFF5, 12),  # length 12, val 0x33
    (6,2): (0xFF6, 12),  # length 12, val 0x62
    (7,2): (0xFF7, 12),  # length 12, val 0x72
    (8,2): (0x7FC0, 15),  # length 15, val 0x82
    (0,9): (0xFF82, 16),  # length 16, val 0x09
    (0,10): (0xFF83, 16),  # length 16, val 0x0A
    (1,6): (0xFF84, 16),  # length 16, val 0x16
    (1,7): (0xFF85, 16),  # length 16, val 0x17
    (1,8): (0xFF86, 16),  # length 16, val 0x18
    (1,9): (0xFF87, 16),  # length 16, val 0x19
    (1,10): (0xFF88, 16),  # length 16, val 0x1A
    (2,5): (0xFF89, 16),  # length 16, val 0x25
    (2,6): (0xFF8A, 16),  # length 16, val 0x26
    (2,7): (0xFF8B, 16),  # length 16, val 0x27
    (2,8): (0xFF8C, 16),  # length 16, val 0x28
    (2,9): (0xFF8D, 16),  # length 16, val 0x29
    (2,10): (0xFF8E, 16),  # length 16, val 0x2A
    (3,4): (0xFF8F, 16),  # length 16, val 0x34
    (3,5): (0xFF90, 16),  # length 16, val 0x35
    (3,6): (0xFF91, 16),  # length 16, val 0x36
    (3,7): (0xFF92, 16),  # length 16, val 0x37
    (3,8): (0xFF93, 16),  # length 16, val 0x38
    (3,9): (0xFF94, 16),  # length 16, val 0x39
    (3,10): (0xFF95, 16),  # length 16, val 0x3A
    (4,3): (0xFF96, 16),  # length 16, val 0x43
    (4,4): (0xFF97, 16),  # length 16, val 0x44
    (4,5): (0xFF98, 16),  # length 16, val 0x45
    (4,6): (0xFF99, 16),  # length 16, val 0x46
    (4,7): (0xFF9A, 16),  # length 16, val 0x47
    (4,8): (0xFF9B, 16),  # length 16, val 0x48
    (4,9): (0xFF9C, 16),  # length 16, val 0x49
    (4,10): (0xFF9D, 16),  # length 16, val 0x4A
    (5,3): (0xFF9E, 16),  # length 16, val 0x53
    (5,4): (0xFF9F, 16),  # length 16, val 0x54
    (5,5): (0xFFA0, 16),  # length 16, val 0x55
    (5,6): (0xFFA1, 16),  # length 16, val 0x56
    (5,7): (0xFFA2, 16),  # length 16, val 0x57
    (5,8): (0xFFA3, 16),  # length 16, val 0x58
    (5,9): (0xFFA4, 16),  # length 16, val 0x59
    (5,10): (0xFFA5, 16),  # length 16, val 0x5A
    (6,3): (0xFFA6, 16),  # length 16, val 0x63
    (6,4): (0xFFA7, 16),  # length 16, val 0x64
    (6,5): (0xFFA8, 16),  # length 16, val 0x65
    (6,6): (0xFFA9, 16),  # length 16, val 0x66
    (6,7): (0xFFAA, 16),  # length 16, val 0x67
    (6,8): (0xFFAB, 16),  # length 16, val 0x68
    (6,9): (0xFFAC, 16),  # length 16, val 0x69
    (6,10): (0xFFAD, 16),  # length 16, val 0x6A
    (7,3): (0xFFAE, 16),  # length 16, val 0x73
    (7,4): (0xFFAF, 16),  # length 16, val 0x74
    (7,5): (0xFFB0, 16),  # length 16, val 0x75
    (7,6): (0xFFB1, 16),  # length 16, val 0x76
    (7,7): (0xFFB2, 16),  # length 16, val 0x77
    (7,8): (0xFFB3, 16),  # length 16, val 0x78
    (7,9): (0xFFB4, 16),  # length 16, val 0x79
    (7,10): (0xFFB5, 16),  # length 16, val 0x7A
    (8,3): (0xFFB6, 16),  # length 16, val 0x83
    (8,4): (0xFFB7, 16),  # length 16, val 0x84
    (8,5): (0xFFB8, 16),  # length 16, val 0x85
    (8,6): (0xFFB9, 16),  # length 16, val 0x86
    (8,7): (0xFFBA, 16),  # length 16, val 0x87
    (8,8): (0xFFBB, 16),  # length 16, val 0x88
    (8,9): (0xFFBC, 16),  # length 16, val 0x89
    (8,10): (0xFFBD, 16),  # length 16, val 0x8A
    (9,2): (0xFFBE, 16),  # length 16, val 0x92
    (9,3): (0xFFBF, 16),  # length 16, val 0x93
    (9,4): (0xFFC0, 16),  # length 16, val 0x94
    (9,5): (0xFFC1, 16),  # length 16, val 0x95
    (9,6): (0xFFC2, 16),  # length 16, val 0x96
    (9,7): (0xFFC3, 16),  # length 16, val 0x97
    (9,8): (0xFFC4, 16),  # length 16, val 0x98
    (9,9): (0xFFC5, 16),  # length 16, val 0x99
    (9,10): (0xFFC6, 16),  # length 16, val 0x9A
    (10,2): (0xFFC7, 16),  # length 16, val 0xA2
    (10,3): (0xFFC8, 16),  # length 16, val 0xA3
    (10,4): (0xFFC9, 16),  # length 16, val 0xA4
    (10,5): (0xFFCA, 16),  # length 16, val 0xA5
    (10,6): (0xFFCB, 16),  # length 16, val 0xA6
    (10,7): (0xFFCC, 16),  # length 16, val 0xA7
    (10,8): (0xFFCD, 16),  # length 16, val 0xA8
    (10,9): (0xFFCE, 16),  # length 16, val 0xA9
    (10,10): (0xFFCF, 16),  # length 16, val 0xAA
    (11,2): (0xFFD0, 16),  # length 16, val 0xB2
    (11,3): (0xFFD1, 16),  # length 16, val 0xB3
    (11,4): (0xFFD2, 16),  # length 16, val 0xB4
    (11,5): (0xFFD3, 16),  # length 16, val 0xB5
    (11,6): (0xFFD4, 16),  # length 16, val 0xB6
    (11,7): (0xFFD5, 16),  # length 16, val 0xB7
    (11,8): (0xFFD6, 16),  # length 16, val 0xB8
    (11,9): (0xFFD7, 16),  # length 16, val 0xB9
    (11,10): (0xFFD8, 16),  # length 16, val 0xBA
    (12,2): (0xFFD9, 16),  # length 16, val 0xC2
    (12,3): (0xFFDA, 16),  # length 16, val 0xC3
    (12,4): (0xFFDB, 16),  # length 16, val 0xC4
    (12,5): (0xFFDC, 16),  # length 16, val 0xC5
    (12,6): (0xFFDD, 16),  # length 16, val 0xC6
    (12,7): (0xFFDE, 16),  # length 16, val 0xC7
    (12,8): (0xFFDF, 16),  # length 16, val 0xC8
    (12,9): (0xFFE0, 16),  # length 16, val 0xC9
    (12,10): (0xFFE1, 16),  # length 16, val 0xCA
    (13,2): (0xFFE2, 16),  # length 16, val 0xD2
    (13,3): (0xFFE3, 16),  # length 16, val 0xD3
    (13,4): (0xFFE4, 16),  # length 16, val 0xD4
    (13,5): (0xFFE5, 16),  # length 16, val 0xD5
    (13,6): (0xFFE6, 16),  # length 16, val 0xD6
    (13,7): (0xFFE7, 16),  # length 16, val 0xD7
    (13,8): (0xFFE8, 16),  # length 16, val 0xD8
    (13,9): (0xFFE9, 16),  # length 16, val 0xD9
    (13,10): (0xFFEA, 16),  # length 16, val 0xDA
    (14,1): (0xFFEB, 16),  # length 16, val 0xE1
    (14,2): (0xFFEC, 16),  # length 16, val 0xE2
    (14,3): (0xFFED, 16),  # length 16, val 0xE3
    (14,4): (0xFFEE, 16),  # length 16, val 0xE4
    (14,5): (0xFFEF, 16),  # length 16, val 0xE5
    (14,6): (0xFFF0, 16),  # length 16, val 0xE6
    (14,7): (0xFFF1, 16),  # length 16, val 0xE7
    (14,8): (0xFFF2, 16),  # length 16, val 0xE8
    (14,9): (0xFFF3, 16),  # length 16, val 0xE9
    (14,10): (0xFFF4, 16),  # length 16, val 0xEA
    (15,1): (0xFFF5, 16),  # length 16, val 0xF1
    (15,2): (0xFFF6, 16),  # length 16, val 0xF2
    (15,3): (0xFFF7, 16),  # length 16, val 0xF3
    (15,4): (0xFFF8, 16),  # length 16, val 0xF4
    (15,5): (0xFFF9, 16),  # length 16, val 0xF5
    (15,6): (0xFFFA, 16),  # length 16, val 0xF6
    (15,7): (0xFFFB, 16),  # length 16, val 0xF7
    (15,8): (0xFFFC, 16),  # length 16, val 0xF8
    (15,9): (0xFFFD, 16),  # length 16, val 0xF9
    (15,10): (0xFFFE, 16),  # length 16, val 0xFA
}

class BitWriter:
    def __init__(self):
        self.data = bytearray()
        self.bit_buffer = 0
        self.bit_count = 0

    def write_bits(self, bits, length):
        self.bit_buffer = (self.bit_buffer << length) | (bits & ((1 << length) - 1))
        self.bit_count += length
        while self.bit_count >= 8:
            self.bit_count -= 8
            byte_val = (self.bit_buffer >> self.bit_count) & 0xFF
            self.data.append(byte_val)
            if byte_val == 0xFF:
                self.data.append(0x00) 

    def flush(self):
        if self.bit_count > 0:
            self.write_bits((1 << (8 - self.bit_count)) - 1, 8 - self.bit_count)
        return self.data

def get_vli(val):
    if val == 0: return 0, 0
    size = val.bit_length() if val > 0 else (-val).bit_length()
    vli = val if val > 0 else val - 1 + (1 << size)
    return vli, size

def build_jfif_header(width, height):
    header = bytearray([
        0xFF, 0xD8, 
        0xFF, 0xE0, 0x00, 0x10, 0x4A, 0x46, 0x49, 0x46, 0x00, 0x01, 0x01, 0x00, 0x00, 0x01, 0x00, 0x01, 0x00, 0x00, 
        0xFF, 0xDB, 0x00, 0x43, 0x00 
    ])
    q_zigzag = np.zeros(64, dtype=np.uint8)
    flat_q = Q_LUM.flatten()
    for i in range(64):
        q_zigzag[i] = flat_q[ZIGZAG[i]]
        
    header.extend(q_zigzag.tobytes())
    header.extend([
        0xFF, 0xC0, 0x00, 0x0B, 0x08, (height >> 8) & 0xFF, height & 0xFF, (width >> 8) & 0xFF, width & 0xFF, 0x01, 0x01, 0x11, 0x00, 
        0xFF, 0xC4, 0x00, 0x1F, 0x00, 0x00, 0x01, 0x05, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 
        0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09, 0x0A, 0x0B, 
        0xFF, 0xC4, 0x00, 0xB5, 0x10, 0x00, 0x02, 0x01, 0x03, 0x03, 0x02, 0x04, 0x03, 0x05, 0x05, 0x04, 0x04, 0x00, 0x00, 0x01, 0x7D, 
        0x01, 0x02, 0x03, 0x00, 0x04, 0x11, 0x05, 0x12, 0x21, 0x31, 0x41, 0x06, 0x13, 0x51, 0x61, 0x07, 0x22, 0x71, 0x14, 0x32, 0x81, 
        0x91, 0xA1, 0x08, 0x23, 0x42, 0xB1, 0xC1, 0x15, 0x52, 0xD1, 0xF0, 0x24, 0x33, 0x62, 0x72, 0x82, 0x09, 0x0A, 0x16, 0x17, 0x18, 
        0x19, 0x1A, 0x25, 0x26, 0x27, 0x28, 0x29, 0x2A, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39, 0x3A, 0x43, 0x44, 0x45, 0x46, 0x47, 0x48, 
        0x49, 0x4A, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58, 0x59, 0x5A, 0x63, 0x64, 0x65, 0x66, 0x67, 0x68, 0x69, 0x6A, 0x73, 0x74, 0x75, 
        0x76, 0x77, 0x78, 0x79, 0x7A, 0x83, 0x84, 0x85, 0x86, 0x87, 0x88, 0x89, 0x8A, 0x92, 0x93, 0x94, 0x95, 0x96, 0x97, 0x98, 0x99, 
        0x9A, 0xA2, 0xA3, 0xA4, 0xA5, 0xA6, 0xA7, 0xA8, 0xA9, 0xAA, 0xB2, 0xB3, 0xB4, 0xB5, 0xB6, 0xB7, 0xB8, 0xB9, 0xBA, 0xC2, 0xC3, 
        0xC4, 0xC5, 0xC6, 0xC7, 0xC8, 0xC9, 0xCA, 0xD2, 0xD3, 0xD4, 0xD5, 0xD6, 0xD7, 0xD8, 0xD9, 0xDA, 0xE1, 0xE2, 0xE3, 0xE4, 0xE5, 
        0xE6, 0xE7, 0xE8, 0xE9, 0xEA, 0xF1, 0xF2, 0xF3, 0xF4, 0xF5, 0xF6, 0xF7, 0xF8, 0xF9, 0xFA, 
        0xFF, 0xDA, 0x00, 0x08, 0x01, 0x01, 0x00, 0x00, 0x3F, 0x00 
    ])
    return header

def encode_block(bit_writer, block_1d, prev_dc):
    dc_diff = int(block_1d[0]) - prev_dc
    vli, size = get_vli(dc_diff)
    dc_code, dc_len = DC_LUM_CODES[size]
    bit_writer.write_bits(dc_code, dc_len)
    if size > 0:
        bit_writer.write_bits(vli, size)

    zero_run = 0
    for i in range(1, 64):
        ac_val = int(block_1d[i])
        if ac_val == 0:
            zero_run += 1
            if zero_run == 16:
                ac_code, ac_len = AC_LUM_CODES[(15, 0)]
                bit_writer.write_bits(ac_code, ac_len)
                zero_run = 0
        else:
            while zero_run >= 16:
                ac_code, ac_len = AC_LUM_CODES[(15, 0)]
                bit_writer.write_bits(ac_code, ac_len)
                zero_run -= 16
            vli, size = get_vli(ac_val)
            ac_code, ac_len = AC_LUM_CODES.get((zero_run, size), (0,0)) 
            bit_writer.write_bits(ac_code, ac_len)
            bit_writer.write_bits(vli, size)
            zero_run = 0

    if zero_run > 0:
        ac_code, ac_len = AC_LUM_CODES[(0, 0)] 
        bit_writer.write_bits(ac_code, ac_len)
        
    return int(block_1d[0])

def print_debug_matrix(title, matrix):
    print(f"\n[{title}]")
    if matrix.ndim == 1:
        print(np.array2string(matrix, max_line_width=150))
    else:
        print(np.array2string(matrix, formatter={'int': lambda x: f"{x:5d}"}))

def process_image(input_path, output_path):
    img = Image.open(input_path).convert('L')
    w, h = img.size
    
    w_pad = (w + 7) & ~7
    h_pad = (h + 7) & ~7
    padded_img = Image.new('L', (w_pad, h_pad))
    padded_img.paste(img, (0, 0))
    img_data = np.array(padded_img)

    try:
        ser = serial.Serial(PORT, BAUD, timeout=2)
        ser.reset_input_buffer()
        ser.reset_output_buffer()
    except Exception as e:
        print(f"UART Init Error: {e}")
        sys.exit(1)

    bit_writer = BitWriter()
    prev_dc = 0
    debug_printed = False
    
    for y in range(0, h_pad, 8):
        for x in range(0, w_pad, 8):
            block = img_data[y:y+8, x:x+8]
            
            ser.write(block.tobytes())
            rx_bytes = ser.read(128)
            if len(rx_bytes) != 128:
                print(f"UART Read Timeout/Error at X:{x} Y:{y}. Got {len(rx_bytes)} bytes.")
                sys.exit(1)

            dct_block = np.frombuffer(rx_bytes, dtype=np.int16).reshape((8, 8))
            quant_block = np.round(dct_block / Q_LUM).astype(np.int32)
            
            flat_block = quant_block.flatten()
            zigzag_block = np.zeros(64, dtype=np.int32)
            for i in range(64):
                zigzag_block[i] = flat_block[ZIGZAG[i]]

            if DEBUG_ENABLE and not debug_printed:
                print("="*60)
                print(f"DEBUG TRACE: Block (X:{x}, Y:{y})")
                print("="*60)
                print_debug_matrix("1. Input 8x8 (uint8)", block)
                print_debug_matrix("2. FPGA DCT 8x8 (int16)", dct_block)
                print_debug_matrix("3. Quantized 8x8 (int32)", quant_block)
                print_debug_matrix("4. ZigZag 1D (int32)", zigzag_block)
                print("="*60 + "\n")
                debug_printed = True
                
            prev_dc = encode_block(bit_writer, zigzag_block, prev_dc)
            
    ser.close()
    
    with open(output_path, 'wb') as f:
        f.write(build_jfif_header(w_pad, h_pad))
        f.write(bit_writer.flush())
        f.write(bytearray([0xFF, 0xD9])) 

if __name__ == "__main__":
    np.set_printoptions(linewidth=200)
    process_image("lena_gray.png", "output_hw_dct.jpg")