
// (c) Technion IIT, Department of Electrical Engineering 2025 
//-- Alex Grinshpun Apr 2017
//-- Dudy Nov 13 2017
// SystemVerilog version Alex Grinshpun May 2018
// coding convention dudy December 2018

//-- Eyal Lev 31 Jan 2021


// DR is drawingrequest

module	obects_mux_space_invaders	(	
//		--------	Clock Input	 	
					input		logic	clk,
					input		logic	resetN,
					input    logic game_active,
		   // player 
					input		logic	playerDR, // two set of inputs per unit
					input		logic	[7:0] playerRGB,
		   // allien 
					input    logic AllienDR,
					input		logic	[7:0] AllienRGB,
		   //player shot 
					input    logic shotDR,
				   input    logic strongshotDR,	
					input		logic	[7:0] shotRGB,
		  // background
               input		logic	BGDR,   		  
		 			input		logic	[7:0] backGroundRGB, 
					input		logic	[7:0] RGB_MIF,
		  // game screen
		         input		logic	game_screenDR,
			      input		logic	[7:0] game_screenRGB, 
					
		  // Allien shot1 
					input    logic Allienshot1DR, 
					input		logic	[7:0] AllienshotRGB1,
		// Allien shot2 
					input    logic Allienshot2DR, 
					input		logic	[7:0] AllienshotRGB2,
	   // Allien shot13 
					input    logic Allienshot3DR, 
					input		logic	[7:0] AllienshotRGB3,
		  // shild
					input    logic shildDR, 
					input		logic	[7:0] shildRGB,
	    // lives 
					input    logic livesDR, 
					input		logic	[7:0] livesRGB,
		 // score 
					input    logic scoreDR, 
					input		logic	[7:0] scoreRGB,
		//gifts
               input    logic heartgiftDR,
			      input    logic shotstronggiftDR,
					input    logic shieldgiftDR,
					input    logic aliengiftDR,
               input		logic	[7:0] giftsRGB,
							
					
				   output	logic	[7:0] RGBOut
);

always_ff@(posedge clk or negedge resetN)
begin
	if(!resetN) begin
			RGBOut	<= 8'b0;
	end
	
	else if (!game_active) begin           // opening / win / game over
        if (game_screenDR)
            RGBOut <= game_screenRGB;
        else if (BGDR)
            RGBOut <= backGroundRGB;
        else if (livesDR)
            RGBOut <=livesRGB ;
		  else if (scoreDR)
            RGBOut <=scoreRGB ;
		  else RGBOut <= RGB_MIF;
    end
    else begin                             // playing
        if (playerDR)
            RGBOut <= playerRGB;           // first priority
		  else if(livesDR)
		      RGBOut <= livesRGB;
		  else if(scoreDR)
		      RGBOut <= scoreRGB;
		  else if (heartgiftDR | shotstronggiftDR | shieldgiftDR | aliengiftDR) 
            RGBOut <= giftsRGB;
        else if (AllienDR)
            RGBOut <= AllienRGB;
		  else if(shildDR)
		      RGBOut <= shildRGB;
        else if (shotDR | strongshotDR) // The player's two types of shots
            RGBOut <= shotRGB;
		  else if (Allienshot1DR)
            RGBOut <= AllienshotRGB1;
		  else if (Allienshot2DR)
            RGBOut <= AllienshotRGB2;
		  else if (Allienshot3DR)
            RGBOut <= AllienshotRGB3;
        else if (BGDR)
            RGBOut <= backGroundRGB;
        else
            RGBOut <= RGB_MIF;             // last priority
    end
end
endmodule


