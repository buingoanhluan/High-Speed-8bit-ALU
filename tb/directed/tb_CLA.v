`timescale 1ns / 1ps

module tb_CLA_8bit_Optimized;

    reg  [7:0] A, B;
    reg        Cin;
    wire [7:0] Sum;
    wire       Cout;

    CLA_8bit_Optimized uut (
        .A(A),
        .B(B),
        .Cin(Cin),
        .Sum(Sum),
        .Cout(Cout)
    );

initial begin
            // Test 1
            A = 8'd15;   B = 8'd10;   Cin = 1'b0;   #50;
    
            // Test 2
            A = 8'd255; B = 8'd1;   Cin = 1'b0;   #50;  
    
            // Test 3
            A = 8'd200; B = 8'd100;   Cin = 1'b0;   #50;
    
            // Test 4
            A = 8'd10; B = 8'd20;  Cin = 1'b0;   #20;
            Cin = 1'b1; #30;
    
            $finish;
        end

endmodule
