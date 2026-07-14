`timescale 1ns/1ps

module reggt;
    reg clk;
    reg rst;
    reg [7:0] d;
    wire [7:0] q;

    regg DUT(
        .clk(clk),
        .rst(rst),
        .d(d),
        .q(q)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("reggt.vcd");
        $dumpvars(0, reggt);
        

        $display("Time       |  clk   | rst   |  d  |  q");   

        $monitor("%0t        | %b      | %b   | %h  | %h", $time, clk, rst, d, q);

        rst = 0; d = 8'b00000000;
        #5 rst = 1;
        #10 d = 8'b00000000;
        #10 d = 8'b11111111;
        #10 rst = 0;
        #10 rst = 1;
        #10 d = 8'b10101010;
        #20 $finish;
    end

endmodule 
