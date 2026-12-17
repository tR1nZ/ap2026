`timescale 1ns/1ps
module tb_apb;
    parameter PATTERN_MODE = 0;
    localparam [31:0] BASE = 32'h70000000;
    reg pclk = 0, presetn = 0;
    wire psel, penable, pwrite, pready, pslverr;
    wire [31:0] paddr, pwdata, prdata;
    reg [31:0] data;
    reg error;
    integer checks = 0;

    apb_master master (pclk, psel, penable, pwrite, paddr, pwdata,
                       pready, pslverr, prdata);
    apb_slave #(.PATTERN_MODE(PATTERN_MODE), .BASE(BASE)) dut
        (.pclk(pclk), .presetn(presetn), .paddr(paddr), .pwdata(pwdata),
         .psel(psel), .penable(penable), .pwrite(pwrite),
         .pready(pready), .pslverr(pslverr), .prdata(prdata));

    always #10 pclk = ~pclk;
    task automatic write_reg(input [31:0] offset, value);
        master.transfer(1, BASE + offset, value, data, error);
        if (error !== 0) $fatal(1, "Write error at %08h", offset);
        checks = checks + 1;
    endtask
    task automatic read_reg(input [31:0] offset, expected);
        master.transfer(0, BASE + offset, 0, data, error);
        if (error !== 0 || data !== expected)
            $fatal(1, "Read %08h expected %08h, got %08h", offset, expected, data);
        checks = checks + 1;
    endtask

    initial begin
        $timeformat(-9, 0, "", 6);
        $dumpfile(PATTERN_MODE ? "pattern.vcd" : "registers.vcd");
        $dumpvars(1, tb_apb);
        repeat (3) @(negedge pclk);
        presetn = 1;
        if (PATTERN_MODE) begin
            write_reg(0, 32'h12345678);
            read_reg(0, 32'haaaa_aaaa);
            repeat (8) @(negedge pclk);
            read_reg(0, 32'haaaa_aaaa);
            write_reg(0, 1);
            read_reg(0, 32'h5555_5555);
            repeat (8) @(negedge pclk);
            read_reg(0, 32'h5555_5555);
        end else begin
            write_reg(0, 12);
            write_reg(4, 32'h17122026);
            write_reg(8, "LESN");
            write_reg(12, "VLAD");
            read_reg(0, 12);
            read_reg(4, 32'h17122026);
            read_reg(8, "LESN");
            read_reg(12, "VLAD");
        end
        master.transfer(1, BASE + 16, 32'hffffffff, data, error);
        if (error !== 1) $fatal(1, "Out-of-range write must fail");
        master.transfer(0, BASE + 1, 0, data, error);
        if (error !== 1) $fatal(1, "Misaligned read must fail");
        read_reg(0, PATTERN_MODE ? 32'h5555_5555 : 12);
        $display("PASS: PATTERN_MODE=%0d, %0d checks", PATTERN_MODE, checks + 2);
    end
    initial begin
        #1100;
        if (checks < (PATTERN_MODE ? 7 : 9))
            $fatal(1, "APB timeout");
    end
endmodule
