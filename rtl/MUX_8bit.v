`timescale 1ns / 1ps
//////////////////////
module MUX_8bit (
    input  [2:0] Op,           
    input  [7:0] logic_out,    
    input  [7:0] sum,             
    output reg [7:0] result
);

    always @(*) begin
        case (Op)
            3'b000, 3'b001:  result = sum;                    // ADD / SUB
            3'b010, 3'b011, 3'b100, 3'b101: result = logic_out; // AND, OR, XOR, NOT            
            default:         result = 8'b0;
        endcase
    end

endmodule
