`timescale 1ns / 1ps

`include "defines.vh"

module CU (
    input  wire [16:0]  din,            // 指令码的�?????17�?????
    output reg  [ 2:0]  npc_op,         // 控制下一条指令的PC�?????
    output reg  [ 2:0]  ext_op,         // 控制立即数扩展方�?????
    output reg  [ 2:0]  ram_ext_op,     // 控制读主存数据的扩展方式（针对load指令�?????
    output reg  [ 4:0]  alu_op,         // 控制运算类型
    output reg          rf_we,          // 控制是否写回寄存器堆
    output reg  [ 3:0]  ram_we,         // 写主存的写使能信号（针对store指令�?????
    output wire         r2_sel,         // 控制源寄存器2的�?�择
    output wire         wr_sel,         // 控制目的寄存器的选择
    output reg  [ 1:0]  wd_sel,         // 控制写回数据�?????
    output reg          rR1_re,         // 指令是否读取rR1，用于检测数据冒�?????
    output reg          rR2_re,         // 指令是否读取rR2，用于检测数据冒�?????
    output reg         alua_sel,       // 选择ALU操作数A的来�?????
    output reg          alub_sel,        // 选择ALU操作数B的来�?????
    output reg          is_br_jmp,
    output reg is_branch,
    output reg is_jump
);


//npc_op
always @(*) begin
    case(din[15:11])
        `BR_BEQ: begin 
            npc_op = `NPC_BEQ;
            is_br_jmp = 1'b1;
            is_branch = 1'b1;
            is_jump = 1'b0;
        end
        `BR_BNE: begin
            npc_op = `NPC_BNE;
            is_br_jmp = 1'b1;
            is_branch = 1'b1;

            is_jump = 1'b0;
        end
        `BL:begin
             npc_op = `NPC_BL;
             is_br_jmp = 1'b1;
             is_jump = 1'b1;
            is_branch = 1'b0;
        end
        `JIRL: begin 
            npc_op = `NPC_JIRL;
            is_br_jmp = 1'b1;
            is_jump = 1'b1;
            is_branch = 1'b0;
        end
        `B : begin
            npc_op = `NPC_B;
            is_br_jmp = 1'b1;
            is_jump = 1'b0;
            is_branch = 1'b1;
        end
        default: begin
            npc_op = `NPC_PC4;
            is_br_jmp = 1'b0;
            is_branch = 1'b0;
            is_jump = 1'b0;
        end
    endcase
end

//ext_op
always @(*) begin
    case (din[15:13])               // ��������ıպ�����???
        3'b000: begin
            if(din[10]) begin
                if(din[9])begin
                    ext_op = `EXT_12z;
                end else begin
                    ext_op = `EXT_si12;
                end
        end
        else begin
            if(din[7])begin
                ext_op = `EXT_ui5;
            end
        end
        end
        3'b010:ext_op = `EXT_si12;
        3'b001:ext_op = `EXT_20; 
        3'b100:ext_op = `EXT_16;
        3'b101:ext_op = (din[12:11]==2'b01|din[12:11]==2'b00)?`EXT_26:`EXT_16;
        default: ext_op = `EXT_20;
    endcase
end

// ram_ext_op
always @(*) begin
    case (din[15:13])
        3'b010: begin
            case (din[10:7])
                4'b0001: ram_ext_op = `RAM_EXT_H;
                4'b0010: ram_ext_op = `RAM_EXT_W;
                4'b0110: ram_ext_op = `RAM_EXT_W;
                4'b0000: ram_ext_op = `RAM_EXT_B; 
                4'b0100: ram_ext_op = `RAM_EXT_B;
                default: ram_ext_op = `RAM_EXT_N;
            endcase
        end
        default: ram_ext_op = `RAM_EXT_N;
    endcase
end

