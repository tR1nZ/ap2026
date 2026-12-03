module rsp (
    input wire [7:0] Q,
    output wire [2:0] Y
);
    function [2:0] decode;
        input [7:0] state;
        begin
            case (state)
                8'h08, 8'h10, 8'h20, 8'h80: decode = 3'b001;
                8'h01, 8'h40:               decode = 3'b010;
                8'h02, 8'h04:               decode = 3'b100;
                default:                    decode = 3'b000;
            endcase
        end
    endfunction

    assign Y = decode(Q);
endmodule
