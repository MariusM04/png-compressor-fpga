module compression_top (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        start_i,      // Semnal de la George (DCT gata)
    input  wire [11:0] ram_data_i,   // Datele brute din RAM-ul DCT
    output wire [5:0]  ram_addr_o,   // Adresa trimisă către RAM-ul DCT
    output wire [7:0]  uart_data_o,  // Datele finale pentru Marius
    output wire        uart_valid_o  // Semnal pentru Marius: "Avem un byte!"
);

    // Fire de legătură între Scanner și RLE
    wire [11:0] w_zigzag_data;
    wire        w_zigzag_valid;

    // Fire de legătură între RLE și Huffman
    wire [3:0]  w_rle_run;
    wire [11:0] w_rle_val;
    wire        w_rle_valid;

    // 1. Instanțiem Scanner-ul (Zig-Zag)
    zigzag_scanner scanner_inst (
        .clk(clk),
        .rst_n(rst_n),
        .start_i(start_i),
        .data_i(ram_data_i),
        .rd_addr_o(ram_addr_o),
        .data_o(w_zigzag_data),
        .valid_o(w_zigzag_valid),
        .done_o()
    );

    // 2. Instanțiem RLE Encoder
    rle_enc rle_inst (
        .clk(clk),
        .rst_n(rst_n),
        .valid_i(w_zigzag_valid),
        .data_i(w_zigzag_data),
        .zero_run(w_rle_run),
        .coeff_val(w_rle_val),
        .valid_o(w_rle_valid)
    );


    huffman_encoder huff_inst (
        .clk(clk),
        .rst_n(rst_n),
        .run_i(w_rle_run),       // De la RLE[cite: 15]
        .val_i(w_rle_val),       // De la RLE[cite: 15]
        .valid_i(w_rle_valid),   // De la RLE[cite: 15]
        .data_o(uart_data_o),    // Către Marius[cite: 6, 13]
        .valid_o(uart_valid_o)   // Către Marius[cite: 6, 13]
    );

endmodule
