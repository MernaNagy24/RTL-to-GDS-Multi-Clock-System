module Stop_Check(
    input wire CLK,
    input wire RST,

    input wire stp_chk_en,
    input wire sampled_bit,
    input wire clr_flag,
    
    output reg stp_err
);

    always @(posedge CLK or negedge RST) begin
        if (!RST) begin
            stp_err <= 1'b0;
        end else if (stp_chk_en) begin
            stp_err <= ~sampled_bit; 
        end
        else if(clr_flag) begin
            stp_err <= 1'b0; // make stop error active for 1 rx clk cycle 
        end
    end
endmodule