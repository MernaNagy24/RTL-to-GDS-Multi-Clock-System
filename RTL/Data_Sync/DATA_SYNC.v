module DATA_SYNC #(parameter BUS_WIDTH = 8,
                   parameter NUM_STAGES = 8
)(
    input wire CLK,
    input wire RST,
    input wire [BUS_WIDTH-1:0] Unsync_bus,
    input wire bus_enable,

    output reg [BUS_WIDTH-1:0] sync_bus,
    output reg enable_pulse 
);
    
    wire Pulse_Gen_OUT;
    wire [BUS_WIDTH-1:0] MUX_OUT;
    wire Multi_FF_OUT;

    reg Pulse_Gen_REG;
    reg [NUM_STAGES-1:0] Multi_FFS;

    
    // multi flip flop
    always @(posedge CLK or negedge RST) begin
        if (!RST) begin
            Multi_FFS <= 'd0;
        end else begin
            Multi_FFS <= {Multi_FFS[NUM_STAGES-2:0], bus_enable};
        end
    end
    assign Multi_FF_OUT = Multi_FFS[NUM_STAGES-1];

    // pulse gen
    always @(posedge CLK or negedge RST) begin
       if (!RST) begin
        Pulse_Gen_REG <= 1'b0;
        enable_pulse <= 1'b0;
       end else begin
        Pulse_Gen_REG <= Multi_FF_OUT;
        enable_pulse <= Pulse_Gen_OUT;
       end
    end

    // sync_out
    always @(posedge CLK or negedge RST) begin
        if (!RST) begin
            sync_bus <= 'd0;
        end else begin
            sync_bus <= MUX_OUT;
        end
    end

    assign Pulse_Gen_OUT = (~Pulse_Gen_REG) & Multi_FF_OUT;
    assign MUX_OUT = (Pulse_Gen_OUT)? Unsync_bus : sync_bus;
endmodule