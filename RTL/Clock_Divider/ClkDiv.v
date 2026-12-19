module ClkDiv #(parameter RATIO = 8)(
    input wire             i_ref_clk,
    input wire             i_rst_n,
    input wire             i_clk_en,
    input wire [RATIO-1:0] i_div_ratio,
    
    output wire            o_div_clk
);

reg [RATIO-1:0] counter;
reg div_clk;
wire ClK_DIV_EN;
wire [RATIO-1:0]high_count;
wire [RATIO-1:0]low_count;

    always @(posedge i_ref_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            div_clk <= 1'b0;
            counter <= 'd0;
        end else if(ClK_DIV_EN)begin
            if(i_div_ratio[0]) begin
                // odd division 
                counter <= 'd0;
                if (div_clk) begin
                    // high period
                    if(counter == high_count-1'b1)begin
                        div_clk <= ~div_clk;
                    end else begin
                        counter <= counter + 1'b1;
                    end
                end else begin
                    // low period
                    if(counter == low_count-1'b1)begin
                        div_clk <= ~div_clk;
                    end else begin
                        counter <= counter + 1'b1;
                    end
                end 
                
            end else begin
                // even division
                counter <= 'd0;
                if (counter == high_count-1'b1) begin
                    div_clk <= ~div_clk;
                end else begin
                    counter <= counter + 1'b1;
                end
            end 
        end
    end

assign ClK_DIV_EN = i_clk_en && ( i_div_ratio != 1'b0) && ( i_div_ratio != 1'b1);
assign o_div_clk = ClK_DIV_EN? div_clk : i_ref_clk;
assign high_count = i_div_ratio >> 1'b1;
assign low_count = i_div_ratio - high_count;
endmodule