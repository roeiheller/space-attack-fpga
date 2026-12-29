//

module scorelogik (
 
 					input	logic	clk,
					input	logic	resetN,
					input	logic	AllienHit,
				   input logic	[10:0] topLeftYAllien ,
				   input logic level_2,	

					output	logic	[3:0]  thousands, 
					output	logic [3:0]  hundreds,
					output	logic [3:0]  tens,
					output	logic [3:0]  ones
 ) ;
 
parameter logic [4:0] UNITSCORE = 5'd20;
parameter int PART_ONE = 150;
parameter int PART_TWO = 200;
 
 
 
  logic [13:0] score ;
  logic [1:0] factor ;
  logic [13:0] points_to_add;
  
assign factor   = (topLeftYAllien > PART_TWO ) ? 2'd1 :     
                  (topLeftYAllien > PART_ONE ) ? 2'd2 : 2'd3;  // 3 level of factor 
assign points_to_add = (level_2) ? ((UNITSCORE * factor) << 1) : (UNITSCORE * factor);

  
  always_comb begin
    thousands = 4'((score / 1000) % 10);
    hundreds  = 4'((score / 100)  % 10);
    tens      = 4'((score / 10)   % 10);
    ones      = 4'(score % 10);
end
	 
  
  
 always_ff @(posedge clk or negedge resetN) begin
             if (!resetN) begin
             score   <= 14'd0 ;
				  end
					 else begin
					 if (AllienHit)
					 score <= score + points_to_add ;
				  
					 end
		  end
  
endmodule