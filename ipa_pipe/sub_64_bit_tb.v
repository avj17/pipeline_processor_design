`timescale 1ns/1ps
`include "sub_64_bit.v"
`include "xor_64_bit.v"
`include "add_64_bit.v"

module sub_64_bit_tb;

    reg [63:0] a;
    reg [63:0] b;

    wire [63:0] y;
    wire cout;

    reg [63:0] expected_diff;
    integer pass_count = 0;
    integer total_tests = 0;

    sub_64_bit uut (
        .y(y), 
        .cout(cout), 
        .a(a), 
        .b(b)
    );

    task check_result;
        input [63:0] in_a;
        input [63:0] in_b;
        begin
            a = in_a;
            b = in_b;
            
            expected_diff = a - b;
            
            #10;
            total_tests = total_tests + 1;

            $display("------------------------------------------------------------------");
            $display("Test Case #%0d", total_tests);
            $display("  Input A:  %064b", a);
            $display("  Input B:  %064b", b);
            $display("  ------------------------------------------------------------------");
            $display("  Expected: %064b", expected_diff);
            $display("  Actual:   %064b", y);

            if (y === expected_diff) begin
                pass_count = pass_count + 1;
                $display("  Result:   PASS");
            end else begin
                $display("  Result:   FAIL");
                if (expected_diff == y + 1)
                    $display("  HINT: Your result is off by 1. Did you set cin to 1'b1?");
            end
        end
    endtask

    initial begin
        $dumpfile("sub_waves.vcd");
        $dumpvars(0, sub_64_bit_tb);

        $display("\n==================================================================");
        $display("       Starting 64-bit Subtractor Binary Testbench       ");
        $display("==================================================================");

        check_result(64'd100, 64'd50);

        check_result(64'd12345, 64'd12345);

        check_result(64'd10, 64'd20);

        check_result(64'hFFFFFFFFFFFFFFFF, 64'd1);

        check_result(64'hDEADBEEFCAFEBABE, 64'h00000000CAFEBABE);

        #10;
        $display("------------------------------------------------------------------");
        if (pass_count == total_tests) 
             $display("\n FINAL VERDICT: PASS (%0d/%0d Tests Passed)\n", pass_count, total_tests);
        else 
             $display("\n FINAL VERDICT: FAIL (%0d/%0d Tests Passed)\n", pass_count, total_tests);
        $finish;
    end

endmodule