module image_block_cropper #(
    parameter IMG_WIDTH  = 1920,
    parameter IMG_HEIGHT = 1080
)(
// ==============================================================================
// Port Declarations
// ==============================================================================
    input               clk_i,
    input               rst_ni,
    
    // Incoming Image Port 
    input   [7:0]       img_pixel_i,
    input               valid_i,
    
    // Interface to DCT Processor
    output signed [7:0] pixel_center_o,
    input         [5:0] pixel_idx_i, 
    output reg          start_dct_o
);

// ==============================================================================
// Internal Signals & Registers
// ==============================================================================
reg [7:0] image_ram [0:(IMG_WIDTH*IMG_HEIGHT)-1];

reg [20:0] write_addr;

// Block tracking
reg [11:0] block_x;
reg [11:0] block_y;
reg        image_loaded;
reg [12:0] wait_cnt;
reg        processing;

// ==============================================================================
// Sequential Logic - Linear Image Buffer
// ==============================================================================
always @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
        write_addr <= 0;
        block_x <= 0;
        block_y <= 0;
        start_dct_o <= 0;
        image_loaded <= 0;
        wait_cnt <= 0;
        processing <= 0;
    end else begin
        start_dct_o <= 0;
        
        if (valid_i && !image_loaded) begin
            // 1. Write incoming pixel to linear memory
            image_ram[write_addr] <= img_pixel_i;
            
            // 2. Track linear position
            if (write_addr == (IMG_WIDTH * IMG_HEIGHT) - 1) begin
                image_loaded <= 1;   // Image is fully stored
                start_dct_o <= 1;    // Trigger first block
                processing <= 1;
                wait_cnt <= 0;
            end else begin
                write_addr <= write_addr + 1;
            end
        end else if (image_loaded && processing) begin
            wait_cnt <= wait_cnt + 1;
            // 4096 cycles per block + some margin for states (S_DONE, S_IDLE)
            if (wait_cnt == 4100) begin
                wait_cnt <= 0;
                
                // Iterate block_x and block_y
                if (block_x + 8 >= IMG_WIDTH) begin
                    block_x <= 0;
                    if (block_y + 8 >= IMG_HEIGHT) begin
                        // Completely finished the image
                        processing <= 0;
                    end else begin
                        block_y <= block_y + 8;
                        start_dct_o <= 1;
                    end
                end else begin
                    block_x <= block_x + 8;
                    start_dct_o <= 1;
                end
            end
        end
    end
end

// ==============================================================================
// Read Out Logic for DCT
// ==============================================================================
// Map the pixel_idx_i (0-63) from DCT into the linear 2D buffer coordinates:
wire [2:0] read_dx = pixel_idx_i[2:0];
wire [2:0] read_dy = pixel_idx_i[5:3];

// Directly calculate the linear address for the current block + pixel offset
wire [20:0] read_addr = (block_y + read_dy) * IMG_WIDTH + (block_x + read_dx);
assign pixel_center_o = image_ram[read_addr];

endmodule