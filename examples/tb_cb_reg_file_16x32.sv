// ///////////////////////////////////////////////////////
// Test del banco de 16 de registros de 32 bits
// ///////////////////////////////////////////////////////

program estimulos_cb_reg_file_16x32
       (input  bit         clk,
        output bit         nRst,
        output bit         we,
        output bit[3:0]    add_r,
        output bit[3:0]    add_w,
        output bit[31:0]   d_in,
        input  logic[31:0] d_out);

  default clocking reloj @(posedge clk); 
    output nRst, we;
    inout add_r, add_w, d_in;
    input  d_out;  
  endclocking 

  //Estimulos
  initial
  begin
    // inicializacion asincrona
    ##1 reloj.nRst <= 1;
    ##1 reloj.nRst <= 0;
    ##1 reloj.we <= 0;
        reloj.add_r <= 0; 
        reloj.add_w <= 0;
        reloj.d_in <= 0;
    ##1 reloj.nRst <= 1;

    // Preparamos el dato para la primera direccion
        reloj.d_in <= 32'h1111_1111; 

    // Repetimos estas acciones para cada una de las direcciones del banco
    for(int i = 0; i <= 15; i = i + 1) begin
      // Escribimos el dato en el registro apuntado
        reloj.we <= 1;
      ##1 reloj.we <= 0; 

      // Leemos los 16 registros del banco
      for (int j = 0; j < 15; j++)
        ##1 reloj.add_r <= reloj.add_r + 1; 

      // Actualizamos dato y nueva direccion de escritura, e inicializamos direccion de lectura 
      ##1 reloj.add_w <= reloj.add_w + 1;
          reloj.d_in <= reloj.d_in + 32'h1111_1111;
          reloj.add_r <= 0;
    end

    // Fin del test
    ##5 $stop;

  end
endprogram

module tb_cb_reg_file_16x32;

  // Definicion de unidad de tiempo y de precision para el simulador
  timeunit 1ns;
  timeprecision 10ps;

  // Variables para la interconexion entre el dut y el generador de estimulos
  bit         clk;	// Reloj
  bit         nRst;	// Reset asincrono activo a nivel bajo
  bit         we;	// Habilitacion de escritura activa nivel alto
  bit[3:0]    add_r;	// Direccion de lectura
  bit[3:0]    add_w;	// Direccion de escritura
  bit[31:0]   d_in;	// Dato a escribir
  logic[31:0] d_out;	// Dato leido

  // Constante para definir el periodo de reloj
  const integer t_clk = 20;

  // Bloque generador de reloj
  initial 
    forever
      #(t_clk/2) clk = ~clk;

  // Emplazamiento del DUT y PUT
//  reg_file_16x32 dut(.*);
  reg_file_16x32_subfields dut(.*);
  estimulos_cb_reg_file_16x32 put(.*);

endmodule