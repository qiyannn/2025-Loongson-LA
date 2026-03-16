`define SerialState 32'hBFD003FC
`define SerialData 32'hBFD003F8
module sram_uart_ctrl(
    input wire clk,
    input wire rst,
    // 取指�???????
    input    wire [31:0]  rom_addr_i,        // 读取指令的地�???????
   
    output   wire [31:0]  rom_data_o,        // 获取到的指令
    
    // 数据存储
    output   wire [31:0]  ram_data_o,        // 读取的数�???????
    input    wire [31:0]  ram_addr_i,        // 读（写）地址
    input    wire [31:0]  ram_data_i,        // 写入的数�???????
    input    wire         ram_we_i,          // 写使能，低有�???????
    input    wire [3:0]   ram_sel_i,         // 字节选择信号
    input    wire         ram_ce_i,          // 片�?�信�???????, 低有�???????
    output   wire         ram_valid_o,
    output   wire         ram_wresp_o,
    //BaseRAM信号
    inout    wire [31:0]  base_ram_data,      // BaseRAM数据，低8位与CPLD串口控制器共�???????
    output   wire [19:0]  base_ram_addr,      // BaseRAM地址
    output   wire [ 3:0]  base_ram_be_n,      // BaseRAM字节使能，低有效。如果不使用字节使能，请保持�???????0
    output   wire         base_ram_ce_n,      // BaseRAM片�?�，低有�???????
    output   wire         base_ram_oe_n,      // BaseRAM读使能，低有�???????
    output   wire         base_ram_we_n,      // BaseRAM写使能，低有�???????

    //ExtRAM信号
    inout    wire [31:0]  ext_ram_data,       // ExtRAM数据
    output   wire [19:0]  ext_ram_addr,       // ExtRAM地址
    output   wire [ 3:0]  ext_ram_be_n,       // ExtRAM字节使能，低有效。如果不使用字节使能，请保持�???????0
    output   wire         ext_ram_ce_n,       // ExtRAM片�?�，低有�???????
    output   wire         ext_ram_oe_n,       // ExtRAM读使能，低有�???????
    output   wire         ext_ram_we_n,       // ExtRAM写使能，低有�???????

    //直连串口信号
    output   wire         txd,                // 直连串口发�?�端
    input    wire         rxd,                // 直连串口接收�???????

    output   wire         stop_inst
);
reg ram_wresp_o_reg,ram_valid_o_reg;//rom_valid_o_reg;
assign ram_wresp_o = ram_wresp_o_reg;
assign ram_valid_o = ram_valid_o_reg;
//assign rom_valid_o = rom_valid_o_reg;
// 串口信号
wire [7:0] ext_uart_rx;                     // 接受数据线路
reg  [7:0] ext_uart_tx;                     // 发�?�数据线�???????
//reg  [7:0] ext_uart_buffer;
wire       ext_uart_ready,                  // 接收器接收到数据完成后，置为1
           ext_uart_busy;                   // 发�?�器状�?�，1为忙碌，0为空�???????
reg        ext_uart_start,                  // 传�?�给发�?�器，为1时，代表可以发�?�，�???????0时，代表不发�???????
  //new         ext_uart_clear,                  // �???????1，在下次时钟有效的时候，会清除接收器的标志位
           ext_uart_avai;

// 内存映射
wire is_SerialState; 
wire is_SerialData;
wire is_base_ram;
wire is_ext_ram;
 //new
wire [7:0] fifo_data_out;
wire fifo_empty, fifo_full;
                
