`timescale 1ns/1ps
module lab1_tb;
    reg C = 0;
    reg [7:0] D = 8'h02;
    wire [2:0] Y;
    reg [2:0] samples [0:7];
    reg [2:0] expected [0:255];
    integer i, c;
    lab1 dut (.C(C), .D(D), .Y(Y));

    initial begin
        samples[0] = 3'b010;
        samples[1] = 3'b100;
        samples[2] = 3'b100;
        samples[3] = 3'b001;
        samples[4] = 3'b001;
        samples[5] = 3'b001;
        samples[6] = 3'b010;
        samples[7] = 3'b001;
        for (i = 0; i < 256; i = i + 1)
            expected[i] = 3'b000;
        for (i = 0; i < 8; i = i + 1)
            expected[1 << ((i + 1) % 8)] = samples[i];

        $timeformat(-9, 0, " ns", 0);
`ifndef VCD_FROM_TCL
        $dumpfile("lab1.vcd");
        $dumpvars(0, lab1_tb);
`endif
        for (i = 0; i < 9; i = i + 1) begin
            D = 8'h01 << ((i + 1) % 8);
            #25;
            C = 1;
            #24;
            if (Y !== samples[i % 8])
                $fatal(1, "Sequence mismatch at step %0d", i + 1);
            $display("step=%0d t=%0t D=%02h Y=%03b", i + 1, $time, D, Y);
            #1;
            C = 0;
        end
        for (c = 0; c < 2; c = c + 1) begin
            C = c;
            for (i = 0; i < 256; i = i + 1) begin
                D = i;
                #50;
                if (Y !== expected[i])
                    $fatal(1, "C=%b D=%02h expected=%03b actual=%03b", C, D, expected[i], Y);
            end
        end
        $display("PASS: 9 sequence samples and all 512 {C,D} input combinations");
        $finish;
    end
endmodule
