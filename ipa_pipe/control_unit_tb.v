`timescale 1ns / 1ps

module control_unit_tb;

    // --- Inputs ---
    reg [6:0] opcode;

    // --- Outputs ---
    wire Branch;
    wire Mem_Read;
    wire Mem_to_Reg;
    wire [1:0] ALUOp;
    wire Mem_Write;
    wire ALUSrc;
    wire Reg_Write;

    // --- Test Variables ---
    integer passed = 0;
    integer total = 0;
    integer errors = 0;

    // --- Instantiate the Unit Under Test (UUT) ---
    control_unit uut (
        .opcode(opcode), 
        .Branch(Branch), 
        .Mem_Read(Mem_Read), 
        .Mem_to_Reg(Mem_to_Reg), 
        .ALUOp(ALUOp), 
        .Mem_Write(Mem_Write), 
        .ALUSrc(ALUSrc), 
        .Reg_Write(Reg_Write)
    );

    // --- Verification Task ---
    // This task takes the "Expected" values for all signals and compares them
    task check;
        input [6:0] op_code;
        input exp_Branch;
        input exp_MemRead;
        input exp_MemtoReg;
        input [1:0] exp_ALUOp;
        input exp_MemWrite;
        input exp_ALUSrc;
        input exp_RegWrite;
        input [8*20:1] test_name; // Name of the test case
        
        begin
            total = total + 1;
            opcode = op_code;
            #1; // Wait for combinational logic
            
            if (Branch === exp_Branch && 
                Mem_Read === exp_MemRead && 
                Mem_to_Reg === exp_MemtoReg && 
                ALUOp === exp_ALUOp && 
                Mem_Write === exp_MemWrite && 
                ALUSrc === exp_ALUSrc && 
                Reg_Write === exp_RegWrite) 
            begin
                $display("PASS [Test %0d] %s (Op: %b)", total, test_name, op_code);
                passed = passed + 1;
            end else begin
                $display("FAIL [Test %0d] %s (Op: %b)", total, test_name, op_code);
                if(Branch !== exp_Branch)      $display("    Err: Branch     | Exp: %b | Got: %b", exp_Branch, Branch);
                if(Mem_Read !== exp_MemRead)   $display("    Err: Mem_Read   | Exp: %b | Got: %b", exp_MemRead, Mem_Read);
                if(Mem_to_Reg !== exp_MemtoReg)$display("    Err: Mem_to_Reg | Exp: %b | Got: %b", exp_MemtoReg, Mem_to_Reg);
                if(ALUOp !== exp_ALUOp)        $display("    Err: ALUOp      | Exp: %b | Got: %b", exp_ALUOp, ALUOp);
                if(Mem_Write !== exp_MemWrite) $display("    Err: Mem_Write  | Exp: %b | Got: %b", exp_MemWrite, Mem_Write);
                if(ALUSrc !== exp_ALUSrc)      $display("    Err: ALUSrc     | Exp: %b | Got: %b", exp_ALUSrc, ALUSrc);
                if(Reg_Write !== exp_RegWrite) $display("    Err: Reg_Write  | Exp: %b | Got: %b", exp_RegWrite, Reg_Write);
                errors = errors + 1;
            end
        end
    endtask

    // --- Main Test Sequence ---
    initial begin
        $display("-----------------------------------------------------------------------");
        $display("                    CONTROL UNIT HARDCORE TEST                         ");
        $display("-----------------------------------------------------------------------");
        
        // Format: check(Opcode, Branch, MemRead, MemToReg, ALUOp, MemWrite, ALUSrc, RegWrite, Name)

        // 1. R-Type (add, sub, etc.) -> 0110011
        // Expected: RegWrite=1, ALUOp=10, rest 0
        check(7'b0110011, 0, 0, 0, 2'b10, 0, 0, 1, "R-Type");

        // 2. Load (ld) -> 0000011
        // Expected: ALUSrc=1, MemtoReg=1, RegWrite=1, MemRead=1, ALUOp=00
        check(7'b0000011, 0, 1, 1, 2'b00, 0, 1, 1, "Load (I-Type)");

        // 3. Store (sd) -> 0100011
        // Expected: ALUSrc=1, MemWrite=1, ALUOp=00, RegWrite=0
        check(7'b0100011, 0, 0, 0, 2'b00, 1, 1, 0, "Store (S-Type)");

        // 4. Branch (beq) -> 1100011
        // Expected: Branch=1, ALUOp=01, RegWrite=0, ALUSrc=0
        check(7'b1100011, 1, 0, 0, 2'b01, 0, 0, 0, "Branch (B-Type)");

        // 5. I-Type ALU (addi) -> 0010011
        // Expected: ALUSrc=1, RegWrite=1, ALUOp=10 (Delegated to ALU Ctrl)
        check(7'b0010011, 0, 0, 0, 2'b10, 0, 1, 1, "Immediate (I-Type)");

        // 6. Default/Unknown Opcode -> 1111111
        // Expected: All 0 safety
        check(7'b1111111, 0, 0, 0, 2'b00, 0, 0, 0, "Unknown Opcode");

        // --- Summary ---
        $display("-----------------------------------------------------------------------");
        $display("Tests: %0d | Passed: %0d | Failed: %0d", total, passed, errors);
        
        if (passed == total) 
            $display("STATUS: SUCCESS - Logic is Flawless");
        else 
            $display("STATUS: FAILED - Check errors above");
        
        $display("-----------------------------------------------------------------------");
        $finish;
    end

endmodule