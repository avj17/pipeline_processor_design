`timescale 1ns / 1ps

module imm_gen_tb;

    // --- Inputs ---
    reg [31:0] ins;

    // --- Outputs ---
    wire [63:0] imm_out;

    // --- Statistics ---
    integer passed = 0;
    integer total = 0;
    integer errors = 0;

    // --- Instantiate Unit Under Test (UUT) ---
    imm_gen uut (
        .ins(ins), 
        .imm_out(imm_out)
    );

    // =================================================================
    //  GOLDEN MODEL TASKS
    // =================================================================

    // 1. I-Type (Standard)
    task test_i_type;
        input [31:0] k; 
        reg [11:0] rnd_imm;
        reg [63:0] expected;
        begin
            rnd_imm = $random;
            // Opcode 0010011 (addi) -> Imm is ins[31:20]
            ins = {rnd_imm, 5'd0, 3'd0, 5'd0, 7'b0010011};
            expected = {{52{rnd_imm[11]}}, rnd_imm};
            #1; check(expected, "I-Type");
        end
    endtask

    // 2. S-Type (Standard)
    task test_s_type;
        input [31:0] k;
        reg [11:0] rnd_imm;
        reg [63:0] expected;
        begin
            rnd_imm = $random;
            // Opcode 0100011 (store)
            // S-Type splits immediate: ins[31:25] = imm[11:5], ins[11:7] = imm[4:0]
            ins = {rnd_imm[11:5], 5'd0, 5'd0, 3'd0, rnd_imm[4:0], 7'b0100011};
            expected = {{52{rnd_imm[11]}}, rnd_imm};
            #1; check(expected, "S-Type");
        end
    endtask

    // 3. B-Type (STANDARD SCRAMBLING - Unshifted)
    task test_b_type;
        input [31:0] k;
        reg [11:0] rnd_imm; // Represents bits 12 down to 1 (unshifted)
        reg [63:0] expected;
        begin
            rnd_imm = $random;
            
            // Opcode 1100011 (branch)
            // We must CONSTRUCT the scrambled instruction from our random value
            // rnd_imm[11] = bit 12 (Sign) -> goes to ins[31]
            // rnd_imm[10] = bit 11        -> goes to ins[7]
            // rnd_imm[9:4] = bits 10:5    -> goes to ins[30:25]
            // rnd_imm[3:0] = bits 4:1     -> goes to ins[11:8]
            
            ins = {
                rnd_imm[11],    // ins[31]
                rnd_imm[9:4],   // ins[30:25]
                5'd0,           // rs2
                5'd0,           // rs1
                3'd0,           // funct3
                rnd_imm[3:0],   // ins[11:8]
                rnd_imm[10],    // ins[7]
                7'b1100011      // opcode
            };
            
            // Expected: Just the 12-bit value sign extended (we do not shift in TB)
            expected = {{52{rnd_imm[11]}}, rnd_imm};

            #1; check(expected, "B-Type (Standard)");
        end
    endtask

    // 4. U-Type (Standard)
    task test_u_type;
        input [31:0] k;
        reg [19:0] rnd_imm;
        reg [63:0] expected;
        begin
            rnd_imm = $random;
            // Opcode 0110111 (lui) -> Imm is ins[31:12]
            ins = {rnd_imm, 5'd0, 7'b0110111};
            expected = {{32{rnd_imm[19]}}, rnd_imm, 12'b0};
            #1; check(expected, "U-Type");
        end
    endtask

    // 5. J-Type (STANDARD SCRAMBLING - Unshifted)
    task test_j_type;
        input [31:0] k;
        reg [19:0] j_imm; // Represents bits 20 down to 1
        reg [63:0] expected;
        begin
            j_imm = $random;
            
            // Opcode 1101111 (jal)
            // We must CONSTRUCT the scrambled instruction
            // j_imm[19] = bit 20 (Sign) -> goes to ins[31]
            // j_imm[18:11] = bits 19:12 -> goes to ins[19:12]
            // j_imm[10] = bit 11        -> goes to ins[20]
            // j_imm[9:0] = bits 10:1    -> goes to ins[30:21]
            
            ins = {
                j_imm[19],      // ins[31]
                j_imm[9:0],     // ins[30:21]
                j_imm[10],      // ins[20]
                j_imm[18:11],   // ins[19:12]
                5'd0,           // rd
                7'b1101111      // opcode
            };
            
            // Expected: The 20-bit value sign extended
            expected = {{44{j_imm[19]}}, j_imm};
            
            #1; check(expected, "J-Type (Standard)");
        end
    endtask

    // =================================================================
    //  CHECKER
    // =================================================================
    task check;
        input [63:0] expected;
        input [8*25:1] type_name;
        begin
            total = total + 1;
            if (imm_out !== expected) begin
                $display("FAIL [Test %0d] %s", total, type_name);
                $display("  Ins:      %h", ins);
                $display("  Expected: %h", expected);
                $display("  Actual:   %h", imm_out);
                errors = errors + 1;
            end else begin
                passed = passed + 1;
            end
        end
    endtask

    // =================================================================
    //  MAIN
    // =================================================================
    integer i;
    initial begin
        $display("---------------------------------------------------");
        $display("   IMMEDIATE GENERATOR TEST (Standard RISC-V)    ");
        $display("---------------------------------------------------");

        for (i=0; i<20; i=i+1) test_i_type(i);
        for (i=0; i<20; i=i+1) test_s_type(i);
        for (i=0; i<20; i=i+1) test_b_type(i);
        for (i=0; i<20; i=i+1) test_u_type(i);
        for (i=0; i<20; i=i+1) test_j_type(i);

        $display("---------------------------------------------------");
        $display("Tested: %0d | Passed: %0d | Failed: %0d", total, passed, errors);
        
        if (passed == total) 
            $display("STATUS: SUCCESS");
        else 
            $display("STATUS: FAILED");
        $finish;
    end

endmodule