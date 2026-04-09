`timescale 1ns / 1ps

// Modul ROM minim necesar pentru compilarea testbench-ului. 
// Trebuie înlocuit cu implementarea finală ROM ce conține valorile cosinusului.
module dct_rom (
    input  wire [5:0]        addr_i,
    output reg  signed [9:0] cos_data_o
);
    always @(*) begin
        cos_data_o = 10'sd1; // Valoare neutră pentru simularea rutării și acumulării
    end
endmodule


module tb_counter;
    reg clk;
    reg rst_n;
    reg [7:0] img_pixel;
    reg valid_in;
    
    wire [11:0] dct_pixel;
    wire valid_out;

    counter uut (
        .clk_i(clk),
        .rst_ni(rst_n),
        .img_pixel_i(img_pixel),
        .DCT_pixel_o(dct_pixel),
        .valid_i(valid_in),
        .valid_o(valid_out)
    );

    always #5 clk = ~clk;

    integer i;

    initial begin
        clk = 0;
        rst_n = 0;
        img_pixel = 0;
        valid_in = 0;

        #25 rst_n = 1;
        #10;

        // Umplerea memoriei RAM pentru a declanșa S_CALC
        valid_in = 1;
        for (i = 0; i < 64; i = i + 1) begin
            img_pixel = i;
            #10;
        end
        valid_in = 0;

        // Așteptare execuție buclă hardware S_CALC (aprox. 4096 cicluri de ceas)
        wait(valid_out == 1'b1);
        
        #50 $stop;
    end
endmodule