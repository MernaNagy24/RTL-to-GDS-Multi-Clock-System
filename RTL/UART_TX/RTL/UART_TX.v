module UART_TX #(parameter Data_Width = 8)(
    input wire CLK,
    input wire RST,
    input wire PAR_TYP,
    input wire PAR_EN,
    input wire [Data_Width-1:0] P_DATA, /////
    input wire DATA_VALID,
    
    output wire TX_OUT,
    output wire Busy
);

    wire ser_done;
    wire ser_en;
    wire ser_data;
    wire [1:0] mux_sel;
    wire par_bit;

    Serializer #(.Data_Width(Data_Width)) Serializer_DUT (
        .CLK(CLK),
        .RST(RST),
        .P_DATA(P_DATA),
        .ser_en(ser_en),
        .Data_Valid(DATA_VALID),
        .Busy(Busy),
        .ser_done(ser_done),
        .ser_data(ser_data)
    );

    UART_TX_FSM FSM_DUT(
        .CLK(CLK),
        .RST(RST),
        .DATA_VALID(DATA_VALID),
        .PAR_EN(PAR_EN),
        .ser_done(ser_done),
        .ser_en(ser_en),
        .mux_sel(mux_sel),
        .Busy(Busy)
    );

    Parity_Calc #(.Data_Width(Data_Width)) Parity_Calc_DUT(       
        .CLK(CLK),
        .RST(RST), 
        .P_DATA(P_DATA),
        .DATA_VALID(DATA_VALID),
        .Busy(Busy),        
        .PAR_TYP(PAR_TYP),
        .par_bit(par_bit)
    );

    Mux_4x1 Mux_4x1_DUT(       
        .ser_data (ser_data),
        .par_bit (par_bit),
        .Sel (mux_sel),
        .mux_out(TX_OUT)
    );

endmodule