//-- feb 2021 add all colors square 
// (c) Technion IIT, Department of Electrical Engineering 2025


module	back_ground_draw	(	

					input	logic	clk,
					input	logic	resetN,
					input 	logic	[10:0]	pixelX,
					input 	logic	[10:0]	pixelY,
					input 	logic game_active ,
					
					output	logic	[7:0]	BG_RGB,
					output	logic		boardersDrawReq, 
					output	logic	[7:0] MIF_VGA
);

logic [18:0] address;
logic [7:0] color;

assign address = (pixelY[8:0] * 19'd640) + pixelX[9:0];

lpm_rom #(
    .LPM_WIDTH(8),
    .LPM_WIDTHAD(19),
    .LPM_NUMWORDS(307200),
    .LPM_FILE("RTL/background.mif"),
    .LPM_TYPE("LPM_ROM"),
    .LPM_ADDRESS_CONTROL("REGISTERED"),
    .LPM_OUTDATA("UNREGISTERED"),
    .INTENDED_DEVICE_FAMILY("Cyclone V")
) bg_rom (
    .address(address),
    .inclock(clk),
    .q(color)
);


assign MIF_VGA = game_active ? color : 8'h00;

const int	xFrameSize	= 635;
const int	yFrameSize	= 475;
const int	bracketOffset = 8;

   	 
always_ff@(posedge clk or negedge resetN)
begin
	if(!resetN) begin
		boardersDrawReq <= 	1'b0 ;
		BG_RGB <= 8'h00 ; 
	end 
	else begin
	  //defult
	   BG_RGB <= 8'h00; 
		boardersDrawReq <= 	1'b0 ; 
		//  draw the green borders
		if (((pixelX <= bracketOffset) ) ||((pixelY <= bracketOffset) ) ||
		((pixelX >= (xFrameSize-bracketOffset))) ||  ((pixelY >= (yFrameSize-bracketOffset))) )
			begin 
					 BG_RGB <= 8'b00010000 ;
					 boardersDrawReq <= 	1'b1; // pulse if drawing the boarders 
			end
	
		
		
	 	


	end 	
end 
endmodule

