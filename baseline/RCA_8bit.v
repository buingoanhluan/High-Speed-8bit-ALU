`timescale 1ns / 1ps
module RCA_8bit (
    input  [7:0] A,
    input  [7:0] B,
    input        Cin,
    output [7:0] Sum,
    output       Cout
);

    wire [7:0] carry;   

    assign carry[0] = Cin;

    WTM_FA fa0 (.a(A[0]), .b(B[0]), .cin(carry[0]), .sum(Sum[0]), .carry(carry[1]));
    WTM_FA fa1 (.a(A[1]), .b(B[1]), .cin(carry[1]), .sum(Sum[1]), .carry(carry[2]));
    WTM_FA fa2 (.a(A[2]), .b(B[2]), .cin(carry[2]), .sum(Sum[2]), .carry(carry[3]));
    WTM_FA fa3 (.a(A[3]), .b(B[3]), .cin(carry[3]), .sum(Sum[3]), .carry(carry[4]));
    WTM_FA fa4 (.a(A[4]), .b(B[4]), .cin(carry[4]), .sum(Sum[4]), .carry(carry[5]));
    WTM_FA fa5 (.a(A[5]), .b(B[5]), .cin(carry[5]), .sum(Sum[5]), .carry(carry[6]));
    WTM_FA fa6 (.a(A[6]), .b(B[6]), .cin(carry[6]), .sum(Sum[6]), .carry(carry[7]));
    WTM_FA fa7 (.a(A[7]), .b(B[7]), .cin(carry[7]), .sum(Sum[7]), .carry(Cout));

endmodule
