`define IMEM_SIZE 4096

module instruction_mem(input clk ,input rst, input [63:0] addr, output reg [31:0] ins);

    reg [7:0] memory [0:`IMEM_SIZE-1];

    initial begin 
        $readmemh("instructions.txt", memory);
    end

    always @(*) begin
        if(rst) begin
            ins = 32'b0;
        end
        else begin
            ins = {memory[addr], memory[addr+1], memory[addr+2], memory[addr+3]};
        end
    end  

endmodule