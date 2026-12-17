`timescale 1ns/1ps
module tb_system;
    reg clk = 0, reset_n = 0;
    reg [7:0] sw = 8'hA5;
    wire [7:0] led;
    reg passed = 0;
    board dut(clk, reset_n, sw, led);
    always #10 clk = ~clk;

    task automatic phase(input [7:0] value);
        @(led);
        if (led !== value) $fatal(1, "Phase %02h expected, got %02h", value, led);
        $display("%0t ns LEDR=%02h", $time, led);
    endtask

    initial begin
        $timeformat(-9, 0, "", 10);
        $dumpfile("system.vcd");
        $dumpvars(1, tb_system);
        repeat (12) @(negedge clk);
        reset_n = 1;
        phase(8'hA5);
        @(negedge clk) sw = 8'hDA;
        phase(8'hDA);
        @(negedge clk) sw = 8'h40;
        phase(8'h09); // A red, B red
        phase(8'h0C); // A green, B red
        phase(8'h0A); // A yellow, B red
        phase(8'h09);
        phase(8'h21); // A red, B green
        phase(8'h11); // A red, B yellow
        phase(8'h09);
        passed = 1;
        $display("PASS: Nios II PIO echo and full traffic cycle");
    end
endmodule
