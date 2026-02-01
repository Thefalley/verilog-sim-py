// ==============================================
// PLANTILLA: Modulo combinacional
// ==============================================
/*
module mi_modulo_comb (
    input  logic [7:0] a,
    input  logic [7:0] b,
    output logic [7:0] result
);

    always_comb begin
        result = a + b;
    end

endmodule
*/

// ==============================================
// PLANTILLA: Modulo secuencial (con clock)
// ==============================================
/*
module mi_modulo_seq (
    input  logic       clk,
    input  logic       rst_n,    // Reset asincrono activo bajo
    input  logic [7:0] din,
    output logic [7:0] dout
);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            dout <= '0;
        else
            dout <= din;
    end

endmodule
*/

// ==============================================
// PLANTILLA: Testbench
// ==============================================
/*
`timescale 1ns/1ps

module mi_modulo_tb;

    // Senales
    logic clk, rst_n;
    logic [7:0] din, dout;

    // DUT (Design Under Test)
    mi_modulo_seq dut (.*);

    // Clock 100MHz (periodo 10ns)
    initial clk = 0;
    always #5 clk = ~clk;

    // Dump para GTKWave
    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, mi_modulo_tb);
    end

    // Secuencia de test
    initial begin
        $display("=== Inicio Test ===");

        // Reset
        rst_n = 0;
        din = 0;
        repeat(3) @(posedge clk);
        rst_n = 1;

        // Tu test aqui...
        din = 8'h42;
        repeat(5) @(posedge clk);

        $display("dout = %0d", dout);
        $display("=== Fin Test ===");
        $finish;
    end

endmodule
*/

// Descomenta la seccion que necesites y renombra el archivo
