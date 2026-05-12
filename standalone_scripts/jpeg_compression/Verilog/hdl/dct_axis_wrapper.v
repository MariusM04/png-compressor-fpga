module dct_axis_wrapper (
    input wire aclk,
    input wire aresetn,

    // AXI4-Stream Slave Interface (Input pixels)
    input wire [7:0] s_axis_tdata,
    input wire s_axis_tvalid,
    input wire s_axis_tlast,
    output wire s_axis_tready,

    // AXI4-Stream Master Interface (Output coefficients)
    output wire [15:0] m_axis_tdata,
    output wire m_axis_tvalid,
    output wire m_axis_tlast,
    input wire m_axis_tready
);

    // Block RAM to hold 64 pixels of a block
    reg [7:0] pixel_ram [0:63];
    reg [5:0] write_addr;
    
    // State machine states
    localparam STATE_IDLE = 2'd0;
    localparam STATE_LOAD = 2'd1;
    localparam STATE_CALC = 2'd2;
    localparam STATE_DRAIN = 2'd3;

    reg [1:0] state, next_state;
    reg start_dct;

    // Interface to dct_processor
    wire [5:0] pixel_idx;
    wire signed [7:0] pixel_center = pixel_ram[pixel_idx];
    wire [11:0] dct_pixel;
    wire valid_out;

    // Output buffering (optional but good for TREADY)
    // Since dct_processor outputs 1 coefficient every 64 cycles,
    // we can output it directly if m_axis_tready is high.
    // If not, we could stall, but dct_processor doesn't have a stall input.
    // Assuming DMA is always ready or we just use a small FIFO. 
    // For simplicity, we assume AXI stream receiver (DMA) is fast enough (1 coefficient per 64 clocks).
    
    reg [5:0] coeff_cnt; // up to 64
    reg out_last;

    assign s_axis_tready = (state == STATE_IDLE) || (state == STATE_LOAD);
    assign m_axis_tvalid = valid_out;
    // Sign extend 12-bit DCT to 16-bit
    assign m_axis_tdata = {{4{dct_pixel[11]}}, dct_pixel};
    assign m_axis_tlast = out_last;

    always @(posedge aclk) begin
        if (!aresetn) begin
            state <= STATE_IDLE;
            write_addr <= 0;
            start_dct <= 0;
            coeff_cnt <= 0;
            out_last <= 0;
        end else begin
            start_dct <= 0;
            out_last <= 0;

            case (state)
                STATE_IDLE: begin
                    write_addr <= 0;
                    coeff_cnt <= 0;
                    if (s_axis_tvalid && s_axis_tready) begin
                        pixel_ram[write_addr] <= s_axis_tdata;
                        write_addr <= write_addr + 1;
                        state <= STATE_LOAD;
                    end
                end

                STATE_LOAD: begin
                    if (s_axis_tvalid && s_axis_tready) begin
                        pixel_ram[write_addr] <= s_axis_tdata;
                        if (write_addr == 63) begin
                            state <= STATE_CALC;
                            start_dct <= 1;
                        end else begin
                            write_addr <= write_addr + 1;
                        end
                    end
                end

                STATE_CALC: begin
                    if (valid_out) begin
                        coeff_cnt <= coeff_cnt + 1;
                        if (coeff_cnt == 63) begin // This is the 64th
                            out_last <= 1;
                            state <= STATE_IDLE;
                        end
                    end
                end
            endcase
        end
    end

    // Instantiate DCT Processor
    dct_processor u_processor (
        .clk_i(aclk),
        .rst_ni(aresetn),
        .pixel_center_i(pixel_center),
        .pixel_idx_o(pixel_idx),
        .DCT_pixel_o(dct_pixel),
        .valid_o(valid_out),
        .start_i(start_dct)
    );

endmodule
