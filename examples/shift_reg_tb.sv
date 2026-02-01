// Testbench para Registro de Desplazamiento
`timescale 1ns/1ps

module shift_reg_tb;

    logic clk, rst_n, enable, din, dout_serial;
    logic [7:0] dout;

    shift_reg #(.WIDTH(8)) dut (.*);

    // Clock
    initial clk = 0;
    always #5 clk = ~clk;

    // Dump
    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, shift_reg_tb);
    end

    // Task para insertar un byte bit a bit
    task send_byte(input [7:0] data);
        for (int i = 7; i >= 0; i--) begin
            din = data[i];
            enable = 1;
            @(posedge clk);
            #1;
            $display("  Bit %0d = %b -> dout = %08b (0x%02h)", i, din, dout, dout);
        end
        enable = 0;
    endtask

    initial begin
        $display("=== Test Shift Register 8-bit ===\n");

        // Reset
        rst_n = 0;
        enable = 0;
        din = 0;
        repeat(3) @(posedge clk);
        rst_n = 1;
        @(posedge clk);

        $display("Enviando 0xA5 (10100101) bit a bit:");
        send_byte(8'hA5);
        $display("Resultado final: 0x%02h (esperado: 0xA5)\n", dout);

        repeat(2) @(posedge clk);

        $display("Enviando 0x3C (00111100) bit a bit:");
        send_byte(8'h3C);
        $display("Resultado final: 0x%02h (esperado: 0x3C)\n", dout);

        // Probar enable = 0 (no debe cambiar)
        $display("Con enable=0, enviando bits (no debe cambiar):");
        enable = 0;
        din = 1;
        repeat(4) @(posedge clk);
        $display("dout = 0x%02h (debe seguir siendo 0x3C)\n", dout);

        repeat(3) @(posedge clk);
        $display("=== Test completado ===");
        $finish;
    end

endmodule
