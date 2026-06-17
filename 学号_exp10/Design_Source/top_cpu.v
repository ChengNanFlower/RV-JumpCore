module top_cpu(
    input clk_100M,
    input [35:0] SW,
    input [7:0] BT,
    output [35:0] LED,
    output [2:0] RYG1,
    output [2:0] RYG2,
    output [7:0] SEG,
    output [7:0] AN
);

// 按键与开关映射
wire clk_step = BT[1];       // BT1：单步时钟（按一次执行一个周期）
wire rst_n = !BT[0];         // BT0：全局复位（按下复位）
wire [1:0] disp_sel = SW[35:34]; // SW35-34：显示选择

// 内部信号
wire [31:0] pc, pc0, pc_add4, inst, imm32, branch_addr;
wire [31:0] alu_a, alu_b, alu_f, mdr, w_data;
wire [4:0] rs1, rs2, rd;
wire [6:0] opcode, funct7;
wire [2:0] funct3;
wire [3:0] flags, ALU_OP;
wire ZF = flags[3]; // 标志位顺序：{ZF,SF,CF,OF}

// 控制与译码信号
wire IS_R, IS_IMM, IS_LUI, IS_LW, IS_SW, IS_BEQ, IS_JAL, IS_JALR;
wire PC_Write, PC0_Write, IR_Write, Reg_Write, Mem_Write;
wire en_RR, en_F, en_WB;
wire [1:0] w_data_s, pc_s;

wire alu_srcB;      // 从 cu 引出的控制信号
wire [31:0] alu_b_src;   // ALU 的实际 B 端口输入
assign alu_b_src = alu_srcB ? imm32 : alu_b;

// 1. 取指模块
if_stage if_u(
    .clk(clk_step), .rst_n(rst_n), .pc_write(PC_Write), .pc_s(pc_s),
    .pc0_write(PC0_Write), .ir_write(IR_Write), .branch_addr(branch_addr),
    .alu_f(alu_f), .pc(pc), .pc0(pc0), .pc_add4(pc_add4), .inst(inst)
);

// 2. 初级译码
id1 id1_u(
    .inst(inst), .rs1(rs1), .rs2(rs2), .rd(rd),
    .opcode(opcode), .funct3(funct3), .funct7(funct7)
);

// 3. 立即数扩展
immu immu_u(
    .inst(inst), .opcode(opcode), .funct3(funct3), .imm32(imm32)
);

// 4. 二级译码
id2 id2_u(
    .opcode(opcode), .funct3(funct3), .IS_R(IS_R), .IS_IMM(IS_IMM),
    .IS_LUI(IS_LUI), .IS_LW(IS_LW), .IS_SW(IS_SW), .IS_BEQ(IS_BEQ),
    .IS_JAL(IS_JAL), .IS_JALR(IS_JALR)
);

// 5. ALU控制
alu_control alu_ctrl_u(
    .IS_R(IS_R), .IS_IMM(IS_IMM), .IS_BEQ(IS_BEQ),
    .IS_LW(IS_LW), .IS_SW(IS_SW), .IS_JALR(IS_JALR),
    .funct3(funct3), .funct7(funct7), .ALU_OP(ALU_OP)
);

// 6. 相对转移地址加法器
branch_adder branch_adder_u(
    .pc0(pc0), .imm32(imm32), .branch_addr(branch_addr)
);

// 7. 执行阶段
exe_stage exe_u(
    .clk(clk_step), .rst_n(rst_n), .R_Addr_A(rs1), .R_Addr_B(rs2),
    .W_Addr(rd), .W_Data(w_data), .Reg_Write(Reg_Write),
    .ALU_OP(ALU_OP), .en_RR(en_RR), .en_F(en_F), .en_WB(en_WB),
    .alu_b_in(alu_b_src),   // 多路器输出给 ALU
    .A(alu_a), .B(alu_b), .F(alu_f), .FR(flags)
);

// 8. 访存阶段
mem_stage mem_u(
    .clk(clk_step), .mem_write(Mem_Write), .addr(alu_f[9:2]),
    .w_data(alu_b), .r_data(mdr)
);

// 9. W_Data四选一
wdata_mux wdata_mux_u(
    .w_data_s(w_data_s),
    .alu_f(alu_f),
    .imm32(imm32),
    .mdr(mdr),
    .pc0_plus4(pc0 + 32'd4),    // 计算 pc0 + 4
    .w_data(w_data)
);

// 10. 控制单元
cu cu_u(
    .clk(clk_step), .rst_n(rst_n), .IS_R(IS_R), .IS_IMM(IS_IMM),
    .IS_LUI(IS_LUI), .IS_LW(IS_LW), .IS_SW(IS_SW), .IS_BEQ(IS_BEQ),
    .IS_JAL(IS_JAL), .IS_JALR(IS_JALR), .ZF(ZF), .PC_Write(PC_Write),
    .PC0_Write(PC0_Write), .IR_Write(IR_Write), .Reg_Write(Reg_Write),
    .Mem_Write(Mem_Write), .en_RR(en_RR), .en_F(en_F), .en_WB(en_WB),
    .w_data_s(w_data_s), .pc_s(pc_s), .alu_srcB(alu_srcB)
);

// 11. 显示选择（可切换显示PC/IR/ALU结果/MDR）
reg [31:0] disp_data;
always @(*) begin
    case(disp_sel)
        2'b00: disp_data = pc;
        2'b01: disp_data = inst;
        2'b10: disp_data = alu_f;
        2'b11: disp_data = mdr;
        default: disp_data = pc;
    endcase
end

// 12. 数码管驱动
seg7_driver seg7_u(
    .clk(clk_100M), .data_in(disp_data), .seg(SEG), .an(AN)
);

// 13. LED输出
assign LED[4:0]   = rs1;
assign LED[9:5]   = rs2;
assign LED[14:10] = rd;
assign LED[21:15] = opcode;
assign LED[24:22] = funct3;
assign LED[31:25] = funct7;
assign LED[35:32] = flags;

// 14. 三色灯（默认关闭，可自行扩展状态指示）
assign RYG1 = 3'b111;
assign RYG2 = 3'b111;

endmodule