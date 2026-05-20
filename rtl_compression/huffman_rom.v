module huffman_rom (
    input  wire [3:0] run,          // De la RLE: câte zerouri[cite: 11]
    input  wire [3:0] size,         // De la RLE: mărimea în biți a numărului[cite: 11]
    output reg [15:0] huff_code,    // Codul binar din standardul JPEG
    output reg [4:0]  huff_len      // Câți biți are codul (lungime variabilă)
);

    // Combinăm run și size într-o singură adresă pentru case
    wire [7:0] symbol = {run, size};

    always @(*) begin
        case (symbol)
            // Format: {run, size}
            8'h00: begin huff_code = 16'b1010;    huff_len = 5'd4;  end // EOB (End of Block)
            8'h01: begin huff_code = 16'b00;      huff_len = 5'd2;  end // 0 zerouri, mărime 1
            8'h02: begin huff_code = 16'b01;      huff_len = 5'd2;  end // 0 zerouri, mărime 2
            8'h11: begin huff_code = 16'b1100;    huff_len = 5'd4;  end // 1 zero, mărime 1[cite: 2]
            8'hF0: begin huff_code = 16'b111111111011; huff_len = 5'd11; end // ZRL (16 zerouri)[cite: 2]
            
            
            default: begin huff_code = 16'h0000; huff_len = 5'd0;   end
        endcase
    end
endmodule
