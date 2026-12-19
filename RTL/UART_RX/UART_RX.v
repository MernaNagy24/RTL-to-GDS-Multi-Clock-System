module UART_RX #(parameter Data_Width = 8)(
    input wire       CLK,
    input wire       RST,  

    input wire       RX_IN,
    input wire [5:0] Prescale,
    input wire       PAR_EN,
    input wire       PAR_TYP, // 0 -> even parity, 1 -> odd parity

    output wire [Data_Width-1:0] P_DATA,
    output wire      Parity_Error,
    output wire      Stop_Error,
    output wire      data_valid
);

    wire [5:0] edge_cnt; // 0:32
    wire sampled_bit;
    wire dat_samp_en;

    wire deser_en;

    wire enable;
    wire [$clog2(Data_Width):0] bit_cnt; // No parity = 10, with parity = 11

    wire stp_chk_en;
    wire stp_err;

    wire par_chk_en;
    wire clr_flag;

    wire strt_chk_en;
    wire strt_glitch;

    data_sampling data_sampling_UUT(
    .CLK(CLK),
    .RST(RST),

    .RX_IN(RX_IN),
    .Prescale(Prescale),
    .dat_samp_en(dat_samp_en),
    .edge_cnt(edge_cnt),

    .sampled_bit(sampled_bit)
    );

    deserializer #(.Data_Width(Data_Width)) deserializer_UUT(
    .CLK(CLK),
    .RST(RST),

    .sampled_bit(sampled_bit),
    .deser_en(deser_en),

    .P_DATA(P_DATA)
    );

    edge_bit_counter #(.Data_Width(Data_Width)) edge_bit_counter_UUT(
    .CLK(CLK),
    .RST(RST),

    .PAR_EN(PAR_EN), ///
    .Prescale(Prescale), ///

    .enable(enable),
    
    .bit_cnt(bit_cnt),
    .edge_cnt(edge_cnt)
    );

    parity_Check #(.Data_Width(Data_Width)) parity_Check_UUT(
    .CLK(CLK),
    .RST(RST),

    .P_DATA(P_DATA), ///
    .PAR_TYP(PAR_TYP),
    .par_chk_en(par_chk_en),
    .sampled_bit(sampled_bit),
    .clr_flag(clr_flag),

    .par_err(Parity_Error)
    );

    Stop_Check Stop_Check_UUT(
    .CLK(CLK),
    .RST(RST),

    .stp_chk_en(stp_chk_en),
    .sampled_bit(sampled_bit),
    .clr_flag(clr_flag),

    .stp_err(Stop_Error)
    );  

    strt_Check strt_Check_UUT(
    .CLK(CLK),
    .RST(RST),

    .strt_chk_en(strt_chk_en),
    .sampled_bit(sampled_bit),
    .clr_flag(clr_flag),

    .strt_glitch(strt_glitch)
    );

    UART_RX_FSM #(.Data_Width(Data_Width)) UART_RX_FSM_UUT(
    .CLK(CLK),
    .RST(RST),

    .Prescale(Prescale),///

    .RX_IN(RX_IN),
    .PAR_EN(PAR_EN),
    .edge_cnt(edge_cnt),
    .bit_cnt(bit_cnt),
    .stp_err(Stop_Error),
    .strt_glitch(strt_glitch),
    .par_err(Parity_Error),

    .dat_samp_en(dat_samp_en),
    .enable(enable),
    .deser_en(deser_en),
    .data_valid(data_valid),
    .stp_chk_en(stp_chk_en),
    .strt_chk_en(strt_chk_en),
    .par_chk_en(par_chk_en),
    .clr_flag(clr_flag)
    );

endmodule