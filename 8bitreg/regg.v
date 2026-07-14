`timescale 1ns/1ps

module regg(
    input wire clk , rst,
    input wire [7:0] d ,
    output reg [7:0] q  

);

always @(posedge clk or negedge rst) begin
    if (!rst) begin
        q <= 8'b000;
    end else begin
        q <= d;
    end
end 

endmodule
