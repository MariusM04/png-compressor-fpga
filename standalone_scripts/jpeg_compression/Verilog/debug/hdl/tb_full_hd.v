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

    // Instantiate Checker
    checker_full_hd checker_inst (
        .clk(clk),
        .rst_n(rst_n),
        .valid_out(valid_out),
        .dct_pixel(dct_pixel)
    );

    // 100MHz clock
    always #5 clk = ~clk;

    // Capture outputs
    initial out_cnt = 0;
    always @(posedge clk) begin
        // Removed checking logic - delegated to checker_full_hd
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
        // 32400 blocks * ~4100 cycles per block = 132,840,000 cycles
        // At 10ns per cycle, that's about 1,328,400,000 ns delay
        #1500000000;
        $display("Timeout or wait period finished.");
        $stop;
    end

endmodule
