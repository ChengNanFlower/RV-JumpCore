module data_mem(
    input clk,
    input mem_write,
    input [7:0] addr,
    input [31:0] w_data,
    output reg [31:0] r_data
);

reg [31:0] mem [0:255];

initial begin
    // 手动初始化，确保 lw 0x10, 0x14, 0x18 能读到 1,2,3
    mem[4]  = 32'h00000001;   // 字地址4 → 字节地址0x10
    mem[5]  = 32'h00000002;   // 字地址5 → 字节地址0x14
    mem[6]  = 32'h00000003;   // 字地址6 → 字节地址0x18
    // 其余默认都是 0
end

always @(posedge clk) begin
    if(mem_write)
        mem[addr] <= w_data;
    r_data <= mem[addr];
end
endmodule