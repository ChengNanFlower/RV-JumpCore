module branch_adder(
    input [31:0] pc0,
    input [31:0] imm32,
    output [31:0] branch_addr
);

assign branch_addr = pc0 + imm32;

endmodule