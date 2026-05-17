#include "xparameters.h"
#include "xil_io.h"
#include "xil_cache.h"
#include "xil_printf.h"

/* Memory Map - Shifted to avoid Code/Data collision */
#define CTRL_FLAG  0x80F00000
#define IN_SIZE    0x80F00004
#define OUT_SIZE   0x80F00008
#define IN_DATA    0x81000000  // 16MB Offset
#define OUT_DATA   0x82000000  // 32MB Offset

#define STATUS_IDLE  0
#define STATUS_START 1
#define STATUS_BUSY  2
#define STATUS_DONE  3

int main() {
    Xil_DCacheDisable();
    
    xil_printf("\r\n--- Image Inverter Online ---\r\n");
    xil_printf("Code Base: 0x80000000 | Data Base: 0x81000000\r\n");

    while(1) {
        while(Xil_In32(CTRL_FLAG) != STATUS_START);

        u32 total_bytes = Xil_In32(IN_SIZE);
        xil_printf("Start signal received. Bytes: %u\r\n", total_bytes);

        Xil_Out32(CTRL_FLAG, STATUS_BUSY);

        volatile u8 *src = (u8*)IN_DATA;
        volatile u8 *dest = (u8*)OUT_DATA;

        for (u32 i = 0; i < total_bytes; i++) {
            dest[i] = 255 - src[i];
            
            if (i % 1000000 == 0 && i > 0) {
                xil_printf("Processing: %u MB done...\r\n", i / 1000000);
            }
        }

        Xil_Out32(OUT_SIZE, total_bytes);
        Xil_Out32(CTRL_FLAG, STATUS_DONE);
        
        xil_printf("Done. Output at 0x%08x\r\n", OUT_DATA);
    }
    return 0;
}