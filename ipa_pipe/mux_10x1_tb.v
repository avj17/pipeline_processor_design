`timescale 1ns/1ps
`include "mux_10x1.v"

module mux_10x1_tb;

    // Inputs
    reg add, sub, xo, o, an;
    reg sll, srl, sra, slt, sltu;
    reg s3, s2, s1, s0;

    // Output
    wire y;

    // Internal loop variable
    integer tests_passed = 0;
    integer total_tests = 0;

    // Instantiate the Unit Under Test (UUT)
    mux_10x1 uut (
        .y(y), 
        .add(add), .sub(sub), .xo(xo), .o(o), .an(an), 
        .sll(sll), .srl(srl), .sra(sra), .slt(slt), .sltu(sltu), 
        .s3(s3), .s2(s2), .s1(s1), .s0(s0)
    );

    // -------------------------------------------------------------------
    // Task: Verify a Single Channel
    // -------------------------------------------------------------------
    task verify_channel;
        input [3:0] select_code;
        input [8*10:1] channel_name; // String for printing
        begin
            total_tests = total_tests + 1;
            
            // 1. Set Select Lines
            {s3, s2, s1, s0} = select_code;

            // 2. Set ALL data inputs to 0
            add=0; sub=0; xo=0; o=0; an=0;
            sll=0; srl=0; sra=0; slt=0; sltu=0;
            
            #5; // Wait for logic to settle
            
            // CHECK 1: Output should be 0
            if (y !== 0) begin
                $display("FAIL: Case %s (%b) - Expected 0, Got %b", channel_name, select_code, y);
            end else begin
                // 3. Set ONLY the target input to 1
                case (select_code)
                    4'b0000: add = 1;
                    4'b0001: sll = 1;
                    4'b0010: slt = 1;
                    4'b0011: sltu = 1;
                    4'b0100: xo = 1;
                    4'b0101: srl = 1;
                    4'b0110: o = 1;
                    4'b0111: an = 1;
                    4'b1000: sub = 1;
                    4'b1101: sra = 1; // The Special Case
                    default: $display("Error: Unknown code in testbench task");
                endcase

                #5; // Wait
                
                // CHECK 2: Output should be 1
                if (y === 1) begin
                    $display("PASS: Case %s (%b) verified.", channel_name, select_code);
                    tests_passed = tests_passed + 1;
                end else begin
                    $display("FAIL: Case %s (%b) - Expected 1, Got %b", channel_name, select_code, y);
                end
            end
        end
    endtask

    // -------------------------------------------------------------------
    // Main Test Block
    // -------------------------------------------------------------------
    initial begin
        $dumpfile("mux_waves.vcd");
        $dumpvars(0, mux_10x1_tb);

        $display("\n==============================================");
        $display("      Testing 10x1 Mux Operation");
        $display("==============================================\n");

        // --- Group 0 Tests ---
        verify_channel(4'b0000, "ADD ");
        verify_channel(4'b0001, "SLL ");
        verify_channel(4'b0010, "SLT ");
        verify_channel(4'b0011, "SLTU");

        // --- Group 1 Tests ---
        verify_channel(4'b0100, "XOR ");
        verify_channel(4'b0101, "SRL ");
        verify_channel(4'b0110, "OR  ");
        verify_channel(4'b0111, "AND ");

        // --- Group 2/3 Tests (Sub & SRA) ---
        verify_channel(4'b1000, "SUB ");

        $display("\n--- Testing Unusual Case (SRA) ---");
        verify_channel(4'b1101, "SRA ");

        $display("\n==============================================");
        $display("Tests Completed: %0d/%0d Passed", tests_passed, total_tests);
        $display("==============================================\n");
        $finish;
    end

endmodule