# RISC-V 多周期 CPU 设计 — 实验10：实现转移指令

## 项目概述

本项目在已实现的 RISC-V RV32I 子集多周期 CPU（支持 R 型、I 型运算指令、U 型（lui）、访存指令 lw/sw）基础上，新增 **beq、jal、jalr** 三条转移指令的支持。

- **目标 FPGA 板**：HCS_A02 系列（100MHz 时钟，36 路开关，36 路 LED，8 个按键，8 位数码管）
- **开发环境**：Xilinx Vivado
- **仿真工具**：Vivado Simulator（行为仿真）

## 目录结构

```
RV-JumpCore/
├── Design Source/            # Verilog 源代码（21 个模块）
│   ├── top_cpu.v            # 顶层连线模块
│   ├── cu.v                 # 控制单元（14 状态 FSM）
│   ├── if_stage.v           # 取指阶段
│   ├── id1.v                # 初级译码
│   ├── id2.v                # 二级译码
│   ├── immu.v               # 立即数生成（R/I/S/B/U/J 六种格式）
│   ├── alu.v                # ALU 运算核心（10 种运算）
│   ├── alu_control.v        # ALU 操作码生成
│   ├── exe_stage.v          # 执行阶段
│   ├── regfile_rv32i.v      # 32×32 位寄存器堆
│   ├── reg_file.v           # 暂存器（A/B/F/FR）
│   ├── mem_stage.v          # 访存阶段
│   ├── data_mem.v           # 数据存储器（256 字深度）
│   ├── wdata_mux.v          # 写回数据四选一
│   ├── pc_reg.v             # PC 寄存器（含三选一）
│   ├── pc_add4.v            # PC+4 加法器
│   ├── pc0_reg.v            # PC0 寄存器（新增）
│   ├── branch_adder.v       # 相对转移地址加法器（新增）
│   ├── ir_reg.v             # 指令寄存器
│   ├── inst_rom_direct.v    # 指令 ROM（测试程序固化）
│   └── seg7_driver.v        # 8 位数码管扫描驱动
├── Simulation Source/       # 仿真模块（tb_top_cpu.v）
├── Constraints/             # 管脚约束文件
│   └── HCS_A02_ALL.xdc     # HCS_A02 开发板 XDC 约束
└── README.md                # 项目说明
```

## 支持的指令集

| 指令类型 | 助记符 | 指令格式 |
| :--- | :--- | :--- |
| **R 型运算** | add, sub, and, or, xor, slt, sltu, sll, srl, sra | R-type |
| **I 型运算** | addi, ori, andi, xori, slti, sltiu, slli, srli, srai | I-type |
| **访存** | lw, sw | I-type / S-type |
| **U 型** | lui | U-type |
| **条件分支** | **beq** | **B-type** |
| **无条件跳转** | **jal** | **J-type** |
| **寄存器跳转** | **jalr** | **I-type** |

## 状态机设计

多周期 CPU 采用 14 状态 FSM：

```
S1(取指) → S2(译码) → S3(R型执行) → S4(R/I型写回) → S1
                    → S5(I型执行) → S4 → S1
                    → S6(lui写回) → S1
                    → S7(地址计算) → S8(lw读) → S9(lw写回) → S1
                                  → S10(sw写) → S1
                                  → S12(jalr跳转链接) → S1  ★ 新增
                    → S11(jal跳转链接) → S1  ★ 新增
                    → S13(beq减法比较) → S14(beq条件跳转) → S1  ★ 新增
```

注：★ 标记状态为本实验新增。

## 快速开始

### 1. 创建 Vivado 工程

```
1. 打开 Vivado → Create Project
2. 选择目标 FPGA：与 HCS_A02_ALL.xdc 配套的器件
3. 添加 Design Source/ 下所有 .v 文件
4. 添加 Constraints/HCS_A02_ALL.xdc
```

### 2. 运行仿真

```
1. 添加仿真文件（Simulation Source/tb_top_cpu.v）
2. Flow Navigator → Simulation → Run Behavioral Simulation
3. 观察波形中 PC/IR/ALU_F/MDR/ZF 等信号，对照 progress.txt 验证
```

### 3. 综合与下载

```
1. Flow Navigator → Generate Bitstream
2. 连接 FPGA 开发板，Open Hardware Manager
3. Program device → 下载 .bit 文件
```

### 4. 板级操作

| 操作 | 功能 |
| :--- | :--- |
| BT[0] 按下 | 全局复位 |
| BT[1] 按下 | 单步时钟（每次执行一个状态周期） |
| SW[35:34] = 00 | 数码管显示 PC |
| SW[35:34] = 01 | 数码管显示 IR（当前指令） |
| SW[35:34] = 10 | 数码管显示 ALU 结果 |
| SW[35:34] = 11 | 数码管显示 MDR（存储器数据） |

**预期结果：** 完整执行 113 拍后，SW[35:34] = 11 时数码管显示 `00000006`。

## 关键设计决策

1. **PC0 寄存器**：在 S1 取指周期锁存"更新前的 PC 值"，作为当前指令地址，用于相对转移地址计算
2. **jalr 复用 S7**：jalr 复用 lw/sw 的地址计算阶段（S7），使用 ALU 计算 `rs1 + imm32`，之后在 S12 完成跳转
3. **beq 两拍执行**：S13 完成减法比较并锁存 ZF 标志，S14 根据 ZF 决定是否跳转（PC_Write = ZF）
4. **W_Data 四选一**：新增 11 通路（PC0+4），用于 jal/jalr 的链接地址写回

## 测试程序执行流程

```
main:     addi a0, zero, 0x10    # 数据首址
          ori  a1, zero, 3       # 累加个数
          xori a2, zero, 0x30    # 结果存放地址
          jal  ra, BankSum       # 调用子程序
          lw   s0, 0(a2)         # 读出累加和（期望 6）

BankSum:  add  t0, a0, zero
          or   t1, a1, zero
          and  t2, zero, zero
L:        lw   t3, 0(t0)
          add  t2, t2, t3
          addi t0, t0, 4
          addi t1, t1, -1
          beq  t1, zero, exit    # 条件退出
          jal  zero, L           # 循环跳转
exit:     sw   t2, 0(a2)
          jalr zero, 0(ra)       # 子程序返回
```

**验证结果：** 累加和 = 1 + 2 + 3 = 6 ✅
