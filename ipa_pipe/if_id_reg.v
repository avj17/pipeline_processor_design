module if_id_reg (
    input clk,
    input reset,
    input en,          
    input flush,       
    input [63:0] pc_in,
    input [31:0] inst_in,
    output reg [63:0] pc_out,
    output reg [31:0] inst_out
);

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            pc_out   <= 64'b0;
            inst_out <= 32'b0; 
        end
        else if (flush) begin
            pc_out   <= 64'b0;
            inst_out <= 32'b0; 
        end
        else if (en) begin
            pc_out   <= pc_in;
            inst_out <= inst_in; 
        end
    end

endmodule