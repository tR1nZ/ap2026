`timescale 1ns/1ps
module tb_system;
    reg clk = 0, reset_n = 0;
    reg [7:0] sw = 0;
    wire [7:0] led;
    reg passed = 0;
    integer writes = 0, reads = 0;
    board dut(clk, reset_n, sw, led);
    always #10 if (!passed) clk = ~clk;
    always @(posedge clk) begin
        if (dut.apb.psel && dut.apb.penable) begin
            if (dut.apb.write_latched) writes = writes + 1;
            else reads = reads + 1;
        end
    end

    task automatic check_led(input [7:0] value);
        @(led);
        if (led !== value) $fatal(1, "LEDR expected %02h, got %02h", value, led);
        $display("%0t ns SW=%02h LEDR=%02h", $time, sw, led);
    endtask
    initial begin
        $timeformat(-9, 0, "", 8);
        $dumpfile("system.vcd");
        $dumpvars(1, tb_system);
        repeat (12) @(negedge clk);
        reset_n = 1;
        check_led(8'h8C);
        @(negedge clk) sw = 1;
        check_led(8'hA6);
        @(negedge clk) sw = 2;
        check_led(8'hCE);
        @(negedge clk) sw = 3;
        check_led(8'hC4);
        if (writes != 4 || reads < 8) $fatal(1, "Wrong number of APB transactions");
        $display("PASS: Nios II writes and reads four APB registers, %0d writes, %0d reads",
                 writes, reads);
        passed = 1;
    end
endmodule
