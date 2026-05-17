`timescale 1ns / 1ps

module tb_full_hd;

    // We scale down the simulated image to 64x64 for much faster simulation
    parameter TEST_WIDTH = 64;
    parameter TEST_HEIGHT = 64;
    parameter TOTAL_PIXELS = TEST_WIDTH * TEST_HEIGHT;
    parameter TOTAL_COEFFS = TOTAL_PIXELS;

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
    
    // Override the default Full HD size to the scaled down size
    defparam uut.u_cropper.IMG_WIDTH = TEST_WIDTH;
    defparam uut.u_cropper.IMG_HEIGHT = TEST_HEIGHT;

    // Instantiate Checker
    checker_full_hd #(
        .TOTAL_COEFFS(TOTAL_COEFFS),
        .REPORT_INTERVAL(512) // Report every 8 blocks
    ) checker_inst (
        .clk(clk),
        .rst_n(rst_n),
        .valid_out(valid_out),
        .dct_pixel(dct_pixel)
    );

    // 100MHz clock
    always #5 clk = ~clk;

    // File descriptors for dumping data
    integer fd_in;
    integer fd_out;

    initial begin
        fd_in = $fopen("input_pixels.txt", "w");
        fd_out = $fopen("output_coeffs.txt", "w");
    end

    // Capture outputs
    initial out_cnt = 0;
    always @(posedge clk) begin
        if (valid_out) begin
            $fdisplay(fd_out, "%d", $signed(dct_pixel));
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
        
        $display("Sending %0dx%0d pixels...", TEST_WIDTH, TEST_HEIGHT);
        valid_in = 1;
        for (i = 0; i < TOTAL_PIXELS; i = i + 1) begin
            // Sending random pixel values for the dummy image
            img_pixel = $random;
            $fdisplay(fd_in, "%d", img_pixel);
            @(negedge clk);
        end
        valid_in = 0;
        $fclose(fd_in);
        $display("Done sending. Waiting for calculation (if pipelined appropriately)...");

        // Allow some time for processing to finish if needed
        // (TEST_WIDTH/8) * (TEST_HEIGHT/8) blocks * ~4100 cycles per block
        // Added extra safety margin
        #6000000;
        $fclose(fd_out);
        $display("Timeout or wait period finished.");
        $stop;
    end

endmodule
