`timescale 1ns / 1ps

module FlashLogic (
    input  [7:0]  A,
    input  [7:0]  B,
    input  [7:0]  result,
    input  [15:0] Product,
    input         cout,
    input  [2:0]  Op,

    output        Zero,
    output        Carry,
    output        Negative,
    output        Overflow
);

    //====================================================
    // OPCODE
    //====================================================
    localparam OP_ADD = 3'b000;
    localparam OP_SUB = 3'b001;
    localparam OP_MUL = 3'b110;


    //====================================================
    // TIN HIEU TRUNG GIAN CHO OVERFLOW
    //====================================================
    wire Overflow_ADD;
    wire Overflow_SUB;


    //====================================================
    // 1. ZERO FLAG
    //====================================================
    assign Zero =
        (Op == OP_MUL)
        ? (Product == 16'b0000_0000_0000_0000)
        : (result  == 8'b0000_0000);


    //====================================================
    // 2. CARRY FLAG
    //====================================================
    assign Carry =
        ((Op == OP_ADD) || (Op == OP_SUB))
        ? cout
        : 1'b0;


    //====================================================
    // 3. NEGATIVE FLAG
    //====================================================
    assign Negative =
        (Op == OP_MUL)
        ? 1'b0
        : result[7];


    //====================================================
    // 4. OVERFLOW FLAG
    //====================================================
    assign Overflow_ADD =
        (~(A[7] ^ B[7])) &
         (A[7] ^ result[7]);


    assign Overflow_SUB =
         (A[7] ^ B[7]) &
         (A[7] ^ result[7]);


    assign Overflow =
        (Op == OP_ADD) ? Overflow_ADD :
        (Op == OP_SUB) ? Overflow_SUB :
                         1'b0;

endmodule
