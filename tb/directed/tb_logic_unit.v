`timescale 1ns / 1ps


module tb_LogicUnit_8bit;

    // Legacy comment omitted (encoding).
    reg  [7:0] A, B;
    reg  [2:0] Op;
    wire [7:0] Result;

    // K?t n?i v?i module c?n test
    LogicUnit_8bit uut (
        .A(A),
        .B(B),
        .Op(Op),
        .Result(Result)
    );

    initial begin
        
        // Test case 1: AND (Op = 000)
        A = 8'hF0; B = 8'h0F; Op = 3'b000; #10;
        
        // Test case 2: OR (Op = 001)
        A = 8'hF0; B = 8'h0F; Op = 3'b001; #10;
        
        // Test case 3: XOR (Op = 010)
        A = 8'hFF; B = 8'h0F; Op = 3'b010; #10;
        
        // Test case 4: NOT A (Op = 011)
        A = 8'h55; B = 8'h00; Op = 3'b011; #10;
       
        $finish;
    end

endmodule
