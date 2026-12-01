`timescale 1ns / 1ps

module ALU_8bit (
    input  [7:0]  A,
    input  [7:0]  B,
    input  [2:0]  Op,

    output [7:0]  result,
    output [15:0] Product,

    output        Zero,
    output        Carry,
    output        Negative,
    output        Overflow
);

    //====================================================
    // 1. KHOI TIEN XU LY ADD / SUB
    //====================================================
    wire [7:0] B_CLA;
    wire       Cin_CLA;

    ADD_SUB_8bit U_ADD_SUB (
        .B       (B),
        .Op      (Op),
        .B_CLA   (B_CLA),
        .Cin_CLA (Cin_CLA)
    );


    //====================================================
    // 2. KHOI CONG CLA 8-BIT
    //====================================================
    wire [7:0] CLA_Sum;
    wire       CLA_Cout;

    CLA_8bit_Optimized U_CLA (
        .A    (A),
        .B    (B_CLA),
        .Cin  (Cin_CLA),
        .Sum  (CLA_Sum),
        .Cout (CLA_Cout)
    );


    //====================================================
    // 3. KHOI DOI OPCODE CHO LOGIC UNIT
    //====================================================
    wire [2:0] Logic_Op;

    Logic_Op U_LOGIC_OP (
        .Op       (Op),
        .Logic_Op (Logic_Op)
    );


    //====================================================
    // 4. KHOI LOGIC 8-BIT
    //====================================================
    wire [7:0] Logic_Result;

    LogicUnit_8bit U_LOGIC (
        .A      (A),
        .B      (B),
        .Op     (Logic_Op),
        .Result (Logic_Result)
    );


    //====================================================
    // 5. KHOI DIEU KHIEN NGO VAO MULTIPLIER
    //====================================================
    wire [7:0] Mul_A;
    wire [7:0] Mul_B;

    Mult_Enable_8bit U_MULT_ENABLE (
        .A     (A),
        .B     (B),
        .Op    (Op),
        .Mul_A (Mul_A),
        .Mul_B (Mul_B)
    );


    //====================================================
    // 6. WALLACE TREE MULTIPLIER
    //
    // Khi Op khac MUL, Mult_Enable_8bit dua Mul_A va Mul_B
    // ve 0 nen Product cung bang 0.
    //====================================================
    WallaceTreeMultiplier_8bit U_MULT (
        .A       (Mul_A),
        .B       (Mul_B),
        .Product (Product)
    );


    //====================================================
    // 7. MUX CHON KET QUA 8-BIT
    //====================================================
    wire [7:0] MUX_Result;

    MUX_8bit U_MUX (
        .Op        (Op),
        .logic_out (Logic_Result),
        .sum       (CLA_Sum),
        .result    (MUX_Result)
    );

    assign result = MUX_Result;


    //====================================================
    // 8. FLASH LOGIC - DIEU KHIEN TOAN BO 4 CO
    //====================================================
    FlashLogic U_FLAG (
        .A         (A),
        .B         (B),
        .result    (MUX_Result),
        .Product   (Product),
        .cout      (CLA_Cout),
        .Op        (Op),

        .Zero      (Zero),
        .Carry     (Carry),
        .Negative  (Negative),
        .Overflow  (Overflow)
    );

endmodule
