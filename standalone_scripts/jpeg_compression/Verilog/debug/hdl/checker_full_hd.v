`timescale 1ns / 1ps

module checker_full_hd #(
    parameter TOTAL_COEFFS = 2073600,
    parameter REPORT_INTERVAL = 64000
)(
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
            if (out_cnt % REPORT_INTERVAL == 0) begin
                $display("Checker: %0d coefficients processed out of %0d", out_cnt, TOTAL_COEFFS);
            end
            
            if (out_cnt == TOTAL_COEFFS) begin
                $display("Checker Complete: All %0d coefficients calculated.", TOTAL_COEFFS);
                $stop;
            end
        end
    end

endmodule
