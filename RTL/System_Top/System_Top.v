module System_Top #(parameter DATA_WIDTH = 8,
                              ADDR_WIDTH = 4,
                              ALU_OUT_WIDTH = 16
) (
    input wire  REF_CLK,
    input wire  RST,
    input wire  UART_CLK,
    input wire  RX_IN,
    
    output wire TX_OUT,
    output wire Parity_Error,
    output wire Stop_Error
);

// Clock & Reset
wire RST_SYNC_1;
wire RST_SYNC_2;
wire ALU_CLK;
wire TX_CLK;
wire RX_CLK;

// System CTRL -> ALU
wire [ALU_OUT_WIDTH-1:0] ALU_OUT;
wire                     Out_Valid;
wire                     ALU_EN;
wire                     CLK_EN;
wire [3:0]               ALU_FUN;

// System CTRL -> Register File
wire                     RdData_Valid;
wire                     WrEn;
wire                     RdEn;
wire [ADDR_WIDTH-1:0]    Address;
wire [DATA_WIDTH-1:0]    RdData;
wire [DATA_WIDTH-1:0]    WrData;
wire [DATA_WIDTH-1:0]    operandA;
wire [DATA_WIDTH-1:0]    operandB;

// UART Configuration
wire [DATA_WIDTH-1:0]    UART_CONFIG;
wire [DATA_WIDTH-1:0]    Div_Ratio;
wire [DATA_WIDTH-1:0]    Div_Ratio_RX;

// UART RX -> DATA SYNC -> SYS CTRL
wire [DATA_WIDTH-1:0]    RX_OUT;
wire [DATA_WIDTH-1:0]    RX_P_Data;
wire                     data_sync_en;
wire                     RX_D_VLD;

// SYS CTRL -> FIFO -> UART TX
wire [DATA_WIDTH-1:0]    TX_P_DATA;
wire                     TX_D_VLD;
wire [DATA_WIDTH-1:0]    FIFO_RD_DATA;
wire                     FULL_FIFO;
wire                     FIFO_EMPTY;
wire                     R_INC;
wire                     Busy;

// Clock Divider
wire                     clk_div_en;

    SYS_CTRL #( .DATA_WIDTH(DATA_WIDTH),
                .ADDR_WIDTH(ADDR_WIDTH),
                .ALU_OUT_WIDTH(ALU_OUT_WIDTH)
    ) SYS_CTRL_UUT (
        .CLK(REF_CLK),
        .RST(RST_SYNC_1),
        .ALU_OUT(ALU_OUT),
        .Out_Valid(Out_Valid),
        .RdData(RdData),
        .RdData_Valid(RdData_Valid),
        .RX_P_Data(RX_P_Data),
        .RX_D_VLD(RX_D_VLD),
        .FIFO_Full(FULL_FIFO),
        .ALU_FUN(ALU_FUN),
        .EN(ALU_EN),
        .CLK_EN(CLK_EN),
        .Address(Address),
        .WrEn(WrEn),
        .RdEn(RdEn),
        .WrData(WrData),
        .TX_P_DATA(TX_P_DATA),
        .TX_D_VLD(TX_D_VLD),
        .clk_div_en(clk_div_en)
    );

    Register_File #(.DATA_WIDTH(DATA_WIDTH),
                    .ADDR_WIDTH(ADDR_WIDTH)
    ) REG_FILE_UUT (
        .CLK(REF_CLK),
        .RST(RST_SYNC_1),        
        .WrEn(WrEn),       
        .RdEn(RdEn),       
        .Address(Address),    
        .WrData(WrData),     
        .RdData(RdData),      
        .RdData_Valid(RdData_Valid),
        .REG0(operandA),
        .REG1(operandB),
        .REG2(UART_CONFIG),
        .REG3(Div_Ratio)
    );

    ALU #(.OPERAND_WIDTH(DATA_WIDTH)) ALU_UUT (
        .A(operandA), 
        .B(operandB),
        .Enable(ALU_EN),
        .ALU_FUN(ALU_FUN),
        .CLK(ALU_CLK),
        .RST(RST_SYNC_1),  
        .ALU_OUT(ALU_OUT),
        .OUT_VALID(Out_Valid) 
    );

    UART #(.DATA_WIDTH(DATA_WIDTH)) UART_UUT (
        .RST(RST_SYNC_2),
        .TX_CLK(TX_CLK),
        .RX_CLK(RX_CLK),
        .TX_IN_P(FIFO_RD_DATA), 
        .TX_IN_V(!FIFO_EMPTY), 
        .RX_IN_S(RX_IN),
        .Prescale(UART_CONFIG[7:2]), 
        .PAR_EN(UART_CONFIG[0]),
        .PAR_TYP(UART_CONFIG[1]),
        .TX_OUT_S(TX_OUT),
        .TX_OUT_V(Busy),  
        .RX_OUT_P(RX_OUT), 
        .RX_OUT_V(data_sync_en),
        .Parity_Error(Parity_Error),
        .Stop_Error(Stop_Error)
    );
    
    DATA_SYNC #(.BUS_WIDTH(DATA_WIDTH),
                .NUM_STAGES(2)
    ) DATA_SYNC_UUT (
        .CLK(REF_CLK),
        .RST(RST_SYNC_1),
        .Unsync_bus(RX_OUT),
        .bus_enable(data_sync_en),
        .sync_bus(RX_P_Data),
        .enable_pulse(RX_D_VLD)
    );

    ASYNC_FIFO #(.DATA_WIDTH(DATA_WIDTH)) ASYNC_FIFO_UUT (
        .W_CLK(REF_CLK),
        .W_RST(RST_SYNC_1),////
        .W_INC(TX_D_VLD),
        .R_CLK(TX_CLK),
        .R_RST(RST_SYNC_2),
        .R_INC(R_INC),
        .WR_DATA(TX_P_DATA),        
        .RD_DATA(FIFO_RD_DATA),
        .FULL(FULL_FIFO),
        .EMPTY(FIFO_EMPTY)
    );

    PULSE_GEN PULSE_GEN_UUT (
        .CLK(TX_CLK),
        .RST(RST_SYNC_2),
        .LVL_SIG(Busy),
        .PULSE_SIG(R_INC)
    );

    CLK_GATE CLK_GATE_UUT (
        .CLK_EN(CLK_EN),
        .CLK(REF_CLK),
        .GATED_CLK(ALU_CLK)
    );

    ClkDiv CLK_DIV_UUT1 (
        .i_ref_clk(UART_CLK),
        .i_rst_n(RST_SYNC_2),
        .i_clk_en(clk_div_en),
        .i_div_ratio(Div_Ratio),
        .o_div_clk(TX_CLK)
    );

    ClkDiv CLK_DIV_UUT2 (
        .i_ref_clk(UART_CLK),
        .i_rst_n(RST_SYNC_2),
        .i_clk_en(clk_div_en),
        .i_div_ratio(Div_Ratio_RX),
        .o_div_clk(RX_CLK)
    );

    CLKDIV_MUX #(.WIDTH(DATA_WIDTH)) CLK_DIVMUX_UUT (
        .IN(UART_CONFIG[7:2]),
        .OUT(Div_Ratio_RX)
    );

    RST_SYNC # (.NUM_STAGES(2)) RST_SYNC_1_UUT (
        .CLK(REF_CLK),
        .RST(RST),
        .SYNC_RST(RST_SYNC_1)
    );

    RST_SYNC # (.NUM_STAGES(2)) RST_SYNC_2_UUT (
        .CLK(UART_CLK),
        .RST(RST),
        .SYNC_RST(RST_SYNC_2)
    );

endmodule