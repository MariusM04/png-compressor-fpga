module uart_rx(
    input clk,
    input rst_n,
    input rx,

    output reg [7:0] data_out,
    output reg data_valid
);

    reg [3:0] bit_cnt;
    reg [7:0] shift_reg;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            bit_cnt <= 0;
            data_valid <= 0;
        end else begin
            data_valid <= 0;

            if (rx == 0) begin // start bit
                bit_cnt <= 0;
            end else begin
                shift_reg <= {rx, shift_reg[7:1]};
                bit_cnt <= bit_cnt + 1;

                if (bit_cnt == 8) begin
                    data_out <= shift_reg;
                    data_valid <= 1;
                end
            end
        end
    end

endmodule