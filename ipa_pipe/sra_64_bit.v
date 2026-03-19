module sra_64_bit(output [63:0] s, input [63:0] a, input [5:0] b);

    wire [63:0] y;
    wire [63:0] z;

    genvar i;
    generate 
        for(i=0;i<64;i=i+1) begin : stage_1

            wire in0 = a[i];
            wire in1 = (i <= 62) ? a[i+1] : a[63];
            wire in2 = (i <= 61) ? a[i+2] : a[63];
            wire in3 = (i <= 60) ? a[i+3] : a[63];

            mux_4x1 m_stg1(y[i],in0,in1,in2,in3,b[1],b[0]);
        end
    endgenerate

    generate 
        for(i=0;i<64;i=i+1) begin : stage_2

            wire in0 = y[i];
            wire in1 = (i <= 59) ? y[i+4] : a[63];
            wire in2 = (i <= 55) ? y[i+8] : a[63]; //63-8
            wire in3 = (i <= 51) ? y[i+12] : a[63];

            mux_4x1 m_stg1(z[i],in0,in1,in2,in3,b[3],b[2]);
        end
    endgenerate

    generate 
        for(i=0;i<64;i=i+1) begin : stage_3

            wire in0 = z[i];
            wire in1 = (i <= 47) ? z[i+16] : a[63];
            wire in2 = (i <= 31) ? z[i+32] : a[63];
            wire in3 = (i <= 15) ? z[i+48] : a[63];

            mux_4x1 m_stg1(s[i],in0,in1,in2,in3,b[5],b[4]);
        end
    endgenerate

endmodule