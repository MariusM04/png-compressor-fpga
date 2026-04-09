module counter #(
    parameter S_IDLE = 2'b00,
    parameter S_CALC = 2'b01,
    parameter S_DONE = 2'b10
)(
    input               clk_i,
    input               rst_ni,
    input   [7:0]       img_pixel_i,
    output  [11:0]      DCT_pixel_o,
    input               valid_i,
    output              valid_o
);

// Declaratii de registri
reg [1:0]           state;
reg [5:0]           pixel_count;
reg [5:0]           pixel_idx;
reg [2:0]           u_cnt;
reg [2:0]           v_cnt;
reg [11:0]          result_reg;
reg signed [33:0]   Accumulation;

// Declaratii wire interne
wire signed [7:0]   pixel_center;
wire signed [9:0]   cos_val_1;
wire signed [9:0]   cos_val_2;

wire [2:0] x = pixel_idx[5:3];
wire [2:0] y = pixel_idx[2:0];

// 1. Instantiere RAM
dct_ram u_buffer_ram (
    .clk_i(clk_i),
    .we_i(valid_i),
    .wr_addr_i(pixel_count),
    .data_i(img_pixel_i),
    .rd_addr_i(pixel_idx),
    .data_o(pixel_center)
);

// ROM 1 Horizontal
dct_rom u_rom_h (
    .addr_i({u_cnt, x}),
    .cos_data_o(cos_val_1)
);

// ROM 2 Vertical
dct_rom u_rom_v (
    .addr_i({v_cnt, y}),
    .cos_data_o(cos_val_2)
);

always @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
        state           <= S_IDLE;
        pixel_count     <= 0;
        pixel_idx       <= 0;
        u_cnt           <= 0;
        v_cnt           <= 0;
        Accumulation    <= 0;
    end else begin
        
        // Write pixel in memory while in IDLE
        if (state == S_IDLE && valid_i) begin
            pixel_count <= pixel_count + 1;
        end

        case (state)
            S_IDLE: begin
                if (pixel_count == 63 && valid_i == 1)
                    state <= S_CALC;
            end
            
            S_CALC: begin
                pixel_idx <= pixel_idx + 1;

                if (pixel_idx == 63) begin
                    v_cnt <= v_cnt + 1;
                    
                    // Buffer salvare date finale in ultimul ciclu
                    result_reg <= Accumulation[29:18];
                    
                    if (v_cnt == 7) begin
                        u_cnt <= u_cnt + 1;
                        
                        if (u_cnt == 7) begin
                            state <= S_DONE;
                        end
                    end
                end
                
                Accumulation <= (pixel_idx == 0) ? (pixel_center * cos_val_1 * cos_val_2) : 
                                                (Accumulation + (pixel_center * cos_val_1 * cos_val_2));
            end

            S_DONE: begin
                state           <= S_IDLE;
                pixel_count     <= 0;
                u_cnt           <= 0;
                v_cnt           <= 0;
                pixel_idx       <= 0;
                Accumulation    <= 0;
            end
        endcase
    end
end

assign valid_o = (state == S_DONE);
assign DCT_pixel_o = result_reg;

endmodule