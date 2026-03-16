 //`define ENABLE_ICACHE
// `define ENABLE_DCACHE

 `define CACHE_BLK_LEN  4
 `define CACHE_BLK_SIZE (`CACHE_BLK_LEN*32)

// PC复位初始�???????
`define PC_INIT_VAL     32'h80000000

// NPC op
`define NPC_PC4 3'b000
`define NPC_BEQ 3'b001
`define NPC_BL  3'b010
`define NPC_BNE 3'b011
`define NPC_JIRL 3'b100
`define NPC_B  3'b101 

// 立即数扩展op
`define EXT_20   3'b110
`define EXT_12   3'b111
`define EXT_12z    3'b100
`define EXT_NONE 3'b000
`define EXT_ui5   3'b101
`define EXT_16 3'b001
`define EXT_26 3'b010
`define EXT_si12 3'b011//�????12�????样了，有空可以改�????
// Load指令读数据后的扩展op
`define RAM_EXT_H  3'b001
`define RAM_EXT_N  3'b000
`define RAM_EXT_W  3'b010
`define RAM_EXT_B  3'b011
// Store指令写数据op
`define RAM_WE_N 4'b0000
`define RAM_WE_P 4'b1111

// ALU op

`define ALU_NONE  5'b11111
`define ALU_ADD  5'b00001
`define ALU_SUB  5'b00010
`define ALU_AND  5'b00011
`define ALU_OR   5'b00100 
`define ALU_XOR  5'b00101
`define ALU_NOR  5'b00110

`define ALU_SLT  5'b00111
`define ALU_SLTU  5'b01000
`define ALU_SLL 5'b01010
`define ALU_SRL 5'b01011
`define ALU_SRA 5'b01100
`define ALU_MUL 5'b01101

// 指令译码相关
`define FR5_ADD 5'b00000
`define FR5_SUB 5'b00010
`define FR5_AND 5'b01001
`define FR5_OR  5'b01010 
`define FR5_XOR 5'b01011
`define FR5_NOR 5'b01000
`define FR5_SLT 5'b00100
`define FR5_SLTU 5'b00101
`define FR5_ADDI 5'b01010
`define FR5_ANDI 5'b01101
`define FR5_ORI 5'b01110
`define FR5_XORI 5'b01111
`define FR5_SLL 5'b01110
`define FR5_SRL 5'b01111
`define FR5_SRA 5'b10000
`define FR5_SLLI 5'b00001
`define FR5_SRLI 5'b01001
`define FR5_SRAI 5'b10001
`define BR_BEQ 5'b10110
`define BR_BNE 5'b10111
`define JIRL 5'b10011
`define BL 5'b10101
`define B 5'b10100
`define FR5_MUL 5'b11000


// 源操作数2的�?�择：�?�择rk或rd
`define R2_RK  1'b1
`define R2_RD  1'b0

// 目的操作数的选择：�?�择rd或r1
`define WR_RD  1'b1
`define WR_Rr1  1'b0

// 写数据�?�择：�?�择将ALU数据或将读主存的数据写回寄存器堆
`define WD_ALU  2'b11
`define WD_RAM  2'b01
`define WD_PC4 2'b00

// ALU操作数A的�?�择：�?�择源寄存器1或PC�???????
`define ALUA_R1  1'b1
`define ALUA_PC  1'b0

// ALU操作数B的�?�择：�?�择源寄存器2或立即数
`define ALUB_R2  1'b1
`define ALUB_EXT 1'b0
