module wdata_mux(
    input [1:0] w_data_s,
    input [31:0] alu_f,    // 00: ALU结果（R/I型运算）
    input [31:0] imm32,    // 01: 立即数（lui）
    input [31:0] mdr,      // 10: 存储器数据（lw）
    input [31:0] pc0_plus4,  // 11: PC+4（jal/jalr链接）
    output reg [31:0] w_data
);

always @(*) begin
    case(w_data_s)
        2'b00: w_data = alu_f;
        2'b01: w_data = imm32;
        2'b10: w_data = mdr;
        2'b11: w_data = pc0_plus4;
        default: w_data = alu_f;
    endcase
end

endmodule