module PULSE_GEN( 
    input  wire CLK, 
    input  wire RST, 
    input  wire LVL_SIG, 

    output wire PULSE_SIG 
); 
 
reg lvl_sig_d, lvl_sig_d2; 
					 	  
always @(posedge CLK or negedge RST) begin 
    if(!RST) begin 
        lvl_sig_d  <= 1'b0; 
        lvl_sig_d2 <= 1'b0;	 
    end 
    else begin 
        lvl_sig_d  <= LVL_SIG;    
        lvl_sig_d2 <= lvl_sig_d; 
    end   
end 
  
assign PULSE_SIG = lvl_sig_d && !lvl_sig_d2; 
 
endmodule