`timescale 1ns / 1ps

//============================================================
// MULTIPLIER INPUT ENABLE / GATING BLOCK
module Mult_Enable_8bit (
    input  [7:0] A,
    input  [7:0] B,
    input  [2:0] Op,

    output [7:0] Mul_A,
    output [7:0] Mul_B
);

    localparam OP_MUL = 3'b110;

    wire Mul_Enable;

    // Tin hieu cho phep nhan
    assign Mul_Enable = (Op == OP_MUL);

    // Chi dua A, B vao mach nhan khi chon MUL
    assign Mul_A = Mul_Enable ? A : 8'b0000_0000;
    assign Mul_B = Mul_Enable ? B : 8'b0000_0000;

endmodule
