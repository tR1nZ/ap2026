module Reg1L (
    input wire C,
    input wire [7:0] D,
    output wire [7:0] Q
);
    // C is reserved for the assigned board pin. D is entered on switches.
    // Inverse of the circular left shift: D = {Q[6:0], Q[7]}.
    assign Q = {D[0], D[7:1]};
endmodule
