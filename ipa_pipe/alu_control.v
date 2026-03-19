module alu_control(
    input [1:0] ALUOp,      
    input [2:0] funct3,     
    input [6:0] funct7,      
    output reg [3:0] ALU_Cnt 
);

    localparam  ADD_Oper  = 4'b0000,
                SLL_Oper  = 4'b0001,
                SLT_Oper  = 4'b0010,
                SLTU_Oper = 4'b0011,
                XOR_Oper  = 4'b0100,
                SRL_Oper  = 4'b0101,
                OR_Oper   = 4'b0110,
                AND_Oper  = 4'b0111,
                SUB_Oper  = 4'b1000,
                SRA_Oper  = 4'b1101;

    always @(*) begin

        case(ALUOp)
            2'b00: begin //load or store
                ALU_Cnt = ADD_Oper; 
            end

            2'b01: begin //branch
                ALU_Cnt = SUB_Oper; 
            end

            2'b10: begin //r-type
                case(funct3)
                    3'b000: begin
                        if (funct7[5]) 
                            ALU_Cnt = SUB_Oper; 
                        else 
                            ALU_Cnt = ADD_Oper;
                    end

                    3'b001: ALU_Cnt = SLL_Oper;
                    3'b010: ALU_Cnt = SLT_Oper; 
                    3'b011: ALU_Cnt = SLTU_Oper; 
                    3'b100: ALU_Cnt = XOR_Oper; 

                    3'b101: begin
                        if (funct7[5])
                            ALU_Cnt = SRA_Oper; 
                        else
                            ALU_Cnt = SRL_Oper; 
                    end

                    3'b110: ALU_Cnt = OR_Oper; 
                    3'b111: ALU_Cnt = AND_Oper; 

                    default: ALU_Cnt = ADD_Oper;
                endcase
            end


            2'b11: begin // I-type 
                case(funct3)
                    3'b000: ALU_Cnt = ADD_Oper; 
                    3'b001: ALU_Cnt = SLL_Oper; 
                    3'b010: ALU_Cnt = SLT_Oper; 
                    3'b011: ALU_Cnt = SLTU_Oper; 
                    3'b100: ALU_Cnt = XOR_Oper; 
                    3'b101: begin
                        if (funct7[5])
                            ALU_Cnt = SRA_Oper; 
                        else
                            ALU_Cnt = SRL_Oper; 
                    end
                    3'b110: ALU_Cnt = OR_Oper; 
                    3'b111: ALU_Cnt = AND_Oper; 
                    default: ALU_Cnt = ADD_Oper;
                endcase
            end
            
            default: ALU_Cnt = ADD_Oper;
        endcase
    end

endmodule