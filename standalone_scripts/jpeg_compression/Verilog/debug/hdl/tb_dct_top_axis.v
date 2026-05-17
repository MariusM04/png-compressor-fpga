`timescale 1ns / 1ps

module tb_dct_top_axis;

    reg clk;
    reg rst_n;
    
    // AXI Stream Slave
    reg [7:0] s_axis_tdata;
    reg s_axis_tvalid;
    reg s_axis_tlast;
    wire s_axis_tready;
    
    // AXI Stream Master
    wire [15:0] m_axis_tdata;
    wire m_axis_tvalid;
    wire m_axis_tlast;
    reg m_axis_tready;
    
    integer i;
    
    // Instantiate dct_top
    dct_top uut (
        .aclk(clk),
        .aresetn(rst_n),
        .s_axis_tdata(s_axis_tdata),
        .s_axis_tvalid(s_axis_tvalid),
        .s_axis_tlast(s_axis_tlast),
        .s_axis_tready(s_axis_tready),
        .m_axis_tdata(m_axis_tdata),
        .m_axis_tvalid(m_axis_tvalid),
        .m_axis_tlast(m_axis_tlast),
        .m_axis_tready(m_axis_tready)
    );
    
    always #5 clk = ~clk;
    
    always @(posedge clk) begin
        if (m_axis_tvalid && m_axis_tready) begin
            $display("DCT coeff output: %d", $signed(m_axis_tdata));
        end
    end
    
    initial begin
        clk = 0;
        rst_n = 0;
        s_axis_tdata = 0;
        s_axis_tvalid = 0;
        s_axis_tlast = 0;
        m_axis_tready = 1; // Always ready to receive
        
        #20 rst_n = 1;
        @(posedge clk);
        
        // Push 1 block of 64 pixels
        for (i = 0; i < 64; i = i + 1) begin
            @(posedge clk);
            while (!s_axis_tready) @(posedge clk);
            s_axis_tdata = $random;
            s_axis_tvalid = 1;
            s_axis_tlast = (i == 63) ? 1 : 0;
        end
        @(posedge clk);
        s_axis_tvalid = 0;
        s_axis_tlast = 0;
        
        // Wait for computation
        #45000;
        
        $display("Simulation Finished");
        $stop;
    end

endmodule