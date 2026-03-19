module hazard_detection_unit (
    input [4:0] if_id_rs1,
    input [4:0] if_id_rs2,
    input [4:0] id_ex_rd,
    input id_ex_mem_read,
    
    input id_ex_reg_write, 
    input [4:0] ex_mem_rd, 
    input ex_mem_mem_read, 

    input is_branch,       
    
    output reg pc_write,
    output reg if_id_write,
    output reg ctrl_mux_sel
);

    reg load_use_stall;
    reg branch_alu_stall;
    reg branch_load_stall;

    always @(*) begin
        load_use_stall = id_ex_mem_read && (id_ex_rd != 5'b0) && 
                         ((id_ex_rd == if_id_rs1) || (id_ex_rd == if_id_rs2));     //automatically handles for ld just before beq

        branch_alu_stall = is_branch && id_ex_reg_write && (id_ex_rd != 5'b0) && 
                           ((id_ex_rd == if_id_rs1) || (id_ex_rd == if_id_rs2));   //for alu just before beq stage

        branch_load_stall = is_branch && ex_mem_mem_read && (ex_mem_rd != 5'b0) && 
                            ((ex_mem_rd == if_id_rs1) || (ex_mem_rd == if_id_rs2));//for ld 2 positions ahead of beq

        if (load_use_stall || branch_alu_stall || branch_load_stall) begin
            pc_write     = 1'b0; 
            if_id_write  = 1'b0; 
            ctrl_mux_sel = 1'b0; 
        end
        else begin
            pc_write     = 1'b1;
            if_id_write  = 1'b1;
            ctrl_mux_sel = 1'b1; 
        end
    end

endmodule