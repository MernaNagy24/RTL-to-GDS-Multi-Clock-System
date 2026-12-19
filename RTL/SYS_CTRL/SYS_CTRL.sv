module SYS_CTRL #( parameter DATA_WIDTH = 8,
                             ADDR_WIDTH = 4,
                             ALU_OUT_WIDTH = 16) (
    input wire                     CLK,
    input wire                     RST,
    input wire [ALU_OUT_WIDTH-1:0] ALU_OUT,
    input wire                     Out_Valid,
    input wire [DATA_WIDTH-1:0]    RdData,
    input wire                     RdData_Valid,
    input wire [DATA_WIDTH-1:0]    RX_P_Data,
    input wire                     RX_D_VLD,
    input wire                     FIFO_Full,////
    
    output reg [3:0]               ALU_FUN,
    output reg                     EN, //ALU_EN
    output reg                     CLK_EN, //Clock gate enable 
    output reg [ADDR_WIDTH-1:0]    Address,
    output reg                     WrEn,
    output reg                     RdEn,
    output reg [DATA_WIDTH-1:0]    WrData,
    output reg [DATA_WIDTH-1:0]    TX_P_DATA,
    output reg                     TX_D_VLD,
    output reg                     clk_div_en // to clock dividers
);
    reg [ALU_OUT_WIDTH-1:0] ALU_OUT_reg;
    reg [ADDR_WIDTH-1:0]    Address_reg;
    reg                     ALU_flag;
    reg                     Address_flag;

    localparam RF_WR_CMD = 8'hAA,
               RF_RD_CMD = 8'hBB,
               ALU_OPER_WITH_OP_CMD = 8'hCC,
               ALU_OPER_DEFAULT_OP_CMD = 8'hDD;

