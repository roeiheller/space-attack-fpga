module player_shot_move
(
    input  logic clk,
    input  logic resetN,
    input  logic startOfFrame,                    // short pulse every frame
    input  logic shooting_trigger,                // key 8
    input  logic collision,                       // alien / shield / boarders
    input  logic signed [10:0] barrel_topLeftX,   // from player_move

    output logic signed [10:0] topLeftX,
    output logic signed [10:0] topLeftY,
    output logic shot_active                      // high while the shot is flying
);

parameter int INITIAL_Y    = 400;  // player Y (400) - shot height (16)
parameter int SHOT_Y_SPEED = 512;  // 512/64 = 8 pixels per frame

localparam int FIXED_POINT_MULTIPLIER = 64;

enum logic [1:0] {IDLE_ST,             // waiting for a new press
                  MOVE_ST,             // flying, checking collision
                  POSITION_CHANGE_ST   // move up once per frame
                 } SM_Motion;

int Xposition;
int Yposition;
logic shooting_trigger_d;              // previous value of the key

always_ff @(posedge clk or negedge resetN)
begin : fsm_sync_proc
    if (!resetN) begin
        SM_Motion          <= IDLE_ST;
        Xposition          <= 0;
        Yposition          <= INITIAL_Y * FIXED_POINT_MULTIPLIER;
        shooting_trigger_d <= 1'b0;
    end
    else begin
        shooting_trigger_d <= shooting_trigger;

        case (SM_Motion)

            IDLE_ST: begin
                Yposition <= INITIAL_Y * FIXED_POINT_MULTIPLIER;
					 Xposition <= barrel_topLeftX * FIXED_POINT_MULTIPLIER;
					 
                if (shooting_trigger && !shooting_trigger_d) begin
                    SM_Motion <= MOVE_ST;
                end
            end

            MOVE_ST: begin
                if (collision)
                    SM_Motion <= IDLE_ST;
                else if (startOfFrame)
                    SM_Motion <= POSITION_CHANGE_ST;
            end

            POSITION_CHANGE_ST: begin
                Yposition <= Yposition - SHOT_Y_SPEED;
                SM_Motion <= MOVE_ST;
            end

            default: SM_Motion <= IDLE_ST;
        endcase
    end
end

int topLeftX_tmp;
int topLeftY_tmp;

assign topLeftX_tmp = Xposition / FIXED_POINT_MULTIPLIER;
assign topLeftY_tmp = Yposition / FIXED_POINT_MULTIPLIER;
assign topLeftX     = topLeftX_tmp[10:0];
assign topLeftY     = topLeftY_tmp[10:0];
assign shot_active  = (SM_Motion != IDLE_ST);

endmodule