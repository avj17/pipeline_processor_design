`timescale 1ns/1ps

module srl_64_bit_tb;

    reg [63:0] a;
    reg [5:0] b;
    wire [63:0] s;
    wire overflow_srl;

    integer pass_count = 0;
    integer total_tests = 0;

    srl_64_bit uut (
        .s(s), 
        .overflow_srl(overflow_srl), 
        .a(a), 
        .b(b)
    );

    task check;
        input [63:0] in_a;
        input [5:0]  shift_amt;
        input [63:0] expected_s;
        input        expected_ov;
        begin
            total_tests = total_tests + 1;
            a = in_a;
            b = shift_amt;
            #10;

            if (s === expected_s && overflow_srl === expected_ov) begin
                pass_count = pass_count + 1;
                $display("[PASS] Shift %2d | Input MSB=%b", shift_amt, a[63]);
            end else begin
                $display("[FAIL] Shift %2d", shift_amt);
                $display("  Input:    %h (MSB=%b)", a, a[63]);
                $display("  Expected: %h | Ov=%b", expected_s, expected_ov);
                $display("  Got:      %h | Ov=%b", s, overflow_srl);
            end
        end
    endtask

    initial begin
        $dumpfile("srl_waves.vcd");
        $dumpvars(0, srl_64_bit_tb);
        
        $display("\n========================================");
        $display("   Testing 64-bit SRL (Shift Right Logical)");
        $display("   Note: Checks TA's Overflow Rules");
        $display("========================================\n");

        check(64'h000000000000000F, 6'd0, 64'h000000000000000F, 0);

        check(64'h00000000000000F0, 6'd4, 64'h000000000000000F, 0);

        check(64'h8000000000000000, 6'd1, 64'h4000000000000000, 1);

        check(64'hFFFFFFFFFFFFFFFF, 6'd63, 64'h0000000000000001, 1);

        check(64'h8000000000000000, 6'd0, 64'h8000000000000000, 0);

        $display("\n========================================");
        $display("TESTS COMPLETED: %0d / %0d Passed", pass_count, total_tests);
        $display("========================================");
        $finish;
    end

endmodule