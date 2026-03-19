`timescale 1ns / 1ps

module control_integration_tb;

    // --- Inputs (Simulating the instruction fields) ---
    reg [6:0] opcode;
    reg [2:0] funct3;
    reg [6:0] funct7;

    // --- Intermediate Wire (The bridge between modules) ---
    wire [1:0] ALUOp_wire; // Connects Control_Unit output to ALU_Control input

    // --- Outputs ---
    // 1. From Control Unit (We want to see these too)
    wire Branch, Mem_Read, Mem_to_Reg, Mem_Write, ALUSrc, Reg_Write;
    
    // 2. From ALU Control (The final goal)
    wire [3:0] ALU_Cnt;

    // --- Testing Variables ---
    integer passed = 0;
    integer total = 0;

    // --------------------------------------------------------
    // 1. Instantiate Main Control Unit
    // --------------------------------------------------------
    control_unit main_ctrl (
        .opcode(opcode),
        .Branch(Branch),
        .Mem_Read(Mem_Read),
        .Mem_to_Reg(Mem_to_Reg),
        .ALUOp(ALUOp_wire),     // Output connected to wire
        .Mem_Write(Mem_Write),
        .ALUSrc(ALUSrc),
        .Reg_Write(Reg_Write)
    );

    // --------------------------------------------------------
    // 2. Instantiate ALU Control Unit
    // --------------------------------------------------------
    alu_control alu_ctrl (
        .ALUOp(ALUOp_wire),     // Input from the wire
        .funct3(funct3),
        .funct7(funct7),
        .ALU_Cnt(ALU_Cnt)       // Final Result
    );

    // --- Check Task ---
    task check;
        input [3:0] expected_alu_cnt;
        input expected_reg_write; // Let's check one main control signal too
        begin
            total = total + 1;
            #1;
            if ((ALU_Cnt === expected_alu_cnt) && (Reg_Write === expected_reg_write)) begin
                $display("Test %0d PASS: Op=%b f3=%b f7=%b -> ALUOp=%b | ALU_Cnt=%b", 
                    total, opcode, funct3, funct7, ALUOp_wire, ALU_Cnt);
                passed = passed + 1;
            end else begin
                $display("Test %0d FAIL: Op=%b f3=%b f7=%b", total, opcode, funct3, funct7);
                $display("    Expected: ALU_Cnt=%b, RegWrite=%b", expected_alu_cnt, expected_reg_write);
                $display("    Actual:   ALU_Cnt=%b, RegWrite=%b (ALUOp was %b)", ALU_Cnt, Reg_Write, ALUOp_wire);
            end
            #9;
        end
    endtask

    initial begin
        $display("---------------------------------------------------------------");
        $display("       Integrated Control System Simulation                    ");
        $display("       Flow: Opcode -> Main Control -> ALUOp -> ALU Control    ");
        $display("---------------------------------------------------------------");
        
        // Initialize
        opcode = 0; funct3 = 0; funct7 = 0;

        // --- Test 1: Load Instruction (ld x1, 0(x2)) ---
        // Opcode: 0000011. Funct fields don't matter for Load, but usually 0.
        // Expect: Main Control sets ALUOp=00 (Force ADD). ALU Control outputs ADD (0000).
        opcode = 7'b0000011; funct3 = 3'b011; funct7 = 7'b0000000; // "ld"
        check(4'b0000, 1); // Expect ADD, RegWrite=1

        // --- Test 2: Store Instruction (sd x1, 0(x2)) ---
        // Opcode: 0100011.
        // Expect: Main Control sets ALUOp=00 (Force ADD). ALU Control outputs ADD (0000).
        opcode = 7'b0100011; funct3 = 3'b011; funct7 = 7'b0000000; // "sd"
        check(4'b0000, 0); // Expect ADD, RegWrite=0

        // --- Test 3: Branch Instruction (beq x1, x2, label) ---
        // Opcode: 1100011.
        // Expect: Main Control sets ALUOp=01 (Force SUB). ALU Control outputs SUB (1000).
        opcode = 7'b1100011; funct3 = 3'b000; funct7 = 7'b0000000; // "beq"
        check(4'b1000, 0); // Expect SUB, RegWrite=0

        // --- Test 4: R-Type ADD (add x1, x2, x3) ---
        // Opcode: 0110011. funct3=000, funct7=00.
        // Expect: ALUOp=10. ALU Control sees 000/00 -> ADD (0000).
        opcode = 7'b0110011; funct3 = 3'b000; funct7 = 7'b0000000;
        check(4'b0000, 1); 

        // --- Test 5: R-Type SUB (sub x1, x2, x3) ---
        // Opcode: 0110011. funct3=000, funct7=20 (bit 5 is 1).
        // Expect: ALUOp=10. ALU Control sees 000/20 -> SUB (1000).
        opcode = 7'b0110011; funct3 = 3'b000; funct7 = 7'b0100000;
        check(4'b1000, 1);

        // --- Test 6: R-Type AND (and x1, x2, x3) ---
        // Opcode: 0110011. funct3=111.
        // Expect: ALUOp=10. ALU Control sees 111 -> AND (0111).
        opcode = 7'b0110011; funct3 = 3'b111; funct7 = 7'b0000000;
        check(4'b0111, 1);

        // --- Test 7: R-Type SRA (sra x1, x2, x3) ---
        // Opcode: 0110011. funct3=101, funct7=20.
        // Expect: ALUOp=10. ALU Control sees 101/20 -> SRA (1101 - Your Custom Code).
        opcode = 7'b0110011; funct3 = 3'b101; funct7 = 7'b0100000;
        check(4'b1101, 1);

        // --- Test 8: I-Type ADDI (addi x1, x2, 10) ---
        // Opcode: 0010011. funct3=000.
        // Expect: ALUOp=10. ALU Control sees 000 -> ADD (0000).
        opcode = 7'b0010011; funct3 = 3'b000; funct7 = 7'b0000000;
        check(4'b0000, 1);

        $display("---------------------------------------------------------------");
        $display("Simulation Complete. Passed: %0d / %0d", passed, total);
        if(passed == total) $display("STATUS: SUCCESS");
        else $display("STATUS: FAILED");
        $finish;
    end
endmodule