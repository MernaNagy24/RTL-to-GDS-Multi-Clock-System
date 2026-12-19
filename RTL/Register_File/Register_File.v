module Register_File #(parameter DATA_WIDTH = 8,
                                 ADDR_WIDTH = 4,
                                 DEPTH = 16)( 
    input wire                  CLK,
    input wire                  RST,
    input wire [DATA_WIDTH-1:0] WrData,
    input wire [ADDR_WIDTH-1:0] Address,
    input wire                  WrEn,
    input wire                  RdEn,

    output reg [DATA_WIDTH-1:0] RdData,
    output reg                  RdData_Valid,
    output wire [DATA_WIDTH-1:0] REG0,
    output wire [DATA_WIDTH-1:0] REG1,
    output wire [DATA_WIDTH-1:0] REG2,
    output wire [DATA_WIDTH-1:0] REG3    
);

reg [DATA_WIDTH-1:0] Reg_File [0:DEPTH-1];
integer i;

always @(posedge CLK or negedge RST) begin
    if (!RST) begin
        RdData <= 'b0;
        RdData_Valid <= 1'b0;
        for (i=0; i<DEPTH; i=i+1) begin
            if (i == 2) begin
                Reg_File[i] <= 'b1000_0001;
            end else if (i == 3) begin
                Reg_File[i] <= 'b0010_0000;
            end else begin
                Reg_File[i] <= 'b0;
            end
        end
    end else begin
        if(WrEn && !RdEn)begin
            Reg_File[Address] <= WrData;
        end else if (RdEn && !WrEn) begin
            RdData <= Reg_File[Address];
            RdData_Valid <= 1'b1;
        end else begin
            RdData_Valid <= 1'b0;
        end
    end
end

assign REG0 = Reg_File[0];
assign REG1 = Reg_File[1];
assign REG2 = Reg_File[2];
assign REG3 = Reg_File[3];

endmodule

