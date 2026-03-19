`timescale 1ns / 1ps

module register_file_tb;

    // Inputs
    reg clk;
    reg reset;
    reg [4:0] read_reg1;
    reg [4:0] read_reg2;
    reg [4:0] write_reg;
    reg [63:0] write_data;
    reg reg_write_en;

    // Outputs
    wire [63:0] read_data1;
    wire [63:0] read_data2;

    // Instantiate the Unit Under Test (UUT)
    register_file uut (
        .clk(clk), 
        .reset(reset), 
        .read_reg1(read_reg1), 
        .read_reg2(read_reg2), 
        .write_reg(write_reg), 
        .write_data(write_data), 
        .reg_write_en(reg_write_en), 
        .read_data1(read_data1), 
        .read_data2(read_data2)
    );

    // Clock Generation (10ns period)
    always #5 clk = ~clk;

    initial begin
        // 1. Initialize Inputs
        clk = 0;
        reset = 1;
        read_reg1 = 0;
        read_reg2 = 0;
        write_reg = 0;
        write_data = 0;
        reg_write_en = 0;
        
        // Setup Waveform
        $dumpfile("rf_test.vcd");
        $dumpvars(0, register_file_tb);

        // 2. Apply Reset
        #10;
        reset = 0;
        
        // --- Test Case 1: Write to x1 ---
        // We want to store 0xDEADBEEF into Register 1
        #10;
        write_reg = 5'd1;           // Target: x1
        write_data = 64'hDEADBEEF;  // Data: DEADBEEF
        reg_write_en = 1;           // Enable Write
        
        #10; // Wait for Clock Edge
        reg_write_en = 0; // Disable Write
        
        // --- Test Case 2: Read x1 ---
        // Now we ask: "What is in x1?"
        read_reg1 = 5'd1; 
        #1; // Wait 1ns for logic
        $display("Test 2: Read x1. Expected: DEADBEEF, Got: %h", read_data1);

        // --- Test Case 3: Write to x2 ---
        // Store 0xCAFEBABE into Register 2
        #9;
        write_reg = 5'd2;
        write_data = 64'hCAFEBABE;
        reg_write_en = 1;
        
        #10; // Wait for Clock Edge
        reg_write_en = 0;

        // --- Test Case 4: Read x1 and x2 at same time ---
        read_reg1 = 5'd1;
        read_reg2 = 5'd2;
        #1;
        $display("Test 4: Read x1=%h, x2=%h", read_data1, read_data2);

        // --- Test Case 5: Try to Write to x0 (Should fail) ---
        #9;
        write_reg = 5'd0;       // Target: x0
        write_data = 64'hFFFF;  // Data: FFFF
        reg_write_en = 1;
        
        #10;
        reg_write_en = 0;
        read_reg1 = 5'd0;       // Read x0
        #1;
        $display("Test 5: Read x0. Expected: 0, Got: %h", read_data1);

        // --- Test Case 6: Generate the File ---
        // Call the task to create registers.txt
        uut.dump_registers(10); 
        $display("Registers dumped to registers.txt");

        $finish;
    end
endmodule