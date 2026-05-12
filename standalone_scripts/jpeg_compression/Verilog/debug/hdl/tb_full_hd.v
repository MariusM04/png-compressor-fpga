`timescale 1ns / 1ps

module tb_full_hd;

    reg clk;
    reg rst_n;
    reg [7:0] img_pixel;
    reg valid_in;
    
    wire [11:0] dct_pixel;
    wire valid_out;

    integer i;
    integer out_cnt;

    // Instantiate DUT (Top Module)
    dct_top uut (
        .clk_i(clk),
        .rst_ni(rst_n),
        .img_pixel_i(img_pixel),
        .valid_i(valid_in),
        .DCT_pixel_o(dct_pixel),
        .valid_o(valid_out)
    );

    // 100MHz clock
    always #5 clk = ~clk;

    // Capture outputs
    initial out_cnt = 0;
    always @(posedge clk) begin
        if (valid_out) begin
            out_cnt = out_cnt + 1;
            if (out_cnt % 64000 == 0) begin
                $display("DCT Coef %0d calculated.", out_cnt);
            end
            
            // Full HD has (1920/8) * (1080/8) = 240 * 135 = 32400 blocks
            // 32400 blocks * 64 pixels = 2,073,600 coefficients
            if (out_cnt == 2073600) begin
                $display("Simulation Complete: All Full HD coefficients calculated.");
                $stop;
            end
        end
    end

    // Stimulus process
    initial begin
        clk = 0;
        rst_n = 0;
        img_pixel = 0;
        valid_in = 0;

        // Reset sequence
        #25 rst_n = 1;
        
        // Sync to negedge
        @(negedge clk);
        
        $display("Sending 1920x1080 pixels...");
        valid_in = 1;
        for (i = 0; i < 1920*1080; i = i + 1) begin
            // Sending random pixel values for the dummy image
            img_pixel = $random;
            @(negedge clk);
        end
        valid_in = 0;
        $display("Done sending. Waiting for calculation (if pipelined appropriately)...");

        // Allow some time for processing to finish if needed
        #1000000;
        $display("Timeout or wait period finished.");
        $stop;
    end

endmodule
