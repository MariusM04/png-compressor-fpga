`timescale 1ns/1ps

module uart_tb;

    reg clk;
    reg rst_n;
    reg uart_rx_i;
    wire uart_tx_o;

    localparam CLK_FREQ = 100000000;
    localparam BAUD_RATE = 115200;
    localparam CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;
    localparam CLK_PERIOD = 10;

    uart_controller #(
        .WIDTH(8),
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .uart_rx_i(uart_rx_i),
        .uart_tx_o(uart_tx_o)
    );

    always #(CLK_PERIOD / 2) clk = ~clk;

    task uart_send_byte;
        input [7:0] data;
        integer i;
        begin
            uart_rx_i = 0;
            #(CLKS_PER_BIT * CLK_PERIOD);

            for (i = 0; i < 8; i = i + 1) begin
                uart_rx_i = data[i];
                #(CLKS_PER_BIT * CLK_PERIOD);
            end

            uart_rx_i = 1;
            #(CLKS_PER_BIT * CLK_PERIOD);
        end
    endtask

    initial begin
        clk = 0;
        rst_n = 0;
        uart_rx_i = 1;

        #100;
        rst_n = 1;
        #100;

        uart_send_byte(8'h11);
        uart_send_byte(8'h22);
        uart_send_byte(8'h33);
        uart_send_byte(8'h44);

        #1000000;

        $stop;
    end

endmodule