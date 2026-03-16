`timescale 1ns / 1ps

`include "defines.vh"

module NPC (
    input  wire [31:0]  if_pc,      // 当前指令的PC�???
    input  wire [ 2:0]  npc_op,     // NPC操作控制信号，用于�?�择下一个PC的�??
   // input  wire flag_in,
    input  wire [31:0]  ext_in,
    input  wire [31:0]  ex_pc,
    input  wire [31:0]  alu_C,
       // 当前PC+4 的�?�（顺序执行的下�???条指令地�???�???
    output reg  [31:0]  npc        // 下一个PC的�??

    
);

wire [31:0] pc4 = ex_pc + 32'h4;//为什么是expc不是ifpc？？？？？？？？？？？？？？？？？？

always @(*) begin
    case (npc_op)
        `NPC_PC4:   // 如果npc_op为NPC_PC4，�?�择顺序执行的下�???条指令地�???
            npc = pc4;
        `NPC_BEQ:
            npc= (~|alu_C) ? (ex_pc + ext_in): pc4;
        `NPC_BNE:
            npc=(|alu_C)? (ex_pc + ext_in): pc4;
        `NPC_BL :
            npc = alu_C;
        `NPC_JIRL:
            npc = alu_C;
        `NPC_B :   npc = ex_pc + ext_in; 
        default :   // 默认情况下，也�?�择顺序执行的下�???条指令地�???
            npc = pc4;
    endcase
end

// inc_dev
// when branch or jump, set jump_taken to 1


endmodule
