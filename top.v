module top #(
    parameter A0REG = 1'b0,
    parameter A1REG = 1'b1,
    parameter B0REG = 1'b0,
    parameter B1REG = 1'b1,
    parameter CREG = 1'b1,
    parameter DREG = 1'b1,
    parameter MREG = 1'b1,
    parameter PREG = 1'b1,
    parameter CARRYINREG = 1'b1,
    parameter CARRYOUTREG = 1'b1,
    parameter OPMODEREG = 1'b1,
    parameter CARRYINSEL = "OPCODE5",
    parameter B_INPUT = "DIRECT",
    parameter RSTTYPE = "SYNC"
)(
    input [17:0] A,
    input [17:0] B,
    input [47:0] C,
    input [17:0] D,
    
    input CARRYIN,
    input [17:0] BCIN,
    input [47:0] PCIN,
    input [7:0] OPMODE,

    input CLK,
    input RSTA,
    input RSTB,
    input RSTC,
    input RSTD,
    input RSTCARRYIN,
    input RSTM,
    input RSTOPMODE,
    input RSTP,
    input CEA,
    input CEB,
    input CEC,
    input CECARRYIN,
    input CED,
    input CEM,
    input CEOPMODE,
    input CEP,

    output [35:0] M,
    output [47:0] P,
    output CARRYOUT,
    output CARRYOUTF,
    output [17:0] BCOUT,
    output [47:0] PCOUT
);

wire [17:0] PRE_ADD_IN_B, PRE_ADD_IN_D, B0_REG_IN, B1_REG_IN, A1_REG_IN, PRE_OPERATION, MULTIPLY_IN_1, MULTIPLY_IN_2;
wire [47:0] M_REG_IN_X, C_IN_Z, X, Z, SUM, P_REG_IN, P_REG_OUT;
wire [35:0] M_REG_IN, M_REG_OUT;
wire [7:0] OPMODE_REG_OUT;
wire CIN, CYI_REG_IN, CYO_REG_IN;

pipeline_reg #(.RSTTYPE(RSTTYPE), .WIDTH(8)) OPMODE_REG (CLK, RSTOPMODE, CEOPMODE, OPMODE, OPMODEREG, OPMODE_REG_OUT);

pipeline_reg #(.RSTTYPE(RSTTYPE), .WIDTH(18)) D_REG (CLK, RSTD, CED, D, DREG, PRE_ADD_IN_D);

assign B0_REG_IN = (B_INPUT == "DIRECT")? B :
                   (B_INPUT == "CASCADE")? BCIN :
                    18'b0;
pipeline_reg #(.RSTTYPE(RSTTYPE), .WIDTH(18)) B0_REG (CLK, RSTD, CEB, B0_REG_IN, B0REG, PRE_ADD_IN_B);

assign PRE_OPERATION = (OPMODE_REG_OUT[6])? (PRE_ADD_IN_D - PRE_ADD_IN_B) : (PRE_ADD_IN_D + PRE_ADD_IN_B);
assign B1_REG_IN = (OPMODE_REG_OUT[4])? PRE_OPERATION : PRE_ADD_IN_B;
pipeline_reg #(.RSTTYPE(RSTTYPE), .WIDTH(18)) B1_REG (CLK, RSTB, CEB, B1_REG_IN, B1REG, MULTIPLY_IN_1);
assign BCOUT = MULTIPLY_IN_1;

pipeline_reg #(.RSTTYPE(RSTTYPE), .WIDTH(18)) A0_REG (CLK, RSTA, CEA, A, A0REG, A1_REG_IN);
pipeline_reg #(.RSTTYPE(RSTTYPE), .WIDTH(18)) A1_REG (CLK, RSTA, CEA, A1_REG_IN, A1REG, MULTIPLY_IN_2);

assign M_REG_IN = MULTIPLY_IN_1 * MULTIPLY_IN_2;
pipeline_reg #(.RSTTYPE(RSTTYPE), .WIDTH(36)) M_REG (CLK, RSTM, CEM, M_REG_IN, MREG, M_REG_OUT);
assign M = M_REG_OUT;

mux4in1 X_MUX (48'b0, {12'b0, M_REG_OUT}, P,{D[11:0], A[17:0], B[17:0]}, OPMODE_REG_OUT[1:0], X);


pipeline_reg #(.RSTTYPE(RSTTYPE), .WIDTH(48)) C_REG (CLK, RSTC, CEC, C, CREG, C_IN_Z);

mux4in1 Z_MUX (48'b0, PCIN, P, C_IN_Z, OPMODE_REG_OUT[3:2], Z);

assign CYI_REG_IN = (CARRYINSEL == "OPCODE5")? OPMODE_REG_OUT[5] :
                    (CARRYINSEL == "CARRYIN")? CARRYIN :
                     1'b0;
pipeline_reg #(.RSTTYPE(RSTTYPE), .WIDTH(1)) CYI_REG (CLK, RSTCARRYIN, CECARRYIN, CYI_REG_IN, CARRYINREG, CIN);

assign {CYO_REG_IN, SUM} = (OPMODE_REG_OUT[7]) ? ({1'b0, Z} - ({1'b0, X} + CIN)) : ({1'b0, Z} + {1'b0, X} + CIN);
assign P_REG_IN = (OPMODE_REG_OUT[7])? Z - (X + CIN) : {1'b0, Z} + {1'b0, X} + CIN;

pipeline_reg #(.RSTTYPE(RSTTYPE), .WIDTH(1)) CYO_REG (CLK, RSTCARRYIN, CECARRYIN, CYO_REG_IN, CARRYOUTREG, CARRYOUT);
pipeline_reg #(.RSTTYPE(RSTTYPE), .WIDTH(48)) P_REG (CLK, RSTP, CEP, P_REG_IN, PREG, P_REG_OUT);

assign CARRYOUTF = CARRYOUT;
assign P = P_REG_OUT;
assign PCOUT = P_REG_OUT;

endmodule