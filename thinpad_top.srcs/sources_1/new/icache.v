`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/07/27 17:02:03
// Design Name: 
// Module Name: icache
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
module icache(
    input  wire         clk,
    input  wire         rst,
    // Interface to CPU
    input  wire [19:0]  inst_sram_addr,      // 来自CPU的取指地�?
    output reg  [31:0]  inst_o,       // 输出给CPU的指�?
   // output reg          stall,          // 暂停信号
    // Interface to SRAM
    input  wire         inst_stop, 
    input  wire [31:0]  inst_sram_rdata,
    output reg icache_valid
);
reg [31:0] cache_mem   [0:31];
reg [14:0] cache_tag   [0:31];
reg        cache_valid [0:31];

// 状�?�机状�??
reg [1:0]state, next_state;
localparam [1:0] IDLE = 2'b00;
localparam [1:0 ] REFILL = 2'b11;


wire [14:0] inst_tag   = inst_sram_addr[19:5];
wire [ 4:0] inst_index = inst_sram_addr[4:0];
wire hit = (state == IDLE) && cache_valid[inst_index] && (cache_tag[inst_index] == inst_tag);

// 状�?�机现�?�的更新逻辑
always @(posedge clk or posedge rst) begin
    if (rst) begin
        state <= IDLE;
    end
   
     else begin
        state <= next_state;
    end
end

// 状�?�机的状态转移�?�辑
always @(*) begin
    if (rst) begin
        next_state = REFILL;

        icache_valid = 1'b0;
    end
    else begin
        case (state)
            IDLE: begin
                if (inst_stop) begin
                    next_state = IDLE;
                    
                    icache_valid = 1'b0;
                end
                else if (~hit) begin
                    next_state = REFILL;
                   
                    icache_valid = 1'b0;
                end
                else begin
                    next_state = IDLE;
                    
                    icache_valid = 1'b1; 
                end
            end
            
            REFILL: begin
                next_state = IDLE;
                 if(inst_sram_rdata !== 32'h0) begin   
                    icache_valid = 1'b1;
                 end
                 else begin
                    icache_valid = 1'b0;
                 end
            end
            default: begin
                next_state = IDLE;
                icache_valid = 1'b0;
            end
        endcase        
    end
end

// 生成状�?�机的输出信�?
always @(*) begin
    if (rst) begin
        inst_o      = 32'h0;
    end else begin
        case (state)
            IDLE: begin
                if (inst_stop) begin
                    inst_o = 32'h0;
                end
                else if (hit) begin
                    inst_o = cache_mem[inst_index];
                end
                else begin
                   inst_o = 32'h0;
                end   
            end
            
            REFILL: begin
                inst_o = inst_sram_rdata;
            end
            default: begin
                inst_o = 32'h0;
            end
        endcase
    end
end

// 存入cache
integer i;
always@(posedge clk or posedge rst)begin
    if(rst)begin
        for(i=0 ; i < 32 ; i=i+1)begin
//            cache_mem[i]   <= 32'b0;
//            cache_tag[i]   <= 15'b0;
            cache_valid[i] <= 1'b0;
        end
    end else begin
        case(state)
        REFILL: begin   
            if(inst_sram_rdata !== 32'h0) begin   
            cache_mem[inst_index]   <= inst_sram_rdata;
            cache_tag[inst_index]   <= inst_tag;
            cache_valid[inst_index] <= 1'b1;
        end
        end
        default:begin
        end
       
        endcase
    end
end
endmodule