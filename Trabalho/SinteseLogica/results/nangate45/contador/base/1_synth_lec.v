module contador (clk,
    rst,
    q);
 input clk;
 input rst;
 output [3:0] q;

 wire _00_;
 wire _01_;
 wire _02_;
 wire _03_;
 wire _04_;
 wire _05_;
 wire _06_;
 wire _07_;
 wire _08_;
 wire _09_;

 INV_X1 _10_ (.A(rst),
    .ZN(_03_));
 NAND3_X2 _11_ (.A1(q[2]),
    .A2(q[1]),
    .A3(q[0]),
    .ZN(_04_));
 XNOR2_X2 _12_ (.A(q[3]),
    .B(_04_),
    .ZN(_01_));
 XOR2_X1 _13_ (.A(q[2]),
    .B(_02_),
    .Z(_00_));
 HA_X1 _14_ (.A(q[0]),
    .B(q[1]),
    .CO(_02_),
    .S(_06_));
 DFFR_X1 \q[0]$_DFF_PP0_  (.D(_05_),
    .RN(_03_),
    .CK(clk),
    .Q(q[0]),
    .QN(_05_));
 DFFR_X1 \q[1]$_DFF_PP0_  (.D(_06_),
    .RN(_03_),
    .CK(clk),
    .Q(q[1]),
    .QN(_07_));
 DFFR_X1 \q[2]$_DFF_PP0_  (.D(_00_),
    .RN(_03_),
    .CK(clk),
    .Q(q[2]),
    .QN(_09_));
 DFFR_X1 \q[3]$_DFF_PP0_  (.D(_01_),
    .RN(_03_),
    .CK(clk),
    .Q(q[3]),
    .QN(_08_));
endmodule
