module UART_RX_FSM #(parameter Data_Width = 8)(
    input wire      CLK,
    input wire      RST,

    input wire [5:0] Prescale, ///
    input wire      RX_IN,
    input wire      PAR_EN,
    input wire [5:0] edge_cnt,
    input wire [$clog2(Data_Width):0] bit_cnt,
    input wire      stp_err,
    input wire      strt_glitch,
    input wire      par_err,

    output reg      dat_samp_en,
    output reg      enable, //edge_bit_counter_enable
    output reg      deser_en,
    output reg      data_valid,
    output reg      stp_chk_en,
    output reg      strt_chk_en,
    output reg      par_chk_en,
    output reg      clr_flag
);
    typedef enum bit [2:0]{ 
        IDLE = 3'b000,
        START = 3'b001,
        DATA = 3'b011,
        PARITY = 3'b010,
        STOP = 3'b110
    } State;

    State Current_State, Next_State;

    // State Transition 		
    always @(posedge CLK or negedge RST) begin
        if(!RST) begin
            Current_State <= IDLE;
        end else begin
            Current_State <= Next_State;
        end
    end

    // Next_State Logic
    always @(*) begin
        case (Current_State)
            IDLE : begin
                if (!RX_IN)begin
                    Next_State = START;
                end else begin
                    Next_State = IDLE;
                end
            end
            START : begin
                if (strt_glitch) begin
                    Next_State = IDLE;
                end else if(bit_cnt == 4'b1) begin
                    Next_State = DATA;
                end else begin
                    Next_State = START;
                end
            end
            DATA : begin
                if (bit_cnt == Data_Width + 1) begin
                    Next_State = (PAR_EN)? PARITY : STOP;
                end else begin
                    Next_State = DATA;
                end
            end
            PARITY : begin
                if (bit_cnt == Data_Width + 2) begin
                    Next_State = STOP;
                end else begin
                    Next_State = PARITY;
                end
            end
            STOP :begin
                if (bit_cnt == 'd0) begin
                        if (RX_IN) begin
                            Next_State = IDLE;
                        end else begin
                            Next_State = START;
                        end 
                end else begin
                    Next_State = STOP;
                end
            end
            default: begin
                Next_State = IDLE;
            end
        endcase
    end

    // Output State Logic
    always @(*) begin
        dat_samp_en = 1'b0;
        enable = 1'b0;
        deser_en = 1'b0;
        data_valid = 1'b0;
        stp_chk_en = 1'b0;
        strt_chk_en = 1'b0;
        par_chk_en = 1'b0;
        clr_flag = 1'b0;
        case (Current_State)
            IDLE : begin
                dat_samp_en = 1'b1;
                if (!RX_IN) begin
                    enable =  1'b1;
                    clr_flag = 1'b1;
                end else begin
                    enable = 1'b0;
                end
            end
            START : begin
                // clr_flag = 1'b1;
                dat_samp_en = 1'b1;
                enable = 1'b1;
                if (edge_cnt == ((Prescale >> 1'b1) + 2'd2)) begin 
                    strt_chk_en = 1'b1;
                end else begin
                    strt_chk_en = 1'b0;
                end
            end
            DATA : begin
                dat_samp_en = 1'b1;
                enable = 1'b1;
                if (edge_cnt == ((Prescale >> 1'b1) + 2'd2)) begin 
                    deser_en = 1'b1;
                end else begin
                    deser_en = 1'b0;
                end                                
            end
            PARITY : begin
                dat_samp_en = 1'b1;
                enable = 1'b1;
                if (edge_cnt == ((Prescale >> 1'b1) + 2'd2)) begin 
                    par_chk_en = 1'b1;
                end else begin
                    par_chk_en = 1'b0;
                end                 
            end
            STOP :begin
                dat_samp_en = 1'b1;
                enable = 1'b1; 
                if (edge_cnt == ((Prescale >> 1'b1) + 2'd2)) begin 
                    stp_chk_en = 1'b1;
                end else begin
                    stp_chk_en = 1'b0;
                end   
                if (!par_err && !stp_err && (edge_cnt == ((Prescale >> 1'b1) + 2'd3))) begin 
                    data_valid = 1'b1;
                end else begin
                    data_valid = 1'b0;
                end                               
            end
            default: begin
                dat_samp_en = 1'b0;
                enable = 1'b0;
                deser_en = 1'b0;
                data_valid = 1'b0;
                stp_chk_en = 1'b0;
                strt_chk_en = 1'b0;
                par_chk_en = 1'b0;
            end
        endcase
    end

endmodule