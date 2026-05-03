module image_buffer #(
    parameter WIDTH = 8
)(
    input wire clk,
    input wire rst_n,

    input wire [7:0] data_in,
    input wire data_valid,

    output reg [7:0] pixel,
    output reg pixel_valid,

    output reg [7:0] left,
    output reg [7:0] top,
    output reg [7:0] top_left,

    output reg [15:0] x,
    output reg [15:0] y
);

reg [7:0] prev_pixel;
reg [7:0] line_buffer [0:WIDTH-1];
reg [7:0] prev_top;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        pixel <= 0;
        pixel_valid <= 0;

        left <= 0;
        top <= 0;
        top_left <= 0;

        prev_pixel <= 0;
        prev_top <= 0;

        x <= 0;
        y <= 0;
    end else begin
        pixel_valid <= 0;

        if (data_valid) begin
            pixel <= data_in;
            pixel_valid <= 1;

            // LEFT
            left <= (x == 0) ? 0 : prev_pixel;

            // TOP
            top <= (y == 0) ? 0 : line_buffer[x];

            // TOP LEFT
            top_left <= (x == 0 || y == 0) ? 0 : prev_top;

            // update buffer
            prev_top <= line_buffer[x];
            line_buffer[x] <= data_in;

            prev_pixel <= data_in;

            // coordonate
            if (x == WIDTH - 1) begin
                x <= 0;
                y <= y + 1;
                prev_pixel <= 0;
                prev_top <= 0;
            end else begin
                x <= x + 1;
            end
        end
    end
end

endmodule