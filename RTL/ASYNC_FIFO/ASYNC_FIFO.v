module ASYNC_FIFO #(
    parameter DATA_WIDTH = 8
    )(
    input wire                   W_CLK,
    input wire                   W_RST,
    input wire                   W_INC,
    input wire                   R_CLK,
    input wire                   R_RST,
    input wire                   R_INC,
    input wire  [DATA_WIDTH-1:0] WR_DATA,
    
    output wire [DATA_WIDTH-1:0] RD_DATA,
    output wire                  FULL,
    output wire                  EMPTY
);
    
    wire [$clog2(DATA_WIDTH):0] wptr;
    wire [$clog2(DATA_WIDTH):0] rq2_wptr;
    wire [$clog2(DATA_WIDTH):0] rptr;
    wire [$clog2(DATA_WIDTH):0] wq2_rptr;
    wire [$clog2(DATA_WIDTH)-1:0] waddr;
    wire [$clog2(DATA_WIDTH)-1:0] raddr;


    FIFO_MEM_CNTRL #(
        .DATA_WIDTH(DATA_WIDTH)
    ) FIFO_MEM_CNTRL_UUT (
        .W_CLK(W_CLK),
        .W_RST(W_RST),
        .W_INC(W_INC),
        .FULL(FULL),
        .waddr(waddr),
        .raddr(raddr),
        .WR_DATA(WR_DATA),
        .RD_DATA(RD_DATA)
    );

    DF_SYNC #(
        .DATA_WIDTH(DATA_WIDTH)
    ) sync_r2w (
        .CLK(W_CLK),
        .RST(W_RST),
        .IN(rptr),
        .OUT(wq2_rptr)
    );

    DF_SYNC #(
        .DATA_WIDTH(DATA_WIDTH)
    ) sync_w2r (
        .CLK(R_CLK),
        .RST(R_RST),
        .IN(wptr),
        .OUT(rq2_wptr)
    ); 

    FIFO_WR #(
        .DATA_WIDTH(DATA_WIDTH)
    ) FIFO_WR_UUT (
      .W_CLK(W_CLK),
      .W_RST(W_RST),
      .W_INC(W_INC),
      .wq2_rptr(wq2_rptr),
      .FULL(FULL),
      .waddr(waddr),
      .wptr(wptr)
    );

    FIFO_RD #(
        .DATA_WIDTH(DATA_WIDTH)
    ) FIFO_RD_UUT (
      .R_CLK(R_CLK),
      .R_RST(R_RST),
      .R_INC(R_INC),
      .rq2_wptr(rq2_wptr),
      .EMPTY(EMPTY),
      .raddr(raddr),
      .rptr(rptr)
    );
endmodule