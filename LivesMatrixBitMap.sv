// LivesMatrixBitMap File
// A single-row bitmap displaying "LIVES" (x: 0..127, single 128x32 MIF) and 4 hearts (tiles 4..7, x: 128..255)

module LivesMatrixBitMap (

    input  logic        clk,
    input  logic        resetN,
    input  logic [10:0] offsetX,               // offset from top left position (0..255)
    input  logic [10:0] offsetY,               // offset from top left position (0..31)
    input  logic        InsideRectangle,       // pixel is within the 256x32 rectangle
    input  logic        collision_player_shot, // player hit signal
    input  logic        startOfFrame,
	 input  logic        giftlives,

    output logic        drawingRequest,        // output that the pixel should be displayed
    output logic [7:0]  RGBout,                // rgb value from the bitmap
    output logic        no_lives               // goes high when all 4 hearts are gone
);

logic hit_done_this_frame;
logic gift_done_this_frame;
logic [2:0] lives_count; // 4, 3, 2, 1, 0

localparam logic [7:0] TRANSPARENT_ENCODING = 8'hFF; // transparent pixel

localparam logic [9:0] TILE_NUMBER_OF_X_BITS = 5; // 2^5 = 32 pixels per heart tile
localparam logic [9:0] TILE_NUMBER_OF_Y_BITS = 5; // 2^5 = 32 pixels per tile

localparam int MAZE_NUMBER_OF__X_BITS = 3; // 2^3 = 8 tiles in a row (0..3 text, 4..7 hearts)

//-----
localparam logic [9:0]  TILE_WIDTH_X  = 10'b1 << TILE_NUMBER_OF_X_BITS; // 32
localparam logic [10:0] MAZE_WIDTH_X  = 11'b1 << MAZE_NUMBER_OF__X_BITS; // 8

// For single LIVES MIF (128x32)
localparam int TEXT_NUMBER_OF_X_BITS = 7; // 2^7 = 128 pixels wide
localparam logic [11:0] TEXT_WIDTH_X = 12'd1 << TEXT_NUMBER_OF_X_BITS; // 128

logic [9:0]  offsetX_LSB;
logic [9:0]  offsetY_LSB;
logic [2:0]  offsetX_MSB;    // 0..7
logic [9:0]  heart_address;  // 10-bit address for 32x32 heart
logic [11:0] text_address;   // 12-bit address for 128x32 LIVES text

logic [7:0]  color_text;
logic [7:0]  color_heart;

assign offsetX_LSB   = offsetX[(TILE_NUMBER_OF_X_BITS-1):0];
assign offsetY_LSB   = offsetY[(TILE_NUMBER_OF_Y_BITS-1):0];
assign offsetX_MSB   = offsetX[(TILE_NUMBER_OF_X_BITS + MAZE_NUMBER_OF__X_BITS - 1):TILE_NUMBER_OF_X_BITS];

assign heart_address = (offsetY_LSB * TILE_WIDTH_X) + offsetX_LSB;
assign text_address  = (offsetY[4:0] * TEXT_WIDTH_X) + offsetX[6:0];

// 1x8 row mask: 4 tiles of "LIVES" (1,1,1,1) + 4 hearts (5,5,5,5)
logic [0:(MAZE_WIDTH_X-1)][3:0] MazeBitMapMask;

localparam logic [0:(MAZE_WIDTH_X-1)][3:0] MazeDefaultBitMapMask = {
    4'h1, 4'h1, 4'h1, 4'h1, // LIVES (single 128x32 MIF spans tiles 0..3)
    4'h5, 4'h5, 4'h5, 4'h5  // 4 hearts (tiles 4..7)
};

// --- Single ROM for "LIVES" (128x32 = 4096 pixels) ---
lpm_rom #(
    .LPM_WIDTH(8),
    .LPM_WIDTHAD(12),
    .LPM_NUMWORDS(4096),
    .LPM_FILE("RTL/lives_text.mif"),
    .LPM_TYPE("LPM_ROM"),
    .LPM_ADDRESS_CONTROL("REGISTERED"),
    .LPM_OUTDATA("UNREGISTERED"),
    .AUTO_CARRY_CHAINS("ON"),
    .AUTO_CASCADE_BUFFERS("ON"),
    .INTENDED_DEVICE_FAMILY("Cyclone V")
) rom_lives (
    .address(text_address),
    .inclock(clk),
    .q(color_text)
);

// --- ROM for Heart (32x32 = 1024 pixels) ---
lpm_rom #(
    .LPM_WIDTH(8),
    .LPM_WIDTHAD(10),
    .LPM_NUMWORDS(1024),
    .LPM_FILE("RTL/heart1.mif"),
    .LPM_TYPE("LPM_ROM"),
    .LPM_ADDRESS_CONTROL("REGISTERED"),
    .LPM_OUTDATA("UNREGISTERED"),
    .AUTO_CARRY_CHAINS("ON"),
    .AUTO_CASCADE_BUFFERS("ON"),
    .INTENDED_DEVICE_FAMILY("Cyclone V")
) rom_heart (
    .address(heart_address),
    .inclock(clk),
    .q(color_heart)
);

//==----------------------------------------------------------------------------------------------------------------=
always_ff @(posedge clk or negedge resetN) begin
    if (!resetN) begin
        RGBout              <= 8'hFF;
        MazeBitMapMask      <= MazeDefaultBitMapMask;
        hit_done_this_frame <= 1'b0;
		  gift_done_this_frame <= 1'b0;
        lives_count         <= 3'd4;
    end
    else begin
        RGBout <= TRANSPARENT_ENCODING; // default

        if (startOfFrame) begin
            hit_done_this_frame  <= 1'b0;
            gift_done_this_frame <= 1'b0;
        end

        // Decrease life once per hit/frame
        if (collision_player_shot && !hit_done_this_frame) begin
            if (lives_count > 3'd0) begin
                lives_count <= lives_count - 3'd1;
                // Zero out the rightmost active heart (tiles 4 -> 5 -> 6 -> 7)
                case (lives_count)
                    3'd4: MazeBitMapMask[4] <= 4'h0;
                    3'd3: MazeBitMapMask[5] <= 4'h0;
                    3'd2: MazeBitMapMask[6] <= 4'h0;
                    3'd1: MazeBitMapMask[7] <= 4'h0;
                endcase
            end
            hit_done_this_frame <= 1'b1;
        end
			  else if (giftlives && !gift_done_this_frame) begin
					if (lives_count < 3'd4) begin
						 lives_count <= lives_count + 3'd1;
						 case (lives_count)
							  3'd3: MazeBitMapMask[4] <= 4'h5;
							  3'd2: MazeBitMapMask[5] <= 4'h5;
							  3'd1: MazeBitMapMask[6] <= 4'h5;
							  3'd0: MazeBitMapMask[7] <= 4'h5;
						 endcase
					end
					gift_done_this_frame <= 1'b1;
			  end

        if (InsideRectangle == 1'b1) begin
            case (MazeBitMapMask[offsetX_MSB])
                4'h0 : RGBout <= TRANSPARENT_ENCODING;
                4'h1 : RGBout <= color_text;  // single LIVES MIF
                4'h5 : RGBout <= color_heart; // heart
                default: RGBout <= TRANSPARENT_ENCODING;
            endcase
        end
    end
end

//==----------------------------------------------------------------------------------------------------------------=
assign drawingRequest = (RGBout != TRANSPARENT_ENCODING) ? 1'b1 : 1'b0;
assign no_lives       = (lives_count == 3'd0) ? 1'b1 : 1'b0;

endmodule