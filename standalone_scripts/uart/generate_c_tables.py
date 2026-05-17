from jpeg_compression import Q_LUM, ZIGZAG, DC_LUM_CODES, AC_LUM_CODES

print("const int q_lum[64] = {")
print(", ".join(map(str, Q_LUM.flatten())))
print("};")

print("const int zigzag[64] = {")
print(", ".join(map(str, ZIGZAG)))
print("};")

print("typedef struct { unsigned short code; unsigned char len; } huff_code_t;")

print("const huff_code_t dc_lum_codes[12] = {")
for i in range(12):
    code, length = DC_LUM_CODES[i]
    print(f"    {{0x{code:02X}, {length}}},")
print("};")

print("const huff_code_t ac_lum_codes[256] = {")
for r in range(16):
    for s in range(11):
        if (r, s) in AC_LUM_CODES:
            code, length = AC_LUM_CODES[(r, s)]
            print(f"    [{((r << 4) | s)}] = {{0x{code:02X}, {length}}},")
print("};")
