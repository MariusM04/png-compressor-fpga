`timescale 1ns/1ps

module uart_tb;

wire clk;
wire rst_n;

reg uart_rx_i;
wire uart_tx_o;

reg [7:0] received_data;

localparam CLK_FREQ   = 1000000;
localparam BAUD_RATE  = 100000;
localparam CLK_PERIOD = 10;
localparam BIT_TIME   = (CLK_FREQ / BAUD_RATE) * CLK_PERIOD;

ck_rst_tb #(
    .CK_SEMIPERIOD(5)
) i_ck_rst_tb (
    .clk   (clk),
    .rst_n (rst_n)
);

uart_controller #(
    .WIDTH(8),
    .CLK_FREQ(CLK_FREQ),
    .BAUD_RATE(BAUD_RATE)
) dut (
    .clk       (clk),
    .rst_n     (rst_n),
    .uart_rx_i (uart_rx_i),
    .uart_tx_o (uart_tx_o)
);

task uart_send_byte;
    input [7:0] data;
    integer i;
    begin
        uart_rx_i = 1'b1;
        #(BIT_TIME);

        // start bit
        uart_rx_i = 1'b0;
        #(BIT_TIME);

        // data bits, LSB first
        for (i = 0; i < 8; i = i + 1) begin
            uart_rx_i = data[i];
            #(BIT_TIME);
        end

        // stop bit
        uart_rx_i = 1'b1;
        #(BIT_TIME);
    end
endtask

task uart_receive_byte;
    output [7:0] data;
    integer i;
    begin
        // asteapta start bit pe TX
        @(negedge uart_tx_o);

        // mergem la mijlocul primului bit de date
        #(BIT_TIME + BIT_TIME/2);

        for (i = 0; i < 8; i = i + 1) begin
            data[i] = uart_tx_o;
            #(BIT_TIME);
        end

        // stop bit
        #(BIT_TIME);
    end
endtask

task uart_test_byte;
    input [7:0] data;
    begin
        fork
            uart_send_byte(data);
            uart_receive_byte(received_data);
        join

        $display("UART TEST: sent = %h, received = %h", data, received_data);
    end
endtask

initial begin
    uart_rx_i = 1'b1;

    @(posedge rst_n);
    repeat(5) @(posedge clk);

    uart_test_byte(8'h11);
    uart_test_byte(8'h22);
    uart_test_byte(8'h33);
    uart_test_byte(8'h44);
    uart_test_byte(8'hA5);

    #1000;

    $display("%M INFO: Terminare simulare UART.");
    $stop;
end

endmodule