`timescale 1ns/1ps
`include "sra_64_bit.v"
`include "mux_10x1.v"

module sra_64_bit_tb;

    reg [63:0] a;
    reg [5:0] b;
    wire [63:0] s;

    integer pass_count = 0;
    integer total_tests = 0;

    sra_64_bit uut (
        .s(s), 
        .a(a), 
        .b(b)
    );

    task check;
        input [63:0] in_a;
        input [5:0]  shift_amt;
        input [63:0] expected_s;
        begin
            total_tests = total_tests + 1;
            a = in_a;
            b = shift_amt;
            #10;

            if (s === expected_s) begin
                pass_count = pass_count + 1;
                $display("[PASS] Shift %2d | A[63]=%b -> S[63]=%b", 
                          shift_amt, a[63], s[63]);
            end else begin
                $display("[FAIL] Shift %2d", shift_amt);
                $display("  Input:    %h", a);
                $display("  Expected: %h", expected_s);
                $display("  Got:      %h", s);
            end
        end
    endtask

    initial begin
        $dumpfile("sra_waves.vcd");
        $dumpvars(0, sra_64_bit_tb);
        
        $display("\n========================================");
        $display("   Testing 64-bit SRA (Shift Right Arith)");
        $display("========================================\n");

        check(64'h00000000000000F0, 6'd4, 64'h000000000000000F);

        check(64'hFFFFFFFFFFFFFFF0, 6'd4, 64'hFFFFFFFFFFFFFFFF);

        check(64'h8000000000000000, 6'd1, 64'hC000000000000000);

        check(64'h8000000000000000, 6'd63, 64'hFFFFFFFFFFFFFFFF);

        check(64'hABCDEF1234567890, 6'd0, 64'hABCDEF1234567890);

        $display("\n========================================");
        $display("TESTS COMPLETED: %0d / %0d Passed", pass_count, total_tests);
        $display("========================================");
        $finish;
    end

endmodule