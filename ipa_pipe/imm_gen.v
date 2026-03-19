module imm_gen(input[31:0] ins , output reg [63:0] imm_out);

    always @ (*) begin
        case(ins[6:0])

            7'b0010011, // I-type like addi etc
            7'b0000011, // Load 
            7'b1100111: //jump
                begin
                    imm_out = {{52{ins[31]}},ins[31:20]};
                end
            7'b0100011: //store
                begin
                    imm_out = {{52{ins[31]}}, ins[31:25], ins[11:7]};
                end
            7'b1100011: //branch
                begin
                    imm_out = {{52{ins[31]}},ins[31],ins[7],ins[30:25],ins[11:8]};
                end
            7'b0110111,//
            7'b0010111:
                begin
                    imm_out = {{32{ins[31]}}, ins[31:12], 12'b0};
                end

            7'b1101111:
                begin
                    imm_out = {{44{ins[31]}}, ins[31], ins[19:12], ins[20], ins[30:21]};
                end
            default: imm_out = 64'b0;
        endcase
    end

endmodule