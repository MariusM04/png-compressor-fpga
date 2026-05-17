module dct_processor #(
// ==============================================================================
// State Machine Parameters
// ==============================================================================
    parameter S_IDLE = 2'b00,
    parameter S_CALC = 2'b01,
    parameter S_DONE = 2'b10
)(
// ==============================================================================
// Port Declarations
// ==============================================================================
    input               clk_i,
    input               rst_ni,
    
    // Pixel Data Interface
    input  signed [7:0] pixel_center_i,
    output        [5:0] pixel_idx_o,
    
    // Output DCT Data Interface
    output       [11:0] DCT_pixel_o,
    output              valid_o,
    
    // Control Interface
    input               start_i
);

// ==============================================================================
// Internal Signals & Registers
// ==============================================================================
reg [1:0]           state;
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

// ==============================================================================
// Combinational Logic
// ==============================================================================
wire signed [33:0]  current_product   = $signed(pixel_center_i) * $signed(cos_val_1) * $signed(cos_val_2);
wire signed [33:0]  next_accumulation = (pixel_idx == 0) ? current_product : (Accumulation + current_product);

assign pixel_idx_o = pixel_idx;

// ==============================================================================
// Module Instantiations
// ==============================================================================
// 1. Horizontal ROM
dct_rom u_rom_h (
    .addr_i({u_cnt, x}),
    .cos_data_o(cos_val_1)
);

// 2. Vertical ROM
dct_rom u_rom_v (
    .addr_i({v_cnt, y}),
    .cos_data_o(cos_val_2)
);

// ==============================================================================
// Sequential Logic
// ==============================================================================
always @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
        state           <= S_IDLE;
        pixel_idx       <= 0;
        u_cnt           <= 0;
        v_cnt           <= 0;
        Accumulation    <= 0;
        result_reg      <= 0;
        valid_out_reg   <= 0;
    end else begin
        
        // Default assignment to prevent latching
        valid_out_reg <= 1'b0;

        case (state)
            S_IDLE: begin
                if (start_i == 1)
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
                u_cnt           <= 0;
                v_cnt           <= 0;
                pixel_idx       <= 0;
                Accumulation    <= 0;
            end
        endcase
    end
end

// ==============================================================================
// Output Assignments
// ==============================================================================
assign valid_o     = valid_out_reg;
assign DCT_pixel_o = result_reg;

endmodule