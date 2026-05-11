module uart_controller #(
    parameter WIDTH = 8,
    parameter CLK_FREQ = 100000000,
    parameter BAUD_RATE = 115200
)(
    input wire clk,
    input wire rst_n,

    input wire uart_rx_i,
    output wire uart_tx_o
);

    wire [7:0] rx_data;
    wire rx_valid;

    wire [7:0] pixel;
    wire pixel_valid;

    wire [7:0] left;
    wire [7:0] top;
    wire [7:0] top_left;

    wire [15:0] x;
    wire [15:0] y;

    wire tx_busy;
    reg tx_send;
    reg [7:0] tx_data;

    uart_rx #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) u_uart_rx (
        .clk(clk),
        .rst_n(rst_n),
        .rx(uart_rx_i),
        .data_out(rx_data),
        .data_valid(rx_valid)
    );

    image_buffer #(
        .WIDTH(WIDTH)
    ) u_image_buffer (
        .clk(clk),
        .rst_n(rst_n),
        .data_in(rx_data),
        .data_valid(rx_valid),
        .pixel(pixel),
        .pixel_valid(pixel_valid),
        .left(left),
        .top(top),
        .top_left(top_left),
        .x(x),
        .y(y)
    );

    uart_tx #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) u_uart_tx (
        .clk(clk),
        .rst_n(rst_n),
        .data_in(tx_data),
        .send(tx_send),
        .tx(uart_tx_o),
        .busy(tx_busy)
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            tx_send <= 0;
            tx_data <= 0;
        end else begin
            tx_send <= 0;

            if (pixel_valid && !tx_busy) begin
                tx_data <= pixel;
                tx_send <= 1;
            end
        end
    end

endmodule