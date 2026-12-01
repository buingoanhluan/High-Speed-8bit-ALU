`timescale 1ns / 1ps

//============================================================
// ADD/SUB PREPROCESSING BLOCK
//============================================================
module ADD_SUB_8bit (
    input  [7:0] B,
    input  [2:0] Op,

    output [7:0] B_CLA,
    output       Cin_CLA
);

    localparam OP_ADD = 3'b000;
    localparam OP_SUB = 3'b001;

    // Dao B chi khi thuc hien SUB
    assign B_CLA =
        (Op == OP_SUB) ? ~B : B;

    // Cong them 1 chi khi thuc hien SUB
    assign Cin_CLA =
        (Op == OP_SUB) ? 1'b1 : 1'b0;

endmodule
