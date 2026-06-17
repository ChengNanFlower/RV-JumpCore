// 8位七段数码管驱动模块
module seg7_driver
(
    input  wire clk,
    input  wire [31:0] data_in,       // 32位输入数据
    output wire [7:0]  seg,           // 段选信号
    output wire [7:0]  an             // 位选信号
);

    //时钟分频：100MHz -> 1kHz
    reg [16:0] counter = 0;
    reg clk_1k = 0;
    
    always @(posedge clk) begin
        if (counter == 49999) begin // 100MHz -> 1kHz
            counter <= 0;
            clk_1k <= ~clk_1k;
        end
        else begin
            counter <= counter + 1;
        end
    end
    
    //扫描计数器
    reg [2:0] scan_counter = 0;
    
    always @(posedge clk_1k) begin
        scan_counter <= scan_counter + 1;
    end
    
    //根据扫描计数器选择当前要显示的4位数据
    wire [3:0] current_digit;
    
    assign current_digit = (scan_counter == 3'b000) ? data_in[3:0] :
                          (scan_counter == 3'b001) ? data_in[7:4] :
                          (scan_counter == 3'b010) ? data_in[11:8] :
                          (scan_counter == 3'b011) ? data_in[15:12] :
                          (scan_counter == 3'b100) ? data_in[19:16] :
                          (scan_counter == 3'b101) ? data_in[23:20] :
                          (scan_counter == 3'b110) ? data_in[27:24] :
                          (scan_counter == 3'b111) ? data_in[31:28] :
                          4'b0000;

    //段选译码
    function [7:0] hex2seg;
        input [3:0] num;
        begin
            case(num)
                //CA CB CC CD CE CF CG DP
                4'h0: hex2seg = 8'b00000011;
                4'h1: hex2seg = 8'b10011111;
                4'h2: hex2seg = 8'b00100101;
                4'h3: hex2seg = 8'b00001101;
                4'h4: hex2seg = 8'b10011001;
                4'h5: hex2seg = 8'b01001001;
                4'h6: hex2seg = 8'b01000001;
                4'h7: hex2seg = 8'b00011111;
                4'h8: hex2seg = 8'b00000001;
                4'h9: hex2seg = 8'b00001001;
                4'ha: hex2seg = 8'b00010001;
                4'hb: hex2seg = 8'b11000001;
                4'hc: hex2seg = 8'b01100011;
                4'hd: hex2seg = 8'b10000101;
                4'he: hex2seg = 8'b01100001;
                4'hf: hex2seg = 8'b01110001;
                default: hex2seg = 8'b11111111;
            endcase
        end
    endfunction
    
    wire [7:0] seg_output;
    assign seg_output = hex2seg(current_digit);
    
    assign seg = seg_output;
    
    //位选信号
    assign an = (scan_counter == 3'b000) ? 8'b11111110 :
                (scan_counter == 3'b001) ? 8'b11111101 :
                (scan_counter == 3'b010) ? 8'b11111011 :
                (scan_counter == 3'b011) ? 8'b11110111 :
                (scan_counter == 3'b100) ? 8'b11101111 :
                (scan_counter == 3'b101) ? 8'b11011111 :
                (scan_counter == 3'b110) ? 8'b10111111 :
                (scan_counter == 3'b111) ? 8'b01111111 :
                8'b11111111;

endmodule