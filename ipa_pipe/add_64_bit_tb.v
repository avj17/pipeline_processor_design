`timescale 1ns/1ps

module add_64_bit_tb;

    reg [63:0] a;
    reg [63:0] b;
    reg cin;

    wire [63:0] s;
    wire cout;


    reg [64:0] expected_sum; 
    integer pass_count = 0;
    integer total_tests = 0;

    add_64_bit uut (
        .s(s), 
        .cout(cout), 
        .a(a), 
        .b(b), 
        .cin(cin)
    );

    task check_result;
        input [63:0] in_a;
        input [63:0] in_b;
        input in_cin;
        begin
            a = in_a;
            b = in_b;
            cin = in_cin;
            
          
            expected_sum = a + b + cin;
            
            #10;
            total_tests = total_tests + 1;

            $display("------------------------------------------------------------------");
            $display("Test Case #%0d", total_tests);
            $display("  Input A:  %064b", a);
            $display("  Input B:  %064b", b);
            $display("  Cin:      %b", cin);
            $display("  ------------------------------------------------------------------");
            $display("  Sum (S):  %064b", s);
            $display("  Cout:     %b", cout);

            if ({cout, s} === expected_sum) begin
                pass_count = pass_count + 1;
                $display("  Result:   PASS");
            end else begin
                $display("  Expected: %064b (Bit 64 is Cout)", expected_sum);
                $display("  Result:   FAIL");
            end
        end
    endtask

    initial begin
        $dumpfile("adder_waves.vcd");
        $dumpvars(0, add_64_bit_tb);

        $display("\n==================================================================");
        $display("      Starting 64-bit Adder Binary Testbench      ");
        $display("==================================================================");

        check_result(64'd0, 64'd0, 0);
        check_result(64'd1, 64'd1, 0);
        check_result(64'hFFFFFFFFFFFFFFFF, 64'd1, 0);
        check_result(64'd1, 64'd1, 1);
        check_result(64'hFFFFFFFFFFFFFFFF, 64'hFFFFFFFFFFFFFFFF, 0);
        check_result(64'hAAAAAAAAAAAAAAAA, 64'h5555555555555555, 0);
        #10;
        $display("------------------------------------------------------------------");
        if (pass_count == total_tests) 
             $display("\n FINAL VERDICT: PASS (%0d/%0d Tests Passed)\n", pass_count, total_tests);
        else 
             $display("\n FINAL VERDICT: FAIL (%0d/%0d Tests Passed)\n", pass_count, total_tests);
        $finish;
    end

endmodule