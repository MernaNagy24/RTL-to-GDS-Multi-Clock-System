module RST_SYNC #(
    parameter NUM_STAGES = 5
)(
    input wire CLK,
    input wire RST,
    
    output wire SYNC_RST
);
    reg [NUM_STAGES-1:0] SYNC_REG;
    integer i;

    always @(posedge CLK or negedge RST) begin
        if (!RST) begin
            SYNC_REG <= 'b0;
        end else begin
            SYNC_REG[0] <= 1'b1;
            for (i = 1; i < NUM_STAGES; i = i + 1'b1) begin
                SYNC_REG[i] <= SYNC_REG[i-1];
            end
        end
    end

    assign SYNC_RST = SYNC_REG[NUM_STAGES-1];
endmodule