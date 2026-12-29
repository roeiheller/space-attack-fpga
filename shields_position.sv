// Position of the shields row (top left corner). Feeds square_object.
module shields_position
(
	input  logic clk,
	input  logic resetN,

	output logic signed [10:0] topLeftX,
	output logic signed [10:0] topLeftY
);

parameter int INITIAL_X = 64;
parameter int INITIAL_Y = 360;   // keep 400 - INITIAL_Y a multiple of 8 (player shot step)

always_ff @(posedge clk or negedge resetN)
begin
	if (!resetN) begin
		topLeftX <= INITIAL_X;
		topLeftY <= INITIAL_Y;
	end
	else begin
		topLeftX <= INITIAL_X;
		topLeftY <= INITIAL_Y;
	end
end

endmodule