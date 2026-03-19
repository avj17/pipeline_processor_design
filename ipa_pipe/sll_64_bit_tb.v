`timescale 1ns/1ps

module sll_64_bit_tb;

    reg [63:0] a;
    reg [5:0] b;
    wire [63:0] s;
    wire overflow_sll;

    integer pass_count = 0;
    integer total_tests = 0;

    sll_64_bit uut (.s(s), .overflow_sll(overflow_sll), .a(a), .b(b));

    task check;
        input [63:0] in_a;
        input [5:0]  shift;
        input [63:0] exp_s;
        input        exp_ov;
        begin
            total_tests = total_tests + 1;
            a = in_a; b = shift;
            #10;
            if (s === exp_s && overflow_sll === exp_ov) begin
                pass_count = pass_count + 1;
                $display("[PASS] Shift %2d | A[63]=%b -> S[63]=%b | Ov=%b", 
                          shift, a[63], s[63], overflow_sll);
            end else begin
                $display("[FAIL] Shift %2d", shift);
                $display("  Input: %h (Sign %b)", a, a[63]);
                $display("  Exp:   %h | Ov=%b", exp_s, exp_ov);
                $display("  Got:   %h | Ov=%b", s, overflow_sll);
            end
        end
    endtask

    initial begin
        $dumpfile("sll_waves.vcd");
        $dumpvars(0, sll_64_bit_tb);
        
        $display("\n========================================");
        $display("   Testing 64-bit SLL (Shift Left)");
        $display("========================================\n");

        check(64'd1, 6'd4, 64'd16, 0);

        check(64'd1, 6'd63, 64'h8000000000000000, 1);

        check(64'h4000000000000000, 6'd1, 64'h8000000000000000, 1);

        check(64'hC000000000000000, 6'd2, 64'd0, 1);

        check(64'hFFFFFFFFFFFFFFFF, 6'd0, 64'hFFFFFFFFFFFFFFFF, 0);

        $display("\n========================================");
        $display("Passed %0d / %0d tests", pass_count, total_tests);
        $finish;
    end
endmodule