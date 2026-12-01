`timescale 1ns / 1ps

//============================================================
// Full Adder 1 bit
// Port order: (a, b, cin, sum, carry)
//============================================================
module WTM_FA(
    input  wire a,
    input  wire b,
    input  wire cin,
    output wire sum,
    output wire carry
);

    assign sum   = a ^ b ^ cin;
    assign carry = (a & b) | (a & cin) | (b & cin);
    
endmodule
