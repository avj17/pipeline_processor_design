module id_ex_reg (
    input clk,
    input reset,
    input flush, 

    input wb_reg_write_in, wb_mem_to_reg_in,
    input mem_branch_in, mem_read_in, mem_write_in,
    input [1:0] ex_alu_op_in,
    input ex_alu_src_in,

    input [63:0] pc_in, read_data1_in, read_data2_in, imm_in,
    input [2:0] funct3_in,
    input [6:0] funct7_in,
    input [4:0] rs1_in, rs2_in, rd_in,

    output reg wb_reg_write_out, wb_mem_to_reg_out,
    output reg mem_branch_out, mem_read_out, mem_write_out,
    output reg [1:0] ex_alu_op_out,
    output reg ex_alu_src_out,

    output reg [63:0] pc_out, read_data1_out, read_data2_out, imm_out,
    output reg [2:0] funct3_out,
    output reg [6:0] funct7_out,
    output reg [4:0] rs1_out, rs2_out, rd_out
);

    always @(posedge clk or posedge reset) begin
        if (reset || flush) begin 
            wb_reg_write_out  <= 0; wb_mem_to_reg_out <= 0;
            mem_branch_out    <= 0; mem_read_out      <= 0; mem_write_out <= 0;
            ex_alu_op_out     <= 0; ex_alu_src_out    <= 0;
            pc_out            <= 0; read_data1_out    <= 0; read_data2_out <= 0; imm_out <= 0;
            funct3_out        <= 0; funct7_out        <= 0;
            rs1_out           <= 0; rs2_out           <= 0; rd_out <= 0;
        end else begin
            wb_reg_write_out  <= wb_reg_write_in; wb_mem_to_reg_out <= wb_mem_to_reg_in;
            mem_branch_out    <= mem_branch_in;   mem_read_out      <= mem_read_in; mem_write_out <= mem_write_in;
            ex_alu_op_out     <= ex_alu_op_in;    ex_alu_src_out    <= ex_alu_src_in;
            pc_out            <= pc_in;           read_data1_out    <= read_data1_in; read_data2_out <= read_data2_in; imm_out <= imm_in;
            funct3_out        <= funct3_in;       funct7_out        <= funct7_in;
            rs1_out           <= rs1_in;          rs2_out           <= rs2_in; rd_out <= rd_in;
        end
    end

endmodule