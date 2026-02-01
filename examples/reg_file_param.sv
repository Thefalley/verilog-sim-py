
// Banco de registros

module reg_file_param
      #(parameter shortint unsigned n_reg = 1024,
                                    reg_width = 32)
      (input  logic   clk,
       input  logic   nRst,
       input  logic   we,
       input  logic[$clog2(n_reg)-1:0] add_r,
       input  logic[$clog2(n_reg)-1:0] add_w,
       input  logic[reg_width-1:0]     d_in,
       output logic[reg_width-1:0]     d_out);

  logic [n_reg-1:0][reg_width-1:0] reg_file;

  always_ff @(posedge clk or negedge nRst)
    if (!nRst)
      reg_file <= 0;
    else
      if (we)
        reg_file [add_w] <= d_in;


  always_comb
    d_out <= reg_file[add_r];

endmodule