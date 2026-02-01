// Testbench para counter
`timescale 1ns/1ps

module counter_tb;

    // Senales
    logic clk;
    logic rst_n;
    logic enable;
    logic [7:0] count;

    // Instancia del DUT
    counter #(.WIDTH(8)) dut (
        .clk(clk),
        .rst_n(rst_n),
        .enable(enable),
        .count(count)
    );

    // Generador de clock (100MHz)
    initial clk = 0;
    always #5 clk = ~clk;

    // ============================================
    // IMPORTANTE: Estas lineas generan el archivo VCD
    // ============================================
    initial begin
        $dumpfile("waveform.vcd");  // Nombre del archivo de salida
        $dumpvars(0, counter_tb);   // Guarda todas las senales del testbench
    end

    // Secuencia de test
    initial begin
        $display("=== Iniciando simulacion ===");

        // Reset inicial
        rst_n = 0;
        enable = 0;
        repeat(3) @(posedge clk);

        // Salir de reset
        rst_n = 1;
        $display("t=%0t: Reset liberado", $time);
        repeat(2) @(posedge clk);

        // Habilitar contador
        enable = 1;
        $display("t=%0t: Contador habilitado", $time);
        repeat(20) @(posedge clk);

        // Deshabilitar
        enable = 0;
        $display("t=%0t: Contador deshabilitado, count=%0d", $time, count);
        repeat(5) @(posedge clk);

        // Habilitar de nuevo
        enable = 1;
        repeat(10) @(posedge clk);

        // Fin
        $display("t=%0t: Fin de simulacion, count=%0d", $time, count);
        $display("=== Simulacion completada ===");
        $finish;
    end

endmodule
