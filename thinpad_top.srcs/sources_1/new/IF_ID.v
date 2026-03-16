`timescale 1ns / 1ps

`include "defines.vh"

module IF_ID (
    input  wire         cpu_clk,
    input  wire         cpu_rstn,
    input  wire         suspend,
    input  wire         valid_in,

    input  wire[31:0]   pc_in,
    input  wire[31:0]   pc4_in,
    input  wire[31:0]   inst_in,
    input  wire         pred_taken_in, // ID阶段预测的跳转是否发�?
    input  wire[15:0]   pred_target_in, // ID阶段预测�?
    
    output reg          valid_out,
    output reg [31:0]   pc_out,
    output reg [31:0]   pc4_out,
    output reg [31:0]   inst_out,
    output reg          pred_taken_out, // ID阶段预测的跳转是否发�?
    output reg [15:0]   pred_target_out // ID阶段预测的跳�?
);

always @(posedge cpu_clk) begin
    valid_out <= !cpu_rstn ?  1'h0 : suspend ? valid_out : valid_in;
    pc_out    <= suspend ? pc_out    : pc_in;
    pc4_out   <=  suspend ? pc4_out   : pc4_in;
    inst_out  <=  suspend ? inst_out  : inst_in;
    pred_taken_out <= !cpu_rstn ? 1'h0 : suspend ? pred_taken_out : pred_taken_in;
    pred_target_out <=  suspend ? pred_target_out : pred_target_in;
end

endmodule
