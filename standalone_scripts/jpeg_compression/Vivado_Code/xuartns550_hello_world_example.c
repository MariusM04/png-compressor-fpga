#include "xparameters.h"
#include "xaxidma.h"
#include "xil_cache.h"
#include "platform.h"
#include "xuartns550_l.h"
#include "xil_printf.h"
#include "c_tables.h"
#include <string.h>
#include "sleep.h"

#define DMA_BASE_ADDR 0x41e00000
#define UART_BASEADDR XPAR_XUARTNS550_0_BASEADDR
#define TX_BUFFER_BYTES 64
#define RX_BUFFER_BYTES 128

// Large enough to hold up to an 8MB grayscale image (e.g. 2560x1440 is ~3.68MB)
#define MAX_IMAGE_SIZE (8 * 1024 * 1024)
u8 ImageRam[MAX_IMAGE_SIZE] __attribute__ ((aligned (64)));

#define REPORT_INTERVAL 100

u8 TxBuffer[TX_BUFFER_BYTES] __attribute__ ((aligned (64)));
s16 RxBuffer[64] __attribute__ ((aligned (64)));

XAxiDma AxiDma;

int init_dma() {
    XAxiDma_Config *CfgPtr = XAxiDma_LookupConfig(DMA_BASE_ADDR);
    if (!CfgPtr) return XST_FAILURE;
    int status = XAxiDma_CfgInitialize(&AxiDma, CfgPtr);
    if (status != XST_SUCCESS) return XST_FAILURE;
    XAxiDma_IntrDisable(&AxiDma, XAXIDMA_IRQ_ALL_MASK, XAXIDMA_DEVICE_TO_DMA);
    XAxiDma_IntrDisable(&AxiDma, XAXIDMA_IRQ_ALL_MASK, XAXIDMA_DMA_TO_DEVICE);
    return XST_SUCCESS;
}

// -------------------------------------------------------------
// JPEG COMPRESSION LOGIC
// -------------------------------------------------------------
u32 bit_buffer = 0;
int bit_count = 0;
u32 total_bytes_generated = 0;
int prev_dc = 0;
u8 send_image_back = 0;

void write_bits(u16 bits, u8 length) {
    if (length == 0) return;
    bit_buffer = (bit_buffer << length) | (bits & ((1 << length) - 1));
    bit_count += length;
    while (bit_count >= 8) {
        bit_count -= 8;
        u8 byte_val = (bit_buffer >> bit_count) & 0xFF;
        total_bytes_generated++;
        if (send_image_back) {
            XUartNs550_SendByte(UART_BASEADDR, byte_val);
        }
        if (byte_val == 0xFF) {
            total_bytes_generated++; // escaped 0x00 byte
            if (send_image_back) {
                XUartNs550_SendByte(UART_BASEADDR, 0x00);
            }
        }
    }
}

void flush_bits() {
    if (bit_count > 0) {
        u8 byte_val = (bit_buffer << (8 - bit_count)) & 0xFF;
        byte_val |= (1 << (8 - bit_count)) - 1;
        
        total_bytes_generated++;
        if (send_image_back) {
            XUartNs550_SendByte(UART_BASEADDR, byte_val);
        }
        if (byte_val == 0xFF) {
            total_bytes_generated++;
            if (send_image_back) {
                XUartNs550_SendByte(UART_BASEADDR, 0x00);
            }
        }
        bit_count = 0;
        bit_buffer = 0;
    }
}

void get_vli(int val, u16 *vli, u8 *size) {
    if (val == 0) {
        *vli = 0;
        *size = 0;
        return;
    }
    int temp = val < 0 ? -val : val;
    int n = 0;
    while (temp > 0) {
        temp >>= 1;
        n++;
    }
    *size = n;
    *vli = val > 0 ? val : (val - 1 + (1 << n));
}

