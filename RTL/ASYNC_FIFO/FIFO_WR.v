module FIFO_WR #(
    parameter DATA_WIDTH = 8
) (
    input wire                           W_CLK,
    input wire                           W_RST,
    input wire                           W_INC,
    input wire [$clog2(DATA_WIDTH):0]    wq2_rptr,
    
    output wire                          FULL,
    output wire [$clog2(DATA_WIDTH)-1:0] waddr,
    output reg [$clog2(DATA_WIDTH):0]    wptr
);

wire [$clog2(DATA_WIDTH):0] gray_wptr;
reg [$clog2(DATA_WIDTH):0] binary_wptr;

    always @(posedge W_CLK or negedge W_RST) begin
        if (!W_RST) begin
            binary_wptr <= 'b0;
        end else if(W_INC && !FULL) begin
            binary_wptr <= binary_wptr + 1'b1;
        end
    end

    always @(posedge W_CLK or negedge W_RST) begin
        if (!W_RST) begin
            wptr <= 'b0;
        end else begin
            wptr <= gray_wptr;
        end
    end

    assign waddr = binary_wptr[$clog2(DATA_WIDTH)-1:0];
    assign gray_wptr = binary_wptr ^ (binary_wptr >> 1'b1);
    assign FULL = (gray_wptr[$clog2(DATA_WIDTH)] != wq2_rptr[$clog2(DATA_WIDTH)] &&
                   gray_wptr[$clog2(DATA_WIDTH)-1] != wq2_rptr[$clog2(DATA_WIDTH)-1] &&
                   gray_wptr[$clog2(DATA_WIDTH)-2:0] == wq2_rptr[$clog2(DATA_WIDTH)-2:0]);
endmodule
