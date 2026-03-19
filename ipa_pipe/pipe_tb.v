`timescale 1ns / 1ps
`include "pipe.v"

module pipe_tb;

    reg clk;
    reg reset;

    pipe UUT (
        .clk(clk),
        .reset(reset)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("pipeline_waves.vcd");
        $dumpvars(0, pipe_tb);

        clk = 0;
        reset = 1;

        #20; 
        reset = 0;
        #10000; 
        $finish;
    end

endmodule