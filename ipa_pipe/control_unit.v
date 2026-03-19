module control_unit (input[6:0] opcode, output reg Branch,output reg Mem_Read,output reg Mem_to_Reg,
                        output reg[1:0] ALUOp,output reg Mem_Write,output reg ALUSrc,output reg Reg_Write);

    always @ (*) begin
        case(opcode[6:0])
            7'b0110011: //R type
                begin 
                    Branch = 1'b0;
                    Mem_Read = 1'b0;
                    Mem_to_Reg = 1'b0;
                    ALUOp[0] = 1'b0;
                    ALUOp[1] = 1'b1;
                    Mem_Write = 1'b0;
                    ALUSrc = 1'b0;
                    Reg_Write = 1'b1;
                end
            7'b0000011://Load
                begin
                    Branch = 1'b0;
                    Mem_Read = 1'b1;
                    Mem_to_Reg = 1'b1;
                    ALUOp[0] = 1'b0;
                    ALUOp[1] = 1'b0;
                    Mem_Write = 1'b0;
                    ALUSrc = 1'b1;
                    Reg_Write = 1'b1;
                end
            7'b0100011://store
                begin
                    Branch = 1'b0;
                    Mem_Read = 1'b0;
                    Mem_to_Reg = 1'b0;
                    ALUOp[0] = 1'b0;
                    ALUOp[1] = 1'b0;
                    Mem_Write = 1'b1;
                    ALUSrc = 1'b1;
                    Reg_Write = 1'b0;
                end
            7'b1100011://Branch
                begin
                    Branch = 1'b1;
                    Mem_Read = 1'b0;
                    Mem_to_Reg = 1'b0;
                    ALUOp[0] = 1'b1;
                    ALUOp[1] = 1'b0;
                    Mem_Write = 1'b0;
                    ALUSrc = 1'b0;
                    Reg_Write = 1'b0;
                end
            7'b0010011: // I-type ALU (addi, slli, etc.)
                begin
                    Branch     = 1'b0;
                    Mem_Read   = 1'b0;
                    Mem_to_Reg = 1'b0;
                    ALUOp      = 2'b11; 
                    Mem_Write  = 1'b0;
                    ALUSrc     = 1'b1;
                    Reg_Write  = 1'b1;
                end
            default : begin
                Branch = 1'b0;
                Mem_Read = 1'b0;
                Mem_to_Reg = 1'b0;
                ALUOp[0] = 1'b0;
                ALUOp[1] = 1'b0;
                Mem_Write = 1'b0;
                ALUSrc = 1'b0;
                Reg_Write = 1'b0;
            end
    endcase
    end
endmodule