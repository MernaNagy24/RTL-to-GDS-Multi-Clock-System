module Parity_Calc #(
    parameter Data_Width = 8
)(
    input wire CLK,
    input wire RST,
    input wire [Data_Width-1:0] P_DATA,
    input wire DATA_VALID,
    input wire Busy,
    input wire PAR_TYP,
    
    output reg par_bit
    );

always @(posedge CLK or negedge RST) begin
    if (!RST) begin
        par_bit <= 1'b0;
    end else if (DATA_VALID && !Busy) begin
        par_bit <= (PAR_TYP)? ~^P_DATA : ^P_DATA; // Parity Type = 1 : odd parity, 0 : even parity
    end
end
endmodule