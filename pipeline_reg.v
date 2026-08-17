module pipeline_reg #(
    parameter RSTTYPE = "SYNC",
    parameter WIDTH = 18
)(
    input CLK,
    input RST,
    input CE,
    input [WIDTH-1:0] in,
    input SEL,
    output [WIDTH-1:0] out
);

wire [WIDTH-1:0] Q;

generate

if (RSTTYPE == "SYNC") begin

    active_high_dff #(.RSTTYPE(RSTTYPE), .WIDTH(WIDTH)) DFF (
        .clk(CLK),
        .rst(RST),
        .CE(CE),
        .D(in),
        .Q(Q),
        .Qbar()
    );

end

else begin

    active_high_dff #(.RSTTYPE(RSTTYPE), .WIDTH(WIDTH)) DFF (
        .clk(CLK),
        .rst(RST),
        .CE(CE),
        .D(in),
        .Q(Q),
        .Qbar()
    );

end

endgenerate

assign out = SEL ? Q : in;
    
endmodule