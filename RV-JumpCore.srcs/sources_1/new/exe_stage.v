module exe_stage(
    input clk, rst_n,
    input [4:0] R_Addr_A, R_Addr_B, W_Addr,
    input [31:0] W_Data,
    input Reg_Write,
    input [3:0] ALU_OP,
    input en_RR, en_F, en_WB,
    input [31:0] alu_b_in,
    output [31:0] A, B, F,
    output [3:0] FR
);

wire [31:0] reg_rdata_a, reg_rdata_b, alu_f;
wire zf, sf, cf, of;

// RV32I标准寄存器堆
regfile_rv32i u_regfile(
    .R_Addr_A(R_Addr_A), .R_Addr_B(R_Addr_B), .W_Addr(W_Addr),
    .W_Data(W_Data), .Reg_Write(Reg_Write), .clk_Regs(clk),
    .en_WB(en_WB), .rst_n(rst_n), .R_Data_A(reg_rdata_a), .R_Data_B(reg_rdata_b)
);

// 运算暂存器
reg_file u_temp_regs(
    .Data_A(reg_rdata_a), .Data_B(reg_rdata_b), .Data_F(alu_f),
    .Flags({zf, sf, cf, of}), .clk(clk), .en_A(en_RR), .en_B(en_RR),
    .en_F(en_F), .rst_n(rst_n), .A(A), .B(B), .F(F), .FR(FR)
);

// ALU核心
alu u_alu(
    .ALU_A(A),
    .ALU_B(alu_b_in),   // 使用外部送来的选择结果
    .ALU_OP(ALU_OP),
    .ALU_F(alu_f), .ZF(zf), .SF(sf), .CF(cf), .OF(of)
);

endmodule