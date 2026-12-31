`timescale 1ns/1ps

module tb_uart_rx_top;

    reg clk = 0;
    reg RsRx = 1;
    reg btnC = 1;

    wire [15:0] led;
    wire [6:0] seg;
    wire [3:0] an;
    wire dp;

    UART_rx_top DUT (
        .clk(clk),
        .RsRx(RsRx),
        .btnC(btnC),
        .led(led),
        .seg(seg),
        .an(an),
        .dp(dp)
    );

    always #5 clk = ~clk;

    initial begin
        // Reset
        #100;
        btnC = 0;
        #100;

        // Send ASCII 'A' (8'h41) wrong (Actually it is 8'hC1)
        RsRx = 0; #104170;  // Start bit
        RsRx = 1; #104170;  // Bit 0
        RsRx = 0; #104170;  // Bit 1
        RsRx = 0; #104170;  // Bit 2
        RsRx = 0; #104170;  // Bit 3
        RsRx = 0; #104170;  // Bit 4
        RsRx = 0; #104170;  // Bit 5
        RsRx = 1; #104170;  // Bit 6
        RsRx = 1; #104170;  // Bit 7
        RsRx = 1; #104170;  // Stop bit

        #1000;

        $display("Received data = %d", led[7:0]);

        if (led[7:0] == 8'h41)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");

            #1000;

             // Send ASCII 'A' (8'h41)
        RsRx = 0; #104170;  // Start bit
        RsRx = 1; #104170;  // Bit 0
        RsRx = 0; #104170;  // Bit 1
        RsRx = 0; #104170;  // Bit 2
        RsRx = 0; #104170;  // Bit 3
        RsRx = 0; #104170;  // Bit 4
        RsRx = 0; #104170;  // Bit 5
        RsRx = 1; #104170;  // Bit 6
        RsRx = 0; #104170;  // Bit 7
        RsRx = 1; #104170;  // Stop bit

        #1000;

        $display("Received data = %d", led[7:0]);

        if (led[7:0] == 8'h41)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");


        $finish;
    end

endmodule