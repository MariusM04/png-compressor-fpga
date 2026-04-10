#include <stdio.h>
#include <math.h>

int pixel_block [8][8];

#define M_PI 3.14159265358979323846

// Standard JPEG Luminance Quantization Matrix (50% Quality)
int q50[8][8] = {
    {16, 11, 10, 16, 24, 40, 51, 61},
    {12, 12, 14, 19, 26, 58, 60, 55},
    {14, 13, 16, 24, 40, 57, 69, 56},
    {14, 17, 22, 29, 51, 87, 80, 62},
    {18, 22, 37, 56, 68, 109, 103, 77},
    {24, 35, 55, 64, 81, 104, 113, 92},
    {49, 64, 78, 87, 103, 121, 120, 101},
    {72, 92, 95, 98, 112, 100, 130, 99}
};


int original_pixels[8][8] = {
    {147, 146, 148, 136, 140, 135, 139, 135},
    {139, 141, 150, 146, 149, 138, 136, 131},
    {150, 144, 146, 139, 141, 132, 139, 144},
    {148, 143, 149, 147, 148, 133, 136, 141},
    {149, 143, 147, 145, 146, 133, 139, 145},
    {154, 144, 143, 135, 139, 135, 146, 152},
    {143, 142, 148, 144, 151, 143, 142, 136},
    {152, 148, 148, 138, 145, 141, 142, 134}
};

int main()
{
    //Level Shifting to be zero centered
    for (int i = 0 ; i < 8; i++)
        for (int j = 0 ; j < 8; j++)
            {
                pixel_block[i][j] = original_pixels[i][j] - 128;
            }

    float fdct_block[8][8];

    for (int u = 0 ; u < 8; u++)
    {
        for (int v = 0 ; v < 8; v++)
            {
                float Accumulation = 0;

                float Cu = (u == 0) ? (1.0 / sqrt(2.0)) : 1.0;
                float Cv = (v == 0) ? (1.0 / sqrt(2.0)) : 1.0;
                
                for (int x = 0 ; x < 8; x++)
                {
                    for (int y = 0 ; y < 8; y++)
                        {
                            float cos_u = cos(((2.0 * x + 1.0) * u * M_PI) / 16.0);
                            float cos_v = cos(((2.0 * y + 1.0) * v * M_PI) / 16.0);
                            Accumulation += pixel_block[x][y] * cos_u * cos_v;
                        }
                        
                }

                fdct_block[u][v] = 0.25 * Cu * Cv * Accumulation;
            }
    }
    
    for (int i = 0 ; i < 8; i++)
    {
        for (int j = 0 ; j < 8; j++)
            {
                printf("%4f", fdct_block[i][j]);
                printf("  ");
            }
    printf("\n");
    }

    int F_quant [8][8];
    for (int x = 0 ; x < 8; x++)
        {
            for (int y = 0 ; y < 8; y++)
                {
                     F_quant[x][y] = round(fdct_block[x][y]/q50[x][y]);
                }
        }
    


    for (int i = 0 ; i < 8; i++)
        {
            for (int j = 0 ; j < 8; j++)
                {
                    printf("%4d", F_quant[i][j]);
                }
        printf("\n");
        }
    
    
}