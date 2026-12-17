`timescale 1ns/1ps
module apb_master (
    input wire pclk,
    output reg psel = 0, penable = 0, pwrite = 0,
    output reg [31:0] paddr = 0, pwdata = 0,
    input wire pready, pslverr,
    input wire [31:0] prdata
);
    task automatic transfer(
        input bit write_op,
        input [31:0] address, write_data,
        output reg [31:0] read_data,
        output reg error
    );
        @(negedge pclk);
        psel = 1;
        penable = 0;
        pwrite = write_op;
        paddr = address;
        pwdata = write_data;
        @(negedge pclk);
        penable = 1;
        do @(posedge pclk); while (!pready);
        read_data = prdata;
        error = pslverr;
        @(negedge pclk);
        psel = 0;
        penable = 0;
    endtask
endmodule
