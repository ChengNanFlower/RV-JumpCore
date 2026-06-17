module pc_reg(
    input clk,
    input rst_n,
    input pc_write,
    input [1:0] pc_s,
    input [31:0] pc_add4,      // 来源00：PC+4（顺序执行）
    input [31:0] branch_addr,  // 来源01：PC0+imm32（beq/jal）
    input [31:0] alu_f,        // 来源10：ALU结果（jalr）
    output reg [31:0] pc
);

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)
        pc <= 32'd0;
    else if(pc_write) begin
        case(pc_s)
            2'b00: pc <= pc_add4;
            2'b01: pc <= branch_addr;
            2'b10: pc <= alu_f;
            default: pc <= pc_add4;
        endcase
    end
end

endmodule