// (c) Technion IIT, Department of Electrical Engineering 2025
//-- Alex Grinshpun Apr 2017
//-- Dudy Nov 13 2017
// SystemVerilog version Alex Grinshpun May 2018
// coding convention dudy December 2018
// updated Eyal Lev April 2023
// updated to state machine Dudy March 2023
// update the hit and collision algoritm - Eyal MAR 2024
// good practice code - Dudy MAR 2025  ert

module	Allien_movment	(

					input	 logic clk,
					input	 logic resetN,
					input	 logic startOfFrame,      //short pulse every start of frame 30Hz
					input  logic collision_Allien_boarders,         //collision if Allien hits an boarders
					input  logic game_active,
					input  logic dont_move,
					input  logic Level2_initialization,
					input  logic [1:0] HitEdgeCode,
					
					output logic signed 	[10:0] topLeftX, // output the top left corner
					output logic signed	[10:0] topLeftY  // can be negative , if the object is partliy outside

);
 int 	 topLeftX_tmp; // output the top left corner
 int   topLeftY_tmp;  // can be negative , if the object is partliy outside

// a module used to generate the  ball trajectory.

parameter int INITIAL_X = 10;
parameter int INITIAL_Y = 10;
parameter int INITIAL_X_SPEED = 40;
parameter int Y_DROP_STEP = 16; //the distance the allien go down

//const int	FIXED_POINT_MULTIPLIER = 64; // note it must be 2^n
const logic signed 	[10:0]	FIXED_POINT_MULTIPLIER = 64; // note it must be 2^n
// FIXED_POINT_MULTIPLIER is used to enable working with integers in high resolution so that
// we do all calculations with topLeftX_FixedPoint to get a resolution of 1/64 pixel in calcuatuions,
// we devide at the end by FIXED_POINT_MULTIPLIER which must be 2^n, to return to the initial proportions


enum  logic [2:0] {IDLE_ST,         	// initial state
						 MOVE_ST, 				// moving no colision
						 POSITION_CHANGE_ST // position interpolate
						}  SM_Motion ;

int Xspeed  ; // speed
int Xposition ; //position
int Yposition ;

  logic [1:0] hit_reg = 2'b00;
 //---------

always_ff @(posedge clk or negedge resetN)
begin : fsm_sync_proc

	if (resetN == 1'b0) begin
		SM_Motion <= IDLE_ST ;
		Xspeed    <= INITIAL_X_SPEED ;
		Xposition <= INITIAL_X * FIXED_POINT_MULTIPLIER ;
		Yposition <= INITIAL_Y * FIXED_POINT_MULTIPLIER ;
		hit_reg   <= 2'b00 ;
	end
	else if (Level2_initialization) begin 
		SM_Motion <= IDLE_ST ;
		Xspeed    <= INITIAL_X_SPEED * 2 ;
		Xposition <= INITIAL_X * FIXED_POINT_MULTIPLIER ;
		Yposition <= INITIAL_Y * FIXED_POINT_MULTIPLIER ;
		hit_reg   <= 2'b00 ;
	end
	else begin
      
		case(SM_Motion)
		//------------
			IDLE_ST: begin
		//------------
				Xposition <= INITIAL_X*FIXED_POINT_MULTIPLIER;
				Yposition <= INITIAL_Y*FIXED_POINT_MULTIPLIER;

				if (startOfFrame && game_active)
					SM_Motion <= MOVE_ST ;

			end

		//------------
			MOVE_ST:  begin     // moving collecting colisions
		//------------
       // collcting collisions
				if (collision_Allien_boarders) begin
				 if(HitEdgeCode == 2'b1)         //1 for LEFT
					hit_reg[0]<=1'b1;
				 else if (HitEdgeCode == 2'h2)  //2 for RIGHT
                        hit_reg[1] <= 1'b1;

				end


				if (startOfFrame )
					SM_Motion <= POSITION_CHANGE_ST ;


		end


		//------------------------
			POSITION_CHANGE_ST : begin  // position interpolate
		//------------------------
	         if ((hit_reg[0] && Xspeed < 0) || (hit_reg[1] && Xspeed > 0)) begin
              Xspeed    <= -Xspeed;
              Xposition <= Xposition - Xspeed;
              Yposition <= Yposition + (Y_DROP_STEP * FIXED_POINT_MULTIPLIER);
            end
           else if (dont_move) begin
			       Xposition <= Xposition ;
			       SM_Motion <= POSITION_CHANGE_ST;

					 end
               else  Xposition <= Xposition + Xspeed;
				         hit_reg <= 2'b00;


			       SM_Motion <= MOVE_ST;
			end

		default: SM_Motion <= IDLE_ST;

		endcase  // case


	end

end // end fsm_sync


//return from FIXED point trunc back to prame size parameters

assign   topLeftX_tmp = Xposition >> 6;   // note it must be 2^n
assign   topLeftY_tmp = Yposition >> 6 ;

assign 	topLeftX = {topLeftX_tmp[10:0]} ;   // note it must be 2^n
assign 	topLeftY = {topLeftY_tmp[10:0]} ;

endmodule
//---------------