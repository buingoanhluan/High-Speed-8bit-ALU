`timescale 1ns / 1ps
// Reconstructed timing harness, not the original archived wrapper.
module CLA_Timing_Wrapper(input clk, input [7:0] A, B, input Cin,
    output reg [7:0] Sum_reg, output reg Cout_reg);
    reg [7:0] A_reg, B_reg;
    reg Cin_reg;
    wire [7:0] sum;
    wire cout;
    CLA_8bit_Optimized uut (.A(A_reg), .B(B_reg), .Cin(Cin_reg), .Sum(sum), .Cout(cout));
    always @(posedge clk) begin
        A_reg <= A;
        B_reg <= B;
        Cin_reg <= Cin;
        Sum_reg <= sum;
        Cout_reg <= cout;
    end
endmodule
