module cu(
    input clk, rst_n,
    input IS_R, IS_IMM, IS_LUI, IS_LW, IS_SW, IS_BEQ, IS_JAL, IS_JALR,
    input ZF,
    output reg PC_Write, PC0_Write, IR_Write, Reg_Write, Mem_Write,
    output reg en_RR, en_F, en_WB,  // 运算器使能信号
    output reg [1:0] w_data_s, pc_s,
    output reg alu_srcB   // 0: ALU_B 选择寄存器值, 1: 选择立即数
);

// 状态定义
localparam S1  = 4'd1;  // 取指周期
localparam S2  = 4'd2;  // 译码/读寄存器周期
localparam S3  = 4'd3;  // R型运算执行
localparam S4  = 4'd4;  // R/I型写回
localparam S5  = 4'd5;  // I型运算执行
localparam S6  = 4'd6;  // lui写回
localparam S7  = 4'd7;  // 地址计算
localparam S8  = 4'd8;  // lw读存储器
localparam S9  = 4'd9;  // lw写回
localparam S10 = 4'd10; // sw写存储器
localparam S11 = 4'd11; // jal转移并链接
localparam S12 = 4'd12; // jalr转移并链接
localparam S13 = 4'd13; // beq比较
localparam S14 = 4'd14; // beq转移判断

reg [3:0] current_state, next_state;

// 状态转移（时序逻辑）
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) current_state <= S1;
    else current_state <= next_state;
end

// 下一状态计算（组合逻辑）
always @(*) begin
    case(current_state)
        S1: next_state = S2;
        S2: begin
            if(IS_R) next_state = S3;
            else if(IS_IMM) next_state = S5;
            else if(IS_LUI) next_state = S6;
            else if(IS_LW || IS_SW || IS_JALR) next_state = S7;
            else if(IS_BEQ) next_state = S13;
            else if(IS_JAL) next_state = S11;
            else next_state = S1;
        end
        S3:  next_state = S4;
        S4:  next_state = S1;
        S5:  next_state = S4;
        S6:  next_state = S1;
        S7:  next_state = IS_LW ? S8 : (IS_SW ? S10 : S12);
        S8:  next_state = S9;
        S9:  next_state = S1;
        S10: next_state = S1;
        S11: next_state = S1;
        S12: next_state = S1;
        S13: next_state = S14;
        S14: next_state = S1;
        default: next_state = S1;
    endcase
end

// 控制信号输出
always @(*) begin
    // 初始默认值
    PC_Write=0; PC0_Write=0; IR_Write=0; Reg_Write=0; Mem_Write=0;
    en_RR=0; en_F=0; en_WB=0; w_data_s=2'b00; pc_s=2'b00;
    alu_srcB = 0;
    
    case(current_state)
        S1: begin  // 取指周期
            PC_Write = 1; PC0_Write = 1; IR_Write = 1;
            pc_s = 2'b00; // PC自增4
        end
        
        S2: en_RR = 1; // 读寄存器到暂存器A/B
        
        S3: en_F = 1;  // R型运算执行，锁存结果
        
        S4: begin  // R/I型写回
            Reg_Write = 1; en_WB = 1;
            w_data_s = 2'b00; // 选择ALU结果
        end
        
        S5: begin          // I 型运算执行
            en_F = 1;
            alu_srcB = 1;   // B 选立即数
        end
        
        S6: begin  // lui写回
            Reg_Write = 1; en_WB = 1;
            w_data_s = 2'b01; // 选择立即数
        end
        
        S7: begin          // 地址计算 (lw/sw/jalr)
            en_F = 1;
            alu_srcB = 1;   // B 选立即数
        end
        
        S9: begin  // lw写回
            Reg_Write = 1; en_WB = 1;
            w_data_s = 2'b10; // 选择存储器数据
        end
        
        S10: Mem_Write = 1; // sw写存储器
        
        S11: begin // jal转移并链接
            PC_Write = 1; Reg_Write = 1; en_WB = 1;
            w_data_s = 2'b11; // 选择PC+4写入rd
            pc_s = 2'b01;     // 跳转到PC0+imm32
        end
        
        S12: begin // jalr转移并链接
            PC_Write = 1; Reg_Write = 1; en_WB = 1;
            w_data_s = 2'b11; // 选择PC+4写入rd
            pc_s = 2'b10;     // 跳转到ALU结果（rs1+imm32）
        end
        
        S13: en_F = 1; // beq比较（A-B），产生ZF标志
        
        S14: begin // beq转移判断
            if(ZF) begin
                PC_Write = 1;
                pc_s = 2'b01; // ZF=1则转移
            end
        end
    endcase
end

endmodule