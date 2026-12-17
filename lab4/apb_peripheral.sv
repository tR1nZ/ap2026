`timescale 1ns/1ps
module apb_peripheral (
    input wire clk, reset_n,
    input wire [1:0] address,
    input wire read, write,
    input wire [31:0] writedata,
    output reg [31:0] readdata,
    output reg readdatavalid,
    output wire waitrequest
);
    localparam IDLE = 2'd0, SETUP = 2'd1, ACCESS = 2'd2;
    reg [1:0] state, address_latched;
    reg write_latched;
    reg [31:0] data_latched;
    wire psel = state != IDLE;
    wire penable = state == ACCESS;
    wire pready;
    wire pslverr;
    wire [31:0] prdata;

    assign waitrequest = !penable || !pready;

    always @(posedge clk) begin
        if (!reset_n) begin
            state <= IDLE;
            address_latched <= 0;
            write_latched <= 0;
            data_latched <= 0;
            readdata <= 0;
            readdatavalid <= 0;
        end else begin
            readdatavalid <= 0;
            case (state)
                IDLE: if (read || write) begin
                    address_latched <= address;
                    write_latched <= write;
                    data_latched <= writedata;
                    state <= SETUP;
                end
                SETUP: state <= ACCESS;
                ACCESS: if (pready) begin
                    if (!write_latched) begin
                        readdata <= prdata;
                        readdatavalid <= 1;
                    end
                    state <= IDLE;
                end
                default: state <= IDLE;
            endcase
        end
    end

    apb_slave registers (
        .pclk(clk), .presetn(reset_n),
        .paddr({28'b0, address_latched, 2'b00}), .pwdata(data_latched),
        .psel(psel), .penable(penable), .pwrite(write_latched),
        .pready(pready), .pslverr(pslverr), .prdata(prdata)
    );
endmodule
