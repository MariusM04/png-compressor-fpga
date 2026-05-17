`timescale 1ns/1ps

module ck_rst_tb #(
    parameter CK_SEMIPERIOD = 5
)(
    output reg clk,
    output reg rst_n
);

initial begin
    clk = 1'b0;
    forever #CK_SEMIPERIOD clk = ~clk;
end

initial begin
    rst_n = 1'b1;
    @(posedge clk);
    rst_n = 1'b0;
    @(posedge clk);
    @(posedge clk);
    rst_n = 1'b1;
end

endmodule