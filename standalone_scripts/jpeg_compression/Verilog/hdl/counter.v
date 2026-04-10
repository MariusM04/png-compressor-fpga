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

// Register declarations
reg [1:0]           state;
reg [5:0]           pixel_count;
reg [5:0]           pixel_idx;
reg [2:0]           u_cnt;
reg [2:0]           v_cnt;
reg [11:0]          result_reg;
reg signed [33:0]   Accumulation;
reg                 valid_out_reg;

// Internal wires
wire signed [7:0]   pixel_center;
wire signed [9:0]   cos_val_1;
wire signed [9:0]   cos_val_2;

// Routing logic
wire [2:0] x = pixel_idx[5:3];
wire [2:0] y = pixel_idx[2:0];

// Combinatorial MAC calculation for accurate final cycle capture
wire signed [33:0]  current_product = $signed(pixel_center) * $signed(cos_val_1) * $signed(cos_val_2);
wire signed [33:0]  next_accumulation = (pixel_idx == 0) ? current_product : (Accumulation + current_product);

// 1. RAM Instantiation
dct_ram u_buffer_ram (
    .clk_i(clk_i),
    .we_i(valid_i),
    .wr_addr_i(pixel_count),
    .data_i(img_pixel_i),
    .rd_addr_i(pixel_idx),
    .data_o(pixel_center)
);

// 2. Horizontal ROM Instantiation
dct_rom u_rom_h (
    .addr_i({u_cnt, x}),
    .cos_data_o(cos_val_1)
);

// 3. Vertical ROM Instantiation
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
        result_reg      <= 0;
        valid_out_reg   <= 0;
    end else begin
        
        // Default assignment to prevent latching
        valid_out_reg <= 1'b0;

        // Write sequential pixels to RAM during IDLE state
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
                
                // Update accumulation synchronously
                Accumulation <= next_accumulation;

                if (pixel_idx == 63) begin
                    v_cnt <= v_cnt + 1;
                    
                    // Capture final complete sum including cycle 63 product
                    result_reg <= next_accumulation[29:18];
                    
                    // Assert valid flag for the generated coefficient
                    valid_out_reg <= 1'b1;
                    
                    if (v_cnt == 7) begin
                        u_cnt <= u_cnt + 1;
                        
                        if (u_cnt == 7) begin
                            state <= S_DONE;
                        end
                    end
                end
            end

            S_DONE: begin
                // Reset architecture for next 8x8 block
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

// Output routing
assign valid_o = valid_out_reg;
assign DCT_pixel_o = result_reg;

endmodule