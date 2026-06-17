module immu(
    input [31:0] inst,
    input [6:0] opcode,
    input [2:0] funct3,
    output reg [31:0] imm32
);

always @(*) begin
    case(opcode)
        // I型-移位立即数(slli/srli/srai)
        7'b0010011:
            if(funct3 == 3'b001 || funct3 == 3'b101)
                imm32 = {27'b0, inst[24:20]};
            // I型-其他立即数
            else
                imm32 = {{20{inst[31]}}, inst[31:20]};
        
        // I型-load/jalr
        7'b0000011, 7'b1100111:
            imm32 = {{20{inst[31]}}, inst[31:20]};
        
        // S型-store
        7'b0100011:
            imm32 = {{20{inst[31]}}, inst[31:25], inst[11:7]};
        
        // B型-条件分支
        7'b1100011:
            imm32 = {{20{inst[31]}}, inst[7], inst[30:25], inst[11:8], 1'b0};
        
        // U型-lui/auipc
        7'b0110111, 7'b0010111:
            imm32 = {inst[31:12], 12'b0};
        
        // J型-jal
        7'b1101111:
            imm32 = {{12{inst[31]}}, inst[19:12], inst[20], inst[30:21], 1'b0};
        
        // R型-无立即数
        default:
            imm32 = 32'd0;
    endcase
end

endmodule