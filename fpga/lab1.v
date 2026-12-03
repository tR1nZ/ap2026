module lab1 (
    input wire C,
    input wire [7:0] D,
    output wire [2:0] Y
);
    wire [7:0] Q;
    Reg1L reg_state (.C(C), .D(D), .Q(Q));
    rsp decoder (.Q(Q), .Y(Y));
endmodule
