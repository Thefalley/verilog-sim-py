// ///////////////////////////////////////////////////////////////
// Estimulos para el test del banco de 16 de registros de 32 bits
// - Con programa
// - Con clocking block
// - Aleatorizacion de estimulos
// - Con scoreboard para autoverificacion
// - Parametrizado
// ///////////////////////////////////////////////////////////////

program estimulos_cb_sb_reg_file_param 
  #(parameter shortint unsigned no_pruebas = 16,
    parameter shortint unsigned n_reg = 16,
    parameter shortint unsigned reg_width = 32)

 (output  bit          nRst,	// Reset asincrono activo a nivel bajo
  output  bit          we,	// Habilitacion de escritura activa nivel alto
  output  bit [$clog2(n_reg)-1:0] add_r, // Direccion de lectura
  output  bit [$clog2(n_reg)-1:0] add_w, // Direccion de escritura
  output  bit [reg_width-1:0]     d_in,  // Dato a escribir
  input   bit                     clk,   // Reloj
  input   logic [reg_width-1:0]   d_out  // Dato leido
  );

  // clocking block por defecto
  default clocking reloj @(posedge clk); 
    output nRst, we;
    inout  add_w, add_r, d_in;
    input  d_out;  
  endclocking  

  // Bloque que genera estimulos para escribir y leer de tantas
  // direcciones del banco de registros como determine el parametro
  // de entrada, elegidas direcciones y datos de forma aleatoria
  initial begin : estimulos
    // Semillas para la generacion aleatoria de la direccion y el dato
    
	/**** PARA SER COMPLETADO ****/
    var static int seed_add_w = 3;
    var static int seed_d_in = 1024;

    // inicializacion asincrona
    ##1 reloj.nRst <= 1;
    ##1 reloj.nRst <= 0;
    ##1 reloj.we <= 0;
        reloj.add_r <= 0; 
        reloj.add_w <= 0;
        reloj.d_in <= 0;
    ##1 reloj.nRst <= 1;


    // Repetimos estas acciones para cada una de las pruebas que se vayan a realizar
    for(int i = 1; i <= no_pruebas; i = i + 1) begin : efectua_prueba 	  /**** PARA SER COMPLETADO ****/

      // Preparamos la direccion destino de la escritura

	  /**** PARA SER COMPLETADO ****/
      reloj.add_w <= $dist_uniform(seed_add_w, 0, n_reg-1); 

	  // Preparamos el dato a escribir

	  /**** PARA SER COMPLETADO ****/
      reloj.d_in <= $dist_uniform(seed_d_in, -2**(reg_width-1), 2**(reg_width-1)-1); 

      // Escribimos el dato en el registro apuntado
      reloj.we <= 1;
      ##1 reloj.we <= 0; 

      // Leemos los 16 registros del banco
      reloj.add_r <= 0;
      for (int j = 0; j < n_reg-1; j++)
        ##1 reloj.add_r <= reloj.add_r + 1; 

      // esperamos un ciclo de reloj para dar tiempo a la lectura del ultimo registro
      ##1;
    end : efectua_prueba

    // Fin de la simulacion
    ##1;  //para que termine scoreboard si ultima escritura en dir_w = 15
    $display("Fin de simulacion"); 
    $stop;         

   end : estimulos
   
   // Scoreboard que supervisa las pruebas de test realizadas
   // y el correcto funcionamiento del modelo
   initial begin : scoreboard
     // Variables para almacenar los datos de la prueba de escritura
     bit[$clog2(n_reg)-1:0]  direccion_w;
     bit[reg_width-1:0] dato_w;

	 // Conteo de pruebas realizadas
     static shortint unsigned cuenta = 1;

    // Handle para el fichero de almacenamiento de pruebas
     integer fd;

	 // Flag que indica nueva escritura realizada a la espera de chequeo de lectura
     static bit nueva_prueba = 0;

    // Las pruebas realizadas se almacenan en un fichero con el nombre: operaciones_test.txt 

	  /**** PARA SER COMPLETADO ****/
     fd = $fopen("operaciones_test.txt"); 
     if (fd)     
       forever begin : pruebas_test
	 ##1  // sincronizamos con el reloj

      // Si se detecta escritura en registro
         if (we) begin
           // Guardamos datos de la prueba para posterior chequeo
           direccion_w = add_w;
           dato_w = d_in;
           // Llevamos a fichero los datos de la prueba realizada
           $fwrite(fd, "%6d.-\t Escritura en la direccion %1h del dato %8h\t", cuenta, direccion_w, dato_w); 
           // Marcamos flag de nueva prueba de escritura
           nueva_prueba = 1;
         end

      // Si se ha escrito un nuevo dato y la direccion de lectura coincide con la
      // direccion que se ha escrito y no se esta escribiendo en este ciclo
         if (nueva_prueba && (add_r == direccion_w) && !we /**** PARA SER COMPLETADO ****/ ) begin
           if (reloj.d_out == dato_w) begin
             // Llevamos a fichero el mensaje de operacion exitosa
             $fwrite(fd, "Dato %8h leido de la direccion %1h\tOK\n", reloj.d_out, reloj.add_r); 
             // Sacamos por pantalla el mensaje de operacion exitosa
             $display("Operacion correcta: %d", cuenta);
             // Si ya se han realizado todas las pruebas cerramos fichero de resultados 
             // La simulacion se acaba en el bloque de generacion de estimulos
             if(cuenta == no_pruebas) 	  /**** PARA SER COMPLETADO ****/
               $fclose(fd);
             // Incrementamos el numero de pruebas realizads
             cuenta++;
             @(posedge we);
             end
           else begin
             // Sacamos por pantalla el mensaje de operacion erronea
             $display("Error en la operacion de lectura o de escritura");
             // Llevamos a fichero el mensaje de operacion erronea
             $fwrite(fd, "Dato %8h leido de la direccion %1h\tERROR\n", reloj.d_out, add_r); 
             // Cerramos el fichero de resultados porque vamos a finalizar la simulacion
             $fclose(fd); 
             // Ordenamos fin de la simulacion
             $stop(2);
           end
           // Borramos el flag hasta nueva escritura en registro
           nueva_prueba = 0;
         end

	end : pruebas_test
   end : scoreboard

  endprogram

