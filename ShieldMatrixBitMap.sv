// Matrix of 2 rows x 32 columns, each tile is a 16x8 brick.
// Tile value: 2 = whole, 1 = broken, 0 = empty
module ShieldMatrixBitMap
(
	input  logic clk,
	input  logic resetN,
	input  logic startOfFrame,
	input  logic game_active,
	input  logic [10:0] offsetX,     // from square_object, 0..511
	input  logic [10:0] offsetY,     // from square_object, 0..15
	input  logic InsideRectangle,
	input  logic collision_shield_shot,
	input  logic restore_shields , // pulse from shield gift to reset all shields back to full (whole) state

	output logic drawingRequest,
	output logic [7:0] RGBout
);

localparam logic [7:0] TRANSPARENT_ENCODING = 8'hFF;

logic hit_done_this_frame;

logic       offsetY_MSB;   // row 0..1
logic [4:0] offsetX_MSB;   // column 0..31
logic [3:0] offsetX_LSB;   // inside the brick 0..15
logic [2:0] offsetY_LSB;   // inside the brick 0..7

assign offsetY_MSB = offsetY[3];
assign offsetX_MSB = offsetX[8:4];
assign offsetX_LSB = offsetX[3:0];
assign offsetY_LSB = offsetY[2:0];

logic [0:1][0:31][3:0] MazeBitMapMask;

// three shields of 6 bricks, 7 empty columns between them
logic [0:1][0:31][3:0] MazeDefaultBitMapMask =
{{128'h222222_0000000_222222_0000000_222222},
 {128'h222222_0000000_222222_0000000_222222}};

//---------------------------- brick pictures ----------------------------
logic [6:0] address;
logic [7:0] whole_color, damaged_color;
logic       inside_d;        // delayed one clock, like the ROM
logic [3:0] state_d;

assign address = {offsetY_LSB, offsetX_LSB};

lpm_rom #(
	.LPM_WIDTH(8),
	.LPM_WIDTHAD(7),
	.LPM_NUMWORDS(128),
	.LPM_FILE("RTL/shield_brick.mif"),
	.LPM_TYPE("LPM_ROM"),
	.LPM_ADDRESS_CONTROL("REGISTERED"),
	.LPM_OUTDATA("UNREGISTERED"),
	.INTENDED_DEVICE_FAMILY("Cyclone V")
) rom_whole (
	.address(address),
	.inclock(clk),
	.q(whole_color)
);

lpm_rom #(
	.LPM_WIDTH(8),
	.LPM_WIDTHAD(7),
	.LPM_NUMWORDS(128),
	.LPM_FILE("RTL/shield_brick_damaged.mif"),
	.LPM_TYPE("LPM_ROM"),
	.LPM_ADDRESS_CONTROL("REGISTERED"),
	.LPM_OUTDATA("UNREGISTERED"),
	.INTENDED_DEVICE_FAMILY("Cyclone V")
) rom_damaged (
	.address(address),
	.inclock(clk),
	.q(damaged_color)
);

//------------------------------- damage ---------------------------------
always_ff @(posedge clk or negedge resetN)
begin
	if (!resetN) begin
		MazeBitMapMask      <= MazeDefaultBitMapMask;
		hit_done_this_frame <= 1'b0;
		inside_d            <= 1'b0;
		state_d             <= 4'h0;
	end
	else begin
		inside_d <= InsideRectangle;
		state_d  <= MazeBitMapMask[offsetY_MSB][offsetX_MSB];

		if (startOfFrame)
			hit_done_this_frame <= 1'b0;

		if (!game_active || restore_shields )
			MazeBitMapMask <= MazeDefaultBitMapMask;
		else if (collision_shield_shot && !hit_done_this_frame) begin
			if (MazeBitMapMask[offsetY_MSB][offsetX_MSB] > 4'h0)
				MazeBitMapMask[offsetY_MSB][offsetX_MSB] <= MazeBitMapMask[offsetY_MSB][offsetX_MSB] - 4'h1;
			hit_done_this_frame <= 1'b1;
		end
	end
end

//------------------------------- drawing --------------------------------
// gaps between bricks are transparent (FF) inside the MIF files
always_comb
begin
	RGBout = TRANSPARENT_ENCODING;
	if (inside_d) begin
		case (state_d)
			4'h2:    RGBout = whole_color;
			4'h1:    RGBout = damaged_color;
			default: RGBout = TRANSPARENT_ENCODING;
		endcase
	end
end

assign drawingRequest = (RGBout != TRANSPARENT_ENCODING);

endmodule
