module ir_reg(
    input clk,
    input rst_n,
    input ir_write,
    input [31:0] inst_in,
    output reg [31:0] inst
);

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)
        inst <= 32'd0;
    else if(ir_write)
        inst <= inst_in;
end

endmodule