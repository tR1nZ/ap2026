module board (
    input wire CLOCK_50, KEY0,
    input wire [7:0] SW,
    output wire [7:0] LEDR
);
    nios_system system_on_chip (
        .clk_clk(CLOCK_50),
        .reset_reset_n(KEY0),
        .sw_export(SW),
        .led_export(LEDR)
    );
endmodule
