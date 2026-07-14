`timescale 1ns/1ps
`define N 2

module mux_n(
    input [`N-1:0] in,
    input [$clog2(`N)-1:0] sel,
    output reg  out
);

always @(*) begin
    out = in[sel];
    
end

endmodule