// /////////////////////////////////////////////////////////////
// Top del testbench para el banco de 16 de registros de 32 bits
// /////////////////////////////////////////////////////////////

module tb_cb_sb_reg_file_param;

  // Parametro que determina el numero de pruebas que se van a realizar
  parameter shortint unsigned no_pruebas = 200;
  // Parametro para dimensionar el banco de registros
  parameter shortint unsigned n_reg = 256;
  parameter shortint unsigned reg_width = 32;

  // Variables para la interconexion entre el dut y el generador de estimulos
  bit         clk;	// Reloj
  bit         nRst;	// Reset asincrono activo a nivel bajo
  bit         we;	// Habilitacion de escritura activa nivel alto
  bit[$clog2(n_reg)-1:0] add_r;	// Direccion de lectura
  bit[$clog2(n_reg)-1:0] add_w;	// Direccion de escritura
  bit[reg_width-1:0]   d_in;	// Dato a escribir
  logic[reg_width-1:0] d_out;	// Dato leido



  // Generacion de reloj
  const shortint unsigned T_clk = 10;
  initial 
    forever #(T_clk/2) clk <=  ~clk;   

  // Emplazamiento del DUT y del generador de estimulos

  /**** PARA SER COMPLETADO ****/
  reg_file_param#(n_reg, reg_width) dut(.*);
  estimulos_cb_sb_reg_file_param#(no_pruebas, n_reg, reg_width) put(.*);

endmodule   