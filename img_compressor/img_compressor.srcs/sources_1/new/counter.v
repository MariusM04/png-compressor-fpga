`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/02/2026 12:33:25 AM
// Design Name: 
// Module Name: counter
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module counter(
    input   clk_i,
    input   rst_i,
    output  led_o
    );
    
reg [2:0] counter_reg;

always @(posedge clk_i) begin
    counter_reg <= counter_reg + 1;
end

assign led_o = counter_reg[23];
    
endmodule