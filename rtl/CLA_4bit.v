`timescale 1ns / 1ps
//////////////////////
module CLA_4bit (
    input  [3:0] A,
    input  [3:0] B,
    input        Cin,
    output [3:0] Sum,
    output       Cout,
    output       PG,
    output       GG
);

    wire [3:0] G, P;
    wire [3:0] C;        

    // Generate va Propagate
    assign G = A & B;
    assign P = A ^ B;

    assign C[0] = Cin;

    assign C[1] = G[0] | (P[0] & Cin);

    assign C[2] = G[1] | (P[1] & G[0]) | (P[1] & P[0] & Cin);

    assign C[3] = G[2] | (P[2] & G[1]) | (P[2] & P[1] & G[0]) |
                  (P[2] & P[1] & P[0] & Cin);

    // Cout 
    assign Cout = G[3] | (P[3] & G[2]) | (P[3] & P[2] & G[1]) |
                  (P[3] & P[2] & P[1] & G[0]) |
                  (P[3] & P[2] & P[1] & P[0] & Cin);

    // Sum
    assign Sum = P ^ {C[3], C[2], C[1], C[0]};

    // G va P cho tang ke tiep
    assign GG = G[3] | (P[3] & G[2]) | (P[3] & P[2] & G[1]) | (P[3] & P[2] & P[1] & G[0]);
    assign PG = P[3] & P[2] & P[1] & P[0];

endmodule
