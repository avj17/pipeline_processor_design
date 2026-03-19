module data_mem(input clk,input  reset,input[63:0] address,input[63:0] write_data,input Mem_Read,
                input Mem_Write ,output reg [63:0] read_data);


    reg[7:0] memory [0:1023];
    integer i;
    always @ (*) begin
        if(Mem_Read) begin
            read_data = {memory[address[9:0]],   memory[address[9:0]+1], 
                        memory[address[9:0]+2], memory[address[9:0]+3], 
                        memory[address[9:0]+4], memory[address[9:0]+5], 
                        memory[address[9:0]+6], memory[address[9:0]+7]};
        end
        else begin
            read_data = 64'b0; 
        end
    end


    always @ (posedge clk or posedge reset) begin
        if(reset) begin
            for (i=0;i<1024;i++) begin
                memory[i] <= 8'b0;
            end
        end
        else begin
            if(Mem_Write) begin
                memory[address[9:0]] <= write_data[63:56];
                memory[address[9:0] + 1] <= write_data[55:48];
                memory[address[9:0] + 2] <= write_data[47:40];
                memory[address[9:0] + 3] <= write_data[39:32];
                memory[address[9:0] + 4] <= write_data[31:24];
                memory[address[9:0] + 5] <= write_data[23:16];
                memory[address[9:0] + 6] <= write_data[15:8];
                memory[address[9:0] + 7] <= write_data[7:0];
            end
        end
    end

    task dump_memory;
        integer f;
        begin
            f = $fopen("data_mem.txt", "w");
            for (i = 0; i < 1024; i = i + 1) begin
                $fwrite(f,"%h\n",
                    memory[i]);
            end
            $fclose(f);
            $display("Data Memory dumped to data_mem.txt");
        end
    endtask
endmodule