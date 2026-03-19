module ex_mem_reg (
    input clk, 
    input reset,
    
    input wb_reg_write_in, 
    input wb_mem_to_reg_in,
    
    input mem_branch_in,
    input mem_read_in,
    input mem_write_in,
    
    input [63:0] branch_target_in,
    input zero_flag_in,
    input [63:0] alu_result_in,
    input [63:0] store_data_in, 
    
    input [4:0] rd_in,

    output reg wb_reg_write_out, 
    output reg wb_mem_to_reg_out,
    
    output reg mem_branch_out,
    output reg mem_read_out,
    output reg mem_write_out,
    
    output reg [63:0] branch_target_out,
    output reg zero_flag_out,
    output reg [63:0] alu_result_out,
    output reg [63:0] store_data_out,
    
    output reg [4:0] rd_out
);

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            wb_reg_write_out  <= 1'b0;
            wb_mem_to_reg_out <= 1'b0;
            mem_branch_out    <= 1'b0;
            mem_read_out      <= 1'b0;
            mem_write_out     <= 1'b0;
            branch_target_out <= 64'b0;
            zero_flag_out     <= 1'b0;
            alu_result_out    <= 64'b0;
            store_data_out    <= 64'b0;
            rd_out            <= 5'b0;
        end else begin
            wb_reg_write_out  <= wb_reg_write_in;
            wb_mem_to_reg_out <= wb_mem_to_reg_in;
            mem_branch_out    <= mem_branch_in;
            mem_read_out      <= mem_read_in;
            mem_write_out     <= mem_write_in;
            branch_target_out <= branch_target_in;
            zero_flag_out     <= zero_flag_in;
            alu_result_out    <= alu_result_in;
            store_data_out    <= store_data_in;
            rd_out            <= rd_in;
        end
    end

endmodule