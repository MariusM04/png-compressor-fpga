`timescale 1ns/1ps

module uart_tb;

    // 1. Semnale pentru ceas și reset
    reg clk;
    reg rst_n;
    
    // 2. Semnale pentru modulul tău de compresie
    reg         start_i;
    reg  [11:0] ram_data_i;
    wire [5:0]  ram_addr_o;
    wire [7:0]  uart_data_o;
    wire        uart_valid_o;

    // 3. Instanțierea modulului tău principal (DUT - Device Under Test)
    // Aici conectăm direct codul tău
    compression_top dut (
        .clk(clk),
        .rst_n(rst_n),
        .start_i(start_i),
        .ram_data_i(ram_data_i),
        .ram_addr_o(ram_addr_o),
        .uart_data_o(uart_data_o),
        .uart_valid_o(uart_valid_o)
    );

    // 4. Generarea ceasului (100 MHz)
    initial clk = 0;
    always #5 clk = ~clk;

    // 5. Procedura de testare
    initial begin
        // Inițializări
        rst_n = 0;
        start_i = 0;
        ram_data_i = 0;

        // Resetăm sistemul
        #100;
        rst_n = 1;
        #50;

        // Pasul A: Pornim procesul de compresie
        $display("T = %0t | Pornire Scanare Zig-Zag...", $time);
        start_i = 1;
        #10;
        start_i = 0;

        // Pasul B: Simulăm că George (RAM-ul DCT) trimite date
        // Trimitem 64 de valori pentru a completa un bloc 8x8
        // Folosim valoarea '2' pentru că există în huffman_rom-ul tău
        repeat(64) begin
            @(posedge clk);
            ram_data_i = 12'd2; 
        end

        // Pasul C: Așteptăm să vedem dacă Huffman scoate ceva
        // Verificăm dacă uart_valid_o devine 1 (semnalul pentru Marius)
        $display("T = %0t | Asteptare generare coduri Huffman...", $time);
        
        #2000; // Așteptăm să proceseze datele prin pipeline

        if (uart_valid_o) 
            $display("SUCCES: S-a generat un byte comprimat: %h", uart_data_o);
        else
            $display("ATENTIE: Nu s-a detectat iesire valida pe UART.");

        $display("T = %0t | Test Incheiat.", $time);
        $stop;
    end

endmodule
