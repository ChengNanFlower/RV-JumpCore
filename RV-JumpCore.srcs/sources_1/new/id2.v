module id2(
    input [6:0] opcode,
    input [2:0] funct3,
    output reg IS_R,      // R型指令
    output reg IS_IMM,    // I型运算指令
    output reg IS_LUI,    // lui指令
    output reg IS_LW,     // lw指令
    output reg IS_SW,     // sw指令
    output reg IS_BEQ,    // beq条件分支
    output reg IS_JAL,    // jal无条件跳转
    output reg IS_JALR    // jalr寄存器跳转
);

always @(*) begin
    // 初始默认值
    IS_R = 0; IS_IMM = 0; IS_LUI = 0; IS_LW = 0;
    IS_SW = 0; IS_BEQ = 0; IS_JAL = 0; IS_JALR = 0;
    
    case(opcode)
        7'b0110011: IS_R = 1;
        7'b0010011: IS_IMM = 1;
        7'b0110111: IS_LUI = 1;
        7'b0000011: IS_LW = 1;
        7'b0100011: IS_SW = 1;
        7'b1100011: if(funct3 == 3'b000) IS_BEQ = 1;
        7'b1101111: IS_JAL = 1;
        7'b1100111: if(funct3 == 3'b000) IS_JALR = 1;
        default: ;
    endcase
end

endmodule