`timescale 1ns / 1ps

`include "defines.vh"

module ALU (
    input  wire [31:0]  A,
    input  wire [31:0]  B,
    input  wire [ 4:0]  alu_op,
    output reg  [31:0]  C
);

// 根据alu_op完成不同的运算操�?
always @(*) begin
    case (alu_op)
        `ALU_ADD:  C = A + B;
        `ALU_SUB:  C = A - B;
        `ALU_AND: C = A & B;
        `ALU_OR: C = A|B;
        `ALU_XOR: C = A ^ B;
        `ALU_NOR: C = ~(A | B);
        `ALU_SLT: C = ($signed(A) < $signed(B)) ? 32'h1 : 32'h0; // A < B ? 1 : 0
        `ALU_SLTU: C = (A < B) ? 32'h1 : 32'h0; // A < B ? 1 : 0
        `ALU_SLL: C = A << B[4:0]; // 左移操作，B[4:0] 指定移位位数
        `ALU_SRL: C = A >> B[4:0]; // 右移操作，B[4:0] 指定移位位数
        `ALU_SRA: C = $signed(A) >>> B[4:0]; // 算术右移操作，B[4:0] 指定移位位数
        `ALU_MUL:   C = $signed(A) * $signed(B); // 乘法操作
        `ALU_NONE: C = B;
        default : C = 32'h0;
    endcase
end

endmodule
