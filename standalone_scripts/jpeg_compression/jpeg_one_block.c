#include <stdio.h>
#include <math.h>

int pixel_block [8][8];

#define M_PI 3.14159265358979323846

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
                    printf("%lf",fdct_block[i][j]);
                    printf("    ");
                }
        printf("\n");
        }
    
    
}