
// Banco de registros

module reg_file_16x32
      (input  logic       clk,
       input  logic       nRst,
       input  logic       we,
       input  logic[3:0]  add_r,
       input  logic[3:0]  add_w,
       input  logic[31:0] d_in,
       output logic[31:0] d_out);

  logic[31:0] reg0, reg1, reg2, reg3, reg4, reg5, reg6, reg7,
              reg8, reg9, reg10, reg11, reg12, reg13, reg14, reg15;

  always_ff @(posedge clk or negedge nRst)
    if (!nRst)
      begin
        reg0 <= 0;
        reg1 <= 0;
        reg2 <= 0;
        reg3 <= 0;
        reg4 <= 0;
        reg5 <= 0;
        reg6 <= 0;
        reg7 <= 0;
        reg8 <= 0;
        reg9 <= 0;
        reg10 <= 0;
        reg11 <= 0;
        reg12 <= 0;
        reg13 <= 0;
        reg14 <= 0;
        reg15 <= 0;
      end
    else
      if (we)
        case (add_w)
          4'd0: reg0 <= d_in;
          4'd1: reg1 <= d_in;
          4'd2: reg2 <= d_in;
          4'd3: reg3 <= d_in;
          4'd4: reg4 <= d_in;
          4'd5: reg5 <= d_in;
          4'd6: reg6 <= d_in;
          4'd7: reg7 <= d_in;
          4'd8: reg8 <= d_in;
          4'd9: reg9 <= d_in;
          4'd10: reg10 <= d_in;
          4'd11: reg11 <= d_in;
          4'd12: reg12 <= d_in;
          4'd13: reg13 <= d_in;
          4'd14: reg14 <= d_in;
          4'd15: reg15 <= d_in;
        endcase

  always_comb
    case (add_r)
      4'd0:    d_out <= reg0;
      4'd1:    d_out <= reg1;
      4'd2:    d_out <= reg2;
      4'd3:    d_out <= reg3;
      4'd4:    d_out <= reg4;
      4'd5:    d_out <= reg5;
      4'd6:    d_out <= reg6;
      4'd7:    d_out <= reg7;
      4'd8:    d_out <= reg8;
      4'd9:    d_out <= reg9;
      4'd10:    d_out <= reg10;
      4'd11:    d_out <= reg11;
      4'd12:    d_out <= reg12;
      4'd13:    d_out <= reg13;
      4'd14:    d_out <= reg14;
      4'd15:    d_out <= reg15;
      default:  d_out <= 32'hx;
    endcase
endmodule