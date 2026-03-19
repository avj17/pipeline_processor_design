`timescale 1ns/1ps

module sltu_64_bit_tb;

    reg [63:0] a, b;

    wire [63:0] s;

    integer pass_count = 0;
    integer total_tests = 0;

    sltu_64_bit uut (
        .s(s), 
        .a(a), 
        .b(b)
    );

    task check;
        input [63:0] in_a;
        input [63:0] in_b;
        input        expected_bool;
        begin
            total_tests = total_tests + 1;
            a = in_a;
            b = in_b;
            #10;

            if (s[0] === expected_bool && s[63:1] == 63'd0) begin
                pass_count = pass_count + 1;
                $display("[PASS] %h < %h ? -> %b", a, b, s[0]);
            end else begin
                $display("[FAIL] %h < %h", a, b);
                $display("  Expected: %b", expected_bool);
                $display("  Got:      %b (Full Word: %h)", s[0], s);
            end
        end
    endtask

    initial begin
        $dumpfile("sltu_waves.vcd");
        $dumpvars(0, sltu_64_bit_tb);
        
        $display("\n========================================");
        $display("   Testing 64-bit SLTU (Unsigned Set Less Than)");
        $display("========================================\n");

        check(64'd10, 64'd20, 1);

        check(64'd20, 64'd10, 0);

        check(64'd10, 64'd10, 0);

        check(64'hFFFFFFFFFFFFFFFF, 64'd1, 0);

        check(64'd0, 64'd1, 1);
        
        check(64'd1, 64'd0, 0);

        check(64'h8000000000000000, 64'h7FFFFFFFFFFFFFFF, 0);

        $display("\n========================================");
        $display("TESTS COMPLETED: %0d / %0d Passed", pass_count, total_tests);
        $display("========================================");
        $finish;
    end

endmodule