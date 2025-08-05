module reg_mux(clk, en, in0, sel, rst, out);

parameter WIDTH = 18;
parameter RSTTYPE = "SYNC"; 

input clk,sel,en,rst;
input [WIDTH-1:0] in0;
output [WIDTH-1:0] out;
reg [WIDTH-1:0] in1;
generate 
    if(RSTTYPE == "SYNC") begin
        always @(posedge clk) begin
            if(rst) 
                in1 <= 0; 
            else 
                if(en) in1 <= in0;
        end
    end
    else if(RSTTYPE == "ASYNC") begin
        always @(posedge clk or posedge rst) begin
            if(rst) 
                in1 <= 0; 
            else
                if(en) in1 <= in0;
        end
    end 
endgenerate
assign out = (sel) ? in1 : in0; // 1 registered input, 1 unregistered input
endmodule

