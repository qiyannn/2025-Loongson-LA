`timescale 1ns / 1ps

`include "defines.vh"

module MEM_REQ (
    input  wire         clk,
    input  wire         rstn,
    input  wire         ex_valid,
    input  wire [ 1:0]  mem_wd_sel,
    input  wire [31:0]  mem_ram_addr,

    input  wire [ 2:0]  mem_ram_ext_op,
    output reg  [ 3:0]  da_ren,
    output reg  [31:0]  da_addr,

    input  wire [ 3:0]  mem_ram_we,
    input  wire [31:0]  mem_ram_wdata,
    output reg  [ 3:0]  da_wen,
    output reg  [31:0]  da_wdata,
    input wire da_valid,
    input wire da_wresp
);

// send_ldst_req用于确保读写请求只有效一个clk
reg        send_ldst_req;       // only valid in the first clk of mem stage
wire [1:0] offset = mem_ram_addr[1:0];
reg [3:0] da_ren_buf;
reg [31:0] da_addr_buf;
reg [3:0] da_wen_buf;
reg [31:0] da_wdata_buf;
reg prev_ldst_req;

always @(posedge clk or negedge rstn) begin
    if (!rstn) begin
        send_ldst_req <= 1'b0;
        prev_ldst_req <= 1'b0;
        da_ren_buf <= 4'b0;
        //da_addr_buf <= 32'b0;
        da_wen_buf <= 4'b0;
        //da_wdata_buf <= 32'b0;
    end else begin
        send_ldst_req <= ex_valid;
        
        prev_ldst_req <= send_ldst_req & (mem_wd_sel == `WD_RAM);
      

        // 当发生新的访存请求时，把组合逻辑中计算的值暂存起�?
        if (send_ldst_req & (mem_wd_sel == `WD_RAM)) begin
            da_ren_buf <= da_ren;
            da_addr_buf <= da_addr;
            da_wen_buf <= da_wen;
            da_wdata_buf <= da_wdata;
        end
        else if (da_valid) begin
            da_ren_buf <= 4'h0;
            
        end
        else if (da_wresp) begin
            da_wen_buf <= 4'h0;
            
            
        end
        
    end
end


always @(*)begin
    da_ren  = 4'h0;
    da_wen  = 4'h0;
    da_wdata =  da_wdata_buf;
    da_addr = da_addr_buf;
    
    if(da_valid) begin
        da_ren  = da_ren_buf;
       
    end
    else if(da_wresp) begin
        da_wen  = da_wen_buf;
  
       
    end
     // 判断是否是访存指�?
     else if (send_ldst_req & (mem_wd_sel == `WD_RAM)) begin
            da_addr = {mem_ram_addr[31:2], 2'h0}; // 地址按字对齐

            // 判断是store还是load指令
            case (mem_ram_we)
                `RAM_WE_N: begin // Load指令
                    case (mem_ram_ext_op)
                        `RAM_EXT_W: begin // ld.w 指令
                                da_ren = 4'hF; // 读使能，表示读取整个�?
                               
                        end
                      
                        `RAM_EXT_B : begin// ld.b 指令
                                da_ren = 4'hF;
                            

                        end
                        default: begin
                            da_ren = 4'hF;
                            // 默认读取整个�?
                        end
                    endcase
                end

                `RAM_WE_P: begin // Store指令
                    case (mem_ram_ext_op)
                        `RAM_EXT_W: begin // st.w 指令
                            if (offset == 2'h0) begin
                                da_wen  = 4'hF; // 写使能，表示写入整个�?
                                da_wdata = mem_ram_wdata; // 写入的数�?
                            end
                        end
                        `RAM_EXT_B:begin//st.b
                           
                                case (offset)
                                    2'd0: begin
                                        da_wen   = 4'b0001;
                                        da_wdata = {24'b0, mem_ram_wdata[7:0]};
                                    end
                                    2'd1: begin
                                        da_wen   = 4'b0010;
                                        da_wdata = {16'b0, mem_ram_wdata[7:0], 8'b0};
                                    end
                                    2'd2: begin
                                        da_wen   = 4'b0100;
                                        da_wdata = {8'b0, mem_ram_wdata[7:0], 16'b0};
                                    end
                                    2'd3: begin
                                        da_wen   = 4'b1000;
                                        da_wdata = {mem_ram_wdata[7:0], 24'b0};
                                    end
                                endcase
                          
                        end
                        default: begin
                            // 其他store指令逻辑（如sd.h等）
                        end
                    endcase
                end
                default: begin
                    // 非法指令或未定义行为
                    //
                end
            endcase
        end
        else if (prev_ldst_req) begin
        da_ren  = da_ren_buf;
        da_wen  = da_wen_buf;
    end
    
end
endmodule
