module deserializer #(parameter Data_Width = 8)(
    input wire       CLK,
    input wire       RST,

    input wire       sampled_bit,
    input wire       deser_en,
    
    output reg [Data_Width-1:0] P_DATA
);

    reg [$clog2(Data_Width)-1:0] data_counter;  // data from 0 : 7

    always @(posedge CLK or negedge RST) begin
        if (!RST) begin
            P_DATA <= 'b0;
            data_counter <= 'b0;
        end else if (deser_en) begin
            P_DATA[data_counter] <= sampled_bit;
            data_counter <= data_counter + 1'b1;
        end
    end  
endmodule