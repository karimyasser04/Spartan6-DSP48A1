module active_high_dff #(
    parameter RSTTYPE = "SYNC",
    parameter WIDTH = 1
)(
    input clk,
    input rst,
    input CE,
    input [WIDTH-1:0] D,
    output reg [WIDTH-1:0] Q,
    output [WIDTH-1:0] Qbar
);

generate

if (RSTTYPE == "SYNC") begin

    always @(posedge clk) begin
        if (rst)
            Q <= 1'b0;
        else if (CE)
            Q <= D;
    end

end

else begin

    always @(posedge clk or posedge rst) begin
        if (rst)
            Q <= 1'b0;
        else if (CE)
            Q <= D;
    end

end

endgenerate

assign Qbar = ~Q;

endmodule