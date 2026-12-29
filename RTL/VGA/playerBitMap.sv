// System-Verilog 'written by Alex Grinshpun May 2018
// New bitmap dudy February 2025
// (c) Technion IIT, Department of Electrical Engineering 2025
// Player ship bitmap with tilt: ship images
// (three ROMs: alien_ship.mif idle, alien_ship_left.mif, alien_ship_right.mif; 64x32 each)

module	playerBitMap	(
					input	logic	clk,
					input	logic	resetN,
					input logic	[10:0] offsetX,       // offset from top left  position
					input logic	[10:0] offsetY,
					input	logic	InsideRectangle,     // input that the pixel is within a bracket
					input logic move_left,            // player moves left
					input logic move_right,           // player moves right

					output	logic	drawingRequest,    // output that the pixel should be displayed
					output	logic	[7:0] RGBout       // rgb value from the bitmap
 ) ;

logic [1:0]  tilt;
logic [10:0] address;
logic [7:0]  color, color_idle, color_left, color_right;

assign tilt    = (move_left  && !move_right) ? 2'd1 :
                 (move_right && !move_left)  ? 2'd2 : 2'd0;   // both keys: no tilt

assign address = {offsetY[4:0], offsetX[5:0]};                // row, column

localparam logic [7:0] TRANSPARENT_ENCODING = 8'hFF ;

// three separate ROMs, one per image
lpm_rom #(.LPM_WIDTH(8), 
          .LPM_WIDTHAD(11), 
			 .LPM_NUMWORDS(2048), 
			 .LPM_FILE("RTL/alien_ship.mif"),
          .LPM_TYPE("LPM_ROM"), 
			 .LPM_ADDRESS_CONTROL("REGISTERED"), 
			 .LPM_OUTDATA("UNREGISTERED"),
          .AUTO_CARRY_CHAINS("ON"), 
			 .AUTO_CASCADE_BUFFERS("ON"), 
			 .INTENDED_DEVICE_FAMILY("Cyclone V")
) rom_idle ( .address(address), .inclock(clk), .q(color_idle) );

lpm_rom #(.LPM_WIDTH(8), 
          .LPM_WIDTHAD(11), 
			 .LPM_NUMWORDS(2048), 
			 .LPM_FILE("RTL/alien_ship_left.mif"),
          .LPM_TYPE("LPM_ROM"), 
			 .LPM_ADDRESS_CONTROL("REGISTERED"), 
			 .LPM_OUTDATA("UNREGISTERED"),
          .AUTO_CARRY_CHAINS("ON"), 
	       .AUTO_CASCADE_BUFFERS("ON"), .INTENDED_DEVICE_FAMILY("Cyclone V")
) rom_left ( .address(address), .inclock(clk), .q(color_left) );

lpm_rom #(.LPM_WIDTH(8), 
          .LPM_WIDTHAD(11), 
			 .LPM_NUMWORDS(2048), 
			 .LPM_FILE("RTL/alien_ship_right.mif"),
          .LPM_TYPE("LPM_ROM"), 
			 .LPM_ADDRESS_CONTROL("REGISTERED"), .LPM_OUTDATA("UNREGISTERED"),
          .AUTO_CARRY_CHAINS("ON"), 
	       .AUTO_CASCADE_BUFFERS("ON"), 
			 .INTENDED_DEVICE_FAMILY("Cyclone V")
) rom_right ( .address(address), .inclock(clk), .q(color_right) );

// choose the image
assign color = (tilt == 2'd1) ? color_left  :
               (tilt == 2'd2) ? color_right : color_idle;

// pipeline (ff) to get the pixel color from the array
always_ff@(posedge clk or negedge resetN)
begin
	if(!resetN) begin
		RGBout <= 8'hFF;
	end
	else begin
		RGBout <= TRANSPARENT_ENCODING ; // default

		if (InsideRectangle == 1'b1 )    // inside an external bracket
			RGBout <= color;
	end
end

// decide if to draw the pixel or not
assign drawingRequest = (RGBout != TRANSPARENT_ENCODING ) ? 1'b1 : 1'b0 ;

endmodule