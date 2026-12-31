
module sevenseg_ascii #(
    parameter integer CLOCK_FREQ = 100_000_000
)(
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] value,
    output reg  [6:0] seg,
    output reg  [3:0] an,
    output wire       dp
);

    // Convert the ASCII byte's numeric value into decimal digits
    wire [3:0] ones;
    wire [3:0] tens;
    wire [3:0] hundreds;
    wire [3:0] thousands;

    assign ones      = value % 10;
    assign tens      = (value / 10) % 10;
    assign hundreds  = (value / 100) % 10;
    assign thousands = value / 1000;

    // Refresh each digit every 1 ms
    localparam integer SCAN_COUNT = CLOCK_FREQ / 1000;

    reg [31:0] timer;
    reg [1:0] digit;

    reg [3:0] current_digit;

    // Decimal point off (active-low output)
    assign dp = 1'b1;

    // Select one digit at a time
    always @(posedge clk) begin
        if (rst) begin
            timer <= 0;
            digit <= 0;
        end
        else if (timer == SCAN_COUNT - 1) begin
            timer <= 0;
            digit <= digit + 1'b1;
        end
        else begin
            timer <= timer + 1'b1;
        end
    end

    // Choose the digit to display
    always @(*) begin
        case (digit)
            2'd0: begin
                an = 4'b1110;
                current_digit = ones;
            end
            2'd1: begin
                an = 4'b1101;
                current_digit = tens;
            end
            2'd2: begin
                an = 4'b1011;
                current_digit = hundreds;
            end
            2'd3: begin
                an = 4'b0111;
                current_digit = thousands;
            end
            default: begin
                an = 4'b1111;
                current_digit = 4'd0;
            end
        endcase
    end

    // Decode decimal digit into active-low segments.
    // seg[0]=a, seg[1]=b, ..., seg[6]=g.
    always @(*) begin
        case (current_digit)
            4'd0: seg = 7'b1000000;
            4'd1: seg = 7'b1111001;
            4'd2: seg = 7'b0100100;
            4'd3: seg = 7'b0110000;
            4'd4: seg = 7'b0011001;
            4'd5: seg = 7'b0010010;
            4'd6: seg = 7'b0000010;
            4'd7: seg = 7'b1111000;
            4'd8: seg = 7'b0000000;
            4'd9: seg = 7'b0010000;
            default: seg = 7'b1111111;
        endcase
    end

endmodule
