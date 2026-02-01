// Registro de desplazamiento de 8 bits
// Serial-in, Parallel-out (SIPO)
module shift_reg #(
    parameter WIDTH = 8
)(
    input  logic             clk,
    input  logic             rst_n,
    input  logic             enable,    // Habilitar desplazamiento
    input  logic             din,       // Entrada serial
    output logic [WIDTH-1:0] dout,      // Salida paralela
    output logic             dout_serial // Bit que sale (MSB)
);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            dout <= '0;
        end else if (enable) begin
            // Desplazar a la izquierda, nuevo bit entra por LSB
            dout <= {dout[WIDTH-2:0], din};
        end
    end

    assign dout_serial = dout[WIDTH-1];

endmodule
