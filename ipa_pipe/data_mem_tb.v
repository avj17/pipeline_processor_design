`timescale 1ns / 1ps

module data_mem_tb;

    // Inputs
    reg clk;
    reg reset;
    reg [63:0] address;
    reg [63:0] write_data;
    reg Mem_Read;
    reg Mem_Write;

    // Outputs
    wire [63:0] read_data;

    // Stats
    integer passed = 0;
    integer total = 0;

    // Instantiate UUT
    data_mem uut (
        .clk(clk), 
        .reset(reset), 
        .address(address), 
        .write_data(write_data), 
        .Mem_Read(Mem_Read), 
        .Mem_Write(Mem_Write), 
        .read_data(read_data)
    );

    // Clock (10ns period)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Check Task
    task check;
        input [63:0] expected;
        input [8*20:1] name;
        begin
            total = total + 1;
            #1; // Wait for combinational logic
            if (read_data === expected) begin
                $display("[%0t ns] PASS: %s | Got: %h", $time, name, read_data);
                passed = passed + 1;
            end else begin
                $display("[%0t ns] FAIL: %s", $time, name);
                $display("    Expected: %h", expected);
                $display("    Actual:   %h", read_data);
            end
        end
    endtask

    // Main Test
    initial begin
        // Init
        reset = 1; Mem_Read = 0; Mem_Write = 0; address = 0; write_data = 0;
        
        $display("---------------------------------------");
        $display("      Timing-Aware Memory Test         ");
        $display("---------------------------------------");

        // Reset
        #12 reset = 0;

        // --- TEST 1: Write 64-bit Data ---
        // We write 0x1122334455667788 to Address 100
        @(negedge clk);
        address = 64'd100;
        write_data = 64'h1122334455667788;
        Mem_Write = 1;
        $display("[%0t ns] Writing 0x1122334455667788 to Addr 100", $time);

        @(posedge clk); // Write happens here
        #1;
        Mem_Write = 0;

        // --- TEST 2: Read Back ---
        #5; 
        Mem_Read = 1;
        address = 64'd100;
        check(64'h1122334455667788, "Read Addr 100");

        // --- TEST 3: Partial Overwrite (Optional Check) ---
        // Let's write a new value to Address 101 (offset by 1 byte)
        // This simulates unaligned access or just seeing byte updates.
        // NOTE: Your memory module writes 64 bits at once, so writing to 
        // Addr 101 will overwrite bytes 101 through 108.
        
        // --- Summary ---
        $display("---------------------------------------");
        $display("Passed: %0d / %0d", passed, total);
        
        if (passed == total) $display("STATUS: SUCCESS");
        else $display("STATUS: FAILED");
        
        // Dump the memory
        // You should look at data_mem.txt around address 100.
        // You will see:
        // @100: 11
        // @101: 22
        // @102: 33 ... and so on.
        uut.dump_memory();
        
        $finish;
    end

endmodule