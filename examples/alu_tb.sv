// Testbench para ALU
`timescale 1ns/1ps

module alu_tb;

    logic [7:0] a, b, result;
    logic [2:0] op;
    logic zero, carry;

    alu #(.WIDTH(8)) dut (.*);

    // Dump
    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, alu_tb);
    end

    // Nombres de operaciones
    function string op_name(input [2:0] o);
        case (o)
            3'b000: return "ADD";
            3'b001: return "SUB";
            3'b010: return "AND";
            3'b011: return "OR";
            3'b100: return "XOR";
            3'b101: return "NOT";
            3'b110: return "SHL";
            3'b111: return "SHR";
        endcase
    endfunction

    initial begin
        $display("=== Test ALU 8-bit ===");
        $display("OP   | A    | B    | Result | Zero | Carry");
        $display("-----|------|------|--------|------|------");

        // ADD
        a = 8'd10; b = 8'd5; op = 3'b000;
        #10 $display("%s | %4d | %4d | %6d | %4b | %5b", op_name(op), a, b, result, zero, carry);

        // ADD con overflow
        a = 8'd200; b = 8'd100; op = 3'b000;
        #10 $display("%s | %4d | %4d | %6d | %4b | %5b", op_name(op), a, b, result, zero, carry);

        // SUB
        a = 8'd10; b = 8'd5; op = 3'b001;
        #10 $display("%s | %4d | %4d | %6d | %4b | %5b", op_name(op), a, b, result, zero, carry);

        // SUB con resultado cero
        a = 8'd42; b = 8'd42; op = 3'b001;
        #10 $display("%s | %4d | %4d | %6d | %4b | %5b", op_name(op), a, b, result, zero, carry);

        // AND
        a = 8'b11110000; b = 8'b10101010; op = 3'b010;
        #10 $display("%s | 0x%02h | 0x%02h | 0x%04h | %4b | %5b", op_name(op), a, b, result, zero, carry);

        // OR
        a = 8'b11110000; b = 8'b00001111; op = 3'b011;
        #10 $display("%s |  0x%02h | 0x%02h | 0x%04h | %4b | %5b", op_name(op), a, b, result, zero, carry);

        // XOR
        a = 8'b11111111; b = 8'b10101010; op = 3'b100;
        #10 $display("%s | 0x%02h | 0x%02h | 0x%04h | %4b | %5b", op_name(op), a, b, result, zero, carry);

        // Shifts
        a = 8'b00000001; op = 3'b110;
        #10 $display("%s | 0x%02h |  --  | 0x%04h | %4b | %5b", op_name(op), a, result, zero, carry);

        a = 8'b10000000; op = 3'b111;
        #10 $display("%s | 0x%02h |  --  | 0x%04h | %4b | %5b", op_name(op), a, result, zero, carry);

        $display("\n=== Test completado ===");
        $finish;
    end

endmodule
