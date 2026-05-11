`timescale 1ns / 1ps

module tb_processor;

    reg clk;
    reg rst_n;
    reg [7:0] img_pixel;
    reg valid_in;
    
    wire [11:0] dct_pixel;
    wire valid_out;

    // Linearized 8x8 matrix
    reg [7:0] original_pixels [0:63];
    integer i;
    integer out_cnt;

    wire signed [7:0] pixel_center;
    wire [5:0] pixel_idx;
    wire start_dct;

    image_block_cropper cropper (
        .clk_i(clk),
        .rst_ni(rst_n),
        .img_pixel_i(img_pixel),
        .valid_i(valid_in),
        .pixel_center_o(pixel_center),
        .pixel_idx_i(pixel_idx),
        .start_dct_o(start_dct)
    );

    // Instantiate DUT
    dct_processor uut (
        .clk_i(clk),
        .rst_ni(rst_n),
        .pixel_center_i(pixel_center),
        .pixel_idx_o(pixel_idx),
        .DCT_pixel_o(dct_pixel),
        .start_i(start_dct),
        .valid_o(valid_out)
    );

    // 100MHz clock
    always #5 clk = ~clk;

    // Capture outputs
    initial out_cnt = 0;
    always @(posedge clk) begin
        if (valid_out) begin
            $display("DCT Coef %0d: %d", out_cnt, $signed(dct_pixel));
            out_cnt = out_cnt + 1;
            if (out_cnt == 64) begin
                $display("Simulation Complete: 64 coefficients calculated.");
                $stop;
            end
        end
    end

    // Stimulus process
    initial begin
        // Init test matrix
        original_pixels[0] = 147; original_pixels[1] = 146; original_pixels[2] = 148; original_pixels[3] = 136; original_pixels[4] = 140; original_pixels[5] = 135; original_pixels[6] = 139; original_pixels[7] = 135;
        original_pixels[8] = 139; original_pixels[9] = 141; original_pixels[10] = 150; original_pixels[11] = 146; original_pixels[12] = 149; original_pixels[13] = 138; original_pixels[14] = 136; original_pixels[15] = 131;
        original_pixels[16] = 150; original_pixels[17] = 144; original_pixels[18] = 146; original_pixels[19] = 139; original_pixels[20] = 141; original_pixels[21] = 132; original_pixels[22] = 139; original_pixels[23] = 144;
        original_pixels[24] = 148; original_pixels[25] = 143; original_pixels[26] = 149; original_pixels[27] = 147; original_pixels[28] = 148; original_pixels[29] = 133; original_pixels[30] = 136; original_pixels[31] = 141;
        original_pixels[32] = 149; original_pixels[33] = 143; original_pixels[34] = 147; original_pixels[35] = 145; original_pixels[36] = 146; original_pixels[37] = 133; original_pixels[38] = 139; original_pixels[39] = 145;
        original_pixels[40] = 154; original_pixels[41] = 144; original_pixels[42] = 143; original_pixels[43] = 135; original_pixels[44] = 139; original_pixels[45] = 135; original_pixels[46] = 146; original_pixels[47] = 152;
        original_pixels[48] = 143; original_pixels[49] = 142; original_pixels[50] = 148; original_pixels[51] = 144; original_pixels[52] = 151; original_pixels[53] = 143; original_pixels[54] = 142; original_pixels[55] = 136;
        original_pixels[56] = 152; original_pixels[57] = 148; original_pixels[58] = 148; original_pixels[59] = 138; original_pixels[60] = 145; original_pixels[61] = 141; original_pixels[62] = 142; original_pixels[63] = 134;

        clk = 0;
        rst_n = 0;
        img_pixel = 0;
        valid_in = 0;

        // Reset sequence
        #25 rst_n = 1;
        
        // Sync to negedge
        @(negedge clk);
        
        valid_in = 1;
        for (i = 0; i < 64; i = i + 1) begin
            img_pixel = original_pixels[i];
            // Advance one cycle
            @(negedge clk);
        end
        valid_in = 0;

        // Safety timeout
        #50000;
        $display("Timeout. Simulation stopped.");
        $stop;
    end

endmodule