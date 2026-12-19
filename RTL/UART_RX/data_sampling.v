module data_sampling(
    input wire      CLK,
    input wire      RST,

    input wire       RX_IN,
    input wire [5:0] Prescale,
    input wire       dat_samp_en,
    input wire [5:0] edge_cnt,

    output reg sampled_bit
);

    reg Sample1, Sample2, Sample3, sample_done;

    always @(posedge CLK or negedge RST) begin
        if (!RST) begin
            Sample1 <= 1'b0;
            Sample2 <= 1'b0;
            Sample3 <= 1'b0;
            sample_done <= 1'b0;
        end else if (dat_samp_en) begin
            case (edge_cnt)
                (Prescale >> 1'b1) - 2'd2 : begin
                    Sample1 <= RX_IN;
                end
                (Prescale >> 1'b1) - 1'b1: begin
                    Sample2 <= RX_IN;
                end
                (Prescale >> 1'b1) : begin
                    Sample3 <= RX_IN;
                    sample_done <= 1'b1;
                end
                default: begin
                    Sample1 <= 1'b0;
                    Sample2 <= 1'b0;
                    Sample3 <= 1'b0;                    
                end
            endcase

            if (sample_done) begin
                sampled_bit <= (Sample1 & Sample2)|(Sample1 & Sample3)|(Sample2 & Sample3);            
                sample_done <= 1'b0;
            end

        end
    end
endmodule