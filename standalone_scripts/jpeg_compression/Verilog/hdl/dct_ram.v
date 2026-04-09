module dct_ram (
    input  wire              clk_i,
    input  wire              we_i,       // ( valid_i         )
    input  wire [5:0]        wr_addr_i,  // ( pixel_count     )
    input  wire [7:0]        data_i,     // ( img_pixel_i     )
    input  wire [5:0]        rd_addr_i,  // ( pixel_idx       )
    output wire signed [7:0] data_o      // ( extracted pixel )
);

    reg [7:0] ram [0:63];

    always @(posedge clk_i) begin
        if (we_i) begin
            ram[wr_addr_i] <= data_i;
        end
    end

    assign data_o = {~ram[rd_addr_i][7], ram[rd_addr_i][6:0]};

endmodule