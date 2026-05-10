module zigzag_scanner (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        start_i,      // Semnalul de la DCT (George) că datele sunt gata
    input  wire [11:0] data_i,       // Datele care vin din RAM-ul DCT[cite: 6]
    output reg [5:0]   rd_addr_o,    // ADRESA ADĂUGATĂ: Trimisă către RAM-ul DCT pentru citire
    output reg [11:0]  data_o,       // Datele reordonate trimise către RLE[cite: 11]
    output reg         valid_o,      // Semnal că data_o este validă
    output reg         done_o        // Semnal că am terminat tot blocul de 64 de coeficienți
);

    reg [5:0] index;
    reg       running;

    // Tabelul de mapare Zig-Zag (Indicii standard JPEG)[cite: 2]
    always @(*) begin
        case (index)
            6'd0:  rd_addr_o = 6'd0;  6'd1:  rd_addr_o = 6'd1;  6'd2:  rd_addr_o = 6'd8;  6'd3:  rd_addr_o = 6'd16;
            6'd4:  rd_addr_o = 6'd9;  6'd5:  rd_addr_o = 6'd2;  6'd6:  rd_addr_o = 6'd3;  6'd7:  rd_addr_o = 6'd10;
            6'd8:  rd_addr_o = 6'd17; 6'd9:  rd_addr_o = 6'd24; 6'd10: rd_addr_o = 6'd32; 6'd11: rd_addr_o = 6'd25;
            6'd12: rd_addr_o = 6'd18; 6'd13: rd_addr_o = 6'd11; 6'd14: rd_addr_o = 6'd4;  6'd15: rd_addr_o = 6'd5;
            6'd16: rd_addr_o = 6'd12; 6'd17: rd_addr_o = 6'd19; 6'd18: rd_addr_o = 6'd26; 6'd19: rd_addr_o = 6'd33;
            6'd20: rd_addr_o = 6'd40; 6'd21: rd_addr_o = 6'd48; 6'd22: rd_addr_o = 6'd41; 6'd23: rd_addr_o = 6'd34;
            6'd24: rd_addr_o = 6'd27; 6'd25: rd_addr_o = 6'd20; 6'd26: rd_addr_o = 6'd13; 6'd27: rd_addr_o = 6'd6;
            6'd28: rd_addr_o = 6'd7;  6'd29: rd_addr_o = 6'd14; 6'd30: rd_addr_o = 6'd21; 6'd31: rd_addr_o = 6'd28;
            6'd32: rd_addr_o = 6'd35; 6'd33: rd_addr_o = 6'd42; 6'd34: rd_addr_o = 6'd49; 6'd35: rd_addr_o = 6'd56;
            6'd36: rd_addr_o = 6'd57; 6'd37: rd_addr_o = 6'd50; 6'd38: rd_addr_o = 6'd43; 6'd39: rd_addr_o = 6'd36;
            6'd40: rd_addr_o = 6'd29; 6'd41: rd_addr_o = 6'd22; 6'd42: rd_addr_o = 6'd15; 6'd43: rd_addr_o = 6'd23;
            6'd44: rd_addr_o = 6'd30; 6'd45: rd_addr_o = 6'd37; 6'd46: rd_addr_o = 6'd44; 6'd47: rd_addr_o = 6'd51;
            6'd48: rd_addr_o = 6'd58; 6'd49: rd_addr_o = 6'd59; 6'd50: rd_addr_o = 6'd52; 6'd51: rd_addr_o = 6'd45;
            6'd52: rd_addr_o = 6'd38; 6'd53: rd_addr_o = 6'd31; 6'd54: rd_addr_o = 6'd39; 6'd55: rd_addr_o = 6'd46;
            6'd56: rd_addr_o = 6'd53; 6'd57: rd_addr_o = 6'd60; 6'd58: rd_addr_o = 6'd61; 6'd59: rd_addr_o = 6'd54;
            6'd60: rd_addr_o = 6'd47; 6'd61: rd_addr_o = 6'd55; 6'd62: rd_addr_o = 6'd62; 6'd63: rd_addr_o = 6'd63;
            default: rd_addr_o = 6'd0;
        endcase
    end

    // Logica de control pentru scanare liniară transformată în zig-zag
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            index   <= 0;
            running <= 0;
            valid_o <= 0;
            done_o  <= 0;
        end else if (start_i) begin
            index   <= 0;
            running <= 1;
            done_o  <= 0;
            valid_o <= 0;
        end else if (running) begin
            data_o  <= data_i; // Buffer pentru valoarea citită din RAM[cite: 16]
            valid_o <= 1;
            if (index == 6'd63) begin
                running <= 0;
                done_o  <= 1; // Am parcurs tot blocul de 8x8[cite: 2, 16]
            end else begin
                index <= index + 1;
            end
        end else begin
            valid_o <= 0;
            done_o  <= 0;
        end
    end
endmodule
