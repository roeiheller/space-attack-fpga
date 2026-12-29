// game controller dudy Febriary 2020
// (c) Technion IIT, Department of Electrical Engineering 2021
//updated --Eyal Lev 2021


  module game_controller
(
			input	logic	clk,
			input	logic	resetN,
			input	logic	startOfFrame,  // short pulse every start of frame 30Hz
			input	logic	DR_player,
			input	logic	DR_boarders,
			input	logic DR_allien,
			input	logic DR_shot,
			input	logic DR_Allien_shot1,
			input	logic DR_Allien_shot2,
			input	logic DR_Allien_shot3,
			input logic DR_shield,
         input logic DR_strongshot,
			input logic DR_heartgift,
			input logic DR_shotstronggift,
			input logic DR_shieldgift,
			input logic DR_aliengift,
			
			output logic collision_Allien_boarders,   // active in case of collision between Allien and boarders
			output logic collision_Allien_player,     // active in case of collision between Allien and player
         output logic collision_player_shot,       // active in case of collision between shot and player
			output logic collision_Allien_shot,       // active in case of collision between Allien and shot
			output logic collision_Shot_from_Allien1,  // active in case of collision between shot from allien and somthing
		   output logic collision_Shot_from_Allien2,  // active in case of collision between shot from allien and somthing
	      output logic collision_Shot_from_Allien3,	// active in case of collision between shot from allien and somthing
			output logic collision_shot, // active in case of collision between shot from player and somthing
			output logic collision_shield_shot,   // any shot hits a shield
			output logic collision_Allien_shield,        // an alien reached a shield
         output logic collision_strongshot, // active in case of collision between strong_shot from player and somthing
         output logic collision_gifts_player, // active in case of collision between player and gift
         output logic collision_heartgift_player, // active in case of collision between player and heartgift
         output logic collision_shotstronggift_player,// active in case of collision between player and shotstronggift
			output logic collision_shieldgift_player,
			output logic collision_aliengift_player
			
			);



assign collision_Allien_boarders = (DR_allien && DR_boarders);

assign collision_Allien_player = (DR_allien && DR_player);

assign collision_Allien_shot = (DR_allien && (DR_shot || DR_strongshot ));

assign collision_player_shot = (DR_player && (DR_Allien_shot1 || DR_Allien_shot2 || DR_Allien_shot3));

// collision_shot is collision shot with any other object
assign collision_shot = (DR_shot && ( DR_boarders || DR_allien || DR_shield ||
                         DR_Allien_shot1 || DR_Allien_shot2 || DR_Allien_shot3));
// collision_strongshot is collision shot with boarders or shield
assign collision_strongshot = (DR_strongshot && ( DR_boarders || DR_shield ));

assign collision_Shot_from_Allien1 = (DR_Allien_shot1 && (DR_shield || DR_player || DR_boarders || DR_allien || DR_shot));
assign collision_Shot_from_Allien2 = (DR_Allien_shot2 && (DR_shield || DR_player || DR_boarders || DR_allien || DR_shot));
assign collision_Shot_from_Allien3 = (DR_Allien_shot3 && (DR_shield || DR_player || DR_boarders || DR_allien || DR_shot));


assign collision_shield_shot = DR_shield && (DR_strongshot || DR_shot || DR_Allien_shot1 || DR_Allien_shot2 || DR_Allien_shot3);
assign collision_Allien_shield = (DR_shield && DR_allien);

assign collision_gifts_player = (DR_player && (DR_heartgift || DR_shotstronggift || DR_shieldgift || DR_aliengift ));
assign collision_heartgift_player = (DR_player && DR_heartgift);
assign collision_shotstronggift_player = (DR_player && DR_shotstronggift);
assign collision_shieldgift_player = (DR_player && DR_shieldgift);
assign collision_aliengift_player = (DR_player && DR_aliengift);


endmodule