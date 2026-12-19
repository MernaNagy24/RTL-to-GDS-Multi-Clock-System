module strt_Check(
    input wire      CLK,
    input wire      RST,

    input wire strt_chk_en,
    input wire sampled_bit,
    input wire clr_flag,

    output reg strt_glitch
);
    always @(posedge CLK or negedge RST) begin
        if (!RST) begin
            strt_glitch <= 1'b0;
        end else if(strt_chk_en)begin
            strt_glitch <= sampled_bit;
        end 
        else if (clr_flag)begin
            strt_glitch <= 1'b0;
        end
    end
endmodule