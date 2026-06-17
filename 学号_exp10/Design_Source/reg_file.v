module reg_file
#(
    parameter WIDTH = 32
)
(
    // 输入数据
    input  wire [WIDTH-1:0] Data_A,   // 待写入A暂存器的数据
    input  wire [WIDTH-1:0] Data_B,   // 待写入B暂存器的数据
    input  wire [WIDTH-1:0] Data_F,   // 待写入F暂存器的数据
    input  wire [3:0]       Flags,    // 待写入FR寄存器的标志位{ZF,SF,CF,OF}
    // 控制信号
    input  wire             clk,       // 全局主时钟
    input  wire             en_A,      // A暂存器写入使能
    input  wire             en_B,      // B暂存器写入使能
    input  wire             en_F,      // F和FR寄存器写入使能
    input  wire             rst_n,     // 异步复位，低电平有效
    // 输出数据
    output reg  [WIDTH-1:0] A,        // 寄存器A输出，接ALU的A操作数
    output reg  [WIDTH-1:0] B,        // 寄存器B输出，接ALU的B操作数
    output reg  [WIDTH-1:0] F,        // 寄存器F输出
    output reg  [3:0]       FR        // 标志寄存器FR输出
);

// 暂存器A写入逻辑
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        A <= 0;
    end else if(en_A) begin
        A <= Data_A;
    end
end

// 暂存器B写入逻辑
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        B <= 0;
    end else if(en_B) begin
        B <= Data_B;
    end
end

// 暂存器F和标志寄存器FR写入逻辑
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        F  <= 0;
        FR <= 0;
    end else if(en_F) begin
        F  <= Data_F;
        FR <= Flags;
    end
end

endmodule