// All the sounds of the game: chooses the song that AUDIO plays
module key_sound
(
	input  logic clk,
	input  logic resetN,
	input  logic key_left,       // keyIsPressed[4]
	input  logic key_right,      // keyIsPressed[6]
	input  logic shot_active,    // high while the player's shot is flying
	input  logic player_hit,     // collision_player_shot
	input  logic alien_hit,      // AllienHit
	input  logic shield_hit,     // collision_shield_shot
	input  logic game_opening,   // high in the opening screen
	input  logic game_win,       // high in the win screen
	input  logic game_over,      // high in the game over screen

	output logic startMelody,          // to AUDIO keypadValid
	output logic [3:0] melodySelect    // to AUDIO keyPad[3..0]
);

// song numbers in songs.mif
localparam logic [3:0] SONG_WIN        = 4'd0;
localparam logic [3:0] SONG_GAME_OVER  = 4'd1;
localparam logic [3:0] SONG_PLAYER_HIT = 4'd3;
localparam logic [3:0] SONG_SHIELD_HIT = 4'd4;
localparam logic [3:0] SONG_ALIEN_HIT  = 4'd5;
localparam logic [3:0] SONG_OPENING    = 4'd12;
localparam logic [3:0] SONG_MOVE       = 4'd13;
localparam logic [3:0] SONG_SHOT       = 4'd14;
localparam logic [3:0] SONG_EMPTY      = 4'd15;   // no notes, stops the player

localparam int CLOCKS_PER_MS = 31_500;
localparam int STOP_CLOCKS   = 32 * CLOCKS_PER_MS;   // the empty song, stops the old song
localparam int START_CLOCK   = STOP_CLOCKS + 4;      // the new song starts

// effects, a higher number is more important
localparam logic [2:0] NO_EFFECT  = 3'd0;
localparam logic [2:0] SHOT       = 3'd1;
localparam logic [2:0] SHIELD_HIT = 3'd2;
localparam logic [2:0] ALIEN_HIT  = 3'd3;
localparam logic [2:0] PLAYER_HIT = 3'd4;

logic shot_active_d;         // previous value, to find the launch
logic [2:0] event_effect;    // the effect that was requested in this clock
logic [2:0] effect;          // the effect that is played now
int   effect_counter;        // clocks left for this effect
logic new_effect;
logic screen;                // one of the screens is shown, no effects

assign screen     = game_opening || game_win || game_over;
assign new_effect = !screen && (event_effect != NO_EFFECT) && (event_effect >= effect);

//------------------------- which effect was requested -------------------------
always_comb
begin
	if (player_hit)
		event_effect = PLAYER_HIT;
	else if (alien_hit)
		event_effect = ALIEN_HIT;
	else if (shield_hit)
		event_effect = SHIELD_HIT;
	else if (shot_active && !shot_active_d)
		event_effect = SHOT;
	else
		event_effect = NO_EFFECT;
end

//--------------------------- the effect played now ----------------------------
always_ff @(posedge clk or negedge resetN)
begin
	if (!resetN) begin
		shot_active_d  <= 1'b0;
		effect         <= NO_EFFECT;
		effect_counter <= 0;
	end
	else begin
		shot_active_d <= shot_active;

		if (screen)
			effect <= NO_EFFECT;
		else if (new_effect) begin
			effect <= event_effect;
			case (event_effect)                  // time of each effect
				PLAYER_HIT: effect_counter <= 485 * CLOCKS_PER_MS;
				ALIEN_HIT:  effect_counter <= 185 * CLOCKS_PER_MS;
				SHIELD_HIT: effect_counter <= 155 * CLOCKS_PER_MS;
				default:    effect_counter <= 245 * CLOCKS_PER_MS;
			endcase
		end
		else if (effect_counter > 0)
			effect_counter <= effect_counter - 1;
		else
			effect <= NO_EFFECT;
	end
end

//------------------------ the song that should be played -----------------------
logic [3:0] next_song;

always_comb
begin
	if (game_opening)
		next_song = SONG_OPENING;
	else if (game_win)
		next_song = SONG_WIN;
	else if (game_over)
		next_song = SONG_GAME_OVER;
	else begin
		case (effect)
			PLAYER_HIT: next_song = SONG_PLAYER_HIT;
			ALIEN_HIT:  next_song = SONG_ALIEN_HIT;
			SHIELD_HIT: next_song = SONG_SHIELD_HIT;
			SHOT:       next_song = SONG_SHOT;
			default:    next_song = (key_left || key_right) ? SONG_MOVE : SONG_EMPTY;
		endcase
	end
end

//------------------------- stop the old song, start new ------------------------
logic [3:0] song;            // the current song
int   counter;               // clocks since the song was changed
logic new_effect_d;          // the same effect again: start it over

always_ff @(posedge clk or negedge resetN)
begin
	if (!resetN) begin
		song         <= SONG_EMPTY;
		counter      <= 0;
		new_effect_d <= 1'b0;
	end
	else begin
		new_effect_d <= new_effect;

		if (new_effect_d || song != next_song) begin
			song    <= next_song;
			counter <= 0;
		end
		else if (counter <= START_CLOCK)
			counter <= counter + 1;
	end
end

assign melodySelect = (counter < STOP_CLOCKS) ? SONG_EMPTY : song;

// the opening and the movement play again and again, all the others play once
logic repeat_song;
assign repeat_song = (song == SONG_OPENING) || (song == SONG_MOVE);
assign startMelody = (song != SONG_EMPTY) &&
                     (repeat_song ? (counter >= START_CLOCK) : (counter == START_CLOCK));

endmodule
