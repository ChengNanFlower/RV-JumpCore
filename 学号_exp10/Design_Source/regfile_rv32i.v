module regfile_rv32i
#(
    parameter WIDTH = 32,       // 寄存器位宽32位
    parameter REG_NUM = 32      // 寄存器数量32个
)
(
    // 读端口A（异步读）
    input  wire [4:0]   R_Addr_A,   // 读端口A寄存器地址
    output wire [WIDTH-1:0] R_Data_A, // 读端口A数据输出
    // 读端口B（异步读）
    input  wire [4:0]   R_Addr_B,   // 读端口B寄存器地址
    output wire [WIDTH-1:0] R_Data_B, // 读端口B数据输出
    // 写端口（同步写，时钟上升沿）
    input  wire [4:0]   W_Addr,     // 写端口寄存器地址
    input  wire [WIDTH-1:0] W_Data,   // 写端口数据输入
    input  wire         Reg_Write,  // 写使能信号，高电平有效
    // 控制信号
    input  wire         clk_Regs,   // 全局主时钟
    input  wire         en_WB,      // 写回使能信号
    input  wire         rst_n       // 全局异步复位，低电平有效
);

// 寄存器阵列：32个32位寄存器
reg [WIDTH-1:0] regs [0:REG_NUM-1];

// 写操作逻辑（x0寄存器恒为0，禁止写入）
always @(posedge clk_Regs or negedge rst_n) begin
    if(!rst_n) begin
        // 复位时所有寄存器清零
        regs[0]  <= 32'd0;
        regs[1]  <= 32'd0;
        regs[2]  <= 32'd0;
        regs[3]  <= 32'd0;
        regs[4]  <= 32'd0;
        regs[5]  <= 32'd0;
        regs[6]  <= 32'd0;
        regs[7]  <= 32'd0;
        regs[8]  <= 32'd0;
        regs[9]  <= 32'd0;
        regs[10] <= 32'd0;
        regs[11] <= 32'd0;
        regs[12] <= 32'd0;
        regs[13] <= 32'd0;
        regs[14] <= 32'd0;
        regs[15] <= 32'd0;
        regs[16] <= 32'd0;
        regs[17] <= 32'd0;
        regs[18] <= 32'd0;
        regs[19] <= 32'd0;
        regs[20] <= 32'd0;
        regs[21] <= 32'd0;
        regs[22] <= 32'd0;
        regs[23] <= 32'd0;
        regs[24] <= 32'd0;
        regs[25] <= 32'd0;
        regs[26] <= 32'd0;
        regs[27] <= 32'd0;
        regs[28] <= 32'd0;
        regs[29] <= 32'd0;
        regs[30] <= 32'd0;
        regs[31] <= 32'd0;
    end else if(en_WB && Reg_Write && (W_Addr != 5'd0)) begin
        regs[W_Addr] <= W_Data;
    end
end

// 读操作逻辑（异步读）
assign R_Data_A = (R_Addr_A == 5'd0) ? 32'd0 : regs[R_Addr_A];
assign R_Data_B = (R_Addr_B == 5'd0) ? 32'd0 : regs[R_Addr_B];

endmodule