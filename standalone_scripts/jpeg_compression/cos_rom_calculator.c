#include <stdio.h>
#include <math.h>

#define SCALE_FACTOR 256.0

int main() {
    int u, x, addr;
    double pi = 3.14159265358979323846;
    double cos_val, c_u;
    int scaled_val;

    for (u = 0; u < 8; u++) {
        for (x = 0; x < 8; x++) {
            
            //calculate address using multiplication by 8
            addr = (u << 3) | x;

            // constant normalization C(u)
            if (u == 0) {
                c_u = 1.0 / sqrt(2.0);
            } else {
                c_u = 1.0;
            }

            // calculating DCT
            cos_val = c_u * cos(((2.0 * x + 1.0) * u * pi) / 16.0);

            // fixed-point scaling and rounding
            scaled_val = (int)round(cos_val * SCALE_FACTOR);

            
            printf("        6'd%d: cos_data_o = 10'sd%d; // u=%d, x=%d\n", addr, scaled_val, u, x);
        }
    }
    return 0;
}