`include "mux_10x1.v" 
`include "add_64_bit.v"  
`include "sub_64_bit.v" 
`include "and_64_bit.v"     
`include "or_64_bit.v"
`include "xor_64_bit.v"
`include "sll_64_bit.v"
`include "srl_64_bit.v"
`include "sra_64_bit.v"
`include "slt_64_bit.v"
`include "sltu_64_bit.v"


module alu_64_bit(
    input [63:0] a, b,
    input [3:0] opcode,
    output [63:0] result,
    output cout, carry_flag, overflow_flag, zero_flag
);

    wire [63:0] w_add, w_sub, w_and, w_or, w_xor;
    wire [63:0] w_sll, w_srl, w_sra, w_slt, w_sltu;
    
    wire cout_add, cout_sub;
    wire overflow_add,overflow_sub,overflow_srl,overflow_sll;

    and_64_bit u_and (.out(w_and), .a(a), .b(b));
    or_64_bit  u_or  (.c(w_or),  .a(a), .b(b));
    xor_64_bit u_xor (.out(w_xor), .a(a), .b(b));

    add_64_bit u_add(
        .s(w_add), 
        .cout(cout_add), 
        .a(a), 
        .b(b), 
        .cin(1'b0),
        .overflow(overflow_add)
    );

    sub_64_bit u_sub (
        .y(w_sub), 
        .cout(cout_sub), 
        .a(a), 
        .b(b),
        .overflow(overflow_sub)
    );

    sll_64_bit u_sll (.s(w_sll), .a(a), .b(b[5:0]) , .overflow_sll(overflow_sll));
    srl_64_bit u_srl (.s(w_srl), .a(a), .b(b[5:0]) , .overflow_srl(overflow_srl));
    sra_64_bit u_sra (.s(w_sra), .a(a), .b(b[5:0]));
    slt_64_bit u_slt (.s(w_slt), .a(a), .b(b));
    sltu_64_bit u_sltu(.s(w_sltu), .a(a), .b(b));

    genvar i;
    generate
        for (i = 0; i < 64; i = i + 1) begin : output_mux
            mux_10x1 m_bit (result[i], w_add[i], w_sub[i],  w_xor[i], w_or[i], w_and[i], w_sll[i],w_srl[i], w_sra[i], w_slt[i], w_sltu[i], opcode[3], opcode[2], opcode[1], opcode[0]);
        end
    endgenerate

    nor m0 (
        zero_flag, 
        result[0],  result[1],  result[2],  result[3],  result[4],  result[5],  result[6],  result[7],
        result[8],  result[9],  result[10], result[11], result[12], result[13], result[14], result[15],
        result[16], result[17], result[18], result[19], result[20], result[21], result[22], result[23],
        result[24], result[25], result[26], result[27], result[28], result[29], result[30], result[31],
        result[32], result[33], result[34], result[35], result[36], result[37], result[38], result[39],
        result[40], result[41], result[42], result[43], result[44], result[45], result[46], result[47],
        result[48], result[49], result[50], result[51], result[52], result[53], result[54], result[55],
        result[56], result[57], result[58], result[59], result[60], result[61], result[62], result[63]
    );

    wire con;
    not (con,cout_sub);
    mux_10x1 m1(overflow_flag,overflow_add,overflow_sub,1'b0,1'b0,1'b0,overflow_sll,overflow_srl,1'b0,1'b0,1'b0,opcode[3],opcode[2],opcode[1],opcode[0]);
    mux_10x1 m2(cout,cout_add,cout_sub,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,opcode[3],opcode[2],opcode[1],opcode[0]);
    mux_10x1 m3(carry_flag,cout_add,con,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,opcode[3],opcode[2],opcode[1],opcode[0]);

endmodule