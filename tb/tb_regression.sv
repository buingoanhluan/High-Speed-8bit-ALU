`timescale 1ns/1ps
module tb_regression;
  reg [7:0] A, B;
  reg [2:0] Op;
  reg Cin;
  wire [7:0] result, cla_sum, rca_sum;
  wire [15:0] Product, wallace_product, array_product;
  wire Zero, Carry, Negative, Overflow, cla_cout, rca_cout;
  ALU_8bit alu (.A(A), .B(B), .Op(Op), .result(result), .Product(Product),
    .Zero(Zero), .Carry(Carry), .Negative(Negative), .Overflow(Overflow));
  CLA_8bit_Optimized cla (.A(A), .B(B), .Cin(Cin), .Sum(cla_sum), .Cout(cla_cout));
  RCA_8bit rca (.A(A), .B(B), .Cin(Cin), .Sum(rca_sum), .Cout(rca_cout));
  WallaceTreeMultiplier_8bit wtm (.A(A), .B(B), .Product(wallace_product));
  ArrayMultiplier_8bit arr (.A(A), .B(B), .Product(array_product));
  integer a, b, op, c;
  integer signed_a, signed_b, signed_result;
  integer alu_checks = 0, adder_checks = 0, multiplier_checks = 0;
  reg [8:0] sum9;
  reg [7:0] exp_result;
  reg [15:0] exp_product;
  reg exp_z, exp_c, exp_n, exp_v;
  initial begin
    Cin = 0; Op = 0;
    for (a=0; a<256; a=a+1) begin
      for (b=0; b<256; b=b+1) begin
        A=a; B=b;
        for (c=0; c<2; c=c+1) begin
          Cin=c; #1;
          sum9=a+b+c;
          if ({cla_cout,cla_sum} !== sum9) $fatal(1,"CLA A=%0d B=%0d Cin=%0d",a,b,c);
          if ({rca_cout,rca_sum} !== sum9) $fatal(1,"RCA A=%0d B=%0d Cin=%0d",a,b,c);
          adder_checks=adder_checks+2;
        end
        exp_product=a*b;
        if (wallace_product !== exp_product) $fatal(1,"WTM A=%0d B=%0d got=%0d exp=%0d",a,b,wallace_product,exp_product);
        if (array_product !== exp_product) $fatal(1,"Array A=%0d B=%0d",a,b);
        multiplier_checks=multiplier_checks+2;
        for(op=0;op<8;op=op+1) begin
          Op=op; #1;
          exp_result=0; exp_product=0; exp_c=0; exp_v=0;
          signed_a=(a>=128)?a-256:a;
          signed_b=(b>=128)?b-256:b;
          case(op)
            0: begin exp_result=a+b; exp_c=(a+b>255);
                signed_result=signed_a+signed_b; exp_v=(signed_result>127 || signed_result< -128); end
            1: begin exp_result=a-b; exp_c=(a>=b);
                signed_result=signed_a-signed_b; exp_v=(signed_result>127 || signed_result< -128); end
            2: exp_result=A & B;
            3: exp_result=A | B;
            4: exp_result=A ^ B;
            5: exp_result=~A;
            6: exp_product=a*b;
            7: ;
          endcase
          exp_z=(op==6)?(exp_product==0):(exp_result==0);
          exp_n=(op==6)?1'b0:exp_result[7];
          if ({result,Product,Zero,Carry,Negative,Overflow} !==
              {exp_result,exp_product,exp_z,exp_c,exp_n,exp_v})
            $fatal(1,"ALU A=%0d B=%0d Op=%0d got=%h/%h/%b%b%b%b expected=%h/%h/%b%b%b%b",
              a,b,op,result,Product,Zero,Carry,Negative,Overflow,exp_result,exp_product,exp_z,exp_c,exp_n,exp_v);
          alu_checks=alu_checks+1;
        end
      end
    end
    $display("PASS ALU=%0d ADDERS=%0d MULTIPLIERS=%0d TOTAL=%0d",alu_checks,adder_checks,multiplier_checks,alu_checks+adder_checks+multiplier_checks);
    $finish;
  end
endmodule
