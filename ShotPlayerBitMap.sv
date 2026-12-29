// System-Verilog 'written by Alex Grinshpun May 2018
// New bitmap dudy February 2025
// (c) Technion IIT, Department of Electrical Engineering 2025 



module	ShotPlayerBitMap	(	
					input	logic	clk,
					input	logic	resetN,
					input logic	[10:0] offsetX,// offset from top left  position 
					input logic	[10:0] offsetY,
					input	logic	InsideRectangle, //input that the pixel is within a bracket 
               input logic strongShotStart,
					input logic strongShotStop,
					
					output	logic	drawingRequest, //output that the pixel should be dispalyed 
					output	logic	[7:0] RGBout,  //rgb value from the bitmap 
				   output logic strongDrawingRequest
 ) ;

parameter  int OBJECT_WIDTH_X = 8;
logic	[10:0] address;
 
assign address = ((offsetY)*OBJECT_WIDTH_X + offsetX);


logic	[7:0] color;
logic [7:0] color_strong;
logic strongShotActive;

localparam logic [7:0] TRANSPARENT_ENCODING = 8'hFF ;// RGB value in the bitmap representing a transparent pixel
 
lpm_rom #(
    .LPM_WIDTH(8),
    .LPM_WIDTHAD(7),
	 .LPM_NUMWORDS(128),
    .LPM_FILE("RTL/player_shot.mif"),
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
    .q(color)
);
lpm_rom #(
    .LPM_WIDTH(8),
    .LPM_WIDTHAD(7),
	 .LPM_NUMWORDS(128),
    .LPM_FILE("RTL/player_shot_strong.mif"),
	   .LPM_TYPE               ("LPM_ROM"),
      .LPM_ADDRESS_CONTROL    ("REGISTERED"), 
		.LPM_OUTDATA            ("UNREGISTERED"), 
		.AUTO_CARRY_CHAINS      ("ON"),
		.AUTO_CASCADE_BUFFERS   ("ON"),
	   .INTENDED_DEVICE_FAMILY ("Cyclone V")  
) rom_inst_strong (
    .address(address),
	 .inclock(clk),
	// .outclock(clk),
    .q(color_strong)
);

always_ff @(posedge clk or negedge resetN) begin
    if (!resetN)
        strongShotActive <= 1'b0;
    else if (strongShotStart)
        strongShotActive <= 1'b1;
    else if (strongShotStop)
        strongShotActive <= 1'b0;
end


 
// pipeline (ff) to get the pixel color from the array 	 

//////////--------------------------------------------------------------------------------------------------------------=
always_ff@(posedge clk or negedge resetN)
begin
	if(!resetN) begin
		RGBout <=	8'hff;
		
	end

	else begin
		RGBout <= TRANSPARENT_ENCODING ; // default  
		
		if (InsideRectangle == 1'b1 ) 
		begin // inside an external bracket 
			 
			RGBout <= strongShotActive ? color_strong : color;
		
		end  	
	end
		
end

//////////--------------------------------------------------------------------------------------------------------------=
// decide if to draw the pixel or not 
assign drawingRequest       = (!strongShotActive && (RGBout != TRANSPARENT_ENCODING)) ? 1'b1 : 1'b0;
assign strongDrawingRequest = ( strongShotActive && (RGBout != TRANSPARENT_ENCODING)) ? 1'b1 : 1'b0;  

endmodule