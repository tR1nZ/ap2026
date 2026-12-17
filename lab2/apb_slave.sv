`timescale 1ns/1ps
module apb_slave #(
    parameter PATTERN_MODE = 0,
    parameter [31:0] BASE = 32'h00000000
) (
    input wire pclk,
    input wire presetn,
    input wire [31:0] paddr,
    input wire [31:0] pwdata,
    input wire psel,
    input wire penable,
    input wire pwrite,
    output wire pready,
    output wire pslverr,
    output reg [31:0] prdata
);
    reg [31:0] register_with_some_name, date_word, surname_word, name_word;
    wire [31:0] offset = paddr - BASE;
    wire valid = offset == 0 || (!PATTERN_MODE &&
                 (offset == 4 || offset == 8 || offset == 12));

    assign pready = presetn && psel && penable;
    assign pslverr = pready && !valid;

    always @* begin
        prdata = 0;
        if (pready && !pwrite && valid)
            case (offset)
                0:  prdata = register_with_some_name;
                4:  prdata = date_word;
                8:  prdata = surname_word;
                12: prdata = name_word;
                default: prdata = 0;
            endcase
    end

    always @(posedge pclk) begin
        if (!presetn) begin
            register_with_some_name <= PATTERN_MODE ? 32'haaaa_aaaa : 0;
            date_word <= 0;
            surname_word <= 0;
            name_word <= 0;
        end else if (pready && pwrite && valid) begin
            case (offset)
                0:  register_with_some_name <= PATTERN_MODE ?
                    (pwdata[0] ? 32'h5555_5555 : 32'haaaa_aaaa) : pwdata;
                4:  date_word <= pwdata;
                8:  surname_word <= pwdata;
                12: name_word <= pwdata;
                default: ;
            endcase
        end
    end

    // synthesis translate_off
    always @(posedge pclk)
        if (pready) begin
            if (pslverr)
                $display("%0t ns APB ERROR paddr=%08h", $time, paddr);
            else if (pwrite)
                $display("%0t ns APB WRITE paddr=%08h pwdata=%08h", $time, paddr, pwdata);
            else
                $display("%0t ns APB READ  paddr=%08h prdata=%08h", $time, paddr, prdata);
        end
    // synthesis translate_on
endmodule
