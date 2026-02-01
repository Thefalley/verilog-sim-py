// Testbench para FSM detector de secuencia
`timescale 1ns/1ps

module fsm_tb;

    logic clk, rst_n, din, detected;

    fsm dut (.*);

    // Clock
    initial clk = 0;
    always #5 clk = ~clk;

    // Dump
    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, fsm_tb);
    end

    // Task para enviar un bit
    task send_bit(input logic b);
        din = b;
        @(posedge clk);
        #1;  // Pequeno delay para ver resultado
        if (detected)
            $display("t=%0t: Secuencia 101 DETECTADA!", $time);
    endtask

    initial begin
        $display("=== Test FSM Detector 101 ===");

        // Reset
        rst_n = 0;
        din = 0;
        repeat(3) @(posedge clk);
        rst_n = 1;
        @(posedge clk);

        $display("\nSecuencia: 1 0 1 (deberia detectar)");
        send_bit(1);
        send_bit(0);
        send_bit(1);  // Detecta aqui

        $display("\nSecuencia: 0 0 1 0 1 (deberia detectar al final)");
        send_bit(0);
        send_bit(0);
        send_bit(1);
        send_bit(0);
        send_bit(1);  // Detecta

        $display("\nSecuencia: 1 1 0 1 (deberia detectar)");
        send_bit(1);
        send_bit(1);
        send_bit(0);
        send_bit(1);  // Detecta

        $display("\nSecuencia: 1 0 0 (no deberia detectar)");
        send_bit(1);
        send_bit(0);
        send_bit(0);  // No detecta

        $display("\nSecuencia: 1 0 1 0 1 (deberia detectar 2 veces)");
        send_bit(1);
        send_bit(0);
        send_bit(1);  // Detecta
        send_bit(0);
        send_bit(1);  // Detecta otra vez (patron solapado)

        repeat(5) @(posedge clk);
        $display("\n=== Test completado ===");
        $finish;
    end

endmodule
