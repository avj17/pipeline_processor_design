`include "pc.v"
`include "register_file.v"
`include "instruction_mem.v"
`include "control_unit.v"
`include "imm_gen.v"
`include "alu_control.v"
`include "alu.v"
`include "data_mem.v"

module seq(
    input clk,
    input reset
);

    wire [63:0] current_pc, next_pc;
    wire [31:0] instruction;
    wire [63:0] read_data1, read_data2;
    wire [63:0] write_data;
    wire [63:0] imm_out;
    wire [63:0] alu_result;
    wire zero_flag;
    wire [63:0] mem_read_data;
   
    wire Branch, MemRead, MemtoReg, MemWrite, ALUSrc, RegWrite;
    wire [1:0] ALUOp;
    wire [3:0] ALU_Control_Signal;


      // --- 9. Write Back Mux ---
    assign write_data = (MemtoReg) ? mem_read_data : alu_result;

    // --- 10. PC Logic ---
    wire [63:0] pc_plus_4 = current_pc + 64'd4;
    // Note: Assuming your imm_gen output is unshifted, we shift here:
    wire [63:0] pc_branch = current_pc + (imm_out << 1); 
    
    wire branch_taken = Branch & zero_flag;
    assign next_pc = branch_taken ? pc_branch : pc_plus_4;


    // --- 1. Program Counter ---
    pc program_counter (
        .clk(clk),
        .reset(reset),
        .pc_in(next_pc),
        .pc_out(current_pc)
    );

    // --- 2. Instruction Memory ---
    instruction_mem inst_mem (
        .clk(clk),        
        .rst(reset),
        .addr(current_pc),
        .ins(instruction)
    );

    // --- 3. Control Unit ---
    control_unit ctrl (
        .opcode(instruction[6:0]),
        .Branch(Branch),
        .Mem_Read(MemRead),
        .Mem_to_Reg(MemtoReg),
        .ALUOp(ALUOp),
        .Mem_Write(MemWrite),
        .ALUSrc(ALUSrc),
        .Reg_Write(RegWrite)
    );

    // --- 4. Register File ---
    register_file rf (
        .clk(clk),
        .reset(reset),
        .read_reg1(instruction[19:15]), 
        .read_reg2(instruction[24:20]), 
        .write_reg(instruction[11:7]),  
        .write_data(write_data),        
        .reg_write_en(RegWrite),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    imm_gen ig (
        .ins(instruction),
        .imm_out(imm_out)
    );

    alu_control alu_ctrl (
        .ALUOp(ALUOp),
        .funct3(instruction[14:12]),
        .funct7(instruction[31:25]),
        .ALU_Cnt(ALU_Control_Signal)
    );

    wire [63:0] alu_input2 = (ALUSrc) ? imm_out : read_data2;

    alu_64_bit main_alu (
        .a(read_data1),
        .b(alu_input2),
        .opcode(ALU_Control_Signal),
        .result(alu_result),
        .zero_flag(zero_flag),
        .cout(),
        .overflow_flag(),
        .carry_flag()
    );

    data_mem dmem (
        .clk(clk),
        .reset(reset),
        .address(alu_result),
        .write_data(read_data2),
        .Mem_Read(MemRead),
        .Mem_Write(MemWrite),
        .read_data(mem_read_data)
    );


    integer cycles;
    integer f, i;
    reg done_flag;

    initial begin
        cycles = 0;
        done_flag = 0;
    end

    always @(posedge clk) begin
        if (reset) begin
            cycles <= 0;
            done_flag <= 0;
        end
        else if (!done_flag) begin
            // Detect end of program (Instruction is 00000000)
            if (instruction === 32'h00000000 || instruction === 32'bx) begin
                
                cycles <= cycles + 1; // Count the final halt cycle
                done_flag <= 1;       // Lock it
                
                // Write the ENTIRE file ourselves
                f = $fopen("register_file.txt", "w");
                
                // 1. Write all 32 registers (pulling directly from your rf module)
                for (i = 0; i < 32; i = i + 1) begin
                    $fwrite(f, "%h\n", rf.registers[i]); 
                end
                
                // 2. Write the exact cycle count
                $fwrite(f, "%0d\n", cycles + 1);
                
                $fclose(f);
                $display(" [SEQ] Auto-Dump Complete! Wrote registers and %0d cycles.", cycles + 1);
            end
            else begin
                cycles <= cycles + 1;
            end
        end
    end

endmodule