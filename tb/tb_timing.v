// SYNTHETIC timing cases: what happens when the "stable before rising edge" rule is broken
`timescale 1ns/1ns
module tb_timing;
    reg clk = 0, reset = 1, enable = 0, a = 0, b = 0;
    wire out;
    integer errors = 0;
    controller dut (.clk(clk), .reset(reset), .enable(enable),
                    .input_a(a), .input_b(b), .out(out));
    always #5 clk = ~clk;          // rising edges at 5, 15, 25 ... ns

    task check(input [8*40:1] name, input exp);
        begin
            if (out !== exp) errors = errors + 1;
            $display("t=%0t ns %0s: expected=%b observed=%b %0s",
                $time, name, exp, out, out === exp ? "PASS" : "FAIL");
        end
    endtask

    initial begin
        $dumpfile("results/timing.vcd");
        $dumpvars(0, tb_timing);
        @(negedge clk); reset = 0; enable = 1; a = 1; b = 0;   // t=10
        @(posedge clk); #2;            // t=17, input_b changes AFTER the edge at 15
        b = 1; #1; check("late change, before next edge", 0);
        @(posedge clk); #1; check("late change, after next edge", 1);
        @(negedge clk); b = 0;         // t=30
        @(posedge clk); #2; b = 1; #3; b = 0;   // pulse 37-40 ns, between edges
        @(posedge clk); #1; check("short pulse between edges", 0);
        @(negedge clk); b = 1;
        @(posedge clk); #2; reset = 1; #1; check("reset raised, before edge", 1);
        @(posedge clk); #1; check("reset raised, after edge", 0);
        $display("Timing errors=%0d", errors);
        $finish;
    end
endmodule
