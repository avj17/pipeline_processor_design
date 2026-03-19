`timescale 1ns / 1ps

module tb_instruction_mem;

    reg clk;
    reg rst;
    reg [63:0] addr;

    wire [31:0] ins;

    instruction_mem uut (
        .clk(clk), 
        .rst(rst), 
        .addr(addr), 
        .ins(ins)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;
        addr = 0;

        $dumpfile("tb_instruction_mem.vcd");
        $dumpvars(0, tb_instruction_mem);

        #10;
        rst = 0; 
       
        addr = 64'd0;
        #10; 
        $display("Time: %0t | Addr: %d | Ins: %h", $time, addr, ins);

        addr = 64'd4;
        #10;
        $display("Time: %0t | Addr: %d | Ins: %h", $time, addr, ins);

        addr = 64'd8;
        #10;
        $display("Time: %0t | Addr: %d | Ins: %h", $time, addr, ins);

        rst = 1;
        #10;
        $display("Time: %0t | Addr: %d | Ins: %h (Should be 0 due to Reset)", $time, addr, ins);
        rst = 0;

        $finish;
    end

endmodule