module FIFO_MEM_CNTRL #(
    parameter DATA_WIDTH = 8,
    parameter FIFO_DEPTH = 8
) (
    input wire                          W_CLK,
    input wire                          W_RST,
    input wire                          W_INC,
    input wire                          FULL,
    input wire [$clog2(DATA_WIDTH)-1:0] waddr,
    input wire [$clog2(DATA_WIDTH)-1:0] raddr,
    input wire [DATA_WIDTH-1:0]         WR_DATA,
   
    output wire [DATA_WIDTH-1:0]        RD_DATA
);
    reg [DATA_WIDTH-1:0] mem [0:FIFO_DEPTH-1];
    integer i;

    always @(posedge W_CLK or negedge W_RST) begin
        if (!W_RST) begin
            for (i = 1'b0; i < FIFO_DEPTH ; i = i + 1'b1 ) begin
                mem[i] <= 'b0;
            end
        end else if(W_INC && !FULL) begin
                mem[waddr] <= WR_DATA;
        end
    end  

    assign RD_DATA = mem[raddr]; 
    
endmodule
