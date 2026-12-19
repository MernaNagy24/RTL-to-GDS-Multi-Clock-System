`timescale 1ns/1ps
module System_Top_tb #(parameter DATA_WIDTH = 8)();
    parameter ADDR_WIDTH = 4;
    parameter ALU_OUT_WIDTH = 16;
    parameter REF_CLOCK_PERIOD = 20;
    parameter UART_CLOCK_PERIOD = 271.267;

    reg RST_tb;
    reg REF_CLK_tb;
    reg UART_CLK_tb;
    reg UART_RX_IN_tb;

    wire UART_TX_OUT_tb;
    wire parity_error_tb;
    wire framing_error_tb;

    integer i;
    reg [DATA_WIDTH-1:0] rx_byte;

// Clock Generator
always begin
    #(REF_CLOCK_PERIOD/2) REF_CLK_tb = ~REF_CLK_tb;
end

always begin
    #(UART_CLOCK_PERIOD/2) UART_CLK_tb = ~UART_CLK_tb;
end

initial begin
    $dumpfile("SYS_TOP.vcd");
    $dumpvars;

    Initialize();
    Reset_n();

    $display("\n _______________________________________________________________" );
    $display("------------ Test 1: System Configuration ------------");
    $display("Configure REG2 with Parity Enable and Prescale = 32");
    send_byte(8'hAA);
    send_byte(8'h02);
    send_byte(8'h81);

    $display("Configure REG3 with Clock Division Ratio = 32");
    send_byte(8'hAA);
    send_byte(8'h03);
    send_byte(8'h20);
    $display("Test 1 completed at time %0t", $time);
    $display("_______________________________________________________________" );

    $display("\n _______________________________________________________________" );
    $display("------------ Test 2: Register File Write ------------");
    $display("Write 0x3C to Register File address 0x06");
    send_byte(8'hAA);
    send_byte(8'h06);
    send_byte(8'h3C);
    $display("Test 2 completed at time %0t", $time);
    $display("_______________________________________________________________" );

    $display("\n _______________________________________________________________" );
    $display("------------ Test 3: Register File Read ------------");
    $display("Read Register File address 0x06");
    send_byte(8'hBB);
    send_byte(8'h06);
    check_uart_tx(8'h3C);
    $display("Test 3 completed at time %0t", $time);
    $display("_______________________________________________________________" );

    $display("\n _______________________________________________________________" );
    $display("------------ Test 4: Register File Boundary Write ------------");
    $display("Write 0xD7 to Register File address 0x0F");
    send_byte(8'hAA);
    send_byte(8'h0F);
    send_byte(8'hD7);
    $display("Test 4 completed at time %0t", $time);
    $display("_______________________________________________________________" );

    $display("\n _______________________________________________________________" );
    $display("------------ Test 5: Register File Boundary Read ------------");
    $display("Read Register File address 0x0F, expect 0xD7");
    send_byte(8'hBB);
    send_byte(8'h0F);
    check_uart_tx(8'hD7);
    $display("Test 5 completed at time %0t", $time);
    $display("_______________________________________________________________" );

    $display("\n _______________________________________________________________" );
    $display("------------ Test 6: ALU Subtraction ------------");
    $display("Calculate 0x3C - 0x17 = 0x0025");
    send_byte(8'hCC);
    send_byte(8'h3C);
    send_byte(8'h17);
    send_byte(8'h01);
    check_uart_tx(8'h25);
    $display("Test 6 completed at time %0t", $time);
    $display("_______________________________________________________________" );

    $display("\n _______________________________________________________________" );
    $display("------------ Test 7: ALU Addition with Carry ------------");
    $display("Calculate 0xD8 + 0x4F = 0x0127");
    send_byte(8'hCC);
    send_byte(8'hD8);
    send_byte(8'h4F);
    send_byte(8'h00);
    check_uart_tx(8'h27);
    check_uart_tx(8'h01);
    $display("Test 7 completed at time %0t", $time);
    $display("_______________________________________________________________" );

    $display("\n _______________________________________________________________" );
    $display("------------ Test 8: ALU Multiplication ------------");
    $display("Calculate 0x0C * 0x09 = 0x006C");
    send_byte(8'hCC);
    send_byte(8'h0C);
    send_byte(8'h09);
    send_byte(8'h02);
    check_uart_tx(8'h6C);
    check_uart_tx(8'h00);
    $display("Test 8 completed at time %0t", $time);
    $display("_______________________________________________________________" );

    $display("\n _______________________________________________________________" );
    $display("------------ Test 9: ALU No-Operand Division ------------");
    $display("Calculate stored operands 0x0C / 0x09 = 0x0001");
    send_byte(8'hDD);
    send_byte(8'h02);
    check_uart_tx(8'h01); 
    check_uart_tx(8'h00); 
    $display("Test 9 completed at time %0t", $time);
    $display("_______________________________________________________________" );

    $display("\n _______________________________________________________________" );
    $display("------------ Test 10: ALU Shift Right Operation ------------");
    $display("Calculate 0x96 >> 1 = 0x4B");
    send_byte(8'hCC);
    send_byte(8'h96);
    send_byte(8'h00);
    send_byte(8'h0C);
    check_uart_tx(8'h4B);
    $display("Test 10 completed at time %0t", $time);
    $display("_______________________________________________________________" );

    $display("\n _______________________________________________________________" );
    $display("------------ Test 11: XOR Operation after Configuration Restore ------------");
    $display("Calculate 0x3C XOR 0xA5 = 0x99");
    send_byte(8'hCC);
    send_byte(8'h3C);
    send_byte(8'hA5);
    send_byte(8'h08);
    check_uart_tx(8'h99);
    $display("Test 11 completed at time %0t", $time);
    $display("_______________________________________________________________" );

    repeat(10) @(posedge UART_CLK_tb);
    $stop;
end

// ============ TASKS ============

task Initialize();
    begin
        $display("\n _______________________________________________________________" );
        $display("Initialize task is started at time %0t", $time);
        REF_CLK_tb = 1'b0;
        UART_CLK_tb = 1'b0;
        UART_RX_IN_tb = 1'b1;
        RST_tb = 1'b1;
        $display("Initialize task is completed at time %0t", $time);
        $display("_______________________________________________________________" );
    end
endtask

task Reset_n();
    begin
        $display("\n _______________________________________________________________" );
        $display("Reset_n task is started at time %0t", $time);
        RST_tb = 1'b1;
        #(REF_CLOCK_PERIOD);
        RST_tb = 1'b0;
        #(REF_CLOCK_PERIOD);
        RST_tb = 1'b1;
        $display("Reset_n task is completed at time %0t", $time);
        $display("_______________________________________________________________" );
    end
endtask

task send_byte(input [DATA_WIDTH-1:0] DATA);
    begin
        @(posedge DUT.UART_UUT.RX_CLK);
        UART_RX_IN_tb = 1'b0;
        #(UART_CLOCK_PERIOD*32);
        for(i=0 ; i<DATA_WIDTH ; i=i+1) begin
            UART_RX_IN_tb = DATA[i];
            #(UART_CLOCK_PERIOD*32);
        end
        if (DUT.REG_FILE_UUT.REG2[0] == 1'b1) begin
            if (DUT.REG_FILE_UUT.REG2[1] == 1'b0) begin
                UART_RX_IN_tb = ^DATA;
            end else begin
                UART_RX_IN_tb = ~^DATA;
            end
            #(UART_CLOCK_PERIOD*32);
        end
        UART_RX_IN_tb = 1'b1;
        #(UART_CLOCK_PERIOD*32);
    end
endtask

task check_uart_tx(input [DATA_WIDTH-1:0] expected);
    begin
        @(posedge DUT.UART_UUT.TX_OUT_V);
        #(UART_CLOCK_PERIOD*32*1.5);
        rx_byte = 'b0;
        for(i=0 ; i<DATA_WIDTH ; i=i+1) begin
            rx_byte[i] = UART_TX_OUT_tb;
            #(UART_CLOCK_PERIOD*32);
        end
        if (rx_byte != expected) begin
            $display("Mismatch: Expected %0h Got %0h at time %0t",
                     expected, rx_byte, $time);
        end else begin
            $display("Match: %0h at time %0t", rx_byte, $time);
        end
    end
endtask

// DUT Instantation
System_Top #(
    .DATA_WIDTH(DATA_WIDTH),
    .ADDR_WIDTH(ADDR_WIDTH),
    .ALU_OUT_WIDTH(ALU_OUT_WIDTH)
) DUT (
    .RST(RST_tb),
    .REF_CLK(REF_CLK_tb),
    .UART_CLK(UART_CLK_tb),
    .RX_IN(UART_RX_IN_tb),
    .TX_OUT(UART_TX_OUT_tb),
    .Parity_Error(parity_error_tb),
    .Stop_Error(framing_error_tb)
);

endmodule