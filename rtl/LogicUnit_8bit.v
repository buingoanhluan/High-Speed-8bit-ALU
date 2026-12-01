`timescale 1ns / 1ps
///////////////////////
module LogicUnit_8bit (
    input  [7:0] A, 
    input  [7:0] B,
    input  [2:0] Op,          // 000:AND, 001:OR, 010:XOR, 011:NOT
    output [7:0] Result
);

    reg [7:0] Result_reg;

    always @(*) begin
        case (Op)
            3'b000: Result_reg = A & B;      // AND
            3'b001: Result_reg = A | B;      // OR
            3'b010: Result_reg = A ^ B;      // XOR
            3'b011: Result_reg = ~A;         // NOT
            default: Result_reg = 8'b0;
        endcase
    end

    assign Result = Result_reg;

endmodule
