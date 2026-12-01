`timescale 1ns / 1ps

module ArrayMultiplier_8bit (
    input  [7:0]  A,
    input  [7:0]  B,
    output [15:0] Product
);

    wire [15:0] pp0;
    wire [15:0] pp1;
    wire [15:0] pp2;
    wire [15:0] pp3;
    wire [15:0] pp4;
    wire [15:0] pp5;
    wire [15:0] pp6;
    wire [15:0] pp7;

    assign pp0 = ({8'b0, A & {8{B[0]}}}) << 0;
    assign pp1 = ({8'b0, A & {8{B[1]}}}) << 1;
    assign pp2 = ({8'b0, A & {8{B[2]}}}) << 2;
    assign pp3 = ({8'b0, A & {8{B[3]}}}) << 3;
    assign pp4 = ({8'b0, A & {8{B[4]}}}) << 4;
    assign pp5 = ({8'b0, A & {8{B[5]}}}) << 5;
    assign pp6 = ({8'b0, A & {8{B[6]}}}) << 6;
    assign pp7 = ({8'b0, A & {8{B[7]}}}) << 7;

    wire [15:0] s1;
    wire [15:0] s2;
    wire [15:0] s3;
    wire [15:0] s4;
    wire [15:0] s5;
    wire [15:0] s6;

    assign s1 = pp0 + pp1;
    assign s2 = s1  + pp2;
    assign s3 = s2  + pp3;
    assign s4 = s3  + pp4;
    assign s5 = s4  + pp5;
    assign s6 = s5  + pp6;

    assign Product = s6 + pp7;

endmodule
