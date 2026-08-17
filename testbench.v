module testbench();

parameter A0REG = 1'b0;
parameter A1REG = 1'b1;
parameter B0REG = 1'b0;
parameter B1REG = 1'b1;
parameter CREG = 1'b1;
parameter DREG = 1'b1;
parameter MREG = 1'b1;
parameter PREG = 1'b1;
parameter CARRYINREG = 1'b1;
parameter CARRYOUTREG = 1'b1;
parameter OPMODEREG = 1'b1;
parameter CARRYINSEL = "OPCODE5";
parameter B_INPUT = "DIRECT";
parameter RSTTYPE = "SYNC";

reg [17:0] A, B, D, BCIN;
reg [47:0] C, PCIN;
reg [7:0] OPMODE;
reg CARRYIN, CLK,
    RSTA, RSTB, RSTC, RSTD, RSTCARRYIN, RSTM, RSTOPMODE, RSTP,
    CEA, CEB, CEC, CECARRYIN, CED, CEM, CEOPMODE, CEP;

wire [35:0] M;
wire [47:0] P, PCOUT;
wire CARRYOUT, CARRYOUTF;
wire [17:0] BCOUT;

top #(
    .A0REG(A0REG),
    .A1REG(A1REG),
    .B0REG(B0REG),
    .B1REG(B1REG),
    .CREG(CREG),
    .DREG(DREG),
    .MREG(MREG),
    .PREG(PREG),
    .CARRYINREG(CARRYINREG),
    .CARRYOUTREG(CARRYOUTREG),
    .OPMODEREG(OPMODEREG),
    .CARRYINSEL(CARRYINSEL),
    .B_INPUT(B_INPUT),
    .RSTTYPE(RSTTYPE)
) DUT (
    .A(A),
    .B(B),
    .C(C),
    .D(D),
    .CARRYIN(CARRYIN),
    .BCIN(BCIN),
    .PCIN(PCIN),
    .OPMODE(OPMODE),

    .CLK(CLK),
    .RSTA(RSTA),
    .RSTB(RSTB),
    .RSTC(RSTC),
    .RSTD(RSTD),
    .RSTCARRYIN(RSTCARRYIN),
    .RSTM(RSTM),
    .RSTOPMODE(RSTOPMODE),
    .RSTP(RSTP),

    .CEA(CEA),
    .CEB(CEB),
    .CEC(CEC),
    .CECARRYIN(CECARRYIN),
    .CED(CED),
    .CEM(CEM),
    .CEOPMODE(CEOPMODE),
    .CEP(CEP),

    .M(M),
    .P(P),
    .CARRYOUT(CARRYOUT),
    .CARRYOUTF(CARRYOUTF),
    .BCOUT(BCOUT),
    .PCOUT(PCOUT)
);

initial begin
    CLK = 0;
    forever #5 CLK = ~CLK;
end

initial begin

// Reset Verification   
CEA = 1;
CEB = 1;
CEC = 1;
CECARRYIN = 1;
CED = 1;
CEM = 1;
CEOPMODE = 1;
CEP = 1; 
RSTA = 1;
RSTB = 1;
RSTC = 1;
RSTD = 1;
RSTCARRYIN = 1;
RSTM = 1;
RSTOPMODE = 1;
RSTP = 1;

A = $random;
B = $random;
C = $random;
D = $random;
CARRYIN = $random;
BCIN = $random;
PCIN = $random;
OPMODE = $random;

@(negedge CLK);
if (&{M, P, CARRYOUT, CARRYOUTF, BCOUT, PCOUT}) $stop;

//DSP Path 1 Verification
RSTA = 0;
RSTB = 0;
RSTC = 0;
RSTD = 0;
RSTCARRYIN = 0;
RSTM = 0;
RSTOPMODE = 0;
RSTP = 0;

OPMODE = 8'b11011101;
A = 20;
B = 10;
C = 350;
D = 25;

BCIN = $random;
PCIN = $random;
CARRYIN = $random;

repeat (4) @(negedge CLK);

if ( (BCOUT !== 18'hf) ||
     (M !== 36'h12c) ||
     (P !== 48'h32) || (PCOUT !== 48'h32) ||
     (CARRYOUT !== 0) || (CARRYOUTF !== 0 ) ) $stop;

//DSP Path 2 Verification
OPMODE = 8'b00010000;
A = 20;
B = 10;
C = 350;
D = 25;

BCIN = $random;
PCIN = $random;
CARRYIN = $random;

repeat (3) @(negedge CLK);

if ( (BCOUT !== 18'h23) ||
     (M !== 36'h2bc) ||
     (P !== 48'h0) || (PCOUT !== 0) ||
     (CARRYOUT !== 0) || (CARRYOUTF !== 0 ) ) $stop;

//DSP Path 3 Verification
OPMODE = 8'b00001010;
A = 20;
B = 10;
C = 350;
D = 25;

BCIN = $random;
PCIN = $random;
CARRYIN = $random;

repeat (3) @(negedge CLK);

if ( (BCOUT !== 18'ha) || (M !== 36'hc8) ) $stop;

//DSP Path 4 Verification
OPMODE = 8'b10100111;

A = 5;
B = 6;
C = 350;
D = 25;
PCIN = 3000;

BCIN = $random;
CARRYIN = $random;

repeat (3) @(negedge CLK);

if ( (BCOUT !== 18'h6) ||
     (M !== 36'h1e) ||
     (P !== 48'hfe6fffec0bb1) || (PCOUT !== 48'hfe6fffec0bb1) ||
     (CARRYOUT !== 1) || (CARRYOUTF !== 1) ) $stop;

$display ("Test Completed");

$stop;

end

endmodule