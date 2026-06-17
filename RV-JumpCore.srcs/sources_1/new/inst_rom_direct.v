module inst_rom_direct(
    input [5:0] addra,          // 6位地址，对应深度64
    output reg [31:0] douta
);
always @(*) begin
    case(addra)
        6'd0: douta = 32'h01000513; // addi a0, zero, 0x10
        6'd1: douta = 32'h00306593; // ori  a1, zero, 3
        6'd2: douta = 32'h03004613; // xori a2, zero, 0x30
        6'd3: douta = 32'h014000ef; // jal  ra, 0x20
        6'd4: douta = 32'h00062403; // lw   s0, 0(a2)
        6'd5: douta = 32'h00000013; // nop
        6'd6: douta = 32'h00000013; // nop
        6'd7: douta = 32'h00000013; // nop
        6'd8: douta = 32'h000502B3; // add  t0, a0, zero
        6'd9: douta = 32'h0005E333; // or   t1, a1, zero
        6'd10: douta = 32'h000003B3; // and  t2, zero, zero
        6'd11: douta = 32'h0002AE03; // lw   t3, 0(t0)
        6'd12: douta = 32'h01C383B3; // add  t2, t2, t3
        6'd13: douta = 32'h00428293; // addi t0, t0, 4
        6'd14: douta = 32'hFFF30313; // addi t1, t1, -1
        6'd15: douta = 32'h00030463; // beq  t1, zero, exit
        6'd16: douta = 32'hFEDFF06F; // jal  zero, L
        6'd17: douta = 32'h00762023; // sw   t2, 0(a2)
        6'd18: douta = 32'h00008067; // jr   ra
        default: douta = 32'h00000013; // nop
    endcase
end
endmodule