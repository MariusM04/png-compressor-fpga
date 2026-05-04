`timescale 1ns/1ps

module top_tb;

reg clk;
reg rst_n;

reg [7:0] fake_data;
reg data_valid;

wire [7:0] filtered_out;
wire valid_out;

// clock
always #5 clk = ~clk;

// instanță TOP
top #(
    .WIDTH(8)
) dut (
    .clk(clk),
    .rst_n(rst_n),
    .sim_data(fake_data),
    .sim_valid(data_valid),
    .filtered_out(filtered_out),
    .valid_out(valid_out)
);

// stimulare
initial begin
    clk = 0;
    rst_n = 0;
    fake_data = 0;
    data_valid = 0;

    #20 rst_n = 1;

    #1000 $stop;
end

// generare date
always @(posedge clk) begin
    if (rst_n) begin
        fake_data <= fake_data + 1;
        data_valid <= 1;
    end
end

endmodule