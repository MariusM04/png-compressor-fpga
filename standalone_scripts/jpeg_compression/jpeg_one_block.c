#include <stdio.h>
#include <math.h>

int pixel_block [8][8];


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
    for (int i = 0 ; i <= 8; i++)
        for (int j = 0 ; j <= 8; j++)
            {
                pixel_block[i][j] = original_pixels[i][j] - 128;
            }
    


    for (int i = 0 ; i <= 8; i++)
        {
            for (int j = 0 ; j <= 8; j++)
                {
                    printf("%4d",pixel_block[i][j]);
                }
        printf("\n");
        }
    
    
}