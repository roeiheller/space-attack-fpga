// ScoreDisplayBitMap
// Displays "SCORE" (x: 0..127, 128x32 MIF) and 4 decimal digits (x: 128..255, 32x32 each)

module ScoreDisplayBitMap (
    input  logic        clk,
    input  logic        resetN,
    input  logic [10:0] offsetX,          // 0..255
    input  logic [10:0] offsetY,          // 0..31
    input  logic        InsideRectangle,  // pixel is within the 256x32 rectangle

    // 4 BCD digits from your score counter (each 0..9)
    input  logic [3:0]  thousands,
    input  logic [3:0]  hundreds,
    input  logic [3:0]  tens,
    input  logic [3:0]  ones,

    output logic        drawingRequest,
    output logic [7:0]  RGBout,
	 output logic bonus_1000,
	 output logic bonus_3000,
	 output logic bonus_6000,
	 output logic bonus_7000
	 
	 
);

    localparam logic [7:0] TRANSPARENT_ENCODING = 8'hFF;
	 logic [3:0] thousands_d; // use for bonus

    logic [4:0]  offsetX_LSB;   // 0..31 within a single digit tile
    logic [4:0]  offsetY_LSB;   // 0..31 row
    logic [2:0]  offsetX_MSB;   // 0..3: "SCORE", 4..7: digits

    logic [11:0] text_address;  // 12-bit address for 128x32 SCORE text
    logic [13:0] digit_address; // 14-bit address for 10x32x32 digits ROM
    logic [3:0]  current_digit;

    logic [7:0]  color_text;
    logic [7:0]  color_digit;
    logic        InsideRectangle_d;

    assign offsetX_LSB = offsetX[4:0];
    assign offsetY_LSB = offsetY[4:0];
    assign offsetX_MSB = offsetX[7:5];

    // Pick which digit corresponds to the current 32px column
    always_comb begin
        case (offsetX_MSB)
            3'd4:    current_digit = thousands;
            3'd5:    current_digit = hundreds;
            3'd6:    current_digit = tens;
            3'd7:    current_digit = ones;
            default: current_digit = 4'd0;
        endcase
    end
	 // given hert for score : 1000 , 2000 , 4000 , 6000
	 assign bonus_1000 = ((thousands == 4'd1) && (thousands_d == 4'd0) ||  (thousands == 4'd2) && (thousands_d == 4'd1) ||
	 (thousands == 4'd4) && (thousands_d == 4'd3)||(thousands == 4'd5) && (thousands_d == 4'd4)) ;
	 
    assign bonus_3000 = (thousands == 4'd3) && (thousands_d == 4'd2);
	 assign bonus_6000 = (thousands == 4'd6) && (thousands_d == 4'd5);
	 assign bonus_7000 = (thousands == 4'd7) && (thousands_d == 4'd6);
    // Address for SCORE text (128x32)
    assign text_address  = (offsetY[4:0] * 12'd128) + offsetX[6:0];

    // Address for digits ROM: (digit * 1024) + (y * 32) + x
    assign digit_address = (current_digit * 14'd1024) + (offsetY_LSB * 14'd32) + offsetX_LSB;

    // --- ROM for "SCORE" (128x32 = 4096 pixels) ---
    lpm_rom #(
        .LPM_WIDTH(8),
        .LPM_WIDTHAD(12),
        .LPM_NUMWORDS(4096),
        .LPM_FILE("RTL/score_text.mif"),
        .LPM_TYPE("LPM_ROM"),
        .LPM_ADDRESS_CONTROL("REGISTERED"),
        .LPM_OUTDATA("UNREGISTERED"),
        .AUTO_CARRY_CHAINS("ON"),
        .AUTO_CASCADE_BUFFERS("ON"),
        .INTENDED_DEVICE_FAMILY("Cyclone V")
    ) rom_score_text (
        .address(text_address),
        .inclock(clk),
        .q(color_text)
    );

    // --- ROM for digits 0..9 (10 tiles of 32x32 = 10240 pixels) ---
    lpm_rom #(
        .LPM_WIDTH(8),
        .LPM_WIDTHAD(14),
        .LPM_NUMWORDS(10240),
        .LPM_FILE("RTL/score_digits.mif"),
        .LPM_TYPE("LPM_ROM"),
        .LPM_ADDRESS_CONTROL("REGISTERED"),
        .LPM_OUTDATA("UNREGISTERED"),
        .AUTO_CARRY_CHAINS("ON"),
        .AUTO_CASCADE_BUFFERS("ON"),
        .INTENDED_DEVICE_FAMILY("Cyclone V")
    ) rom_digits (
        .address(digit_address),
        .inclock(clk),
        .q(color_digit)
    );

    // Pipeline alignment with 1-cycle ROM latency
    always_ff @(posedge clk or negedge resetN) begin
        if (!resetN) begin
            RGBout            <= TRANSPARENT_ENCODING;
            InsideRectangle_d <= 1'b0;
				thousands_d <= 4'd0;
        end
        else begin
		      thousands_d <= thousands;
            InsideRectangle_d <= InsideRectangle;
            RGBout            <= TRANSPARENT_ENCODING;

            if (InsideRectangle_d) begin
                if (offsetX_MSB < 3'd4)
                    RGBout <= color_text;  // x: 0..127 -> "SCORE"
                else
                    RGBout <= color_digit; // x: 128..255 -> 4 digits
            end
        end
    end

    assign drawingRequest = (RGBout != TRANSPARENT_ENCODING) ? 1'b1 : 1'b0;

endmodule