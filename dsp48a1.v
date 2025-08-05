module dsp48a1 (CLK,OPMODE,A,B,C,D,CARRYIN,M,P,CARRYOUT,CARRYOUTF,
CEA,CEB,CEC,CED,CEM,CEP,CECARRYIN,CEOPMODE,RSTA,RSTB,RSTC,RSTD,
RSTM,RSTP,RSTCARRYIN,RSTOPMODE,BCOUT,PCOUT,PCIN,BCIN);

parameter A0REG = 1'b0;
parameter A1REG = 1'b1;
parameter B0REG = 1'b0;
parameter B1REG = 1'b1;
// 1 or 0 for registered or unregistered 
parameter CREG = 1'b1;
parameter DREG = 1'b1;
parameter MREG = 1'b1;
parameter PREG = 1'b1;
parameter CARRYINREG = 1'b1;
parameter CARRYOUTREG = 1'b1;
parameter OPMODEREG = 1'b1;

parameter CARRYINSEL = "OPMODE5"; // "CARRYIN" or "OPMODE5"
parameter B_INPUT = "DIRECT"; // "DIRECT" or "CASCADE" for B or BCIN
parameter RSTTYPE = "SYNC"; // "SYNC" or "ASYNC"

input CLK;
input [7:0]OPMODE;
input [17:0]A,B,D;
input [47:0]C;
input CARRYIN;
input [17:0]BCIN;
input CEA,CEB,CEC,CED,CEM,CEP,CECARRYIN,CEOPMODE;
input RSTA,RSTB,RSTC,RSTD,RSTM,RSTP,RSTCARRYIN,RSTOPMODE;
input [47:0]PCIN;
output  [35:0]M;
output  [47:0]P;
output  CARRYOUT, CARRYOUTF;
output [17:0]BCOUT;
output  [47:0]PCOUT;

wire [17:0] D_wire, B0_in_wire, B0_wire,
add_sub_wire, B1_wire, B1_in_wire, A0_wire,
A1_wire;
wire [7:0]OPMODE_wire;
wire [35:0]mult_in_wire,mult_out_wire;
wire [47:0] D_A_B,P_wire,C_wire,P_in_wire;
reg [47:0] X_wire,Z_wire;
wire CYI,CIN,CYO;
//module reg_mux(clk,en, in0, sel,rst, out);

reg_mux #(.RSTTYPE(RSTTYPE),.WIDTH(8)) opmode(CLK,CEOPMODE,OPMODE,OPMODEREG,RSTOPMODE,OPMODE_wire);
reg_mux #(.RSTTYPE(RSTTYPE)) D_REG(CLK,CED,D,DREG,RSTD,D_wire);
assign B0_in_wire = (B_INPUT=="DIRECT")? B:(B_INPUT=="CASCADE")? BCIN:0;
reg_mux #(.RSTTYPE(RSTTYPE)) B0_REG(CLK,CEB,B0_in_wire,B0REG,RSTB,B0_wire);
assign add_sub_wire = (OPMODE_wire[6])? D_wire-B0_wire : D_wire+B0_wire;
assign B1_in_wire = (OPMODE_wire[4])? add_sub_wire : B0_wire; 
reg_mux #(.RSTTYPE(RSTTYPE)) B1_REG(CLK,CEB,B1_in_wire,B1REG,RSTB,B1_wire);
assign BCOUT = B1_wire;
reg_mux #(.RSTTYPE(RSTTYPE)) A0_REG(CLK,CEA,A,A0REG,RSTA,A0_wire);
reg_mux #(.RSTTYPE(RSTTYPE)) A1_REG(CLK,CEA,A0_wire,A1REG,RSTA,A1_wire);

assign mult_in_wire = B1_wire * A1_wire;
reg_mux #(.RSTTYPE(RSTTYPE), .WIDTH(36)) M_REG(CLK,CEM,mult_in_wire,MREG,RSTM,mult_out_wire);
assign M = mult_out_wire;

reg_mux #(.RSTTYPE(RSTTYPE),.WIDTH(48)) C_REG(CLK,CEC,C,CREG,RSTC,C_wire);

assign D_A_B = {D_wire[11:0],A1_wire[17:0],B1_wire[17:0]};
assign P_wire = P;
// Mux X
always@(*) begin
    case(OPMODE_wire[1:0])
    2'b00: X_wire = 48'b0;
    2'b01: X_wire = {12'b0,mult_out_wire};
    2'b10: X_wire = P_wire;
    2'b11: X_wire = D_A_B;
    endcase
end

// Mux Z
always@(*) begin
    case(OPMODE_wire[3:2])
    2'b00: Z_wire = 48'b0;
    2'b01: Z_wire = PCIN;
    2'b10: Z_wire = P_wire;
    2'b11: Z_wire = C_wire;
    endcase
end

assign CYI = (CARRYINSEL == "OPMODE5")? OPMODE_wire[5]: (CARRYINSEL == "CARRYIN")? CARRYIN : 0;

reg_mux #(.RSTTYPE(RSTTYPE), .WIDTH(1)) CYI_REG(CLK,CECARRYIN,CYI,CARRYINREG,RSTCARRYIN,CIN);

assign {CYO,P_in_wire} = (OPMODE_wire[7])? (Z_wire - (CIN + X_wire)): (X_wire + Z_wire + CIN);
reg_mux #(.RSTTYPE(RSTTYPE), .WIDTH(1)) CYO_REG(CLK,CECARRYIN,CYO,CARRYOUTREG,RSTCARRYIN,CARRYOUT);
assign CARRYOUTF = CARRYOUT;

reg_mux #(.RSTTYPE(RSTTYPE), .WIDTH(48)) P_REG(CLK,CEP,P_in_wire,RSTP,PREG,P);
assign PCOUT = P;
endmodule
