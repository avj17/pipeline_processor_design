`include "alu.v"
`include "pc.v"
`include "instruction_mem.v"
`include "if_id_reg.v"
`include "register_file.v"
`include "imm_gen.v"
`include "control_unit.v"
`include "hazard_detection_unit.v"
`include "id_ex_reg.v"
`include "alu_control.v"
`include "forwarding_unit.v"
`include "ex_mem_reg.v"
`include "data_mem.v"
`include "mem_wb_reg.v"


module or3_gate (
    input a, input b, input c,
    output y
);
    wire ab_out;
    or g1 (ab_out, a, b);
    or g2 (y, ab_out, c);
endmodule

module mux2_1bit (
    input in0, input in1, input sel,
    output out
);
    wire sel_n, w0, w1;
    not g_inv (sel_n, sel);
    and g0 (w0, in0, sel_n);
    and g1 (w1, in1, sel);
    or  g2 (out, w0, w1);
endmodule

module mux2_2bit (
    input [1:0] in0, input [1:0] in1, input sel,
    output [1:0] out
);
    mux2_1bit mux0 (.in0(in0[0]), .in1(in1[0]), .sel(sel), .out(out[0]));
    mux2_1bit mux1 (.in0(in0[1]), .in1(in1[1]), .sel(sel), .out(out[1]));
endmodule

module mux2x1_64 (
    input  [63:0] in0, input [63:0] in1, input sel,
    output [63:0] out
);
    wire sel_n;
    not g_inv (sel_n, sel);
    genvar i;
    generate
        for (i = 0; i < 64; i = i + 1) begin : mux_bits
            wire w0, w1;
            and g0 (w0, in0[i], sel_n);
            and g1 (w1, in1[i], sel);
            or  g2 (out[i], w0, w1);
        end
    endgenerate
endmodule

module mux3x1_64 (
    input  [63:0] in0, input [63:0] in1, input [63:0] in2,
    input  [1:0]  sel,
    output [63:0] out
);
    wire sel0_n, sel1_n, en0, en1, en2;
    not g_inv0 (sel0_n, sel[0]);
    not g_inv1 (sel1_n, sel[1]);
    and g_en0 (en0, sel1_n, sel0_n);
    and g_en1 (en1, sel1_n, sel[0]);
    and g_en2 (en2, sel[1],  sel0_n);
    genvar i;
    generate
        for (i = 0; i < 64; i = i + 1) begin : mux_bits
            wire w0, w1, w2;
            and g0 (w0, in0[i], en0);
            and g1 (w1, in1[i], en1);
            and g2 (w2, in2[i], en2);
            or3_gate g3 (.a(w0), .b(w1), .c(w2), .y(out[i]));
        end
    endgenerate
endmodule

