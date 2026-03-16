`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/21 00:16:05
// Design Name: 
// Module Name: uart_rx_fifo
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


module uart_rx_fifo #(
    parameter DATA_WIDTH = 8,
    parameter FIFO_DEPTH = 16
)(
    input  wire                  clk,
    input  wire                  rst,
    input  wire [DATA_WIDTH-1:0] rx_data,
    input  wire                  rx_valid,   // 对应 ext_uart_ready
    input  wire                  rd_en,      // CPU 从 FIFO 读取数据
    output reg  [DATA_WIDTH-1:0] data_out,
    output wire                  empty,
    output wire                  full,
    input  wire                  rd_update
);
    reg [DATA_WIDTH-1:0] fifo_mem[FIFO_DEPTH-1:0];
    reg [$clog2(FIFO_DEPTH):0] wr_ptr = 0;
    reg [$clog2(FIFO_DEPTH):0] rd_ptr = 0;
    reg [$clog2(FIFO_DEPTH+1):0] count = 0;

    assign empty = (count == 0);
    assign full  = (count == FIFO_DEPTH);

  always @(posedge clk) begin
    if (rst) begin
        wr_ptr <= 0;
        rd_ptr <= 0;
        count  <= 0;
    end else begin
        // 写数据
        if (rx_valid && !full) begin
            fifo_mem[wr_ptr] <= rx_data;
            wr_ptr <= (wr_ptr == FIFO_DEPTH - 1) ? 0 : wr_ptr + 1;
            count <= count + 1;
        end
        // 读数据
        if (rd_en && !empty) begin
            data_out <= fifo_mem[rd_ptr];
            end
            if(rd_update && !empty)begin
            rd_ptr <= (rd_ptr == FIFO_DEPTH - 1) ? 0 : rd_ptr + 1;
            count <= count - 1;
        end
    end
end

endmodule
