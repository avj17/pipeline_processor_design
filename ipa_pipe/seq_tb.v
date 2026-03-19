`timescale 1ns / 1ps
`include "seq.v"
module seq_tb;

    // 1. Signals
    reg clk;
    reg reset;

    // 2. Instantiate the Top-Level Processor
    seq uut (
        .clk(clk),
        .reset(reset)
    );

    // 3. Clock Generation (10ns period)
    initial begin
        clk = 0;
        forever #5 clk = ~clk; 
    end

    // 4. Main Test Sequence (Reset and Timeout)
    initial begin
        // Start with reset HIGH
        reset = 1;
        
        // Wait 10ns, then drop reset to start the processor
        #10 reset = 0;
        
        // --- SAFETY NET ---
        // If the TA runs a program with an infinite loop, this stops Vivado/ModelSim
        // from hanging your PC forever. It forces a quit after 2000ns.
        #2000;
        $display(" [TB] ERROR: Timeout reached. Simulation force-quit.");
        $finish;
    end

    // 5. The "Graceful Exit" Watcher
    always @(posedge clk) begin
        // We peek inside your `seq.v` to look at the `done_flag` you made.
        // Once your auto-dumper locks that flag, the testbench knows it can safely end.
        if (uut.done_flag === 1'b1) begin
            #5; // Wait one extra half-cycle just to ensure file I/O completes safely
            $display(" [TB] Detected Auto-Dump completion. Ending simulation gracefully.");
            $finish;
        end
    end

endmodule