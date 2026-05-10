module rle_enc (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        valid_i,      // Vine de la valid_o al Zig-Zag
    input  wire [11:0] data_i,       // Vine de la data_o al Zig-Zag
    output reg [3:0]   zero_run,     // Numărul de zerouri (max 15 conform JPEG)
    output reg [11:0]  coeff_val,    // Valoarea coeficientului ne-nul
    output reg         valid_o       // Semnal că avem o pereche gata pentru Huffman
);

    reg [3:0] zero_count;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            zero_count <= 0;
            valid_o <= 0;
        end else if (valid_i) begin
            if (data_i == 0 && zero_count < 15) begin
                // Dacă e zero, doar numărăm
                zero_count <= zero_count + 1;
                valid_o <= 0;
            end else begin
                // Dacă e diferit de zero (sau am ajuns la 15 zerouri)
                zero_run <= zero_count;
                coeff_val <= data_i;
                valid_o <= 1;
                zero_count <= 0; // Resetăm contorul pentru următoarea serie
            end
        end else begin
            valid_o <= 0;
        end
    end
endmodule
