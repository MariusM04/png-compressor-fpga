module png_filter(
    input wire clk,
    input wire rst_n,

    input wire [7:0] current,
    input wire [7:0] left,
    input wire [7:0] top,
    input wire [7:0] top_left,

    input wire valid_in,

    output reg [7:0] filtered,
    output reg valid_out
);

// Paeth predictor
function [7:0] paeth;
    input [7:0] a, b, c;
    reg signed [9:0] p, pa, pb, pc;
begin
    p  = a + b - c;
    pa = (p > a) ? (p - a) : (a - p);
    pb = (p > b) ? (p - b) : (b - p);
    pc = (p > c) ? (p - c) : (c - p);

    if (pa <= pb && pa <= pc)
        paeth = a;
    else if (pb <= pc)
        paeth = b;
    else
        paeth = c;
end
endfunction

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        filtered <= 0;
        valid_out <= 0;
    end else begin
        valid_out <= 0;

        if (valid_in) begin
            valid_out <= 1;
            filtered <= current - paeth(left, top, top_left);
        end
    end
end

endmodule