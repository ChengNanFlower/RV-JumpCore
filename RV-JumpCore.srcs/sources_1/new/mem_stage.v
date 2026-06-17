module mem_stage(
    input clk,
    input mem_write,
    input [7:0] addr,
    input [31:0] w_data,
    output [31:0] r_data
);

data_mem dm_u(
    .clk(clk), .mem_write(mem_write), .addr(addr),
    .w_data(w_data), .r_data(r_data)
);

endmodule