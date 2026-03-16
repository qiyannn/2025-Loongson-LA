`timescale 1ns / 1ps

`include "defines.vh"

module PC (
    input  wire         cpu_rstn,
    input  wire         cpu_clk,
    input  wire         suspend,        // 流水线暂停信�??
    //input  wire [31:0] npc,
    input  wire [31:0]  din  ,          // 下一条指令地�??
    output reg  [31:0]  pc   ,          // 当前程序计数器（PC）的�??
    output wire         valid,          // IF阶段有效信号
    input  pred_error,
    // inc_dev
    //output reg          inst_req,    // IF阶段请求取指�??
    input  wire         ex_flag
    
);

always @(posedge cpu_clk or negedge cpu_rstn) begin
    if (!cpu_rstn)begin
        pc <= `PC_INIT_VAL;
        //inst_req <= 1'b1; // 初始化时请求取指�??
        end
    else if(suspend)begin
        pc <= pc;
       // inst_req <= 1'b0; // 流水线暂停时不请求取指令
    end else if(ex_flag| pred_error) begin
        pc <= din;
       // inst_req <= 1'b1; // 当ex_flag或pred_error为真时，请求取指�??
    end else begin
        pc <= pc;
       // inst_req <= 1'b1; 
    end
end

//sync和jumptaken的区别是�??么？？不都是分支跳转？sync_inc又跟�??般的pc4有什么区�??
// assign valid = !cpu_rstn ? 1'b0 : ex_flag;
assign valid = !cpu_rstn ? 1'b0 : ex_flag ;    // inc_dev
//assign inst_req = !cpu_rstn ? 1'b0 : ex_flag| pred_error; 
endmodule
