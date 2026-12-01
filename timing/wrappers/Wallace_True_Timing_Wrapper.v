`timescale 1ns / 1ps
// Reconstructed timing harness, not the original archived wrapper.
module Wallace_True_Timing_Wrapper(input clk, input [7:0] A, B, output reg [15:0] Product_reg);
    reg [7:0] A_reg, B_reg;
    wire [15:0] product;
    WallaceTreeMultiplier_8bit uut (.A(A_reg), .B(B_reg), .Product(product));
    always @(posedge clk) begin
        A_reg <= A;
        B_reg <= B;
        Product_reg <= product;
    end
endmodule
