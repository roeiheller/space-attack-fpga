
// (c) Technion IIT, Department of Electrical Engineering 2025 
//-- Alex Grinshpun Apr 2017
//-- Dudy Nov 13 2017
// SystemVerilog version Alex Grinshpun May 2018
// coding convention dudy December 2018

//-- Eyal Lev 31 Jan 2021

module	obects_mux_Allien_shot	(	
//		--------	Clock Input	 	
					input		logic	clk,
					input		logic	resetN,
		   // player 
					input		logic	DrawingRequest1, // two set of inputs per unit
					input		logic	[7:0] RGB1,
		   // allien 
					input    logic DrawingRequest2,
					input		logic	[7:0] RGB2,
		   //player shot 
					input    logic DrawingRequest3, 
					input		logic	[7:0] RGB3,
		 
					output   logic ShotAllienDrawingRequest,
				   output	logic	[7:0] RGBOut
);

always_ff @(posedge clk or negedge resetN)
begin
	if (!resetN) begin
		RGBOut                   <= 8'hFF;
		ShotAllienDrawingRequest <= 1'b0;
	end
	else begin
		ShotAllienDrawingRequest <= DrawingRequest1 | DrawingRequest2 | DrawingRequest3;

		if (DrawingRequest1)
			RGBOut <= RGB1;
		else if (DrawingRequest2)
			RGBOut <= RGB2;
		else if (DrawingRequest3)
			RGBOut <= RGB3;
		else
			RGBOut <= 8'hFF;
	end
end

endmodule