typedef enum bit [3:0] {
    IDLE = 4'b0000,
    WRITE_ADDR = 4'b0001,
    WRITE_DATA = 4'b0011,
    READ_ADDR = 4'b0010,
    SEND_RD_DATA = 4'b0110,
    OPERAND_A = 4'b0111,
    OPERAND_B = 4'b0101,
    ALU_FUNC = 4'b0100,
    WAIT_ALU_OUT = 4'b1100,
    SEND_ALU_LSB = 4'b1101,
    SEND_ALU_MSB = 4'b1111
} STATE;

    STATE CURRENT_STATE, NEXT_STATE;
	
    always @(posedge CLK or negedge RST) begin
        if (!RST) begin
            CURRENT_STATE <= IDLE;
        end else begin
            CURRENT_STATE <= NEXT_STATE;
        end
    end

    always @(*) begin
        case (CURRENT_STATE)
            IDLE: begin
                if (RX_D_VLD) begin
                    case (RX_P_Data)
                        RF_WR_CMD: NEXT_STATE = WRITE_ADDR;
                        RF_RD_CMD: NEXT_STATE = READ_ADDR;
                        ALU_OPER_WITH_OP_CMD: NEXT_STATE = OPERAND_A;
                        ALU_OPER_DEFAULT_OP_CMD: NEXT_STATE = ALU_FUNC;
                        default: NEXT_STATE = IDLE;
                    endcase
                end else begin
                    NEXT_STATE = IDLE;
                end
            end
            WRITE_ADDR: NEXT_STATE = RX_D_VLD? WRITE_DATA : WRITE_ADDR;
            WRITE_DATA: NEXT_STATE = RX_D_VLD? IDLE : WRITE_DATA;
            READ_ADDR: NEXT_STATE = RX_D_VLD? SEND_RD_DATA : READ_ADDR;
            SEND_RD_DATA: NEXT_STATE = (RdData_Valid && !FIFO_Full)? IDLE : SEND_RD_DATA;
            OPERAND_A: NEXT_STATE = RX_D_VLD? OPERAND_B : OPERAND_A;
            OPERAND_B: NEXT_STATE = RX_D_VLD? ALU_FUNC : OPERAND_B;
            ALU_FUNC: NEXT_STATE = RX_D_VLD? WAIT_ALU_OUT : ALU_FUNC;
            WAIT_ALU_OUT: NEXT_STATE = Out_Valid? SEND_ALU_LSB : WAIT_ALU_OUT;
            SEND_ALU_LSB: NEXT_STATE = SEND_ALU_MSB;
            SEND_ALU_MSB: NEXT_STATE = IDLE;
            default: NEXT_STATE = IDLE;
        endcase
    end

    always @(*) begin
        ALU_FUN = 4'b0;
        EN = 1'b0;
        CLK_EN = 1'b0;
        Address = 'b0;
        WrEn = 1'b0;
        RdEn = 1'b0;
        WrData = 'b0;
        TX_P_DATA = 'b0;
        TX_D_VLD = 1'b0;
        clk_div_en = 1'b1;
        ALU_flag = 1'b0;
        Address_flag = 1'b0;
        case (CURRENT_STATE)
            IDLE: begin
                ALU_FUN = 4'b0;
                EN = 1'b0;
                CLK_EN = 1'b0;
                Address = 'b0;
                WrEn = 1'b0;
                RdEn = 1'b0;
                WrData = 'b0;
                TX_P_DATA = 'b0;
                TX_D_VLD = 1'b0;
                clk_div_en = 1'b1;
                ALU_flag = 1'b0;
                Address_flag = 1'b0;
            end
            WRITE_ADDR: begin
                if (RX_D_VLD) begin
                    Address_flag = 1'b1;
                end else begin
                    Address_flag = 1'b0;
                end
            end
            WRITE_DATA: begin
                if (RX_D_VLD) begin
                    WrEn = 1'b1;
                    Address = Address_reg;
                    WrData = RX_P_Data;
                end else begin
                    WrEn = 1'b0;
                    Address = 'b0;
                    WrData = 'b0;
                end
            end
            READ_ADDR: begin
                if (RX_D_VLD) begin
                    RdEn = 1'b1;
                    Address = RX_P_Data[ADDR_WIDTH-1:0];
                end else begin
                    RdEn = 1'b0;
                    Address = 'b0;
                end
            end
            SEND_RD_DATA: begin
                if (RdData_Valid && !FIFO_Full) begin
                    TX_P_DATA = RdData;
                    TX_D_VLD = 1'b1;
                end else begin
                    TX_P_DATA = 'b0;
                    TX_D_VLD = 1'b0;
                end
            end
            OPERAND_A: begin
                if (RX_D_VLD) begin
                    WrEn = 1'b1;
                    Address = 'b0;
                    WrData = RX_P_Data;
                end else begin
                    WrEn = 1'b0;
                    Address = 'b0;
                    WrData = 'b0;
                end
            end
            OPERAND_B: begin
                if (RX_D_VLD) begin
                    WrEn = 1'b1;
                    Address = 'b1;
                    WrData = RX_P_Data;
                end else begin
                    WrEn = 1'b0;
                    Address = 'b0;
                    WrData = 'b0;
                end
            end
            ALU_FUNC: begin
                CLK_EN = 1'b1;
                if (RX_D_VLD) begin
                    EN = 1'b1;
                    ALU_FUN = RX_P_Data[ADDR_WIDTH-1:0];
                end else begin
                    EN = 1'b0;
                    ALU_FUN = 'b0;
                end
            end 
            WAIT_ALU_OUT: begin
                CLK_EN = 1'b1;
                if (Out_Valid) begin
                    ALU_flag = 1'b1;
                end else begin
                    ALU_flag = 1'b0;
                end
            end
            SEND_ALU_LSB: begin
                if (!FIFO_Full) begin
                    TX_D_VLD = 1'b1;
                    TX_P_DATA = ALU_OUT_reg[DATA_WIDTH-1:0];
                end else begin
                    TX_D_VLD = 1'b0;
                    TX_P_DATA = 'b0;
                end
            end
            SEND_ALU_MSB: begin
                if (!FIFO_Full) begin
                    TX_D_VLD = 1'b1;
                    TX_P_DATA = ALU_OUT_reg[ALU_OUT_WIDTH-1:DATA_WIDTH];
                end else begin
                    TX_D_VLD = 1'b0;
                    TX_P_DATA = 'b0;
                end
            end
            default: begin
                ALU_FUN = 4'b0;
                EN = 1'b0;
                CLK_EN = 1'b0;
                Address = 'b0;
                WrEn = 1'b0;
                RdEn = 1'b0;
                WrData = 'b0;
                TX_P_DATA = 'b0;
                TX_D_VLD = 1'b0;
                clk_div_en = 1'b1;
                ALU_flag = 1'b0;
                Address_flag = 1'b0;
            end
        endcase
    end

    always @(posedge CLK or negedge RST) begin
        if (!RST) begin
            ALU_OUT_reg <= 'b0;
        end else if (ALU_flag) begin
            ALU_OUT_reg <= ALU_OUT;
        end
    end

    always @(posedge CLK or negedge RST) begin
        if (!RST) begin
            Address_reg <= 'b0;
        end else if (Address_flag) begin
            Address_reg <= RX_P_Data[ADDR_WIDTH-1:0];
        end 
    end
endmodule