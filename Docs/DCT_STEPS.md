## 1. Block Partitioning
The first step in any JPEG implementation is to divide the image into non-overlapping **8x8 blocks**. If the image dimensions are not multiples of 8, it is padded (usually by repeating the edge pixels). Processing occurs on these small blocks to capture local frequency variations.

## 2. Level Shifting (Zero-Centering)
Standard 8-bit image pixels range from **0 to 255**. To optimize the mathematical range for the DCT, each pixel value is shifted by subtracting **128**. This centers the range around zero ($[-128, 127]$), which reduces the magnitude of the DC coefficient.

## 3. Applying the Forward DCT (FDCT)
Each 8x8 block is transformed using the 2D-DCT formula. This converts the spatial representation (brightness/color) into a frequency representation.

$$F(u, v) = \frac{1}{4} C(u) C(v) \sum_{x=0}^7 \sum_{y=0}^7 f(x, y) \cos \left[ \frac{(2x+1)u\pi}{16} \right] \cos \left[ \frac{(2y+1)v\pi}{16} \right]$$

**Variables:**
* $x, y$: Pixel coordinates within the 8x8 block.
* $u, v$: Horizontal and vertical frequency coordinates.
* $f(x, y)$: The level-shifted pixel value.
* $C(i) = \frac{1}{\sqrt{2}}$ if $i = 0$, otherwise $C(i) = 1$.



The result is an 8x8 matrix where:
* **$F(0,0)$ (DC Coefficient):** Represents the average intensity of the block.
* **Other 63 values (AC Coefficients):** Represent progressively higher frequencies.

## 4. Quantization
While not part of the transform itself, quantization is the step where DCT implementation becomes useful for compression. Each coefficient $F(u, v)$ is divided by a value from a **Quantization Table ($Q$)** and rounded to the nearest integer:

$$F_{quant}(u, v) = \text{round}\left( \frac{F(u, v)}{Q(u, v)} \right)$$

This process zeroes out many high-frequency coefficients that the human eye cannot perceive, significantly reducing the amount of data to be stored.

## 5. Zig-Zag Ordering
To prepare for final encoding (Huffman or RLE), the 2D matrix of quantized coefficients is serialized into a 1D vector using a **zig-zag scan**. 



This pattern ensures that the low-frequency coefficients (likely to be non-zero) are placed at the beginning of the stream, while the high-frequency zeros are grouped at the end, maximizing compression efficiency.