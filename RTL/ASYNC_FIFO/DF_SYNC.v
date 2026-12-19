module DF_SYNC #(
    parameter DATA_WIDTH = 8
) (
    input wire CLK,
    input wire RST,
    input wire [$clog2(DATA_WIDTH):0] IN,
    
    output reg [$clog2(DATA_WIDTH):0] OUT
);

reg [$clog2(DATA_WIDTH):0] Reg;

   always @(posedge CLK or negedge RST) begin
        if (!RST) begin
            Reg <= 'b0;
            OUT <= 'b0;
        end else begin
            Reg <= IN;
            OUT <= Reg;
        end
   end 
endmodule
