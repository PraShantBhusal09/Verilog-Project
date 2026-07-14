`timescale 1ns/1ps

module alu_tb;
    reg [7:0] a;
    reg [7:0] b;
    reg [2:0] op;
    reg en;

    wire [7:0] out;

// Simple ALU model to drive 'out' for the testbench
module alu(
    input [7:0] a,
    input [7:0] b,
    input [2:0] op,
    input en,
    output reg [7:0] out
);
    always @(*) begin
        if (!en) begin
            out = 8'd0;
        end else begin
            case (op)
                3'b000: out = a + b;        // Addition
                3'b001: out = a - b;        // Subtraction
                3'b010: out = a & b;        // AND
                3'b011: out = a | b;        // OR
                3'b100: out = a ^ b;        // XOR
                3'b101: out = ~a;           // NOT (on A)
                3'b110: out = a + 1;        // Increment A
                3'b111: out = a - 1;        // Decrement A
                default: out = 8'd0;
            endcase
        end
    end
endmodule

  
      alu DUT (
        .a(a),
        .b(b),
        .op(op),
        .en(en),
        .out(out)
    );

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        // Display results
        $display("----------------------------------------------------------");
        $display("Time\tEn\tOp\tA\tB\tOutput");
        $display("----------------------------------------------------------");

        $monitor("%0t\t%b\t%b\t%d\t%d\t%d",
                 $time, en, op, a, b, out);

        // Enable ALU
        en = 1;

        // Test values
        a = 8'd25;
        b = 8'd10;

        // Test each operation
        op = 3'b000; #10;   // Addition
        op = 3'b001; #10;   // Subtraction
        op = 3'b010; #10;   // AND
        op = 3'b011; #10;   // OR
        op = 3'b100; #10;   // XOR
        op = 3'b101; #10;   // NOT
        op = 3'b110; #10;   // Increment
        op = 3'b111; #10;   // Decrement

        // Disable ALU
        en = 0;
        #10;

        // Overflow test
        en = 1;
        a = 8'd255;
        b = 8'd1;
        op = 3'b000;
        #10;

        // Underflow test
        a = 8'd0;
        b = 8'd1;
        op = 3'b001;
        #10;

        $finish;

    end

endmodule
