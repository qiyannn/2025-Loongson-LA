`timescale 1ns / 1ps

`include "defines.vh"

module EXT (
    input  wire [25:0] din,
    input  wire [ 2:0] ext_op,
    output reg  [31:0] ext
);

// 根据ext_op完成不同的立即数扩展操作
always @(*) begin
    case (ext_op)
        `EXT_20: ext = {din[24:5],12'h000};
        `EXT_12: ext = {{20{din[21]}}, din[21:10]};
        `EXT_12z: ext = {20'b0, din[21:10]};
        `EXT_ui5: ext = {27'b0, din[14:10]};
        `EXT_16: ext ={{15{din[25]}},din[24:10],2'b0};//??????????
        `EXT_26: ext = {{4{din[9]}},din[9:0],din[25:10],2'b0};
        `EXT_si12: ext = {{20{din[21]}}, din[21:10]};
        default: ext = {6'h0, din};
    endcase
end

endmodule
