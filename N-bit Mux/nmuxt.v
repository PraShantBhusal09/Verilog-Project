`timescale 1ns/1ps
`define N 2
`define S $clog2(`N)


module muxt;
    reg [`N-1:0] in ;
    reg [`S-1:0] sel;
    wire out;

//loop variables
     integer i, j;
    integer test_count = 0; 

    mux_n DUT (
        .in(in),
        .sel(sel),
        .out(out)
    );

initial begin
    $dumpfile("nbitmux.vcd");
    $dumpvars(0, muxt);

    $display("Time | Inputs | select | Output");
    $display("-------------------------------");
   
   $monitor("%0t | %b | %b | %b", $time, in, sel, out);


  for (i = 0; i < (2**`N); i = i + 1) begin
            in = i;
            for (j = 0; j < `N; j = j + 1) begin
                sel = j;
                #5;
            end
        end

        #5 $finish;
    end
  

endmodule