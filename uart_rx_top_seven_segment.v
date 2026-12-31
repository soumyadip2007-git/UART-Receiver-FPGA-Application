
module UART_rx_top (
    input  wire clk,
    input  wire RsRx,
    input  wire btnC,

    output reg  [15:0] led,
    output wire [6:0]  seg,
    output wire [3:0]  an,
    output wire        dp
);

    wire [7:0] rx_data;
    wire parity;
    wire data_ready;
    wire rx_error;

    // Store the most recently received byte
    reg [7:0] display_value;

    UART_rx_ctrl #(
        .CLOCK_FREQ(100_000_000),
        .BAUD(9600)
    ) RX (
        .clk(clk),
        .rst(btnC),
        .rx(RsRx),
        .data(rx_data),
        .parity(parity),
        .ready(data_ready),
        .error(rx_error)
    );

    // Remember the last valid byte
    always @(posedge clk) begin
        if (btnC) begin
            display_value <= 8'd0;
            led <= 16'd0;
        end
        else begin
            if (data_ready) begin
                display_value <= rx_data;

                // LEDs 7:0 show the received byte
                led[7:0] <= rx_data;

                // Increment valid-byte counter
                led[14:9] <= led[14:9] + 1'b1;
            end

            if (rx_error)
                led[8] <= 1'b1;
        end
    end

    sevenseg_ascii #(
        .CLOCK_FREQ(100_000_000)
    ) DISPLAY (
        .clk(clk),
        .rst(btnC),
        .value(display_value),
        .seg(seg),
        .an(an),
        .dp(dp)
    );

endmodule
