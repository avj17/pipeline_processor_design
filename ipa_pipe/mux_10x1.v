module mux_2x1(output y,input a,input b , input s);
    wire t1,t2,sb;
    not g0 (sb,s);
    and g1 (t1,a,sb);
    and g2 (t2,b,s);
    or g3 (y,t1,t2);  
endmodule

module mux_4x1(output y, input a, input b , input c , input d , input s1 , input s0);
    wire y1,y2;
    mux_2x1 m0 (y1,a,b,s0);
    mux_2x1 m1 (y2,c,d,s0);
    mux_2x1 m2 (y,y1,y2,s1);
endmodule

module mux_10x1 (output y,input add,input sub,input xo,input o,input an,input sll,input srl,input sra, input slt, input sltu,
input s3,input s2,input s1,input s0);
    wire y0,y1,y2,y3;
    mux_4x1 m0 (y0,add,sll,slt,sltu,s1,s0);
    mux_4x1 m1 (y1,xo,srl,o,an,s1,s0);
    mux_4x1 m2 (y2,sub,sra,1'b0,1'b0,s1,s0);
    mux_4x1 m3 (y,y0,y1,y2,y2,s3,s2);
endmodule