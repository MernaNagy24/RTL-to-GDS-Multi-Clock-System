module FIFO_RD #(
    parameter DATA_WIDTH = 8
) (
    input wire                           R_CLK,
    input wire                           R_RST,
    input wire                           R_INC,
    input wire [$clog2(DATA_WIDTH):0]    rq2_wptr,
   
    output wire                          EMPTY,
    output wire [$clog2(DATA_WIDTH)-1:0] raddr,
    output reg [$clog2(DATA_WIDTH):0]    rptr
);

wire [$clog2(DATA_WIDTH):0] gray_rptr;
reg  [$clog2(DATA_WIDTH):0] binary_rptr;

    always @(posedge R_CLK or negedge R_RST) begin
        if (!R_RST) begin
            binary_rptr <= 'b0;
        end else if(R_INC && !EMPTY) begin
            binary_rptr <= binary_rptr + 1'b1;
        end
    end

    always @(posedge R_CLK or negedge R_RST) begin
        if (!R_RST) begin
            rptr <= 'b0;
        end else begin
            rptr <= gray_rptr;
        end
    end

    assign raddr = binary_rptr[$clog2(DATA_WIDTH)-1:0];
    assign gray_rptr = binary_rptr ^ (binary_rptr >> 1'b1);
    assign EMPTY = (gray_rptr == rq2_wptr);
endmodule
