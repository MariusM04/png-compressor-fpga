#include "xparameters.h"
#include "xaxidma.h"
#include "xil_cache.h"
#include "platform.h"
#include "xuartns550_l.h"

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

void process_and_send_block() {
    Xil_DCacheFlushRange((UINTPTR)TxBuffer, TX_BUFFER_BYTES);
    Xil_DCacheInvalidateRange((UINTPTR)RxBuffer, RX_BUFFER_BYTES);

    XAxiDma_SimpleTransfer(&AxiDma, (UINTPTR)RxBuffer, RX_BUFFER_BYTES, XAXIDMA_DEVICE_TO_DMA);
    XAxiDma_SimpleTransfer(&AxiDma, (UINTPTR)TxBuffer, TX_BUFFER_BYTES, XAXIDMA_DMA_TO_DEVICE);

    while (XAxiDma_Busy(&AxiDma, XAXIDMA_DEVICE_TO_DMA) || XAxiDma_Busy(&AxiDma, XAXIDMA_DMA_TO_DEVICE)) {}

    Xil_DCacheInvalidateRange((UINTPTR)RxBuffer, RX_BUFFER_BYTES);

    u8 *byte_ptr = (u8 *)RxBuffer;
    for (int i = 0; i < RX_BUFFER_BYTES; i++) {
        XUartNs550_SendByte(UART_BASEADDR, byte_ptr[i]);
    }
}

int main() {
    init_platform();

#ifndef SDT
    XUartNs550_SetBaud(UART_BASEADDR, XPAR_XUARTNS550_0_CLOCK_FREQ, 576000);
#else
    XUartNs550_SetBaud(UART_BASEADDR, 100000000, 576000);
#endif

    if (init_dma() != XST_SUCCESS) return -1;

    // Infinite loop: Wait for 8x8 block -> Process via DMA -> Send back via UART
    while (1) {
        receive_8x8_block();
        process_and_send_block();
    }

    cleanup_platform();
    return 0;
}