module edge_bit_counter #(parameter Data_Width = 8) (
    input wire       CLK,
    input wire       RST,

    input wire       enable,
    input wire       PAR_EN,
    input wire [5:0] Prescale,
    
    output reg [5:0] edge_cnt,
    output reg [$clog2(Data_Width):0] bit_cnt
);
    // edge_cnt
    always @(posedge CLK or negedge RST) begin
        if (!RST) begin
            edge_cnt <= 6'b0;
        end else if(enable) begin
                if (edge_cnt < (Prescale - 6'b1)) begin
                    edge_cnt <= edge_cnt + 1'b1;
                end else begin
                    edge_cnt <= 6'b0;
                end
        end
    end

    // bit_cnt   
    always @(posedge CLK or negedge RST) begin
        if (!RST) begin
            bit_cnt <= 'b0;
        end else if(enable && (edge_cnt == (Prescale - 6'b1))) begin
            if (PAR_EN && (bit_cnt == Data_Width + 2)) begin
                bit_cnt <= 'b0;
            end else if (!PAR_EN && (bit_cnt == Data_Width + 1)) begin
                bit_cnt <= 'b0;
            end else begin
                bit_cnt <= bit_cnt + 1'b1;
            end
        end 
    end
endmodule