`timescale 1ns / 1ps

module tb_dct_ram;
    reg clk;
    reg we;
    reg [5:0] wr_addr;
    reg [7:0] data_in;
    reg [5:0] rd_addr;
    wire signed [7:0] data_out;

    dct_ram uut (
        .clk_i(clk),
        .we_i(we),
        .wr_addr_i(wr_addr),
        .data_i(data_in),
        .rd_addr_i(rd_addr),
        .data_o(data_out)
    );

    always #5 clk = ~clk;

    integer i;

    initial begin
        clk = 0;
        we = 0;
        wr_addr = 0;
        data_in = 0;
        rd_addr = 0;

        #15;
        
        // Faza de scriere sincronă
        we = 1;
        for (i = 0; i < 64; i = i + 1) begin
            wr_addr = i;
            data_in = i + 8'hA0; // Date de test generice
            #10;
        end
        we = 0;

        #20;

        // Faza de citire combinatorie
        for (i = 0; i < 64; i = i + 1) begin
            rd_addr = i;
            #10; 
        end

        #20 $stop;
    end
endmodule