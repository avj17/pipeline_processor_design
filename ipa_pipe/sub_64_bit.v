
module sub_64_bit(output [63:0] y,output cout , output overflow, input [63:0] a, input [63:0] b);

    wire [63:0] z;
    xor_64_bit m0(z,b, 64'hFFFFFFFFFFFFFFFF);
    
    add_64_bit m1(y,cout,overflow,a,z,1'b1);

endmodule