module Serializer #(
    parameter Data_Width = 8
) (
    input wire CLK,
    input wire RST,
    input wire [Data_Width-1:0] P_DATA,
    input wire ser_en,
    input wire Data_Valid,
    input wire Busy,
    
    output wire ser_done,
    output wire ser_data
);
    reg [$clog2(Data_Width)-1:0] Data_Counter;
    reg [Data_Width-1:0] Shift_Reg;

    // Counter
    always @(posedge CLK or negedge RST) begin
        if (!RST) begin
            Data_Counter <= 'b0;
        end else if(ser_en) begin
                Data_Counter <= Data_Counter + 1'b1;
            end else begin
                Data_Counter <= 'b0;
            end
        end    

    // Shift Reg
    always @(posedge CLK or negedge RST) begin
        if (!RST) begin
               Shift_Reg <= 'b0;
        end else if(Data_Valid && !Busy) begin
               Shift_Reg <= P_DATA;
        end else if(ser_en) begin
               Shift_Reg <= {1'b0, Shift_Reg[7:1]};
            end
        end    
    assign ser_data = Shift_Reg[0];
    assign ser_done = (Data_Counter == 'd7)? 1'b1 : 1'b0;

endmodule 

    