void process_jpeg_block() {
    // 1. Send via DMA for DCT
    Xil_DCacheFlushRange((UINTPTR)TxBuffer, TX_BUFFER_BYTES);
    Xil_DCacheInvalidateRange((UINTPTR)RxBuffer, RX_BUFFER_BYTES);

    XAxiDma_SimpleTransfer(&AxiDma, (UINTPTR)RxBuffer, RX_BUFFER_BYTES, XAXIDMA_DEVICE_TO_DMA);
    XAxiDma_SimpleTransfer(&AxiDma, (UINTPTR)TxBuffer, TX_BUFFER_BYTES, XAXIDMA_DMA_TO_DEVICE);

    while (XAxiDma_Busy(&AxiDma, XAXIDMA_DEVICE_TO_DMA) || XAxiDma_Busy(&AxiDma, XAXIDMA_DMA_TO_DEVICE)) {}
    Xil_DCacheInvalidateRange((UINTPTR)RxBuffer, RX_BUFFER_BYTES);

    // 2. Quantization and ZigZag
    int zigzag_block[64];
    for (int i = 0; i < 64; i++) {
        int flat_idx = zigzag[i];
        int val = RxBuffer[flat_idx];
        int q = q_lum[flat_idx];
        
        int quant_val;
        if (val >= 0) quant_val = (val + (q / 2)) / q;
        else quant_val = (val - (q / 2)) / q;
        
        zigzag_block[i] = quant_val;
    }

    // 3. Huffman Encoding
    int dc_diff = zigzag_block[0] - prev_dc;
    prev_dc = zigzag_block[0];
    
    u16 vli;
    u8 size;
    get_vli(dc_diff, &vli, &size);
    huff_code_t dc_code = dc_lum_codes[size];
    write_bits(dc_code.code, dc_code.len);
    if (size > 0) {
        write_bits(vli, size);
    }
    
    int zero_run = 0;
    for (int i = 1; i < 64; i++) {
        int ac_val = zigzag_block[i];
        if (ac_val == 0) {
            zero_run++;
            if (zero_run == 16) {
                huff_code_t zrl_code = ac_lum_codes[(15 << 4) | 0];
                write_bits(zrl_code.code, zrl_code.len);
                zero_run = 0;
            }
        } else {
            while (zero_run >= 16) {
                huff_code_t zrl_code = ac_lum_codes[(15 << 4) | 0];
                write_bits(zrl_code.code, zrl_code.len);
                zero_run -= 16;
            }
            get_vli(ac_val, &vli, &size);
            u16 index = (zero_run << 4) | size;
            huff_code_t ac_code = ac_lum_codes[index];
            write_bits(ac_code.code, ac_code.len);
            write_bits(vli, size);
            zero_run = 0;
        }
    }
    
    if (zero_run > 0) {
        huff_code_t eob_code = ac_lum_codes[0]; // (0,0)
        write_bits(eob_code.code, eob_code.len);
    }
}

int main() {
    init_platform();

#ifndef SDT
    XUartNs550_SetBaud(UART_BASEADDR, XPAR_XUARTNS550_0_CLOCK_FREQ, 576000);
#else
    XUartNs550_SetBaud(UART_BASEADDR, 100000000, 576000);
#endif

    if (init_dma() != XST_SUCCESS) {
        xil_printf("DMA Init Failed!\r\n");
        return -1;
    }
    
    while (1) {
        // Send a single READY and wait infinitely without sleeping!
        xil_printf("READY\r\n");
        
        int received_header = 0;
        u8 header_buffer[5];
        while (!received_header) {
            // Keep spinning VERY FAST. If we sleep, the Python script blasts the UART while we sleep, overflowing the tiny 16-byte FIFO!
            if (XUartNs550_IsReceiveData(UART_BASEADDR)) {
                header_buffer[0] = XUartNs550_RecvByte(UART_BASEADDR);
                for(int i=1; i<5; i++) {
                    header_buffer[i] = XUartNs550_RecvByte(UART_BASEADDR);
                }
                received_header = 1;
            }
        }
        
        u32 total_blocks = 0;
        total_blocks |= header_buffer[0] << 24;
        total_blocks |= header_buffer[1] << 16;
        total_blocks |= header_buffer[2] << 8;
        total_blocks |= header_buffer[3];
        
        u8 config_flag = header_buffer[4];
        send_image_back = (config_flag & 0x01); // Bit 0: stream image
        u8 quiet_mode   = (config_flag & 0x02); // Bit 1: hide UI reports
        
        // Guard checking size
        if (total_blocks * 64 > MAX_IMAGE_SIZE) {
            xil_printf("ERROR: Image too large\r\n");
            continue;
        }

        // Receive entire image fully
        u32 total_bytes_to_receive = total_blocks * 64;
        for (u32 i = 0; i < total_bytes_to_receive; i++) {
            ImageRam[i] = XUartNs550_RecvByte(UART_BASEADDR);
        }
        
        // Acknowledge receipt
        xil_printf("RECEIVED\r\n");
        
        // Reset JPEG compression stats
        total_bytes_generated = 0;
        prev_dc = 0;
        bit_buffer = 0;
        bit_count = 0;
        
        // Process each block efficiently from RAM
        for (u32 b = 0; b < total_blocks; b++) {
            memcpy(TxBuffer, &ImageRam[b * 64], 64);
            process_jpeg_block();
            
            if (!quiet_mode) {
                if (((b + 1) % REPORT_INTERVAL == 0) || ((b + 1) == total_blocks)) {
                    xil_printf("R:%lu:%lu\r\n", b + 1, total_blocks);
                }
            }
        }
        
        flush_bits();
        
        // Final completion text
        xil_printf("\nDONE:%lu\r\n", total_bytes_generated);
        
        // Delay at the end so the PC has time to read STOP before we spam READY
        sleep(1);
    }
}
