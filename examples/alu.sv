// ALU simple de 8 bits
module alu #(
    parameter WIDTH = 8
)(
    input  logic [WIDTH-1:0] a,
    input  logic [WIDTH-1:0] b,
    input  logic [2:0]       op,      // Operacion
    output logic [WIDTH-1:0] result,
    output logic             zero,    // Result == 0
    output logic             carry    // Carry/Borrow
);

    logic [WIDTH:0] tmp;  // Un bit extra para carry

    always_comb begin
        carry = 0;
        case (op)
            3'b000: tmp = a + b;           // ADD
            3'b001: tmp = a - b;           // SUB
            3'b010: tmp = {1'b0, a & b};   // AND
            3'b011: tmp = {1'b0, a | b};   // OR
            3'b100: tmp = {1'b0, a ^ b};   // XOR
            3'b101: tmp = {1'b0, ~a};      // NOT A
            3'b110: tmp = {a, 1'b0};       // Shift left (a << 1)
            3'b111: tmp = {a[0], 1'b0, a[WIDTH-1:1]}; // Shift right
            default: tmp = '0;
        endcase

        result = tmp[WIDTH-1:0];
        carry = tmp[WIDTH];
        zero = (result == '0);
    end

endmodule
