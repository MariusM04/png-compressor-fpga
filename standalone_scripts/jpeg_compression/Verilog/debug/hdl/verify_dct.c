#include <stdio.h>
#include <stdlib.h>

#define TEST_WIDTH 64
#define TEST_HEIGHT 64

// Hardcoded values from dct_rom.v
int cos_rom[8][8] = {
    {181, 181, 181, 181, 181, 181, 181, 181},
    {251, 213, 142, 50, -50, -142, -213, -251},
    {237, 98, -98, -237, -237, -98, 98, 237},
    {213, -50, -251, -142, 142, 251, 50, -213},
    {181, -181, -181, 181, 181, -181, -181, 181},
    {142, -251, 50, 213, -213, -50, 251, -142},
    {98, -237, 237, -98, -98, 237, -237, 98},
    {50, -142, 213, -251, 251, -213, 142, -50}
};

int main() {
    FILE *fin = fopen("input_pixels.txt", "r");
    FILE *fout = fopen("output_coeffs.txt", "r");
    
    if (!fin || !fout) {
        printf("Error: input_pixels.txt or output_coeffs.txt not found.\n");
        return 1;
    }

    int *image = (int *)malloc(TEST_WIDTH * TEST_HEIGHT * sizeof(int));
    for (int i = 0; i < TEST_WIDTH * TEST_HEIGHT; i++) {
        fscanf(fin, "%d", &image[i]);
        // Expand 8-bit unsigned random value logic, but verilog treated it as signed [7:0].
        // In Verilog: image_ram <= img_pixel_i, then read out as signed 8-bit?
        // Wait, image_block_cropper says: output signed [7:0] pixel_center_o;
        // The value read is directly image_ram[addr], so just cast to 8-bit signed.
        char raw_val = (char)image[i];
        image[i] = (int)raw_val;
    }
    fclose(fin);

    int errors = 0;
    int coeffs_checked = 0;

    // Process block by block
    for (int by = 0; by < TEST_HEIGHT; by += 8) {
        for (int bx = 0; bx < TEST_WIDTH; bx += 8) {
            
            // For each coefficient
            for (int v = 0; v < 8; v++) {
                for (int u = 0; u < 8; u++) {
                    
                    long long sum = 0;
                    for (int y = 0; y < 8; y++) {
                        for (int x = 0; x < 8; x++) {
                            int pixel = image[(by + y) * TEST_WIDTH + (bx + x)];
                            int cos1 = cos_rom[u][x];
                            int cos2 = cos_rom[v][y];
                            sum += (long long)pixel * cos1 * cos2;
                        }
                    }
                    
                    // Hardware mimics a right shift by 18, signed.
                    int hw_expected = sum >> 18;
                    // Apply masking for 12-bit signed
                    if (hw_expected >= 2048) {
                        hw_expected -= 4096;
                    } else if (hw_expected < -2048) {
                        hw_expected += 4096;
                    }
                    
                    hw_expected = hw_expected & 0xFFF;
                    if (hw_expected & 0x800) hw_expected -= 4096;
                    
                    int verilog_coeff;
                    if (fscanf(fout, "%d", &verilog_coeff) != 1) {
                        printf("Error: Not enough coefficients in output_coeffs.txt\n");
                        return 1;
                    }
                    
                    if (hw_expected != verilog_coeff) {
                        errors++;
                        if (errors <= 10) {
                            printf("Mismatch at block(%d,%d) coeff(%d,%d): expected = %d, got = %d\n", bx, by, u, v, hw_expected, verilog_coeff);
                        }
                    }
                    coeffs_checked++;
                }
            }
        }
    }
    
    fclose(fout);
    
    printf("\nTotal Coefficients Checked: %d\n", coeffs_checked);
    if (errors == 0) {
        printf("SUCCESS! Simulation matches the math perfectly.\n");
    } else {
        printf("FAILED! %d errors found.\n", errors);
    }
    
    free(image);
    return 0;
}
