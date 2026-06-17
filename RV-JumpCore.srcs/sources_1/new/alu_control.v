module alu_control(
    input IS_R,
    input IS_IMM,
    input IS_BEQ,
    input IS_LW,
    input IS_SW,
    input IS_JALR,
    input [2:0] funct3,
    input [6:0] funct7,
    output reg [3:0] ALU_OP
);

always @(*) begin
    if(IS_R) begin
        case(funct3)
            3'b000: ALU_OP = (funct7 == 7'b0000000) ? 4'b0000 : 4'b1000; // add/sub
            3'b001: ALU_OP = 4'b0001; // sll
            3'b010: ALU_OP = 4'b0010; // slt
            3'b011: ALU_OP = 4'b0011; // sltu
            3'b100: ALU_OP = 4'b0100; // xor
            3'b101: ALU_OP = (funct7 == 7'b0000000) ? 4'b0101 : 4'b1101; // srl/sra
            3'b110: ALU_OP = 4'b0110; // or
            3'b111: ALU_OP = 4'b0111; // and
            default: ALU_OP = 4'b0000;
        endcase
    end else if(IS_IMM) begin
        case(funct3)
            3'b000: ALU_OP = 4'b0000; // addi
            3'b001: ALU_OP = 4'b0001; // slli
            3'b010: ALU_OP = 4'b0010; // slti
            3'b011: ALU_OP = 4'b0011; // sltiu
            3'b100: ALU_OP = 4'b0100; // xori
            3'b101: ALU_OP = (funct7 == 7'b0000000) ? 4'b0101 : 4'b1101; // srli/srai
            3'b110: ALU_OP = 4'b0110; // ori
            3'b111: ALU_OP = 4'b0111; // andi
            default: ALU_OP = 4'b0000;
        endcase
    end else if(IS_BEQ) begin
        ALU_OP = 4'b1000; // beq用减法比较（A-B）
    end else if(IS_LW || IS_SW || IS_JALR) begin
        ALU_OP = 4'b0000; // 地址计算用加法
    end else begin
        ALU_OP = 4'b0000; // 默认加法
    end
end

endmodule