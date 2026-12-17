module board (
    input wire CLOCK_50, KEY0,
    input wire [7:0] SW,
    output wire [7:0] LEDR
);
    wire [3:0] address;
    wire read, write, waitrequest, readdatavalid;
    wire [31:0] writedata, readdata;
    nios_system system_on_chip (
        .clk_clk(CLOCK_50),
        .reset_reset_n(KEY0),
        .sw_export(SW),
        .led_export(LEDR),
        .avalon_address(address),
        .avalon_read(read), .avalon_write(write),
        .avalon_waitrequest(waitrequest), .avalon_readdatavalid(readdatavalid),
        .avalon_writedata(writedata), .avalon_readdata(readdata)
    );
    apb_peripheral apb (
        .clk(CLOCK_50), .reset_n(KEY0),
        .address(address[3:2]), .read(read), .write(write),
        .writedata(writedata), .readdata(readdata),
        .readdatavalid(readdatavalid), .waitrequest(waitrequest)
    );
endmodule
