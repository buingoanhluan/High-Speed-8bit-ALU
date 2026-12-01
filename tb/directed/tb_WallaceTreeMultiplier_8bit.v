`timescale 1ns / 1ps

module tb_WallaceTreeMultiplier_8bit;

    reg  [7:0]  A;
    reg  [7:0]  B;
    wire [15:0] Product;

    WallaceTreeMultiplier_8bit DUT (
        .A(A),
        .B(B),
        .Product(Product)
    );

    initial begin
        A = 8'd13;  B = 8'd11;   #50;
        A = 8'd0;   B = 8'd0; #50;
        A = 8'd0;  B = 8'd200;  #50;
        A = 8'd255;  B = 8'd1;  #50;
        A = 8'd255;  B = 8'd255;   #50;
        $finish;
    end

endmodule
