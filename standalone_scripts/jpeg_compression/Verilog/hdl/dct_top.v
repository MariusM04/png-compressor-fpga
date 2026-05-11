module dct_top (
    input               clk_i,
    input               rst_ni,
    input   [7:0]       img_pixel_i,
    input               valid_i,
    output [11:0]       DCT_pixel_o,
    output              valid_o
);

//-----------------------------------------------------------------------------
// Internal Signals
//-----------------------------------------------------------------------------
wire signed [7:0] pixel_center;
wire        [5:0] pixel_idx;
wire              start_dct;

//-----------------------------------------------------------------------------
// Image Block Cropper (RAM Buffer)
//-----------------------------------------------------------------------------
image_block_cropper u_cropper (
    .clk_i          (clk_i),
    .rst_ni         (rst_ni),
    .img_pixel_i    (img_pixel_i),
    .valid_i        (valid_i),
    .pixel_center_o (pixel_center),
    .pixel_idx_i    (pixel_idx),
    .start_dct_o    (start_dct)
);

//-----------------------------------------------------------------------------
// DCT Processor
//-----------------------------------------------------------------------------
dct_processor u_processor (
    .clk_i          (clk_i),
    .rst_ni         (rst_ni),
    .pixel_center_i (pixel_center),
    .pixel_idx_o    (pixel_idx),
    .DCT_pixel_o    (DCT_pixel_o),
    .start_i        (start_dct),
    .valid_o        (valid_o)
);

endmodule