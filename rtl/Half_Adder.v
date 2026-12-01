`timescale 1ns / 1ps

//============================================================
// Half Adder 1 bit
// Port order: (a, b, sum, carry)
//============================================================
module WTM_HA(
    input  wire a,
    input  wire b,
    output wire sum,
    output wire carry
);

    assign sum   = a ^ b;
    assign carry = a & b;
    
endmodule
