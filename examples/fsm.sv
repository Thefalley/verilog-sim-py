// FSM: Detector de secuencia "101"
// Detecta cuando la entrada tiene el patron 1-0-1
module fsm (
    input  logic clk,
    input  logic rst_n,
    input  logic din,       // Bit de entrada
    output logic detected   // Pulso cuando detecta "101"
);

    // Estados (one-hot recomendado para FPGAs)
    typedef enum logic [2:0] {
        IDLE  = 3'b001,   // Esperando primer 1
        GOT_1 = 3'b010,   // Recibido "1"
        GOT_10 = 3'b100   // Recibido "10", esperando ultimo 1
    } state_t;

    state_t state, next_state;

    // Registro de estado
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            state <= IDLE;
        else
            state <= next_state;
    end

    // Logica de siguiente estado y salida
    always_comb begin
        next_state = state;
        detected = 1'b0;

        case (state)
            IDLE: begin
                if (din)
                    next_state = GOT_1;
            end

            GOT_1: begin
                if (!din)
                    next_state = GOT_10;
                // Si din=1, quedarse en GOT_1
            end

            GOT_10: begin
                if (din) begin
                    detected = 1'b1;    // Detectado "101"!
                    next_state = GOT_1; // El ultimo 1 puede ser inicio de nuevo patron
                end else begin
                    next_state = IDLE;
                end
            end

            default: next_state = IDLE;
        endcase
    end

endmodule
