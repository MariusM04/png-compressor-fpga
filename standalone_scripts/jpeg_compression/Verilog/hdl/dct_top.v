`timescale 1ns / 1ps

module dct_top (
    input wire aclk,
    input wire aresetn,

    // AXI4-Stream Slave Interface (Input 4 pixels from DMA)
    input wire [31:0] s_axis_tdata,
    input wire s_axis_tvalid,
    input wire s_axis_tlast,
    output wire s_axis_tready,

    // AXI4-Stream Master Interface (Output 2 coefficients to DMA)
    output wire [31:0] m_axis_tdata,
    output reg m_axis_tvalid,
    output reg m_axis_tlast,
    input wire m_axis_tready
);

    reg [7:0] pixel_ram [0:63];
    reg [5:0] write_addr;

    localparam STATE_IDLE = 2'd0;
    localparam STATE_LOAD = 2'd1;
    localparam STATE_CALC = 2'd2;

    reg [1:0] state;
    reg start_dct;

    wire [5:0] pixel_idx;
    wire signed [7:0] pixel_center;
    wire [11:0] dct_pixel;
    wire valid_out;

    assign pixel_center = {~pixel_ram[pixel_idx][7], pixel_ram[pixel_idx][6:0]};

    reg [5:0] coeff_cnt;
    
    // Output packing registers
    reg [15:0] coeff_hold;
    reg hold_full;
    reg [31:0] m_axis_tdata_reg;

    assign s_axis_tready = (state == STATE_IDLE) || (state == STATE_LOAD);
    assign m_axis_tdata  = m_axis_tdata_reg;

    always @(posedge aclk) begin
        if (!aresetn) begin
            state <= STATE_IDLE;
            write_addr <= 0;
            start_dct <= 0;
            coeff_cnt <= 0;
            m_axis_tlast <= 0;
            m_axis_tvalid <= 0;
            hold_full <= 0;
        end else begin
            start_dct <= 0;
            m_axis_tlast <= 0;
            
            // Clear valid flag after downstream DMA acknowledgment
            if (m_axis_tvalid && m_axis_tready) begin
                m_axis_tvalid <= 0;
            end

            case (state)
                STATE_IDLE: begin
                    write_addr <= 0;
                    coeff_cnt <= 0;
                    hold_full <= 0;
                    if (s_axis_tvalid && s_axis_tready) begin
                        pixel_ram[0] <= s_axis_tdata[7:0];
                        pixel_ram[1] <= s_axis_tdata[15:8];
                        pixel_ram[2] <= s_axis_tdata[23:16];
                        pixel_ram[3] <= s_axis_tdata[31:24];
                        write_addr <= 4;
                        state <= STATE_LOAD;
                    end
                end

                STATE_LOAD: begin
                    if (s_axis_tvalid && s_axis_tready) begin
                        pixel_ram[write_addr]   <= s_axis_tdata[7:0];
                        pixel_ram[write_addr+1] <= s_axis_tdata[15:8];
                        pixel_ram[write_addr+2] <= s_axis_tdata[23:16];
                        pixel_ram[write_addr+3] <= s_axis_tdata[31:24];
                        
                        if (write_addr == 60) begin
                            state <= STATE_CALC;
                            start_dct <= 1;
                        end else begin
                            write_addr <= write_addr + 4;
                        end
                    end
                end

                STATE_CALC: begin
                    if (valid_out) begin
                        coeff_cnt <= coeff_cnt + 1;
                        
                        if (!hold_full) begin
                            // Store first coefficient
                            coeff_hold <= {{4{dct_pixel[11]}}, dct_pixel};
                            hold_full <= 1;
                        end else begin
                            // Pack second coefficient and transmit 32-bit word
                            m_axis_tdata_reg <= {{{4{dct_pixel[11]}}, dct_pixel}, coeff_hold};
                            m_axis_tvalid <= 1;
                            hold_full <= 0;
                            
                            if (coeff_cnt == 63) begin 
                                m_axis_tlast <= 1;
                                state <= STATE_IDLE;
                            end
                        end
                    end
                end
            endcase
        end
    end

    dct_processor u_processor (
        .clk_i          (aclk),
        .rst_ni         (aresetn),
        .pixel_center_i (pixel_center),
        .pixel_idx_o    (pixel_idx),
        .DCT_pixel_o    (dct_pixel),
        .start_i        (start_dct),
        .valid_o        (valid_out)
    );

endmodule