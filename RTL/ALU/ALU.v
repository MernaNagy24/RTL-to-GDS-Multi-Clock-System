module ALU #(parameter OPERAND_WIDTH = 8,
                       OUT_WIDTH = OPERAND_WIDTH*2)(
    input wire                     CLK,
    input wire                     RST,
    input wire [OPERAND_WIDTH-1:0] A,
    input wire [OPERAND_WIDTH-1:0] B,
    input wire [3:0]               ALU_FUN,
    input wire                     Enable,
    
    output reg [OUT_WIDTH-1:0]     ALU_OUT,
    output reg                     OUT_VALID
);

reg [OUT_WIDTH-1:0] ALU_OUT_COMB;
reg                 OUT_VALID_COMB;

always @(posedge CLK or negedge RST) begin
    if (!RST) begin
        ALU_OUT <= 'b0;
        OUT_VALID <= 1'b0;
    end else begin
        ALU_OUT <= ALU_OUT_COMB;
        OUT_VALID <= OUT_VALID_COMB;
    end
end
    always @(*) begin
        ALU_OUT_COMB = 'b0;
        OUT_VALID_COMB = 1'b0;
        if (Enable) begin
            OUT_VALID_COMB = 1'b1;
            case (ALU_FUN)
                4'b0000:begin
                    ALU_OUT_COMB <= A + B;
                end 
                4'b0001:begin
                    ALU_OUT_COMB <= A - B; 
                end 
                4'b0010:begin
                    ALU_OUT_COMB <= A * B;
                end 
                4'b0011:begin
                    ALU_OUT_COMB <= (B != 16'b0)? (A / B) : 16'b0; 
                end 
                4'b0100:begin
                    ALU_OUT_COMB <= A & B; 
                end 
                4'b0101:begin
                    ALU_OUT_COMB <= A | B; 
                end 
                4'b0110:begin
                    ALU_OUT_COMB <= ~(A & B); 
                end 
                4'b0111:begin
                    ALU_OUT_COMB <= ~(A | B); 
                end
                4'b1000:begin
                    ALU_OUT_COMB <= A ^ B; 
                end
                4'b1001:begin
                    ALU_OUT_COMB <= A ~^ B; 
                end            
                4'b1010:begin
                    ALU_OUT_COMB <= (A == B)? 16'b01 : 16'b0; 
                end 
                4'b1011:begin
                    ALU_OUT_COMB <= (A > B)? 16'b10 : 16'b0; 
                end             
                4'b1100:begin
                    ALU_OUT_COMB <= (A < B)? 16'b11 : 16'b0; 
                end             
                4'b1101:begin
                    ALU_OUT_COMB <= A >> 1; 
                end 
                4'b1110:begin
                    ALU_OUT_COMB <= A << 1; 
                end 
                default:begin
                    ALU_OUT_COMB <= 16'b0;
                end 
            endcase
        end else begin
            OUT_VALID_COMB = 1'b0;
        end
    end
endmodule