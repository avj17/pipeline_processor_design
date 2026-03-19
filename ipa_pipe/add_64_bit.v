module add_1bit(output s,output cout,input a , input b , input cin);

    wire y1,y2,y3;
    xor g0(y1,a,b);
    xor g1(s,y1,cin);
    and g2(y2,a,b);
    and g3(y3,y1,cin);
    or g4(cout,y2,y3);

endmodule

module add_64_bit (output [63:0] s,output cout,output overflow,input [63:0] a,input [63:0] b,input cin);

    wire [63:1] c;

    add_1bit m0 (s[0], c[1], a[0], b[0], cin);
    add_1bit m1 (s[1], c[2], a[1], b[1], c[1]);
    add_1bit m2 (s[2], c[3], a[2], b[2], c[2]);
    add_1bit m3 (s[3], c[4], a[3], b[3], c[3]);
    add_1bit m4 (s[4], c[5], a[4], b[4], c[4]);
    add_1bit m5 (s[5], c[6], a[5], b[5], c[5]);
    add_1bit m6 (s[6], c[7], a[6], b[6], c[6]);
    add_1bit m7 (s[7], c[8], a[7], b[7], c[7]);
    add_1bit m8 (s[8], c[9], a[8], b[8], c[8]);
    add_1bit m9 (s[9], c[10], a[9], b[9], c[9]);
    add_1bit m10 (s[10], c[11], a[10], b[10], c[10]);
    add_1bit m11 (s[11], c[12], a[11], b[11], c[11]);
    add_1bit m12 (s[12], c[13], a[12], b[12], c[12]);
    add_1bit m13 (s[13], c[14], a[13], b[13], c[13]);
    add_1bit m14 (s[14], c[15], a[14], b[14], c[14]);
    add_1bit m15 (s[15], c[16], a[15], b[15], c[15]);
    add_1bit m16 (s[16], c[17], a[16], b[16], c[16]);
    add_1bit m17 (s[17], c[18], a[17], b[17], c[17]);
    add_1bit m18 (s[18], c[19], a[18], b[18], c[18]);
    add_1bit m19 (s[19], c[20], a[19], b[19], c[19]);
    add_1bit m20 (s[20], c[21], a[20], b[20], c[20]);
    add_1bit m21 (s[21], c[22], a[21], b[21], c[21]);
    add_1bit m22 (s[22], c[23], a[22], b[22], c[22]);
    add_1bit m23 (s[23], c[24], a[23], b[23], c[23]);
    add_1bit m24 (s[24], c[25], a[24], b[24], c[24]);
    add_1bit m25 (s[25], c[26], a[25], b[25], c[25]);
    add_1bit m26 (s[26], c[27], a[26], b[26], c[26]);
    add_1bit m27 (s[27], c[28], a[27], b[27], c[27]);
    add_1bit m28 (s[28], c[29], a[28], b[28], c[28]);
    add_1bit m29 (s[29], c[30], a[29], b[29], c[29]);
    add_1bit m30 (s[30], c[31], a[30], b[30], c[30]);
    add_1bit m31 (s[31], c[32], a[31], b[31], c[31]);
    add_1bit m32 (s[32], c[33], a[32], b[32], c[32]);
    add_1bit m33 (s[33], c[34], a[33], b[33], c[33]);
    add_1bit m34 (s[34], c[35], a[34], b[34], c[34]);
    add_1bit m35 (s[35], c[36], a[35], b[35], c[35]);
    add_1bit m36 (s[36], c[37], a[36], b[36], c[36]);
    add_1bit m37 (s[37], c[38], a[37], b[37], c[37]);
    add_1bit m38 (s[38], c[39], a[38], b[38], c[38]);
    add_1bit m39 (s[39], c[40], a[39], b[39], c[39]);
    add_1bit m40 (s[40], c[41], a[40], b[40], c[40]);
    add_1bit m41 (s[41], c[42], a[41], b[41], c[41]);
    add_1bit m42 (s[42], c[43], a[42], b[42], c[42]);
    add_1bit m43 (s[43], c[44], a[43], b[43], c[43]);
    add_1bit m44 (s[44], c[45], a[44], b[44], c[44]);
    add_1bit m45 (s[45], c[46], a[45], b[45], c[45]);
    add_1bit m46 (s[46], c[47], a[46], b[46], c[46]);
    add_1bit m47 (s[47], c[48], a[47], b[47], c[47]);
    add_1bit m48 (s[48], c[49], a[48], b[48], c[48]);
    add_1bit m49 (s[49], c[50], a[49], b[49], c[49]);
    add_1bit m50 (s[50], c[51], a[50], b[50], c[50]);
    add_1bit m51 (s[51], c[52], a[51], b[51], c[51]);
    add_1bit m52 (s[52], c[53], a[52], b[52], c[52]);
    add_1bit m53 (s[53], c[54], a[53], b[53], c[53]);
    add_1bit m54 (s[54], c[55], a[54], b[54], c[54]);
    add_1bit m55 (s[55], c[56], a[55], b[55], c[55]);
    add_1bit m56 (s[56], c[57], a[56], b[56], c[56]);
    add_1bit m57 (s[57], c[58], a[57], b[57], c[57]);
    add_1bit m58 (s[58], c[59], a[58], b[58], c[58]);
    add_1bit m59 (s[59], c[60], a[59], b[59], c[59]);
    add_1bit m60 (s[60], c[61], a[60], b[60], c[60]);
    add_1bit m61 (s[61], c[62], a[61], b[61], c[61]);
    add_1bit m62 (s[62], c[63], a[62], b[62], c[62]);
    add_1bit m63 (s[63], cout , a[63], b[63], c[63]);

    xor m64 (overflow,c[63],cout);
    
endmodule