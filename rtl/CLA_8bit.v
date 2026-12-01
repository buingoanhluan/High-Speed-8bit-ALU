`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
module CLA_8bit_Optimized (
    input  [7:0] A,
    input  [7:0] B,
    input        Cin,
    output [7:0] Sum,
    output       Cout
);
    wire [3:0] Sum_Low, Sum_High;
    wire       Cout_Low;
    wire       PG_Low, GG_Low;
    wire       C_High;           // Legacy comment omitted (encoding).
    wire       Cout_Hight;

    //(bit 0-3)
    CLA_4bit CLA_Low (
        .A(A[3:0]),
        .B(B[3:0]),
        .Cin(Cin),
        .Sum(Sum_Low),
        .Cout(Cout_Low),
        .PG(PG_Low),
        .GG(GG_Low)
    );

    // Cin cho tang tiep theo
    assign C_High = GG_Low | (PG_Low & Cin);

    // (bit 4-7)
    CLA_4bit CLA_High (
        .A(A[7:4]),
        .B(B[7:4]),
        .Cin(C_High),
        .Sum(Sum_High),
        .Cout(Cout_Hight),           
        .PG(),
        .GG()
    );

    assign Sum  = {Sum_High, Sum_Low};
    assign Cout = Cout_Hight;   

endmodule
