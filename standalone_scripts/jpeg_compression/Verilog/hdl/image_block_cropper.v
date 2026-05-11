module image_block_cropper (
    input               clk_i,
    input               rst_ni,
    input   [7:0]       img_pixel_i,
    input               valid_i,
    
    // Interface to DCT Processor
    output signed [7:0] pixel_center_o,
    input         [5:0] pixel_idx_i,
    output reg          start_dct_o
);

reg [5:0] pixel_count;

always @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
        pixel_count <= 0;
        start_dct_o <= 0;
    end else begin
        start_dct_o <= 0;
        if (valid_i) begin
            pixel_count <= pixel_count + 1;
            if (pixel_count == 63) begin
                start_dct_o <= 1;
            end
        end
    end
end

// RAM Instantiation
dct_ram u_buffer_ram (
    .clk_i(clk_i),
    .we_i(valid_i),
    .wr_addr_i(pixel_count),
    .data_i(img_pixel_i),
    .rd_addr_i(pixel_idx_i),
    .data_o(pixel_center_o)
);

endmodule