module eq_comparator_64 (
    input  [63:0] a,
    input  [63:0] b,
    output        eq
);
    wire [63:0] xnor_out;
    wire [7:0]  and8_out;
    wire [1:0]  and2_out;

    genvar i;
    generate
        for (i = 0; i < 64; i = i + 1) begin : xnor_bits
            xnor g_xnor (xnor_out[i], a[i], b[i]);
        end
    endgenerate

    and g_and8_0 (and8_out[0], xnor_out[0],  xnor_out[1],  xnor_out[2],  xnor_out[3],
                               xnor_out[4],  xnor_out[5],  xnor_out[6],  xnor_out[7]);
    and g_and8_1 (and8_out[1], xnor_out[8],  xnor_out[9],  xnor_out[10], xnor_out[11],
                               xnor_out[12], xnor_out[13], xnor_out[14], xnor_out[15]);
    and g_and8_2 (and8_out[2], xnor_out[16], xnor_out[17], xnor_out[18], xnor_out[19],
                               xnor_out[20], xnor_out[21], xnor_out[22], xnor_out[23]);
    and g_and8_3 (and8_out[3], xnor_out[24], xnor_out[25], xnor_out[26], xnor_out[27],
                               xnor_out[28], xnor_out[29], xnor_out[30], xnor_out[31]);
    and g_and8_4 (and8_out[4], xnor_out[32], xnor_out[33], xnor_out[34], xnor_out[35],
                               xnor_out[36], xnor_out[37], xnor_out[38], xnor_out[39]);
    and g_and8_5 (and8_out[5], xnor_out[40], xnor_out[41], xnor_out[42], xnor_out[43],
                               xnor_out[44], xnor_out[45], xnor_out[46], xnor_out[47]);
    and g_and8_6 (and8_out[6], xnor_out[48], xnor_out[49], xnor_out[50], xnor_out[51],
                               xnor_out[52], xnor_out[53], xnor_out[54], xnor_out[55]);
    and g_and8_7 (and8_out[7], xnor_out[56], xnor_out[57], xnor_out[58], xnor_out[59],
                               xnor_out[60], xnor_out[61], xnor_out[62], xnor_out[63]);

    and g_and2_0 (and2_out[0], and8_out[0], and8_out[1], and8_out[2], and8_out[3]);
    and g_and2_1 (and2_out[1], and8_out[4], and8_out[5], and8_out[6], and8_out[7]);
    and g_final  (eq,          and2_out[0], and2_out[1]);

endmodule


