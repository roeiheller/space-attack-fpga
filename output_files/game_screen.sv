// Opening / win / game over screens. Images: RTL/opening.mif, win.mif, game_over.mif
module game_screen
(
	input  logic clk,
	input  logic resetN,
	input  logic startOfFrame,
	input  logic enter_key,
	input  logic alienDrawingRequest,
	input  logic collision_player_alien,
	input  logic collision_alien_shield,
	input  logic no_lives,
	input  logic signed [10:0] alienTopLeftY,
	input  logic signed [10:0] pixelX,
	input  logic signed [10:0] pixelY,

	output logic drawingRequest,
	output logic [7:0] RGBout,
   output logic game_active,
	output logic game_opening,
	output logic game_win,
	output logic game_over,
	output logic between_level1_2,
   output logic level2

);

parameter int LOSE_Y = 400;

//---------------------------- state machine ----------------------------
enum logic [2:0] 
                 {OPENING_ST, //show start screen
                  PLAY_ST,    //while playing
						BETWEEN1_2_ST,      // "Press Enter for Level 2"
						LEVEL_2,
						WIN_ST,     //if all allien hit
						LOSE_ST} SM_Game; //if the player fail

logic alien_flag;   // an alien was drawn in this frame
logic first_frame;  // the first frame of the game is partial, don't check it

always_ff @(posedge clk or negedge resetN)
begin
	if (!resetN) begin
		SM_Game     <= OPENING_ST;
		alien_flag  <= 1'b0;
		first_frame <= 1'b1;
	end
	else begin
		case (SM_Game)
//---------------------------------------------------------
			OPENING_ST:
				if (enter_key)
					SM_Game <= PLAY_ST;
//---------------------------------------------------------
			PLAY_ST: begin
				if (alienDrawingRequest)
					alien_flag <= 1'b1;

				if (collision_player_alien || collision_alien_shield ||
				    no_lives || (alienTopLeftY > LOSE_Y))
					SM_Game <= LOSE_ST;

				else if (startOfFrame) begin
					if (!alien_flag && !first_frame)
						SM_Game <=BETWEEN1_2_ST ;  // only this depends on the inner if
						
						
					alien_flag  <= 1'b0;   // happens on every startOfFrame
					first_frame <= 1'b0;   // happens on every startOfFrame
				end
			end
//---------------------------------------------------------
			BETWEEN1_2_ST:
    if (enter_key) begin
        SM_Game     <= LEVEL_2;
        alien_flag  <= 1'b0;
        first_frame <= 1'b1; 
    end
//---------------------------------------------------------
			LEVEL_2: begin
				if (alienDrawingRequest)
					alien_flag <= 1'b1;

				if (collision_player_alien || collision_alien_shield ||
				    no_lives || (alienTopLeftY > LOSE_Y))
					SM_Game <= LOSE_ST;

				else if (startOfFrame) begin
					if (!alien_flag && !first_frame)
						SM_Game <=WIN_ST ;  // only this depends on the inner if
						
						
					alien_flag  <= 1'b0;   // happens on every startOfFrame
					first_frame <= 1'b0;   // happens on every startOfFrame
				end
			end

			default: ;   // WIN_ST, LOSE_ST: only reset leaves

		endcase
	end
end

assign game_active = (SM_Game == PLAY_ST) || (SM_Game == LEVEL_2);
assign game_opening = (SM_Game == OPENING_ST);
assign game_win     = (SM_Game == WIN_ST);
assign game_over    = (SM_Game == LOSE_ST);
assign between_level1_2 = (SM_Game == BETWEEN1_2_ST);
assign level2    = (SM_Game == LEVEL_2);

//------------------------------- drawing -------------------------------
// image 256 x 128, magnified by 2 and centered on the screen
logic signed [10:0] dx, dy;
logic in_image, in_image_d;
logic [7:0] color, opening_color, between1_2_color, win_color, lose_color;


assign dx = pixelX - 11'sd64;
assign dy = pixelY - 11'sd112;
assign in_image = !game_active && dx >= 0 && dx < 512 && dy >= 0 && dy < 256;

lpm_rom #(
	.LPM_WIDTH(8),
	.LPM_WIDTHAD(15),
	.LPM_NUMWORDS(32768),
	.LPM_FILE("RTL/opening.mif"),
	.LPM_TYPE("LPM_ROM"),
	.LPM_ADDRESS_CONTROL("REGISTERED"),
	.LPM_OUTDATA("UNREGISTERED"),
	.INTENDED_DEVICE_FAMILY("Cyclone V")
) opening_rom (
	.address({dy[7:1], dx[8:1]}),
	.inclock(clk),
	.q(opening_color)
);

lpm_rom #(
	.LPM_WIDTH(8),
	.LPM_WIDTHAD(15),
	.LPM_NUMWORDS(32768),
	.LPM_FILE("RTL/between1_2.mif"),
	.LPM_TYPE("LPM_ROM"),
	.LPM_ADDRESS_CONTROL("REGISTERED"),
	.LPM_OUTDATA("UNREGISTERED"),
	.INTENDED_DEVICE_FAMILY("Cyclone V")
) between_rom (
	.address({dy[7:1], dx[8:1]}),
	.inclock(clk),
	.q(between1_2_color)
);
lpm_rom #(
	.LPM_WIDTH(8),
	.LPM_WIDTHAD(15),
	.LPM_NUMWORDS(32768),
	.LPM_FILE("RTL/win.mif"),
	.LPM_TYPE("LPM_ROM"),
	.LPM_ADDRESS_CONTROL("REGISTERED"),
	.LPM_OUTDATA("UNREGISTERED"),
	.INTENDED_DEVICE_FAMILY("Cyclone V")
) win_rom (
	.address({dy[7:1], dx[8:1]}),
	.inclock(clk),
	.q(win_color)
);

lpm_rom #(
	.LPM_WIDTH(8),
	.LPM_WIDTHAD(15),
	.LPM_NUMWORDS(32768),
	.LPM_FILE("RTL/game_over.mif"),
	.LPM_TYPE("LPM_ROM"),
	.LPM_ADDRESS_CONTROL("REGISTERED"),
	.LPM_OUTDATA("UNREGISTERED"),
	.INTENDED_DEVICE_FAMILY("Cyclone V")
) lose_rom (
	.address({dy[7:1], dx[8:1]}),
	.inclock(clk),
	.q(lose_color)
);

// choose the image according to the state
always_comb
begin
	case (SM_Game)
		OPENING_ST:    color = opening_color;
		BETWEEN1_2_ST: color = between1_2_color;
		WIN_ST:        color = win_color;
		LOSE_ST:       color = lose_color;
		default:       color = 8'hFF;           // PLAY : transparent
	endcase
end

always_ff @(posedge clk or negedge resetN)
begin
	if (!resetN)
		in_image_d <= 1'b0;
	else
		in_image_d <= in_image;      // wait one clock, like the ROM
end

assign RGBout         = color;
assign drawingRequest = in_image_d && (color != 8'hFF);

endmodule