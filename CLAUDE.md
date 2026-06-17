# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

RISC-V 多周期 CPU 设计（RV32I 子集），在 FPGA 开发板上用 Verilog 实现。本实验（实验10）在已有的 R/I 型运算、U 型（lui）、访存（lw/sw）指令基础上，新增 **beq、jal、jalr** 三条转移指令的支持。

目标 FPGA 板资源：100MHz 时钟、36 路开关、36 路 LED、8 个按键、8 位数码管、三色灯。

## 开发环境

- **Xilinx Vivado** — 综合、布线、生成比特流、行为仿真
- 约束文件：`RV-JumpCore.srcs/constrs_1/new/HCS_A02_ALL.xdc`
- 无 Vivado 工程文件（`.xpr`），需手动创建工程并添加 `sources_1/new/` 下的所有 `.v` 文件

## 模块架构与数据流

```
clk_step → [if_stage] → inst → [id1/id2/immu] → 译码信号
               ↑                        ↓
           pc_reg                  [cu] FSM状态机
           pc0_reg                    ↓
           branch_adder     [exe_stage] ← ALU, RegFile, 暂存器
               ↑                        ↓
               └──── branch_addr    [mem_stage] → [wdata_mux] → 写回RegFile
```

### 核心模块职责

| 模块 | 文件 | 功能 |
|:---|:---|:---|
| **top_cpu** | `top_cpu.v` | 顶层连线，FPGA 外设映射 |
| **if_stage** | `if_stage.v` | 取指：PC 寄存器、PC0 寄存器、IR 寄存器、指令 ROM |
| **id1** | `id1.v` | 初级译码：从指令中拆出 opcode/funct3/funct7/rs1/rs2/rd |
| **id2** | `id2.v` | 二级译码：识别指令类型（IS_R/IS_IMM/IS_LW/IS_BEQ/IS_JAL/IS_JALR 等） |
| **immu** | `immu.v` | 立即数生成（支持 R/I/S/B/U/J 六种格式） |
| **cu** | `cu.v` | **控制单元核心**：14 状态 FSM + 全部控制信号输出 |
| **alu_control** | `alu_control.v` | ALU 操作码生成（含 beq 的减法 1000、jalr/lw/sw 的加法 0000） |
| **exe_stage** | `exe_stage.v` | 执行阶段：寄存器堆 + 暂存器(A/B/F/FR) + ALU |
| **mem_stage** | `mem_stage.v` | 访存阶段：data_mem 实例化 |
| **wdata_mux** | `wdata_mux.v` | 写回数据 4 选 1：00=ALU_F, 01=imm32, 10=MDR, 11=PC0+4 |
| **pc_reg** | `pc_reg.v` | PC 寄存器 + 3 选 1 选择器（00:PC+4, 01:PC0+imm32, 10:ALU_F） |
| **pc0_reg** | `pc0_reg.v` | 当前指令地址寄存器（S1 取指时锁存 PC 旧值） |
| **branch_adder** | `branch_adder.v` | 相对转移地址加法器：`PC0 + imm32` |

### 多周期状态机（CU.v）

```
S1(取指) → S2(译码) → S3(R型执行) → S4(R/I型写回) → S1
                    → S5(I型执行) → S4 → S1
                    → S6(lui写回) → S1
                    → S7(地址计算) → S8(lw读) → S9(lw写回) → S1
                                  → S10(sw写) → S1
                                  → S12(jalr跳转链接) → S1
                    → S11(jal跳转链接) → S1
                    → S13(beq减法比较) → S14(beq条件跳转) → S1
```

### FPGA 外设映射（top_cpu.v）

- **BT[0]**：全局复位（rst_n，按下 = 复位，低有效）
- **BT[1]**：单步时钟（clk_step，每按一次执行一个状态周期）
- **SW[35:34]**：数码管显示选择（00=PC, 01=IR, 10=ALU_F, 11=MDR）
- **LED[35:32]**：标志位 {ZF, SF, CF, OF}
- **LED[31:0]**：指令字段（funct7, funct3, opcode, rd, rs2, rs1）
- **AN[7:0] / SEG[7:0]**：8 位数码管扫描显示

## 测试程序

固化在 `inst_rom_direct.v` 中，数据初始化在 `data_mem.v` 中：

```assembly
# 数据：mem[0x10]=1, mem[0x14]=2, mem[0x18]=3
main:
    addi a0, zero, 0x10   # 数组首址
    ori  a1, zero, 3       # 累加个数
    xori a2, zero, 0x30    # 结果存放地址
    jal  ra, BankSum       # 调用子程序
    lw   s0, 0(a2)         # 读出累加和（期望值 = 6）
BankSum:
    add  t0, a0, zero      # t0 = 数据指针
    or   t1, a1, zero      # t1 = 计数器
    and  t2, zero, zero    # t2 = 累加和，初始清零
L:  lw   t3, 0(t0)         # 取数
    add  t2, t2, t3        # 累加
    addi t0, t0, 4         # 指针+4
    addi t1, t1, -1        # 计数器-1
    beq  t1, zero, exit    # 计数器=0 则退出循环
    jal  zero, L           # 否则继续循环
exit:
    sw   t2, 0(a2)         # 存累加和
    jalr zero, 0(ra)       # 返回
```

期望结果：累加和 = 1 + 2 + 3 = **6**，存入地址 `0x30`。

仿真记录 `progress.txt` 包含完整的 113 拍执行过程，验证通过的标志是最终 MDR = `0x00000006`。

## 关键设计约定

- **PC0 寄存器**在 S1 取指时与 PC 同步更新：PC 更新为 `PC+4` 的同时，PC0 锁存**更新前的 PC 值**（即当前指令的地址）
- **jal/jalr 的链接地址** = `PC0 + 4`（下一条指令地址），通过 wdata_mux 的 `11` 通路写回寄存器堆
- **beq** 的 ALU 运算在 S13 完成（减法），ZF 标志被锁存到 FR 寄存器；S14 根据 ZF 决定是否更新 PC
- **jalr** 复用 S7 计算地址（rs1 + imm32），然后在 S12 将 ALU_F 选通到 PC 并完成链接写回
- 数据存储器采用**同步读**（`posedge clk`），字节地址通过 `alu_f[9:2]` 转换为字地址
- 寄存器堆 x0 恒为 0（写使能被硬件屏蔽）
- BT[1] 作为单步时钟的引脚在约束文件中被设为 `CLOCK_DEDICATED_ROUTE FALSE`（绕开专用时钟引脚限制，因为按键输入不是时钟源）
