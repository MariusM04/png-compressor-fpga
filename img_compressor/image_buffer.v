module image_buffer #(
    parameter WIDTH = 320
)(
    input wire clk,
    input wire rst_n,

    input wire [7:0] data_in,
    input wire data_valid,

    output reg [7:0] pixel,
    output reg pixel_valid,

    output reg [15:0] x,
    output reg [15:0] y
);

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        pixel <= 0;
        pixel_valid <= 0;
        x <= 0;
        y <= 0;
    end else begin
        pixel_valid <= 0;

        if (data_valid) begin
            pixel <= data_in;
            pixel_valid <= 1;

            if (x == WIDTH - 1) begin
                x <= 0;
                y <= y + 1;
            end else begin
                x <= x + 1;
            end
        end
    end
end

endmodule