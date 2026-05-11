module image_block_cropper #(
    parameter IMG_WIDTH  = 1920,
    parameter IMG_HEIGHT = 1080
)(
// ==============================================================================
// Port Declarations
// ==============================================================================
    input               clk_i,
    input               rst_ni,
    
    // Incoming Image Port (Raster scan order)
    input   [7:0]       img_pixel_i,
    input               valid_i,
    
    // Interface to DCT Processor
    output signed [7:0] pixel_center_o,
    input         [5:0] pixel_idx_i, // 0 to 63 mapping the 8x8
    output reg          start_dct_o
);

// ==============================================================================
// Internal Signals & Registers
// ==============================================================================
// Counters for Full HD grid
reg [11:0] x_cnt; // 0 to 1919
reg [11:0] y_cnt; // 0 to 1079

// 8-line buffer: stores 8 rows of 1920 pixels = 15360 pixels
reg [7:0] line_buffer [0:IMG_WIDTH*8-1];

// Block tracking
reg [11:0] block_x;
reg [11:0] block_y;
reg        processing_block;

// ==============================================================================
// Sequential Logic - Line Buffer & Counters
// ==============================================================================
always @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
        x_cnt <= 0;
        y_cnt <= 0;
        block_x <= 0;
        block_y <= 0;
        start_dct_o <= 0;
        processing_block <= 0;
    end else begin
        start_dct_o <= 0;
        
        if (valid_i) begin
            // 1. Write incoming pixel to standard 8-line circular buffer
            line_buffer[(y_cnt % 8) * IMG_WIDTH + x_cnt] <= img_pixel_i;
            
            // 2. Track raster scan position
            if (x_cnt == IMG_WIDTH - 1) begin
                x_cnt <= 0;
                if (y_cnt == IMG_HEIGHT - 1) y_cnt <= 0;
                else y_cnt <= y_cnt + 1;
            end else begin
                x_cnt <= x_cnt + 1;
            end
            
            // 3. Trigger DCT when an 8x8 block is fully buffered
            // For a basic implementation, we can trigger processing blocks once 8 lines arrive.
            // (Advanced implementations require a separate read-out state machine to push 64 pixels at a time)
        end
    end
end

// ==============================================================================
// Read Out Logic for DCT
// ==============================================================================
// Map the pixel_idx_i (0-63) from DCT into the 8-line buffer coordinates:
wire [2:0] read_dx = pixel_idx_i[2:0];
wire [2:0] read_dy = pixel_idx_i[5:3];

// We subtract 128 to center the pixel around 0 for DCT (-128 to 127) if required, 
// or pass it raw if standard processing handles it. Assuming direct routing:
wire [13:0] read_addr = ((block_y % 8) + read_dy) * IMG_WIDTH + (block_x + read_dx);
assign pixel_center_o = line_buffer[read_addr];

endmodule