module pipe (
    input clk,
    input reset
);

    wire [63:0] pc_in, pc_out, pc_plus_4;
    wire [31:0] instruction;

    wire [63:0] if_id_pc;
    wire [31:0] if_id_inst;
    wire [63:0] read_data1, read_data2, imm_out;
    wire ctrl_branch, ctrl_mem_read, ctrl_mem_to_reg, ctrl_mem_write, ctrl_alu_src, ctrl_reg_write;
    wire [1:0] ctrl_alu_op;

    wire pc_write, if_id_write, ctrl_mux_sel;
    wire id_branch, id_mem_read, id_mem_to_reg, id_mem_write, id_alu_src, id_reg_write;
    wire [1:0] id_alu_op;

    wire ex_wb_reg_write, ex_wb_mem_to_reg;
    wire ex_mem_branch, ex_mem_read, ex_mem_write;
    wire [1:0] ex_alu_op;
    wire ex_alu_src;
    wire [63:0] ex_pc, ex_read_data1, ex_read_data2, ex_imm;
    wire [2:0] ex_funct3;
    wire [6:0] ex_funct7;
    wire [4:0] ex_rs1, ex_rs2, ex_rd;

    wire [1:0] forward_a, forward_b;
    wire [63:0] alu_in_a, alu_in_b_forwarded, alu_in_b_actual;
    wire [3:0] alu_cnt;
    wire alu_zero;
    wire [63:0] alu_result;

    wire mem_wb_reg_write, mem_wb_mem_to_reg;
    wire mem_branch, mem_read_ctrl, mem_write_ctrl, mem_zero;
    wire [63:0] mem_branch_target, mem_alu_result, mem_store_data, mem_read_data;
    wire [4:0] mem_rd;

    wire wb_reg_write, wb_mem_to_reg;
    wire [63:0] wb_read_data, wb_alu_result;
    wire [4:0] wb_rd;
    wire [63:0] write_back_data;

    wire branch_eq;
    wire [63:0] id_branch_target;
    wire id_branch_adder_cout, id_branch_adder_ovf;
    wire pc_src;

    wire flush;
    assign flush = pc_src;

    wire flush_n, pass;
    not g_flush_n (flush_n, flush);
    and g_pass    (pass, ctrl_mux_sel, flush_n);

    and g_pc_src (pc_src, ctrl_branch, branch_eq, ctrl_mux_sel);

 
    // STAGE 1:IF

    wire pc_adder_cout, pc_adder_ovf;
    add_64_bit pc_adder (
        .a(pc_out), .b(64'd4), .cin(1'b0),
        .s(pc_plus_4),
        .cout(pc_adder_cout), .overflow(pc_adder_ovf)
    );

    mux2x1_64 pc_mux (
        .in0(pc_plus_4),
        .in1(id_branch_target),
        .sel(pc_src),
        .out(pc_in)
    );

    pc PC (
        .clk(clk), .reset(reset), .pc_write(pc_write),
        .pc_in(pc_in), .pc_out(pc_out)
    );

    instruction_mem IM (
        .clk(clk), .rst(reset),
        .addr(pc_out), .ins(instruction)
    );

    if_id_reg IF_ID (
        .clk(clk), .reset(reset),
        .en(if_id_write), .flush(flush),
        .pc_in(pc_out), .inst_in(instruction),
        .pc_out(if_id_pc), .inst_out(if_id_inst)
    );

    // STAGE 2:ID

    hazard_detection_unit HDU (
        .if_id_rs1(if_id_inst[19:15]), 
        .if_id_rs2(if_id_inst[24:20]),
        .id_ex_rd(ex_rd), 
        .id_ex_mem_read(ex_mem_read),
        
        .id_ex_reg_write(ex_wb_reg_write), 
        .ex_mem_rd(mem_rd),                
        .ex_mem_mem_read(mem_read_ctrl),   
        .is_branch(ctrl_branch),           

        .pc_write(pc_write), 
        .if_id_write(if_id_write), 
        .ctrl_mux_sel(ctrl_mux_sel)
    );

    control_unit CU (
        .opcode(if_id_inst[6:0]),
        .Branch(ctrl_branch), .Mem_Read(ctrl_mem_read), .Mem_to_Reg(ctrl_mem_to_reg),
        .ALUOp(ctrl_alu_op), .Mem_Write(ctrl_mem_write),
        .ALUSrc(ctrl_alu_src), .Reg_Write(ctrl_reg_write)
    );

    register_file RF (
        .clk(clk), .reset(reset),
        .read_reg1(if_id_inst[19:15]), .read_reg2(if_id_inst[24:20]),
        .write_reg(wb_rd), .write_data(write_back_data),
        .reg_write_en(wb_reg_write),
        .read_data1(read_data1), .read_data2(read_data2)
    );

    imm_gen IG (
        .ins(if_id_inst),
        .imm_out(imm_out)
    );

    add_64_bit id_branch_adder (
        .a(if_id_pc), 
        .b(imm_out << 1), 
        .cin(1'b0),
        .s(id_branch_target),
        .cout(id_branch_adder_cout), .overflow(id_branch_adder_ovf)
    );

    mux2_1bit mux_branch   (.in0(1'b0),  .in1(ctrl_branch),     .sel(pass), .out(id_branch));
    mux2_1bit mux_memread  (.in0(1'b0),  .in1(ctrl_mem_read),   .sel(pass), .out(id_mem_read));
    mux2_1bit mux_mem2reg  (.in0(1'b0),  .in1(ctrl_mem_to_reg), .sel(pass), .out(id_mem_to_reg));
    mux2_1bit mux_memwrite (.in0(1'b0),  .in1(ctrl_mem_write),  .sel(pass), .out(id_mem_write));
    mux2_1bit mux_alusrc   (.in0(1'b0),  .in1(ctrl_alu_src),    .sel(pass), .out(id_alu_src));
    mux2_1bit mux_regwrite (.in0(1'b0),  .in1(ctrl_reg_write),  .sel(pass), .out(id_reg_write));
    mux2_2bit mux_aluop    (.in0(2'b00), .in1(ctrl_alu_op),     .sel(pass), .out(id_alu_op));

    id_ex_reg ID_EX (
        .clk(clk), .reset(reset),
        .flush(1'b0),
        .wb_reg_write_in(id_reg_write), .wb_mem_to_reg_in(id_mem_to_reg),
        .mem_branch_in(id_branch), .mem_read_in(id_mem_read), .mem_write_in(id_mem_write),
        .ex_alu_op_in(id_alu_op), .ex_alu_src_in(id_alu_src),
        .pc_in(if_id_pc), .read_data1_in(read_data1), .read_data2_in(read_data2), .imm_in(imm_out),
        .funct3_in(if_id_inst[14:12]), .funct7_in(if_id_inst[31:25]),
        .rs1_in(if_id_inst[19:15]), .rs2_in(if_id_inst[24:20]), .rd_in(if_id_inst[11:7]),

        .wb_reg_write_out(ex_wb_reg_write), .wb_mem_to_reg_out(ex_wb_mem_to_reg),
        .mem_branch_out(ex_mem_branch), .mem_read_out(ex_mem_read), .mem_write_out(ex_mem_write),
        .ex_alu_op_out(ex_alu_op), .ex_alu_src_out(ex_alu_src),
        .pc_out(ex_pc), .read_data1_out(ex_read_data1), .read_data2_out(ex_read_data2), .imm_out(ex_imm),
        .funct3_out(ex_funct3), .funct7_out(ex_funct7),
        .rs1_out(ex_rs1), .rs2_out(ex_rs2), .rd_out(ex_rd)
    );
   
    // STAGE 3:EX

    wire [1:0] forward_id_a, forward_id_b;

    forwarding_unit FU (
        .id_ex_rs1(ex_rs1), .id_ex_rs2(ex_rs2),
        .ex_mem_rd(mem_rd), .ex_mem_reg_write(mem_wb_reg_write),
        .mem_wb_rd(wb_rd), .mem_wb_reg_write(wb_reg_write),
        
        .if_id_rs1(if_id_inst[19:15]),
        .if_id_rs2(if_id_inst[24:20]),
        .forward_id_a(forward_id_a),
        .forward_id_b(forward_id_b),
        .forward_a(forward_a), .forward_b(forward_b)
    );

    wire [63:0] cmp_in_a, cmp_in_b;

    mux3x1_64 id_fwd_mux_a (
        .in0(read_data1),       
        .in1(write_back_data),  
        .in2(mem_alu_result),   
        .sel(forward_id_a), 
        .out(cmp_in_a)
    );

    mux3x1_64 id_fwd_mux_b (
        .in0(read_data2), 
        .in1(write_back_data), 
        .in2(mem_alu_result),
        .sel(forward_id_b), 
        .out(cmp_in_b)
    );

    eq_comparator_64 EQ_CMP (
        .a(cmp_in_a),
        .b(cmp_in_b),
        .eq(branch_eq)
    );

    mux3x1_64 fwd_mux_a (
        .in0(ex_read_data1), .in1(write_back_data), .in2(mem_alu_result),
        .sel(forward_a), .out(alu_in_a)
    );

    mux3x1_64 fwd_mux_b (
        .in0(ex_read_data2), .in1(write_back_data), .in2(mem_alu_result),
        .sel(forward_b), .out(alu_in_b_forwarded)
    );

    mux2x1_64 alu_src_mux (
        .in0(alu_in_b_forwarded), .in1(ex_imm),
        .sel(ex_alu_src), .out(alu_in_b_actual)
    );

    alu_control ALU_CTRL (
        .ALUOp(ex_alu_op), .funct3(ex_funct3), .funct7(ex_funct7),
        .ALU_Cnt(alu_cnt)
    );

    alu_64_bit ALU (
        .a(alu_in_a), .b(alu_in_b_actual),
        .opcode(alu_cnt),
        .result(alu_result), .zero_flag(alu_zero)
    );

    wire ex_branch_adder_cout, ex_branch_adder_ovf;

    add_64_bit ex_branch_adder (
        .a(ex_pc), .b(ex_imm), .cin(1'b0),
        .s(mem_branch_target),
        .cout(ex_branch_adder_cout), .overflow(ex_branch_adder_ovf)
    );

    ex_mem_reg EX_MEM (
        .clk(clk), .reset(reset),
        .wb_reg_write_in(ex_wb_reg_write), .wb_mem_to_reg_in(ex_wb_mem_to_reg),
        .mem_branch_in(1'b0),
        .mem_read_in(ex_mem_read), .mem_write_in(ex_mem_write),
        .branch_target_in(mem_branch_target), .zero_flag_in(alu_zero),
        .alu_result_in(alu_result), .store_data_in(alu_in_b_forwarded), .rd_in(ex_rd),

        .wb_reg_write_out(mem_wb_reg_write), .wb_mem_to_reg_out(mem_wb_mem_to_reg),
        .mem_branch_out(mem_branch), .mem_read_out(mem_read_ctrl), .mem_write_out(mem_write_ctrl),
        .branch_target_out(),
        .zero_flag_out(mem_zero),
        .alu_result_out(mem_alu_result), .store_data_out(mem_store_data), .rd_out(mem_rd)
    );

  
    // STAGE 4: MEMORY (MEM)

    data_mem DM (
        .clk(clk), .reset(reset),
        .address(mem_alu_result), .write_data(mem_store_data),
        .Mem_Read(mem_read_ctrl), .Mem_Write(mem_write_ctrl),
        .read_data(mem_read_data)
    );

    mem_wb_reg MEM_WB (
        .clk(clk), .reset(reset),
        .wb_reg_write_in(mem_wb_reg_write), .wb_mem_to_reg_in(mem_wb_mem_to_reg),
        .read_data_in(mem_read_data), .alu_result_in(mem_alu_result), .rd_in(mem_rd),

        .wb_reg_write_out(wb_reg_write), .wb_mem_to_reg_out(wb_mem_to_reg),
        .read_data_out(wb_read_data), .alu_result_out(wb_alu_result), .rd_out(wb_rd)
    );

    // STAGE 5: WRITE BACK (WB)

    mux2x1_64 wb_mux (
        .in0(wb_alu_result), .in1(wb_read_data),
        .sel(wb_mem_to_reg), .out(write_back_data)
    );


    integer active_cycles;
    integer f, i;
    reg done_flag;
    reg [63:0] prev_pc;
    reg [63:0] prev_prev_pc;
    reg [3:0]  stuck_counter;

    initial begin
        active_cycles  = 0;
        done_flag      = 0;
        prev_pc        = 64'hFFFFFFFFFFFFFFFF;
        prev_prev_pc   = 64'hFFFFFFFFFFFFFFFE;
        stuck_counter  = 0;
    end

    always @(posedge clk) begin
        if (reset) begin
            active_cycles  <= 0;
            done_flag      <= 0;
            prev_pc        <= 64'hFFFFFFFFFFFFFFFF;
            prev_prev_pc   <= 64'hFFFFFFFFFFFFFFFE;
            stuck_counter  <= 0;
        end
        else if (!done_flag) begin
            active_cycles <= active_cycles + 1;
            prev_pc       <= pc_out;
            prev_prev_pc  <= prev_pc;

            if (pc_out === prev_pc || pc_out === prev_prev_pc)
                stuck_counter <= stuck_counter + 1;
            else
                stuck_counter <= 0;

            if (active_cycles > 0 &&
                (instruction === 32'h00000000 || ^instruction === 1'bx || stuck_counter >= 8)) begin
                
                done_flag <= 1;
                f = $fopen("register_file.txt", "w");
                for (i = 0; i < 32; i = i + 1) begin
                    $fwrite(f, "%016x\n", RF.registers[i]);
                end
                
                $fwrite(f, "%0d\n", active_cycles + 1); 
                $fclose(f);

                DM.dump_memory();

                $display("[PIPE] Instant Halt Triggered! Wrote registers and %0d active cycles.", active_cycles + 1);
                $finish; 
            end
        end
    end

endmodule