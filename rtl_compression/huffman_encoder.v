`timescale 1ns/1ps

module huffman_encoder (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [3:0]  run_i,      // De la RLE
    input  wire [11:0] val_i,      // De la RLE
    input  wire        valid_i,    // Semnal de date noi de la RLE
    output reg [7:0]   data_o,     // Către UART (Marius)
    output reg         valid_o     // Semnal validitate pentru UART
);

    reg [3:0] size;
    wire [15:0] h_code;
    wire [4:0]  h_len;
    
    // 1. Calculăm mărimea (Category) 
    // Am simplificat logica pentru a fi siguri că valoarea 2 este detectată corect
    always @(*) begin
        if      (val_i == 0)      size = 4'd0;
        else if (val_i < 2)       size = 4'd1;
        else if (val_i < 4)       size = 4'd2; // Aici intră valoarea 2 din simulare
        else if (val_i < 8)       size = 4'd3;
        else if (val_i < 16)      size = 4'd4;
        else if (val_i < 32)      size = 4'd5;
        else if (val_i < 64)      size = 4'd6;
        else                      size = 4'd7;
    end

    // 2. Instanțiem dicționarul (ROM-ul)
    huffman_rom rom_inst (
        .run(run_i),
        .size(size),
        .huff_code(h_code),
        .huff_len(h_len)
    );

    // 3. Logica de Bit-Packing
    reg [31:0] bit_buffer;
    reg [5:0]  bits_in_buffer;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            // RESET: Aici am adăugat data_o <= 0 ca să dispară liniile roșii XX
            bit_buffer     <= 0;
            bits_in_buffer <= 0;
            valid_o        <= 0;
            data_o         <= 8'h00; 
        end else if (valid_i) begin
            // Adăugăm codul Huffman și apoi biții de valoare
            bit_buffer <= (bit_buffer << h_len) | h_code;
            bit_buffer <= (bit_buffer << size)  | (val_i & ((1 << size) - 1));
            
            bits_in_buffer <= bits_in_buffer + h_len + size;
            valid_o <= 0;
        end else if (bits_in_buffer >= 8) begin
            // Când avem minim 8 biți, trimitem un byte către Marius
            data_o <= bit_buffer[bits_in_buffer-1 -: 8]; 
            bits_in_buffer <= bits_in_buffer - 8;
            valid_o <= 1;
        end else begin
            valid_o <= 0;
        end
    end
    
endmodule
