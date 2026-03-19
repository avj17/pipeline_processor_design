module eq_comparator_64 (
    input  [63:0] a,
    input  [63:0] b,
    output        eq
);

    wire [63:0] xor_out;
    xor_64_bit XOR_AB (
        .out(xor_out),
        .a(a),
        .b(b)
    );

    wire [63:0] not_out;
    not n0  (not_out[0],  xor_out[0]);
    not n1  (not_out[1],  xor_out[1]);
    not n2  (not_out[2],  xor_out[2]);
    not n3  (not_out[3],  xor_out[3]);
    not n4  (not_out[4],  xor_out[4]);
    not n5  (not_out[5],  xor_out[5]);
    not n6  (not_out[6],  xor_out[6]);
    not n7  (not_out[7],  xor_out[7]);
    not n8  (not_out[8],  xor_out[8]);
    not n9  (not_out[9],  xor_out[9]);
    not n10 (not_out[10], xor_out[10]);
    not n11 (not_out[11], xor_out[11]);
    not n12 (not_out[12], xor_out[12]);
    not n13 (not_out[13], xor_out[13]);
    not n14 (not_out[14], xor_out[14]);
    not n15 (not_out[15], xor_out[15]);
    not n16 (not_out[16], xor_out[16]);
    not n17 (not_out[17], xor_out[17]);
    not n18 (not_out[18], xor_out[18]);
    not n19 (not_out[19], xor_out[19]);
    not n20 (not_out[20], xor_out[20]);
    not n21 (not_out[21], xor_out[21]);
    not n22 (not_out[22], xor_out[22]);
    not n23 (not_out[23], xor_out[23]);
    not n24 (not_out[24], xor_out[24]);
    not n25 (not_out[25], xor_out[25]);
    not n26 (not_out[26], xor_out[26]);
    not n27 (not_out[27], xor_out[27]);
    not n28 (not_out[28], xor_out[28]);
    not n29 (not_out[29], xor_out[29]);
    not n30 (not_out[30], xor_out[30]);
    not n31 (not_out[31], xor_out[31]);
    not n32 (not_out[32], xor_out[32]);
    not n33 (not_out[33], xor_out[33]);
    not n34 (not_out[34], xor_out[34]);
    not n35 (not_out[35], xor_out[35]);
    not n36 (not_out[36], xor_out[36]);
    not n37 (not_out[37], xor_out[37]);
    not n38 (not_out[38], xor_out[38]);
    not n39 (not_out[39], xor_out[39]);
    not n40 (not_out[40], xor_out[40]);
    not n41 (not_out[41], xor_out[41]);
    not n42 (not_out[42], xor_out[42]);
    not n43 (not_out[43], xor_out[43]);
    not n44 (not_out[44], xor_out[44]);
    not n45 (not_out[45], xor_out[45]);
    not n46 (not_out[46], xor_out[46]);
    not n47 (not_out[47], xor_out[47]);
    not n48 (not_out[48], xor_out[48]);
    not n49 (not_out[49], xor_out[49]);
    not n50 (not_out[50], xor_out[50]);
    not n51 (not_out[51], xor_out[51]);
    not n52 (not_out[52], xor_out[52]);
    not n53 (not_out[53], xor_out[53]);
    not n54 (not_out[54], xor_out[54]);
    not n55 (not_out[55], xor_out[55]);
    not n56 (not_out[56], xor_out[56]);
    not n57 (not_out[57], xor_out[57]);
    not n58 (not_out[58], xor_out[58]);
    not n59 (not_out[59], xor_out[59]);
    not n60 (not_out[60], xor_out[60]);
    not n61 (not_out[61], xor_out[61]);
    not n62 (not_out[62], xor_out[62]);
    not n63 (not_out[63], xor_out[63]);

    wire [63:0] l1_in_a, l1_in_b;
    wire [63:0] l1_out;

    assign l1_in_a = {{32{1'b1}}, not_out[31:0]};   
    assign l1_in_b = {{32{1'b1}}, not_out[63:32]};  

    and_64_bit AND_L1 (
        .out(l1_out),
        .a(l1_in_a),
        .b(l1_in_b)
    );

    wire [63:0] l2_in_a, l2_in_b;
    wire [63:0] l2_out;

    assign l2_in_a = {{48{1'b1}}, l1_out[15:0]};
    assign l2_in_b = {{48{1'b1}}, l1_out[31:16]};

    and_64_bit AND_L2 (
        .out(l2_out),
        .a(l2_in_a),
        .b(l2_in_b)
    );

    wire [63:0] l3_in_a, l3_in_b;
    wire [63:0] l3_out;

    assign l3_in_a = {{56{1'b1}}, l2_out[7:0]};
    assign l3_in_b = {{56{1'b1}}, l2_out[15:8]};

    and_64_bit AND_L3 (
        .out(l3_out),
        .a(l3_in_a),
        .b(l3_in_b)
    );
    
    wire [63:0] l4_in_a, l4_in_b;
    wire [63:0] l4_out;

    assign l4_in_a = {{60{1'b1}}, l3_out[3:0]};
    assign l4_in_b = {{60{1'b1}}, l3_out[7:4]};

    and_64_bit AND_L4 (
        .out(l4_out),
        .a(l4_in_a),
        .b(l4_in_b)
    );

    wire [63:0] l5_in_a, l5_in_b;
    wire [63:0] l5_out;

    assign l5_in_a = {{62{1'b1}}, l4_out[1:0]};
    assign l5_in_b = {{62{1'b1}}, l4_out[3:2]};

    and_64_bit AND_L5 (
        .out(l5_out),
        .a(l5_in_a),
        .b(l5_in_b)
    );

    and g_final (eq, l5_out[0], l5_out[1]);

endmodule
