
// Banco de registros

module reg_file_16x32_subfields
      (input  logic       clk,
       input  logic       nRst,
       input  logic       we,
       input  logic[3:0]  add_r,
       input  logic[3:0]  add_w,
       input  logic[31:0] d_in,
       output logic[31:0] d_out);

  logic [15:0][31:0] reg_file;

  always_ff @(posedge clk or negedge nRst)
    if (!nRst)
      reg_file <= 0;
    else
      if (we)
        reg_file [add_w] <= d_in;


  always_comb
    d_out <= reg_file[add_r];

endmodule