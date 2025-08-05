module tb();
reg CLK;
reg [7:0]OPMODE;
reg [17:0]A,B,D;
reg [47:0]C;
reg CARRYIN;
reg [17:0]BCIN;
reg CEA,CEB,CEC,CED,CEM,CEP,CECARRYIN,CEOPMODE;
reg RSTA,RSTB,RSTC,RSTD,RSTM,RSTP,RSTCARRYIN,RSTOPMODE;
reg [47:0]PCIN;
wire [35:0]M;
wire [47:0]P;
wire CARRYOUT, CARRYOUTF;
wire[17:0]BCOUT;
wire[47:0]PCOUT;

always #5 CLK = ~CLK;
dsp48a1 uut(CLK,OPMODE,A,B,C,D,CARRYIN,M,P,CARRYOUT,CARRYOUTF,
CEA,CEB,CEC,CED,CEM,CEP,CECARRYIN,CEOPMODE,RSTA,RSTB,RSTC,RSTD,
RSTM,RSTP,RSTCARRYIN,RSTOPMODE,BCOUT,PCOUT,PCIN,BCIN); // no parameters override

initial begin
    // 2.1
    CLK = 0;
    
    RSTA = 1;
    RSTB = 1;
    RSTC = 1;
    RSTCARRYIN = 1;
    RSTD = 1;
    RSTM = 1;
    RSTOPMODE = 1;
    RSTP = 1;
    CEA = $random;
    CEB = $random;
    CEC = $random;
    CECARRYIN = $random;
    CED = $random;
    CEM = $random;
    CEOPMODE = $random;
    CEP = $random;
    A = $random;
    B = $random;
    C = $random;
    D = $random;
    CARRYIN = $random;
    BCIN = $random;
    OPMODE = $random;
    PCIN = $random;
    @(negedge CLK);
    if(P != 0 || PCOUT != 0 || M != 0 || CARRYOUT != 0 || CARRYOUTF != 0 || BCOUT != 0)
        $display("Incorrect Reset Operation");
    else
        $display("Correct Reset Operation");


    // 2.2 PATH 1
    RSTA = 0;
    RSTB = 0;
    RSTC = 0;
    RSTCARRYIN = 0;
    RSTD = 0;
    RSTM = 0;
    RSTOPMODE = 0;
    RSTP = 0;
    CEA = 1;
    CEB = 1;
    CEC = 1;
    CECARRYIN = 1;
    CED = 1;
    CEM = 1;
    CEOPMODE = 1;
    A = 20;
    B = 10;
    C = 350;
    D = 25;
    CARRYIN = $random;
    BCIN = $random;
    PCIN = $random;
    OPMODE = 8'b11011101;
    repeat(4)@(negedge CLK);
    if(P != 'h32 || PCOUT != 'h32 || M != 'h12c ||
    CARRYOUT != 0 || CARRYOUTF != 0 || BCOUT != 'hf)
        $display("Incorrect Path 1");
    else
        $display("Correct Path 1");


    // 2.3 PATH 2
    OPMODE = 8'b00010000;
    A = 20; B = 10; C = 350; D = 25;
    CARRYIN = $random;
    BCIN = $random;
    PCIN = $random;
    repeat(3)@(negedge CLK);
    if(P != 0 || PCOUT != 0 || M != 'h2bc ||
    CARRYOUT != 0 || CARRYOUTF != 0 || BCOUT != 'h23)
        $display("Incorrect Path 2");
    else
        $display("Correct Path 2");

    // 2.4 PATH 3
    OPMODE = 8'b00001010;
    A = 20; B = 10; C = 350; D = 25;
    CARRYIN = $random;
    BCIN = $random;
    PCIN = $random;
    repeat(3)@(negedge CLK);
    if(P != 0 || PCOUT != 0 || M != 'hc8 ||
    CARRYOUT != 0 || CARRYOUTF != 0 || BCOUT != 'ha)
        $display("Incorrect Path 3");
    else
        $display("Correct Path 3");


    // 2.5 PATH 4
    OPMODE = 8'b10100111;
    A = 5; B = 6; C = 350; D = 25; PCIN = 3000;
    CARRYIN = $random;
    BCIN = $random;
    repeat(3)@(negedge CLK);
    if(P != 'hfe6fffec0bb1 || PCOUT != 'hfe6fffec0bb1 || M != 'h1e ||
    CARRYOUT != 1 || CARRYOUTF != 1 || BCOUT != 'h6)
        $display("Incorrect Path 4");
    else
        $display("Correct Path 4");


$stop;
end

endmodule
