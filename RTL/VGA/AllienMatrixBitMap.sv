// AllienMatrixBitMap File 
// A two level bitmap. dosplaying harts on the screen Feb 2025 
//(c) Technion IIT, Department of Electrical Engineering 2025 

module AllienMatrixBitMap (
 
 					input	logic	clk,
					input	logic	resetN,
					input logic	[10:0] offsetX,// offset from top left  position 
					input logic	[10:0] offsetY,
					input	logic	InsideRectangle, //input that the pixel is within a bracket 
					input logic startOfFrame,
					input logic collision_Allien_shot,
					input logic aliens_reset,
					input logic freeze_start_aliens,
					input logic freeze_stop_aliens,
				   	

					output	logic	drawingRequest, //output that the pixel should be dispalyed 
					output	logic	[7:0] RGBout,  //rgb value from the bitmap 
					output	logic AllienHit,
					output	logic freeze_active // for Allien_movment
 ) ;
 
logic hit_done_this_frame;

// walking animation: toggles between two poses
localparam logic [5:0] ANIM_FRAMES = 6'd36;  // frames per pose, about half a second
logic [5:0] anim_count;
logic       anim_pose;

localparam logic [7:0] TRANSPARENT_ENCODING = 8'hFF ;// RGB value in the bitmap representing a transparent pixel 


localparam  logic [9:0] TILE_NUMBER_OF_X_BITS = 5;  // 2^5 = 32  everu object 
localparam  logic [9:0] TILE_NUMBER_OF_Y_BITS = 5;  // 2^5 = 32 

localparam  int MAZE_NUMBER_OF__X_BITS = 4;  // 2^4 = 16 / /the maze of the objects 
localparam  int MAZE_NUMBER_OF__Y_BITS = 3;  // 2^3 = 8 

//-----

localparam  logic [9:0] TILE_WIDTH_X = 10'b1 << TILE_NUMBER_OF_X_BITS ;
localparam  logic [9:0] TILE_HEIGHT_Y = 1'b1 <<  TILE_NUMBER_OF_Y_BITS ;
localparam  logic [10:0] MAZE_WIDTH_X = 11'b1 << MAZE_NUMBER_OF__X_BITS ;
localparam  logic [10:0] MAZE_HEIGHT_Y = 11'b1 << MAZE_NUMBER_OF__Y_BITS ;


 logic [9:0] offsetX_LSB  ;
 logic [9:0] offsetY_LSB  ; 
 logic [10:0] offsetX_MSB ;
 logic [10:0] offsetY_MSB  ;
 logic [9:0] address  ;
 logic [0:3][7:0] color  ;   // 0,1: pose A (whole, damaged)  2,3: pose B
 logic [7:0]color_freeze ;
 
 assign offsetX_LSB  = offsetX[(TILE_NUMBER_OF_X_BITS-1):0] ; // get lower bits 
 assign offsetY_LSB  = offsetY[(TILE_NUMBER_OF_Y_BITS-1):0] ; // get lower bits 
 assign offsetX_MSB  = offsetX[(TILE_NUMBER_OF_X_BITS + MAZE_NUMBER_OF__X_BITS -1 ):TILE_NUMBER_OF_X_BITS] ; // get higher bits 
 assign offsetY_MSB  = offsetY[(TILE_NUMBER_OF_Y_BITS + MAZE_NUMBER_OF__Y_BITS -1 ):TILE_NUMBER_OF_Y_BITS] ; // get higher bits 
 assign address = (offsetY_LSB*TILE_WIDTH_X + offsetX_LSB);



 
// the screen is 640*480  or  20 * 15 squares of 32*32  bits ,  we wiil round up to 8 *16 
// this is the bitmap  of the maze , if there is a specific value  the  whole 32*32 rectange will be drawn on the screen
// there are  16 options of differents kinds of 32*32 squares 
// all numbers here are hard coded to simplify the understanding 


logic [0:(MAZE_HEIGHT_Y-1)][0:(MAZE_WIDTH_X-1)] [3:0]  MazeBitMapMask ;  

