module sltu_64_bit (output [63:0] s, input [63:0] a,input [63:0]b);

    wire cout,overflow;
    wire [63:0] y;
    sub_64_bit m0(y,cout,overflow,a,b);
    
    genvar i;
    generate
        for (i = 1 ; i < 64 ;i = i + 1) begin : slt
            assign s[i] = 1'b0;
        end
    endgenerate

    not m1(s[0],cout);

endmodule