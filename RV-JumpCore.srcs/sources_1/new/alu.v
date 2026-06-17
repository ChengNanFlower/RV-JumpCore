module alu
#(
    parameter WIDTH = 32  // 运算位宽32位
)
(
    input  wire [WIDTH-1:0] ALU_A,    // 第一个操作数A
    input  wire [WIDTH-1:0] ALU_B,    // 第二个操作数B
    input  wire [3:0]       ALU_OP,    // 4位运算功能选择码
    output reg  [WIDTH-1:0] ALU_F,    // 运算结果F
    output wire             ZF,        // 零标志：结果为0时置1
    output wire             SF,        // 符号标志：结果最高位（符号位）
    output reg              CF,        // 进位/借位标志：无符号加减有进位/借位时置1
    output reg              OF         // 溢出标志：有符号加减溢出时置1
);

// 移位位数：RV32I规定32位数仅需低5位作为移位量（0~31）
wire [4:0] shamt = ALU_B[4:0];

// 零标志：结果所有位都是0时，ZF=1
assign ZF = ~|ALU_F;
// 符号标志：直接取结果的最高位（有符号数的符号位）
assign SF = ALU_F[WIDTH-1];

// 核心运算逻辑
always @(*) begin
    // 初始默认值，避免锁存器
    ALU_F = 0;
    CF    = 0;
    OF    = 0;
    
    case(ALU_OP)
        4'b0000: begin  // add：加法 A+B
            {CF, ALU_F} = {1'b0, ALU_A} + {1'b0, ALU_B};
            // 有符号溢出判断
            OF = (ALU_A[WIDTH-1] == ALU_B[WIDTH-1]) && (ALU_F[WIDTH-1] != ALU_A[WIDTH-1]);
        end
        
        4'b1000: begin  // sub：减法 A-B（beq指令使用）
            {CF, ALU_F} = {1'b0, ALU_A} - {1'b0, ALU_B};
            // 有符号溢出判断
            OF = (ALU_A[WIDTH-1] != ALU_B[WIDTH-1]) && (ALU_F[WIDTH-1] != ALU_A[WIDTH-1]);
        end
        
        4'b0001: begin  // sll：逻辑左移
            ALU_F = ALU_A << shamt;
        end
        
        4'b0101: begin  // srl：逻辑右移
            ALU_F = ALU_A >> shamt;
        end
        
        4'b1101: begin  // sra：算术右移
            ALU_F = $signed(ALU_A) >>> shamt;
        end
        
        4'b0010: begin  // slt：有符号数比较
            ALU_F = ($signed(ALU_A) < $signed(ALU_B)) ? 1 : 0;
        end
        
        4'b0011: begin  // sltu：无符号数比较
            ALU_F = (ALU_A < ALU_B) ? 1 : 0;
        end
        
        4'b0100: begin  // xor：按位异或
            ALU_F = ALU_A ^ ALU_B;
        end
        
        4'b0110: begin  // or：按位或
            ALU_F = ALU_A | ALU_B;
        end
        
        4'b0111: begin  // and：按位与
            ALU_F = ALU_A & ALU_B;
        end
        
        default: begin  // 默认输出0
            ALU_F = 0;
            CF    = 0;
            OF    = 0;
        end
    endcase
end

endmodule