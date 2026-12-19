module UART_TX_FSM (
    input wire CLK,
    input wire RST,
    input wire DATA_VALID,
    input wire PAR_EN,
    input wire ser_done,
    
    output reg ser_en,
    output reg [1:0] mux_sel,
    output reg Busy
);
    localparam  [1:0] S0 = 2'b00,   //start_bit
                      S1 = 2'b01,   //stop_bit
                      S2 = 2'b10,   //ser_data
                      S3 = 2'b11;   //par_bit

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
                if (DATA_VALID)begin
                    Next_State = START;
                end else begin
                    Next_State = IDLE;
                end
            end
            START : begin
                Next_State = DATA;
            end
            DATA : begin
                if (ser_done) begin
                    Next_State = (PAR_EN)? PARITY : STOP;
                end else begin
                    Next_State = DATA;
                end
            end
            PARITY : begin
                Next_State = STOP;
            end
            STOP :begin
                Next_State = IDLE;
            end
            default: begin
                Next_State = IDLE;
            end
        endcase
    end


    // Output State Logic
    always @(*) begin
        ser_en = 1'b0; 
        Busy = 1'b0;
        mux_sel = S1;
        case (Current_State)
            IDLE : begin
                ser_en = 1'b0; 
                Busy = 1'b0;
                mux_sel = S1; 
            end
            START : begin
                ser_en = 1'b0; 
                Busy = 1'b1;
                mux_sel = S0; 
            end
            DATA : begin
                if (ser_done) begin
                    ser_en = 1'b0; 
                    Busy = 1'b1;
                    mux_sel = S2;                         
                end else begin
                    ser_en = 1'b1; 
                    Busy = 1'b1;
                    mux_sel = S2;
                end
            end
            PARITY : begin
                ser_en = 1'b0; 
                Busy = 1'b1;
                mux_sel = S3; 
            end
            STOP :begin
                ser_en = 1'b0; 
                Busy = 1'b1;
                mux_sel = S1;                    
            end
            default: begin
                ser_en = 1'b0; 
                Busy = 1'b0;
                mux_sel = S1; 
            end
        endcase
    end
endmodule
