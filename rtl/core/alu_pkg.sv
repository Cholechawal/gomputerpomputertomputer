// ALU operation codes, shared by the ALU and (later) the decoder.
// If you change a value here, change it in sim/tests/alu_tb.cpp too.
package alu_pkg;

  typedef enum logic [3:0] {
    ALU_ADD  = 4'd0,
    ALU_SUB  = 4'd1,
    ALU_AND  = 4'd2,
    ALU_OR   = 4'd3,
    ALU_XOR  = 4'd4,
    ALU_SLL  = 4'd5,   // shift left
    ALU_SRL  = 4'd6,   // shift right, fill with 0
    ALU_SRA  = 4'd7,   // shift right, fill with the sign bit
    ALU_SLT  = 4'd8,   // 1 if a < b, signed
    ALU_SLTU = 4'd9    // 1 if a < b, unsigned
  } alu_op_t;

endpackage
