module Mux_4x1 (
    input wire ser_data,
    input wire par_bit,
    input wire [1:0] Sel,
    
    output reg mux_out
    );

    always @(*) begin
        case (Sel)
        2'b00: mux_out = 1'b0;
        2'b01: mux_out = 1'b1;
        2'b10: mux_out = ser_data;
        2'b11: mux_out = par_bit;
        default: mux_out = 'bx;
      endcase
    end  
  
endmodule