assign is_SerialState = (ram_addr_i == `SerialState)&& !ram_ce_i; 
assign is_SerialData  = (ram_addr_i == `SerialData)&& !ram_ce_i;
assign is_base_ram    = (ram_addr_i >= 32'h80000000) 
                      && (ram_addr_i < 32'h80400000) && !ram_ce_i;
assign is_ext_ram     = (ram_addr_i >= 32'h80400000)
                      && (ram_addr_i < 32'h80800000) && !ram_ce_i;

reg  [31:0] serial_o;        //串口输出数据

async_receiver #(.ClkFrequency(51000000),.Baud(9600)) 
    ext_uart_r(
        .clk(clk),                          // 外部时钟信号
        .RxD(rxd),                          // 外部串行信号输入
        .RxD_data_ready(ext_uart_ready),    // 数据接收到标�???????
        .RxD_clear(ext_uart_ready),//.RxD_clear(ext_uart_clear),         // 清除接收标志 new
        .RxD_data(ext_uart_rx)              // 接收到的�???????字节数据
    );


async_transmitter #(.ClkFrequency(51000000),.Baud(9600)) //发�?�模块，9600无检验位
    ext_uart_t(
        .clk(clk),                      // 外部时钟信号
        .TxD(txd),                          // 串行信号输出
        .TxD_busy(ext_uart_busy),           // 发�?�器忙状态指�???????
        .TxD_start(ext_uart_start),         // �???????始发送信�???????
        .TxD_data(ext_uart_tx)              // 待发送的数据
    );


    //rom_valid_o
reg ext_uart_busy_buffer;


always @(posedge clk) begin
    if (rst) begin
        ext_uart_busy_buffer <= 1'b0;
    end else 
        ext_uart_busy_buffer  <= ext_uart_busy;
        
end

reg ram_valid_o_reg_reg,ram_wresp_o_reg_reg;

//�???? �????拍生成ram_valid_o
always @(posedge clk) begin
    ram_valid_o_reg_reg <= ram_valid_o_reg;
    if(ram_valid_o_reg) ram_valid_o_reg <= 1'b0;
    else if(ram_valid_o_reg_reg)  ram_valid_o_reg <= 1'b0;
    else if(!ram_ce_i && ram_we_i) begin
        if (is_base_ram || is_ext_ram || is_SerialState ||is_SerialData) 
            ram_valid_o_reg <= 1'b1;   
    end
    else ram_valid_o_reg <= 1'b0;
    end

//打一拍生成wresp
always @(posedge clk) begin
    ram_wresp_o_reg_reg <= ram_wresp_o_reg;
    if(ram_wresp_o_reg) ram_wresp_o_reg <= 1'b0;
    else if(ram_wresp_o_reg_reg) ram_wresp_o_reg<= 1'b0;
    else if(!ram_we_i) begin
        if(is_base_ram || is_ext_ram ||is_SerialData) 
            ram_wresp_o_reg <= 1'b1;      
    end
     
    else ram_wresp_o_reg <= 1'b0;
    end

    
// 处理收发
always @(*) begin
    if (rst) begin
        ext_uart_start <= 1'b0;
        serial_o <= 32'h0000_0000;
        ext_uart_tx <= 8'b0;
    end
    else if(is_SerialState) begin                           // 更新串口状�??
             serial_o <= {30'b0, {!fifo_empty, !ext_uart_busy}};
            ext_uart_start <= 1'b0;
            ext_uart_tx <= 8'b0;
    end
    else if(is_SerialData) begin                  
        if(ram_we_i) begin                             // 读串�???????    
            serial_o <= {24'h000000,fifo_data_out};
            ext_uart_start <= 1'b0;
            ext_uart_tx <= 8'b0;
        end
        else if(!ext_uart_busy)begin      // 发数�???????
            ext_uart_tx <= ram_data_i[7:0];
            ext_uart_start <= 1'b1;
            serial_o <= 32'h0000_0000;
        end else begin
            ext_uart_start <= 1'b0;
            serial_o <= 32'h0000_0000;
            ext_uart_tx <= 8'b0;
        end
    end
    else begin
        ext_uart_start <= 1'b0;
        serial_o <= 32'h0000_0000;
        ext_uart_tx <= 8'b0;
    end
end

assign stop_inst = is_base_ram || is_SerialState || is_SerialData;


// 处理BaseRam


reg [31:0]  base_ram_data_r;
reg [19:0]  base_ram_addr_r;
reg [ 3:0]  base_ram_be_n_r;
reg         base_ram_ce_n_r;
reg         base_ram_oe_n_r;
reg         base_ram_we_n_r;
reg [31:0]  base_ram_o;

// output 分配保持不变
assign base_ram_data = (is_base_ram & !ram_we_i) ? base_ram_data_r : 32'hzzzzzzzz;
assign base_ram_addr = base_ram_addr_r;
assign base_ram_be_n = base_ram_be_n_r;
assign base_ram_ce_n = base_ram_ce_n_r;
assign base_ram_oe_n = base_ram_oe_n_r;
assign base_ram_we_n = base_ram_we_n_r;
always @(*) begin
    if (rst) begin
        base_ram_data_r <= 32'h00000000;
        base_ram_addr_r <= 20'h00000;
        base_ram_be_n_r <= 4'b1111;
        base_ram_ce_n_r <= 1'b1;
        base_ram_oe_n_r <= 1'b1;
        base_ram_we_n_r <= 1'b1;
    end
    else if (is_base_ram) begin
            base_ram_data_r <= ram_data_i;
            base_ram_addr_r <= ram_addr_i[21:2];
            base_ram_be_n_r <= ram_sel_i;
            base_ram_ce_n_r <= 1'b0;
            base_ram_oe_n_r <= !ram_we_i;
            base_ram_we_n_r <= ram_we_i;
        end else begin
            base_ram_data_r <= 32'h00000000;
            base_ram_addr_r <= rom_addr_i[21:2];
            base_ram_be_n_r <= 4'b0000;
            base_ram_ce_n_r <= 1'b0;
            base_ram_oe_n_r <= 1'b0;
            base_ram_we_n_r <= 1'b1;
        end
end
// 当mem阶段�???????要向BaseRam的地�???????写入或读取数据时，发生结构冒�???????
// always @(*) begin
//     if (rst) begin
//         base_ram_data_r <= 32'h00000000;
//         base_ram_addr_r <= 20'h00000;
//         base_ram_be_n_r <= 4'b1111;
//         base_ram_ce_n_r <= 1'b1;
//         base_ram_oe_n_r <= 1'b1;
//         base_ram_we_n_r <= 1'b1;
//     end
//     else if (is_base_ram) begin
//             base_ram_data_r <= ram_data_i;
//             base_ram_addr_r <= ram_addr_i[21:2];
//             base_ram_be_n_r <= ram_sel_i;
//             base_ram_ce_n_r <= 1'b0;
//             base_ram_oe_n_r <= !ram_we_i;
//             base_ram_we_n_r <= ram_we_i;
//         end else begin
//             base_ram_data_r <= 32'h00000000;
//             base_ram_addr_r <= rom_addr_i[21:2];
//             base_ram_be_n_r <= 4'b0000;
//             base_ram_ce_n_r <= 1'b0;
//             base_ram_oe_n_r <= 1'b0;
//             base_ram_we_n_r <= 1'b1;
//         end
// end

assign rom_data_o = base_ram_o;

always @(*) begin
    if (rst) begin
        base_ram_o <= 32'h00000000;
    end
    else if (is_base_ram) begin
            base_ram_o <= 32'h00000000;
        end else begin
            base_ram_o <= base_ram_data;
        end
end

// 当mem阶段�???????要向BaseRam的地�???????写入或读取数据时，发生结构冒�???????


//处理ExtRam（数据存储器�???????
reg [31:0]  ext_ram_data_r;
reg [19:0]  ext_ram_addr_r;
reg [ 3:0]  ext_ram_be_n_r;
reg         ext_ram_ce_n_r;
reg         ext_ram_oe_n_r;
reg         ext_ram_we_n_r;
reg [31:0]  ext_ram_o;

assign ext_ram_data = (is_ext_ram & ram_we_i) ?   32'hzzzzzzzz:ext_ram_data_r;
assign ext_ram_addr = ext_ram_addr_r;
assign ext_ram_be_n = ext_ram_be_n_r;
assign ext_ram_ce_n = ext_ram_ce_n_r;
assign ext_ram_oe_n = ext_ram_oe_n_r;
assign ext_ram_we_n = ext_ram_we_n_r;

assign ram_data_o = ext_ram_o;


always @(*) begin
    if (rst) begin
        ext_ram_data_r <= 32'h00000000;
        ext_ram_addr_r <= 20'h00000;
        ext_ram_be_n_r <= 4'b1111;
        ext_ram_ce_n_r <= 1'b1;
        ext_ram_oe_n_r <= 1'b1;
        ext_ram_we_n_r <= 1'b1;
    end
    else if(is_ext_ram) begin         
            ext_ram_data_r <= ram_data_i;
            ext_ram_addr_r <= ram_addr_i[21:2];
            ext_ram_be_n_r <= ram_sel_i;
            ext_ram_ce_n_r <= ram_ce_i;
            ext_ram_oe_n_r <= !ram_we_i;
            ext_ram_we_n_r <= ram_we_i;
        end else begin
            ext_ram_data_r <= 32'h00000000;
            ext_ram_addr_r <= 20'h00000;
            ext_ram_be_n_r <= 4'b1111;
            ext_ram_ce_n_r <= 1'b1;
            ext_ram_oe_n_r <= 1'b1;
            ext_ram_we_n_r <= 1'b1;
        end
end

always @(*) begin
    if (rst) begin
        ext_ram_o <= 32'h00000000;
    end
    else if (is_SerialState || is_SerialData) begin
            ext_ram_o <= serial_o;
        end 
        else if (is_base_ram) begin
            ext_ram_o <= base_ram_data;
        end
        else begin
            ext_ram_o <= ext_ram_data;
        end
end


//fifo,预存数据量大时的uart_rx_data new


uart_rx_fifo uart_fifo_inst (
    .clk(clk),
    .rst(rst),
    .rx_data(ext_uart_rx),
    .rx_valid(ext_uart_ready),
    .rd_en(is_SerialData && ram_we_i && !fifo_empty), // CPU 正在�?????
    .data_out(fifo_data_out),
    .empty(fifo_empty),
    .full(fifo_full),
    .rd_update(ram_valid_o && is_SerialData)//此时在fifo模块中�?�删掉�?�最前的数据
);

endmodule
