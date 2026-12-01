`timescale 1ns / 1ps

module Logic_Op (
    input  [2:0] Op,
    output reg [2:0] Logic_Op
);

    // Opcode cua ALU:
    // 010 -> AND
    // 011 -> OR
    // 100 -> XOR
    // 101 -> NOT
    //
    // Opcode noi bo cua LogicUnit_8bit:
    // 000 -> AND
    // 001 -> OR
    // 010 -> XOR
    // 011 -> NOT

    always @(*) begin
        case (Op)
            3'b010: Logic_Op = 3'b000;  // AND
            3'b011: Logic_Op = 3'b001;  // OR
            3'b100: Logic_Op = 3'b010;  // XOR
            3'b101: Logic_Op = 3'b011;  // NOT
            default: Logic_Op = 3'b000;
        endcase
    end

endmodule