//alu_op
always @(*) begin
    case (din[15:13])
        3'b000: begin
            if (!din[10]) begin
                if (!din[7]) begin
                    case (din[4:0])
                        `FR5_ADD: alu_op = `ALU_ADD;
                        `FR5_SUB: alu_op = `ALU_SUB;
                        `FR5_AND: alu_op = `ALU_AND;
                        `FR5_OR : alu_op = `ALU_OR;
                        `FR5_XOR: alu_op = `ALU_XOR;
                        `FR5_NOR: alu_op = `ALU_NOR;
                        `FR5_MUL: alu_op = `ALU_MUL;
                        `FR5_SLT: alu_op = `ALU_SLT;
                        `FR5_SLTU:alu_op = `ALU_SLTU;
                        `FR5_SLL: alu_op = `ALU_SLL;
                        `FR5_SRL: alu_op = `ALU_SRL;
                        `FR5_SRA: alu_op = `ALU_SRA;
                        default : alu_op = `ALU_NONE;
                    endcase
                end else begin
                    case (din[4:0])
                        `FR5_SLLI: alu_op = `ALU_SLL;
                        `FR5_SRLI:alu_op = `ALU_SRL;
                        `FR5_SRAI:alu_op = `ALU_SRA;
                        default : alu_op = `ALU_NONE;
                    endcase
                    
                end
            end else
                case (din[11:7])
                `FR5_ANDI: alu_op = `ALU_AND;
                `FR5_ORI : alu_op = `ALU_OR;
                `FR5_XORI: alu_op = `ALU_XOR;
                `FR5_ADDI: alu_op = `ALU_ADD;
                default : alu_op = `ALU_NONE;
                endcase
        end
        3'b100:alu_op = `ALU_ADD;
        3'b101: begin
            case(din[15:11])
            `BR_BEQ: alu_op =`ALU_SUB;
            `BR_BNE:alu_op = `ALU_SUB;
            `BL : alu_op = `ALU_ADD;
            `B : alu_op = `ALU_ADD;
            default: alu_op = `ALU_NONE;
            endcase
        end
        3'b001: begin
            if (din[12:11] == 2'b11) begin
                alu_op = `ALU_ADD; // pacddu12i指令
            end else begin
                alu_op = `ALU_NONE; // lu12i.w
            end
        end
        3'b010: alu_op = `ALU_ADD; 
        default: alu_op=`ALU_NONE;
    endcase
end

//控制是否写回寄存器堆
//rf_we
always @(*) begin
    case (din[15:13])
        3'b010 : begin
            if (!din[9]) rf_we = 1'b1;
            else         rf_we = 1'b0;
        end
        3'b101 : rf_we = (din[15:11] == `BL) ? 1'b1:1'b0;
        
        default: rf_we = 1'b1;
    endcase
end

//控制写主存的写使能信号
//ram_we
always @(*) begin
    case (din[15:13])
        3'b010 : begin
            if(!din[9]) ram_we = `RAM_WE_N; // load指令不写主存
            else ram_we = `RAM_WE_P; // store指令写主存
        end
        default: ram_we = `RAM_WE_N;
    endcase
end


assign r2_sel = (din[15]|din[15:13]==3'b010) ? `R2_RD : `R2_RK;//选择控制源寄存器2
assign wr_sel = (din[15:11]==`BL) ? `WR_Rr1: `WR_RD;//选择目的寄存器


//assign r2_sel = `R2_RK;     // 选择rk为源寄存�?????2
//assign wr_sel = `WR_RD;     // 选择rd为目的寄存器

//控制选择写回的数据来自哪里
//wd_sel
always @(*) begin
    case (din[15:13])
        3'b010 : wd_sel = `WD_RAM;
        3'b100 : wd_sel = `WD_PC4;
        3'b101 : wd_sel = (din[12:11]==2'b01)? `WD_PC4:`WD_ALU;
        default: wd_sel = `WD_ALU;
    endcase
end

//控制指令是否读取rR1和rR2
//rR1_re
//rR2_re
always @(*) begin
    if (din[15:13] == 3'b001)
        rR1_re = 1'b0;
    else if(din[15:12] == 4'b1010 ) rR1_re = 1'b0;
    else
        rR1_re = 1'b1;
end

always @(*) begin
    case (din[15:12])
        4'b0000: begin
            if(din[9:7] == 3'b000) rR2_re=1'b1;
else rR2_re=1'b0;
        end
        4'b0101:begin
            if(din[9]) rR2_re=1'b1;
            else rR2_re=1'b0;
        end
        4'b1011: rR2_re =1'b1;
        4'b1100: rR2_re = 1'b1;
        4'b1101: rR2_re =1'b1;
        default: rR2_re=1'b0;
    endcase
end

//assign alua_sel = din[15:11] == 5'b00111 ? `ALUA_PC : `ALUA_R1;
//alua_sel
always @(*)begin
    case (din[15:13])
        3'b000 :alua_sel=`ALUA_R1;
        3'b001 :alua_sel=`ALUA_PC;
        3'b101: alua_sel =(din[12:11] == 2'b10)?`ALUA_R1 : (din[12:11] == 2'b11)?`ALUA_R1 : `ALUA_PC; //?????????????????
       // 3'b101 : alua_sel =(din[12:11] == 2'b01)?`ALUA_PC : `ALUA_R1;//?????????????????
        3'b100 : alua_sel =`ALUA_R1;
        default:alua_sel =`ALUA_R1;
    endcase
end 
//alub_sel
always @(*) begin
    case (din[15:13])
        3'b000 : begin
            if(!din[10]) begin 
                if(!din[7]) begin
                    alub_sel = `ALUB_R2;
                end else begin
                    alub_sel = `ALUB_EXT;
                end
            end else begin
                alub_sel = `ALUB_EXT;
            end
        end

        3'b001 : alub_sel = `ALUB_EXT;
        3'b010 : alub_sel = `ALUB_EXT;
        3'b101: alub_sel =(din[12:11] == 2'b10)?`ALUB_R2 : (din[12:11] == 2'b11)?`ALUB_R2 : `ALUB_EXT; //?????????????????
       // 3'b101 : alua_sel =(din[12:11] == 2'b01)?`ALUA_PC : `ALUA_R1;//?????????????????
        //3'b101: alub_sel = `ALUB_EXT;//??????????????
        3'b100: alub_sel = `ALUB_EXT;
        default: alub_sel = `ALUB_R2;
    endcase
end

endmodule
