`timescale 1ns/1ps

module tb_counter();

    reg clk;
    reg rst_n;
    reg [7:0] pixel_in;
    reg valid_in;
    
    wire [11:0] dct_out;
    wire valid_out;

    counter uut (
        .clk_i(clk),
        .rst_ni(rst_n),
        .img_pixel_i(pixel_in),
        .DCT_pixel_o(dct_out),
        .valid_i(valid_in),
        .valid_o(valid_out)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst_n = 0;
        valid_in = 0;
        pixel_in = 8'h00;

        
        #15 rst_n = 1;

        // start sending first 4 pixels
        @(posedge clk); 
        valid_in = 1; pixel_in = 8'd147; 
        
        @(posedge clk); 
        valid_in = 1; pixel_in = 8'd146; 
        
        @(posedge clk); 
        valid_in = 1; pixel_in = 8'd148; 
        
        @(posedge clk); 
        valid_in = 1; pixel_in = 8'd136; 
        
        // stop data transfer
        @(posedge clk); 
        valid_in = 0; pixel_in = 8'hXX; 

        #50;
    end

endmodule