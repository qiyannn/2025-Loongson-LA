`timescale 1ns / 1ps

//`define BHT_IDX_W 10                    // 保留未使�?
//`define BHT_ENTRY (1 << `BHT_IDX_W)
//`define BHT_TAG_W 8

module static_predictor (
    input  wire         cpu_clk    ,
    input  wire         cpu_rstn   ,
    input  wire [31:0]  if_pc      ,        // IF阶段PC
    input  wire [31:0]  if_inst    ,        // IF阶段指令
    // predict branch direction and target
    output wire [31:0]  pred_target,        // 预测目标地址
    output wire         pred_error ,        // 是否预测错误
    // signals to update prediction
    input  wire         ex_valid   ,        // EX阶段是否有效
    input  wire         ex_is_bj   ,        // EX阶段是否分支指令
    //input  wire [31:0]  ex_pc      ,        // EX阶段PC
    input  wire         real_taken ,        // EX阶段真实跳转方向
    input  wire [15:0]  real_target_16,        // EX阶段真实跳转目标
    //input  wire         id_valid   ,
    input  wire         if_valid   ,
   // input  wire         no_suspend
    input wire       ex_pred_taken,
    input wire [15:0] ex_pred_target_16,
    output wire pred_taken        // ID阶段是否暂停（流水线暂停信�?）
);

// === 1. 指令解码（静态预测方�? + 偏移�? ===
wire [4:0] op_31_27 = if_inst[31:27];
wire is_cond_bj = (op_31_27 == 5'b01011) ||  // beq/bne
                  (op_31_27 == 5'b01100) ||  // blt
                  (op_31_27 == 5'b01101);    // bltu
wire is_uncond_bj = (op_31_27 == 5'b01010);  // b / bl



wire [15:0] imm16 = if_inst[25:10];
wire [25:0] imm26 = {if_inst[9:0], if_inst[25:10]};

wire signed [31:0] offset = is_uncond_bj ?
    {{4{imm26[25]}}, imm26, 2'b00} :               // b / bl: si26
    {{14{imm16[15]}}, imm16, 2'b00};               // beq/blt: si16

// 后跳跳（offset 为负），前跳不跳；无条件跳转�?定跳
wire static_pred_taken = is_uncond_bj | (is_cond_bj & offset[31]);

assign pred_taken = if_valid & static_pred_taken;
assign pred_target = pred_taken ? (if_pc + offset) : (if_pc + 4);

wire is_bj            = ex_is_bj;
wire is_not_bj        = ~ex_is_bj;

wire taken_mismatch   = ex_pred_taken ^ real_taken;
wire target_mismatch  = ex_pred_taken & (|(ex_pred_target_16 ^ real_target_16));

wire direction_error  = is_bj     & taken_mismatch;
wire target_error     = is_bj     & target_mismatch;
wire not_bj_error     = is_not_bj & ex_pred_taken;

wire any_error        = direction_error | target_error | not_bj_error;
assign pred_error     = ex_valid & any_error;

endmodule
