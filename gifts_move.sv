module gifts_move
(
    input  logic clk,
    input  logic resetN,
    input  logic startOfFrame,                    // short pulse every frame
    input  logic decline_trigger,                // 
	 input  logic [8:0] initial_x_random,
    input  logic collision,                       // player
    
    output logic signed [10:0] topLeftX,
    output logic signed [10:0] topLeftY
    
);

parameter int INITIAL_Y    = -16;  // player Y (400) - shot height (16)
parameter int GIFT_Y_SPEED = 128;  // 128/64 = 2 pixels per frame
parameter int  MAX_Y       = 480;

localparam int FIXED_POINT_MULTIPLIER = 64;

enum logic [1:0] {IDLE_ST,             // waiting for a new press
                  MOVE_ST,             // flying, checking collision
                  POSITION_CHANGE_ST   // move up once per frame
                 } SM_Motion;

int Xposition;
int Yposition;
logic decline_trigger_d;              // previous value of the key

always_ff @(posedge clk or negedge resetN)
begin : fsm_sync_proc
    if (!resetN) begin
        SM_Motion          <= IDLE_ST;
        Xposition          <= 0;
        Yposition          <= INITIAL_Y * FIXED_POINT_MULTIPLIER;
        decline_trigger_d <= 1'b0;
    end
    else begin
        decline_trigger_d <= decline_trigger;

        case (SM_Motion)

            IDLE_ST: begin
                Yposition <= INITIAL_Y * FIXED_POINT_MULTIPLIER;
					 Xposition <= initial_x_random * FIXED_POINT_MULTIPLIER;
					 
                if (decline_trigger_d && !decline_trigger) begin // Trigger on next cycle so initial_x_random holds the newly latched random value
                    SM_Motion <= MOVE_ST;
                end
            end

            MOVE_ST: begin
                if (collision || (topLeftY >= MAX_Y))
                    SM_Motion <= IDLE_ST;
                else if (startOfFrame)
                    SM_Motion <= POSITION_CHANGE_ST;
            end

            POSITION_CHANGE_ST: begin
                Yposition <= Yposition + GIFT_Y_SPEED;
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


endmodule