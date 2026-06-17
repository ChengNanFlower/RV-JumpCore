module pc0_reg(
    input clk,
    input rst_n,
    input pc0_write,
    input [31:0] pc_in,
    output reg [31:0] pc0_out
);

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)
        pc0_out <= 32'd0;
    else if(pc0_write)
        pc0_out <= pc_in;
end

endmodule