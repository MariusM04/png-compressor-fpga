module dct_rom (
    input  wire [5:0]        addr_i,
    output reg  signed [9:0] cos_data_o
);

    always @(*) begin
        case (addr_i)
            6'd0:  cos_data_o = 10'sd181;  // u=0, x=0
            6'd1:  cos_data_o = 10'sd181;  // u=0, x=1
            6'd2:  cos_data_o = 10'sd181;  // u=0, x=2
            6'd3:  cos_data_o = 10'sd181;  // u=0, x=3
            6'd4:  cos_data_o = 10'sd181;  // u=0, x=4
            6'd5:  cos_data_o = 10'sd181;  // u=0, x=5
            6'd6:  cos_data_o = 10'sd181;  // u=0, x=6
            6'd7:  cos_data_o = 10'sd181;  // u=0, x=7
            6'd8:  cos_data_o = 10'sd251;  // u=1, x=0
            6'd9:  cos_data_o = 10'sd213;  // u=1, x=1
            6'd10: cos_data_o = 10'sd142;  // u=1, x=2
            6'd11: cos_data_o = 10'sd50;   // u=1, x=3
            6'd12: cos_data_o = -10'sd50;  // u=1, x=4
            6'd13: cos_data_o = -10'sd142; // u=1, x=5
            6'd14: cos_data_o = -10'sd213; // u=1, x=6
            6'd15: cos_data_o = -10'sd251; // u=1, x=7
            6'd16: cos_data_o = 10'sd237;  // u=2, x=0
            6'd17: cos_data_o = 10'sd98;   // u=2, x=1
            6'd18: cos_data_o = -10'sd98;  // u=2, x=2
            6'd19: cos_data_o = -10'sd237; // u=2, x=3
            6'd20: cos_data_o = -10'sd237; // u=2, x=4
            6'd21: cos_data_o = -10'sd98;  // u=2, x=5
            6'd22: cos_data_o = 10'sd98;   // u=2, x=6
            6'd23: cos_data_o = 10'sd237;  // u=2, x=7
            6'd24: cos_data_o = 10'sd213;  // u=3, x=0
            6'd25: cos_data_o = -10'sd50;  // u=3, x=1
            6'd26: cos_data_o = -10'sd251; // u=3, x=2
            6'd27: cos_data_o = -10'sd142; // u=3, x=3
            6'd28: cos_data_o = 10'sd142;  // u=3, x=4
            6'd29: cos_data_o = 10'sd251;  // u=3, x=5
            6'd30: cos_data_o = 10'sd50;   // u=3, x=6
            6'd31: cos_data_o = -10'sd213; // u=3, x=7
            6'd32: cos_data_o = 10'sd181;  // u=4, x=0
            6'd33: cos_data_o = -10'sd181; // u=4, x=1
            6'd34: cos_data_o = -10'sd181; // u=4, x=2
            6'd35: cos_data_o = 10'sd181;  // u=4, x=3
            6'd36: cos_data_o = 10'sd181;  // u=4, x=4
            6'd37: cos_data_o = -10'sd181; // u=4, x=5
            6'd38: cos_data_o = -10'sd181; // u=4, x=6
            6'd39: cos_data_o = 10'sd181;  // u=4, x=7
            6'd40: cos_data_o = 10'sd142;  // u=5, x=0
            6'd41: cos_data_o = -10'sd251; // u=5, x=1
            6'd42: cos_data_o = 10'sd50;   // u=5, x=2
            6'd43: cos_data_o = 10'sd213;  // u=5, x=3
            6'd44: cos_data_o = -10'sd213; // u=5, x=4
            6'd45: cos_data_o = -10'sd50;  // u=5, x=5
            6'd46: cos_data_o = 10'sd251;  // u=5, x=6
            6'd47: cos_data_o = -10'sd142; // u=5, x=7
            6'd48: cos_data_o = 10'sd98;   // u=6, x=0
            6'd49: cos_data_o = -10'sd237; // u=6, x=1
            6'd50: cos_data_o = 10'sd237;  // u=6, x=2
            6'd51: cos_data_o = -10'sd98;  // u=6, x=3
            6'd52: cos_data_o = -10'sd98;  // u=6, x=4
            6'd53: cos_data_o = 10'sd237;  // u=6, x=5
            6'd54: cos_data_o = -10'sd237; // u=6, x=6
            6'd55: cos_data_o = 10'sd98;   // u=6, x=7
            6'd56: cos_data_o = 10'sd50;   // u=7, x=0
            6'd57: cos_data_o = -10'sd142; // u=7, x=1
            6'd58: cos_data_o = 10'sd213;  // u=7, x=2
            6'd59: cos_data_o = -10'sd251; // u=7, x=3
            6'd60: cos_data_o = 10'sd251;  // u=7, x=4
            6'd61: cos_data_o = -10'sd213; // u=7, x=5
            6'd62: cos_data_o = 10'sd142;  // u=7, x=6
            6'd63: cos_data_o = -10'sd50;  // u=7, x=7
            default: cos_data_o = 10'sd0;
        endcase
    end

endmodule