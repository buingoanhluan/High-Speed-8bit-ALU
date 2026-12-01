`timescale 1ns / 1ps

module tb_ALU_8bit;

    reg  [7:0] A;
    reg  [7:0] B;
    reg  [2:0] Op;

    wire [7:0]  result;
    wire [15:0] Product;

    wire Zero;
    wire Carry;
    wire Negative;
    wire Overflow;


    ALU_8bit uut (
        .A(A),
        .B(B),
        .Op(Op),

        .result(result),
        .Product(Product),

        .Zero(Zero),
        .Carry(Carry),
        .Negative(Negative),
        .Overflow(Overflow)
    );


    initial begin

        //================================================
        // PHAN 1: KIEM TRA MACH LOGIC
        //================================================

        // Test 1: AND
        A  = 8'b00111100;
        B  = 8'b00001111;
        Op = 3'b010;
        #50;


        // Test 2: OR
        A  = 8'b00110000;
        B  = 8'b00001111;
        Op = 3'b011;
        #50;


        // Test 3: XOR
        A  = 8'b01010101;
        B  = 8'b00110011;
        Op = 3'b100;
        #50;


        // Test 4: NOT A
        A  = 8'b10101010;
        B  = 8'b00000000;
        Op = 3'b101;
        #50;



        //================================================
        // PHAN 2: KIEM TRA MACH CONG / TRU CLA
        //================================================


        //================================================
        // A. KIEM TRA PHEP CONG KHONG DAU
        //================================================

        // Test 5: ADD co ban
        A  = 8'd5;
        B  = 8'd3;
        Op = 3'b000;
        #50;


        // Test 6: ADD co carry lan truyen noi bo
        A  = 8'd15;
        B  = 8'd1;
        Op = 3'b000;
        #50;


        // Test 7: ADD cho ket qua bang 0
        A  = 8'd0;
        B  = 8'd0;
        Op = 3'b000;
        #50;


        // Test 8: ADD co Carry
        A  = 8'd200;
        B  = 8'd100;
        Op = 3'b000;
        #50;


        // Test 9: ADD co Carry va Zero
        A  = 8'd255;
        B  = 8'd1;
        Op = 3'b000;
        #50;


        // Test 10: ADD gia tri unsigned lon nhat
        A  = 8'd255;
        B  = 8'd255;
        Op = 3'b000;
        #50;



        //================================================
        // B. KIEM TRA PHEP CONG CO DAU
        //================================================

        // Test 11: Duong + Duong, khong Overflow
        A  = 8'b00110010;   // +50
        B  = 8'b00010100;   // +20
        Op = 3'b000;
        #50;


        // Test 12: Am + Am, khong Overflow
        A  = 8'b11001110;   // -50
        B  = 8'b11101100;   // -20
        Op = 3'b000;
        #50;


        // Test 13: Hai so khac dau
        A  = 8'b11001110;   // -50
        B  = 8'b00010100;   // +20
        Op = 3'b000;
        #50;


        // Test 14: Overflow theo huong duong
        A  = 8'b01111111;   // +127
        B  = 8'b00000001;   // +1
        Op = 3'b000;
        #50;


        // Test 15: Overflow theo huong am
        A  = 8'b10000000;   // -128
        B  = 8'b11111111;   // -1
        Op = 3'b000;
        #50;



        //================================================
        // C. KIEM TRA PHEP TRU KHONG DAU
        //================================================

        // Test 16: SUB khong borrow
        A  = 8'd20;
        B  = 8'd5;
        Op = 3'b001;
        #50;


        // Test 17: SUB bang 0
        A  = 8'd50;
        B  = 8'd50;
        Op = 3'b001;
        #50;


        // Test 18: SUB co borrow
        A  = 8'd5;
        B  = 8'd20;
        Op = 3'b001;
        #50;


        // Test 19: SUB bien unsigned
        A  = 8'd255;
        B  = 8'd1;
        Op = 3'b001;
        #50;



        //================================================
        // D. KIEM TRA PHEP TRU CO DAU
        //================================================

        // Test 20: Duong - Duong, ket qua duong
        A  = 8'b00110100;   // +52
        B  = 8'b00010100;   // +20
        Op = 3'b001;
        #50;


        // Test 21: Duong - Duong, ket qua am
        A  = 8'b00000101;   // +5
        B  = 8'b00010100;   // +20
        Op = 3'b001;
        #50;


        // Test 22: Am - Am, khong Overflow
        A  = 8'b11001110;   // -50
        B  = 8'b11101100;   // -20
        Op = 3'b001;
        #50;


        // Test 23: Overflow theo huong am
        A  = 8'b10000000;   // -128
        B  = 8'b00000001;   // +1
        Op = 3'b001;
        #50;


        // Test 24: Overflow theo huong duong
        A  = 8'b01111111;   // +127
        B  = 8'b11111111;   // -1
        Op = 3'b001;
        #50;



        //================================================
        // PHAN 3: KIEM TRA MACH NHAN WALLACE TREE
        //================================================

        // Test 25: MUL co ban
        A  = 8'd5;
        B  = 8'd5;
        Op = 3'b110;
        #50;


        // Test 26: MUL voi 0
        A  = 8'd0;
        B  = 8'd200;
        Op = 3'b110;
        #50;

        // Test 27: 0 x 0
        A  = 8'd0;
        B  = 8'd0;
        Op = 3'b110;
        #50;
        
        // Test 28: MUL voi 1
        A  = 8'd255;
        B  = 8'd1;
        Op = 3'b110;
        #50;

        // Test 33: MUL lon nhat
        A  = 8'd255;
        B  = 8'd255;
        Op = 3'b110;
        #50;



        //================================================
        // PHAN 4: OPCODE DU PHONG
        //================================================

        // Test 34: Op = 111
        A  = 8'd10;
        B  = 8'd5;
        Op = 3'b111;
        #50;


        //================================================
        // KET THUC MO PHONG
        //================================================
        $finish;

    end
endmodule
