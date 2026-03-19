module mem_wb_reg (
    input clk, 
    input reset,
    
    input wb_reg_write_in, 
    input wb_mem_to_reg_in,
    
    input [63:0] read_data_in,   
    input [63:0] alu_result_in,  
    
    input [4:0] rd_in,

    output reg wb_reg_write_out, 
    output reg wb_mem_to_reg_out,
    
    output reg [63:0] read_data_out,
    output reg [63:0] alu_result_out,
    
    output reg [4:0] rd_out
);

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            wb_reg_write_out  <= 1'b0;
            wb_mem_to_reg_out <= 1'b0;
            read_data_out     <= 64'b0;
            alu_result_out    <= 64'b0;
            rd_out            <= 5'b0;
        end else begin
            wb_reg_write_out  <= wb_reg_write_in;
            wb_mem_to_reg_out <= wb_mem_to_reg_in;
            read_data_out     <= read_data_in;
            alu_result_out    <= alu_result_in;
            rd_out            <= rd_in;
        end
    end

endmodule