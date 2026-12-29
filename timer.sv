module timer (
    input  logic clk,
    input  logic resetN,
    input  logic startOfFrame,
    input  logic start, 

    output logic stop   // stop pulse to ShotPlayerBitMap
);
   
parameter int DURATION_FRAMES = 700; // 10 seconds  
    logic [9:0] frame_cnt;
    logic       active;

    always_ff @(posedge clk or negedge resetN) begin
        if (!resetN) begin
            frame_cnt      <= 10'd0;
            active         <= 1'b0;
            stop <= 1'b0;
        end
        else begin
            stop <= 1'b0; // default: single clock cycle pulse

            if (start) begin
                active    <= 1'b1;
                frame_cnt <= DURATION_FRAMES[9:0];
            end
            else if (active && startOfFrame) begin
                if (frame_cnt == 10'd1) begin
                    active         <= 1'b0;
                    frame_cnt      <= 10'd0;
                    stop <= 1'b1; 
                end
                else begin
                    frame_cnt <= frame_cnt - 10'd1;
                end
            end
        end
    end

endmodule