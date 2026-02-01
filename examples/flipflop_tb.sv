// Testbench para Flip-Flop D
`timescale 1ns/1ps

module flipflop_tb;

    logic clk, rst_n, d, q;

    flipflop dut (.*);  // Conexion automatica por nombre

    // Clock 100MHz
    initial clk = 0;
    always #5 clk = ~clk;

    // Dump para GTKWave
    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, flipflop_tb);
    end

    // Test
    initial begin
        $display("=== Test Flip-Flop D ===");

        // Reset
        rst_n = 0; d = 0;
        #20 rst_n = 1;

        // Probar transiciones
        #10 d = 1;  // D=1, esperar Q=1 en siguiente flanco
        #10 d = 0;  // D=0, esperar Q=0
        #10 d = 1;
        #10 d = 1;  // Mantener
        #10 d = 0;

        // Reset en medio
        #5 rst_n = 0;
        #10 rst_n = 1;

        #20 $display("Test completado");
        $finish;
    end

endmodule
