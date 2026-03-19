`timescale 1ns/1ps

module slt_64_bit_tb;

    reg signed [63:0] a, b; 
    wire [63:0] s;
    integer pass_count = 0;
    integer total_tests = 0;

    slt_64_bit uut (
        .s(s), 
        .a(a), 
        .b(b)
    );

    task check;
        input [63:0] in_a, in_b;
        input expected; 
        begin
            total_tests = total_tests + 1;
            a = in_a;
            b = in_b;
            #10;
            
            if (s[0] === expected && s[63:1] == 63'd0) begin
                pass_count = pass_count + 1;
                $display("[PASS]");
                $display("  A (Bin): %b", a);
                $display("  B (Bin): %b", b);
                $display("  Result : %h (LSB=%b)", s, s[0]);
                $display("---------------------------------------------------------------");
            end else begin
                $display("[FAIL]");
                $display("  A (Bin): %b", a);
                $display("  B (Bin): %b", b);
                $display("  Exp LSB: %b", expected);
                $display("  Got Res: %h", s);
                $display("---------------------------------------------------------------");
            end
        end
    endtask

    initial begin
        $dumpfile("slt_waves.vcd");
        $dumpvars(0, slt_64_bit_tb);
        
        $display("\n===============================================================");
        $display("       Testing 64-bit SLT (Binary Inputs & Overflow)");
        $display("===============================================================\n");

        check(64'd10, 64'd20, 1'b1); 

        check(64'h8000000000000000, 64'd1, 1'b1);

        check(64'h7FFFFFFFFFFFFFFF, -64'd1, 1'b0);

        $display("Passed %0d / %0d tests", pass_count, total_tests);
        $finish;
    end

endmodule