// Alien shot movement only (no drawing, no collision detection).
// Waits for the X of the random column, takes the lowest alien pixel seen there
// during one frame, and flies down from it until "collision" or the floor.
module alien_shot_move
(
	input  logic clk,
	input  logic resetN,
	input  logic startOfFrame,
	input  logic game_active,
	input  logic can_fire,                         // 1 for the first shot, previous shot's busy for the others
	input  logic [3:0] random_col,                 // random 0..10
	input  logic signed [10:0] alienTopLeftX,      // from Allien_movment
	input  logic alienDrawingRequest,              // from the alien matrix only
	input  logic signed [10:0] pixelX,
	input  logic signed [10:0] pixelY,
	input  logic collision,                        // this shot hit player / frame / shield

	output logic signed [10:0] topLeftX,
	output logic signed [10:0] topLeftY,
	output logic shot_active,
	output logic busy                              // scanning or flying
);

parameter int ALIEN_SIZE   = 32;
parameter int SHOT_WIDTH   = 4;
parameter int SHOT_SPEED   = 4;                    // pixels per frame
parameter int BOTTOM_LIMIT = 464;
parameter int WAIT_FRAMES  = 60;                  // fixed pause between shots (frames)

localparam int FIXED_POINT_MULTIPLIER = 64;

enum logic [1:0] {IDLE_ST,        // waiting for a random time
                  SCAN_ST,        // one frame: looking for the lowest alien in the column
                  FLY_ST          // flying down
                 } SM_Shot;

logic [3:0] col;
logic signed [10:0] target_x;
logic signed [10:0] lowest_y;
logic found;
logic [7:0] wait_frames;
int Xposition;
int Yposition;

assign col = random_col;

always_ff @(posedge clk or negedge resetN)
begin
	if (!resetN) begin
		SM_Shot     <= IDLE_ST;
		target_x    <= 11'sd0;
		lowest_y    <= 11'sd0;
		found       <= 1'b0;
		wait_frames <= 8'd0;
		Xposition   <= 0;
		Yposition   <= 0;
	end
	else if (!game_active)
		SM_Shot <= IDLE_ST;
	else begin
		case (SM_Shot)

			IDLE_ST:
				if (startOfFrame && can_fire) begin
					if (wait_frames != 0)
						wait_frames <= wait_frames - 8'd1;
					else begin
						// random column: matrix corner + column * alien size + half alien - half shot
						target_x <= alienTopLeftX + col * ALIEN_SIZE + (ALIEN_SIZE - SHOT_WIDTH) / 2;
						lowest_y <= 11'sd0;
						found    <= 1'b0;
						SM_Shot  <= SCAN_ST;
					end
				end

			SCAN_ST: begin
				// the right X and an alien pixel: keep the lowest one
				if (alienDrawingRequest && pixelX >= target_x && pixelX < target_x + SHOT_WIDTH &&
				    pixelY > lowest_y) begin
					lowest_y <= pixelY;
					found    <= 1'b1;
				end

				if (startOfFrame) begin
					if (found) begin
						Xposition <= target_x * FIXED_POINT_MULTIPLIER;
						Yposition <= (lowest_y + 1) * FIXED_POINT_MULTIPLIER;
						SM_Shot   <= FLY_ST;
					end
					else begin
						SM_Shot <= IDLE_ST;              // nothing there: try another column at once
					end
				end
			end

			FLY_ST: begin
				if (collision || (Yposition / FIXED_POINT_MULTIPLIER) > BOTTOM_LIMIT) begin
					wait_frames <= WAIT_FRAMES;       // fixed pause after every shot
					SM_Shot     <= IDLE_ST;
				end
				else if (startOfFrame)
					Yposition <= Yposition + SHOT_SPEED * FIXED_POINT_MULTIPLIER;
			end

			default: SM_Shot <= IDLE_ST;
		endcase
	end
end

int topLeftX_tmp;
int topLeftY_tmp;
assign topLeftX_tmp = Xposition / FIXED_POINT_MULTIPLIER;
assign topLeftY_tmp = Yposition / FIXED_POINT_MULTIPLIER;
assign topLeftX     = topLeftX_tmp[10:0];
assign topLeftY     = topLeftY_tmp[10:0];
assign shot_active  = (SM_Shot == FLY_ST);
assign busy         = (SM_Shot != IDLE_ST);

endmodule