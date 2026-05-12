`timescale 1ns / 1ps

module checker_full_hd (
    input clk,
    input rst_n,
    input valid_out,
    input [11:0] dct_pixel
);

    integer out_cnt;

    initial begin
        out_cnt = 0;
    end

    always @(posedge clk) begin
        if (!rst_n) begin
            out_cnt = 0;
        end else if (valid_out) begin
            out_cnt = out_cnt + 1;
            if (out_cnt % 64000 == 0) begin
                $display("Checker: %0d coefficients processed out of 2,073,600", out_cnt);
            end
            
            if (out_cnt == 2073600) begin
                $display("Checker Complete: All 2,073,600 Full HD coefficients calculated.");
                $stop;
            end
        end
    end

endmodule
