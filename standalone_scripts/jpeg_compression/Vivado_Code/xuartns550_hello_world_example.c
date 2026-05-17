#include "xparameters.h"
#include "xaxidma.h"
#include "xil_cache.h"
#include "platform.h"
#include "xuartns550_l.h"
#include "xil_printf.h"
#include "c_tables.h"

#define DMA_BASE_ADDR 0x41e00000
#define UART_BASEADDR XPAR_XUARTNS550_0_BASEADDR
#define TX_BUFFER_BYTES 64
#define RX_BUFFER_BYTES 128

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

void receive_8x8_block() {
    for (int i = 0; i < TX_BUFFER_BYTES; i++) {
        TxBuffer[i] = XUartNs550_RecvByte(UART_BASEADDR);
    }
}

// -------------------------------------------------------------
// JPEG COMPRESSION LOGIC
// -------------------------------------------------------------
u32 bit_buffer = 0;
int bit_count = 0;
u32 total_bytes_generated = 0;
int prev_dc = 0;

void write_bits(u16 bits, u8 length) {
    if (length == 0) return;
    bit_buffer = (bit_buffer << length) | (bits & ((1 << length) - 1));
    bit_count += length;
    while (bit_count >= 8) {
        bit_count -= 8;
        u8 byte_val = (bit_buffer >> bit_count) & 0xFF;
        total_bytes_generated++;
        if (byte_val == 0xFF) {
            total_bytes_generated++; // escaped 0x00 byte
        }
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

// Simulated Timer for Benchmarking (Modify to read standard AXI Timer if instantiated)
u32 get_hw_cycles() {
    volatile u32 dummy;
    // To enable actual Moblaze cycle timer, uncomment if C_USE_PCMP_INSTR is set:
    // asm volatile ("mfs %0, rtc" : "=r" (dummy));
    // return dummy;
    
    // Defaulting to loop increments since Timer availability is unknown
    static u32 pseudo_timer = 0;
    return pseudo_timer++; 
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
    
    xil_printf("==========================================\r\n");
    xil_printf(" FPGA JPEG COMPRESSION BENCHMARKING APPS\r\n");
    xil_printf("==========================================\r\n");

    u32 block_idx = 0;
    u64 total_time_taken = 0;
    
    while (1) {
        // Wait for one block over UART
        receive_8x8_block();
        
        // Start processing benchmark
        u32 start_time = get_hw_cycles();
        
        process_jpeg_block();
        
        u32 end_time = get_hw_cycles();
        
        // Accumulate Stats
        u32 time_taken = end_time - start_time;
        total_time_taken += time_taken;
        block_idx++;
        
        u32 avg_time = total_time_taken / block_idx;
        
        xil_printf("\r\n--- Block %lu Processed ---\r\n", block_idx);
        xil_printf("Time taken (Ticks): %lu\r\n", time_taken);
        xil_printf("Average time      : %lu ticks/block\r\n", avg_time);
        xil_printf("Total JPEG Bytes  : %lu bytes encoded\r\n", total_bytes_generated);
    }

    cleanup_platform();
    return 0;
}
