module sll_64_bit(output [63:0] s,output overflow_sll, input [63:0] a, input [5:0] b);

    wire [63:0] y; 
    wire [63:0] z; 

    genvar i;
    generate
        for (i = 0; i < 64; i = i + 1) begin : stage_1
            
            wire in0 = a[i];
            wire in1 = (i >= 1) ? a[i-1] : 1'b0; 
            wire in2 = (i >= 2) ? a[i-2] : 1'b0;
            wire in3 = (i >= 3) ? a[i-3] : 1'b0;

            mux_4x1 m_stg1 (y[i], in0, in1, in2, in3, b[1], b[0]);
        end
    endgenerate
    
    generate
        for (i = 0; i < 64; i = i + 1) begin : stage_2
            wire in0 = y[i];
            wire in1 = (i >= 4)  ? y[i-4]  : 1'b0;
            wire in2 = (i >= 8)  ? y[i-8]  : 1'b0;
            wire in3 = (i >= 12) ? y[i-12] : 1'b0;

            mux_4x1 m_stg2 (z[i], in0, in1, in2, in3, b[3], b[2]);
        end
    endgenerate

    generate
        for (i = 0; i < 64; i = i + 1) begin : stage_3
            wire in0 = z[i];
            wire in1 = (i >= 16) ? z[i-16] : 1'b0;
            wire in2 = (i >= 32) ? z[i-32] : 1'b0;
            wire in3 = (i >= 48) ? z[i-48] : 1'b0;

            mux_4x1 m_stg3 (s[i], in0, in1, in2, in3, b[5], b[4]);
        end
    endgenerate

    xor x_over(overflow_sll,a[63],s[63]);

endmodule