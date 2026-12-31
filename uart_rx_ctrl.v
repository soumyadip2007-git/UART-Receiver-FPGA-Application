
module UART_rx_ctrl #(
    parameter integer CLOCK_FREQ = 100_000_000,
    parameter integer BAUD       = 9600
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       rx,
    output reg  [7:0] data,
    output wire       parity,
    output reg        ready,
    output reg        error
);

    localparam integer BAUD_TIMER = CLOCK_FREQ / BAUD;
    localparam integer HALF_BIT   = BAUD_TIMER / 2;

    localparam [2:0] RDY     = 3'b000,
                     START   = 3'b001,
                     RECEIVE = 3'b010,
                     STOP    = 3'b011;

    reg [2:0] state;
    reg [31:0] timer;
    reg [2:0] bitIndex;
    reg [7:0] rxdata;

    // Synchronize the asynchronous UART input.
    reg rx_meta, rx_sync;

    always @(posedge clk) begin
        if (rst) begin
            rx_meta <= 1'b1;
            rx_sync <= 1'b1;
        end else begin
            rx_meta <= rx;
            rx_sync <= rx_meta;
        end
    end

    // This design uses 8-N-1, so no parity bit is transmitted.
    assign parity = ^data;

    always @(posedge clk) begin
        if (rst) begin
            state    <= RDY;
            timer    <= 0;
            bitIndex <= 0;
            rxdata   <= 0;
            data     <= 0;
            ready    <= 0;
            error    <= 0;
        end else begin
            // Both outputs are pulses, not permanent flags.
            ready <= 1'b0;
            error <= 1'b0;

            case (state)

                RDY: begin
                    timer <= 0;

                    if (rx_sync == 1'b0) begin
                        state <= START;
                    end
                end

                START: begin
                    if (timer == HALF_BIT - 1) begin
                        timer <= 0;

                        // Confirm that the start bit is still LOW.
                        if (rx_sync == 1'b0) begin
                            bitIndex <= 0;
                            state <= RECEIVE;
                        end else begin
                            state <= RDY;
                        end
                    end else begin
                        timer <= timer + 1'b1;
                    end
                end

                RECEIVE: begin
                    if (timer == BAUD_TIMER - 1) begin
                        timer <= 0;
                        rxdata[bitIndex] <= rx_sync;

                        if (bitIndex == 3'd7) begin
                            state <= STOP;
                        end else begin
                            bitIndex <= bitIndex + 1'b1;
                        end
                    end else begin
                        timer <= timer + 1'b1;
                    end
                end

                STOP: begin
                    if (timer == BAUD_TIMER - 1) begin
                        timer <= 0;
                        state <= RDY;

                        if (rx_sync == 1'b1) begin
                            data <= rxdata;
                            ready <= 1'b1;
                        end else begin
                            error <= 1'b1;
                        end
                    end else begin
                        timer <= timer + 1'b1;
                    end
                end

                default: begin
                    state <= RDY;
                    timer <= 0;
                end

            endcase
        end
    end

endmodule
