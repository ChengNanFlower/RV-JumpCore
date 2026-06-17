module if_stage(
    input clk,
    input rst_n,
    input pc_write,
    input [1:0] pc_s,
    input pc0_write,
    input ir_write,
    input [31:0] branch_addr,
    input [31:0] alu_f,
    output [31:0] pc,
    output [31:0] pc0,
    output [31:0] pc_add4,
    output [31:0] inst
);

wire [31:0] inst_rom;

// PC寄存器（带三选一）
pc_reg pc_u(
    .clk(clk), .rst_n(rst_n), .pc_write(pc_write), .pc_s(pc_s),
    .pc_add4(pc_add4), .branch_addr(branch_addr), .alu_f(alu_f), .pc(pc)
);

// PC自增4加法器
pc_add4 add4_u(.pc(pc), .pc_next(pc_add4));

// PC0寄存器（保存本条指令地址）
pc0_reg pc0_u(
    .clk(clk), .rst_n(rst_n), .pc0_write(pc0_write),
    .pc_in(pc), .pc0_out(pc0)
);

// ====================== Block Memory Generator IP核实例化 ======================
// 生成IP核时名称为inst_rom，配置为单端口ROM，32位宽，64深度
//inst_rom inst_rom_ip (
//  .clka(clk),      // 输入时钟，与单步时钟同步
//  .addra(pc[7:2]), // 地址线：256字深度对应pc[7:2]（字对齐）
//  .douta(inst_rom) // 32位指令输出
//);
// ==============================================================================

inst_rom_direct rom_u (
    .addra(pc[7:2]),
    .douta(inst_rom)
);

// 指令寄存器
ir_reg ir_u(
    .clk(clk), .rst_n(rst_n), .ir_write(ir_write),
    .inst_in(inst_rom), .inst(inst)
);

endmodule