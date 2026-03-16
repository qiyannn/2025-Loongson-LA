`timescale 1ns / 1ps

//`include "defines.vh"
module gen_real_pc (
    input  wire         cpu_clk,
    input  wire         cpu_rstn,
    input  wire[31:0]   id_pc,
    input  wire[31:0]   id_pc4,
    input  wire[31:0]   sext_imm,

    input  wire[31:0]   id_inst,
    input  wire[31:0]   id_alu_A,
    input  wire[31:0]   id_alu_B,
    input  wire[31:0]   id_real_rD1,
    
    output wire          real_taken,
    output wire [31:0]   real_target_16
);
wire real_taken_beq_bne = (id_inst[26])?(~(id_alu_A == id_alu_B)):(id_alu_A ==id_alu_B);
assign real_taken = id_inst[30]?((id_inst[29:27]==3'b011)?(real_taken_beq_bne):(1'b1)):1'b0;

wire [31:0] pc_or_rj = (id_inst[30:28]==3'b100)?(id_real_rD1):(id_pc);
wire [31:0] taken_direction = pc_or_rj + sext_imm;
wire [31:0] real_target = id_inst[30]?((id_inst[29:27]==3'b011)?(real_taken_beq_bne?taken_direction:id_pc4):taken_direction):(id_pc4);
assign real_target_16 = real_target[15:0];
endmodule