logic [0:(MAZE_HEIGHT_Y-1)][0:(MAZE_WIDTH_X-1)] [3:0]   MazeDefaultBitMapMask= // defult table to load on reset 
{{64'h22222222222_00000},
 {64'h22222222222_00000},
 {64'h22222222222_00000},
 {64'h22222222222_00000},
 {64'h00000000000_00000},
 {64'h00000000000_00000},
 {64'h00000000000_00000},
 {64'h00000000000_00000}};
 
 
 always_ff@(posedge clk or negedge resetN)
begin
	if(!resetN) begin
	freeze_active <= 1'b0 ;
	end
	else begin
    if (freeze_start_aliens)
	 freeze_active <= 1'b1 ;

	 else if (freeze_stop_aliens)
	 	freeze_active <= 1'b0 ;
	end
end

lpm_rom #(
    .LPM_WIDTH(8),
    .LPM_WIDTHAD(10),
	 .LPM_NUMWORDS(1024),
    .LPM_FILE("RTL/alien_green.mif"),
	   .LPM_TYPE               ("LPM_ROM"),
      .LPM_ADDRESS_CONTROL    ("REGISTERED"), 
		.LPM_OUTDATA            ("UNREGISTERED"), 
		.AUTO_CARRY_CHAINS      ("ON"),
		.AUTO_CASCADE_BUFFERS   ("ON"),
	   .INTENDED_DEVICE_FAMILY ("Cyclone V")  
) rom_inst (
    .address(address),
	 .inclock(clk),
	// .outclock(clk),
    .q(color[0])
);

 
lpm_rom #(
    .LPM_WIDTH(8),
    .LPM_WIDTHAD(10),
	 .LPM_NUMWORDS(1024),
    .LPM_FILE("RTL/alien_green_damaged.mif"),
	   .LPM_TYPE               ("LPM_ROM"),
      .LPM_ADDRESS_CONTROL    ("REGISTERED"), 
		.LPM_OUTDATA            ("UNREGISTERED"), 
		.AUTO_CARRY_CHAINS      ("ON"),
		.AUTO_CASCADE_BUFFERS   ("ON"),
	   .INTENDED_DEVICE_FAMILY ("Cyclone V")  
) rom_inst2 (
    .address(address),
	 .inclock(clk),
	// .outclock(clk),
    .q(color[1])
);

lpm_rom #(
    .LPM_WIDTH(8),
    .LPM_WIDTHAD(10),
    .LPM_NUMWORDS(1024),
    .LPM_FILE("RTL/alien_green_b.mif"),
    .LPM_TYPE("LPM_ROM"),
    .LPM_ADDRESS_CONTROL("REGISTERED"),
    .LPM_OUTDATA("UNREGISTERED"),
    .AUTO_CARRY_CHAINS("ON"),
    .AUTO_CASCADE_BUFFERS("ON"),
    .INTENDED_DEVICE_FAMILY("Cyclone V")
) rom_inst3 (
    .address(address),
    .inclock(clk),
    .q(color[2])
);

lpm_rom #(
    .LPM_WIDTH(8),
    .LPM_WIDTHAD(10),
    .LPM_NUMWORDS(1024),
    .LPM_FILE("RTL/alien_green_damaged_b.mif"),
    .LPM_TYPE("LPM_ROM"),
    .LPM_ADDRESS_CONTROL("REGISTERED"),
    .LPM_OUTDATA("UNREGISTERED"),
    .AUTO_CARRY_CHAINS("ON"),
    .AUTO_CASCADE_BUFFERS("ON"),
    .INTENDED_DEVICE_FAMILY("Cyclone V")
) rom_inst4 (
    .address(address),
    .inclock(clk),
    .q(color[3])
);

lpm_rom #(
    .LPM_WIDTH(8),
    .LPM_WIDTHAD(10),
    .LPM_NUMWORDS(1024),
    .LPM_FILE("RTL/alien_freeze.mif"),
    .LPM_TYPE("LPM_ROM"),
    .LPM_ADDRESS_CONTROL("REGISTERED"),
    .LPM_OUTDATA("UNREGISTERED"),
    .AUTO_CARRY_CHAINS("ON"),
    .AUTO_CASCADE_BUFFERS("ON"),
    .INTENDED_DEVICE_FAMILY("Cyclone V")
) rom_inst5 (
    .address(address),
    .inclock(clk),
    .q(color_freeze)
);
//==----------------------------------------------------------------------------------------------------------------=
always_ff @(posedge clk or negedge resetN)
begin
	if (!resetN) begin
		RGBout              <= 8'h00;
		MazeBitMapMask      <= MazeDefaultBitMapMask;
		hit_done_this_frame <= 1'b0;	
		anim_count          <= 6'd0;
		anim_pose           <= 1'b0;
		AllienHit           <= 1'b0; 
	end
	else if (aliens_reset) begin
		MazeBitMapMask      <= MazeDefaultBitMapMask;
		hit_done_this_frame <= 1'b0;	
		AllienHit           <= 1'b0; 
	end
	else begin
		RGBout <= TRANSPARENT_ENCODING ; // default
		AllienHit <= 1'b0 ;
		if (startOfFrame) begin
			hit_done_this_frame <= 1'b0; 

			if (anim_count == ANIM_FRAMES - 6'd1) begin
				anim_count <= 6'd0;
				anim_pose  <= ~anim_pose;
			end
			else
				anim_count <= anim_count + 6'd1;
		end
	    if (collision_Allien_shot && !hit_done_this_frame) begin
				if (MazeBitMapMask[offsetY_MSB][offsetX_MSB] > 4'h0) begin
				MazeBitMapMask[offsetY_MSB][offsetX_MSB] <= MazeBitMapMask[offsetY_MSB][offsetX_MSB] - 4'h1;
				AllienHit <= 1'b1 ;
				end
		hit_done_this_frame <= 1'b1;
	end
		
		if (InsideRectangle == 1'b1 )	
			begin 
			     if (freeze_active) 
				  begin 
				 case (MazeBitMapMask[offsetY_MSB][offsetX_MSB])
								 4'h0 : RGBout <= TRANSPARENT_ENCODING ;
								 4'h1 : RGBout <= color_freeze  ;
								 4'h2 : RGBout <= color_freeze ;
								 default:  RGBout <= TRANSPARENT_ENCODING ; 
							endcase
		         end // if freeze
					else begin 
							case (MazeBitMapMask[offsetY_MSB][offsetX_MSB])
								 4'h0 : RGBout <= TRANSPARENT_ENCODING ;
								 4'h1 : RGBout <= anim_pose ? color[3] : color[1] ;
								 4'h2 : RGBout <= anim_pose ? color[2] : color[0] ;
								 default:  RGBout <= TRANSPARENT_ENCODING ; 
							endcase
							end // else
			end 

	end 
end

//==----------------------------------------------------------------------------------------------------------------=
// decide if to draw the pixel or not 
assign drawingRequest = (RGBout != TRANSPARENT_ENCODING ) ? 1'b1 : 1'b0 ; // get optional transparent command from the bitmpap   
endmodule