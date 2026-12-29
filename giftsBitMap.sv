

module giftsBitMap (
    input  logic        clk,
    input  logic        resetN,
    input  logic [10:0] offsetX,         // offset from top left position
    input  logic [10:0] offsetY,
    input  logic        InsideRectangle, // input that the pixel is within a bracket
    input  logic        heartgift,       // pulse for gift 0 (00)
    input  logic        shotstronggift,  // pulse for gift 1 (01)
    input  logic        shieldgift,      // pulse for gift 2 (10) 
    input  logic        aliengift,       // pulse for gift 3 (11) 

    output logic        heartgiftdrawingRequest,
    output logic        shotstronggiftDrawingRequest,
    output logic        shieldgiftDrawingRequest,
    output logic        aliengiftDrawingRequest,
    output logic [7:0]  RGBout
);

    parameter int OBJECT_WIDTH_X = 32;
    localparam logic [7:0] TRANSPARENT_ENCODING = 8'hFF;

    logic [9:0]  address;   // 10-bit pixel address (32x32 = 1024 pixels per gift)
    logic [11:0] full_addr; // 12-bit address (4 gifts x 1024 pixels = 4096 words)
    logic [7:0]  color;
    logic [1:0]  gift_sel;  // 00 = heart, 01 = strong shot, 10 = shield, 11 = alien

    // Calculate pixel offset inside the 32x32 sprite
    assign address = (offsetY[4:0] * OBJECT_WIDTH_X) + offsetX[4:0];

    // Concatenate gift_sel as the 2 MSBs to jump to the right 1024-word block
    assign full_addr = {gift_sel, address};

    // Single unified ROM for all 4 gifts
    lpm_rom #(
        .LPM_WIDTH(8),
        .LPM_WIDTHAD(12),                  // 12-bit address
        .LPM_NUMWORDS(4096),               // 4096 total pixels
        .LPM_FILE("RTL/all_gifts.mif"),    // unified MIF file
        .LPM_TYPE("LPM_ROM"),
        .LPM_ADDRESS_CONTROL("REGISTERED"),
        .LPM_OUTDATA("UNREGISTERED"),
        .AUTO_CARRY_CHAINS("ON"),
        .AUTO_CASCADE_BUFFERS("ON"),
        .INTENDED_DEVICE_FAMILY("Cyclone V")
    ) rom_all_gifts (
        .address(full_addr),
        .inclock(clk),
        .q(color)
    );

    // Latch the last gift trigger pulse to select which block of the MIF to read
    always_ff @(posedge clk or negedge resetN) begin
        if (!resetN)
            gift_sel <= 2'd0;
        else if (heartgift)
            gift_sel <= 2'd0;
        else if (shotstronggift)
            gift_sel <= 2'd1;
        else if (shieldgift)
            gift_sel <= 2'd2;
        else if (aliengift)
            gift_sel <= 2'd3;
    end

    // Pipeline (ff) to output the pixel color from the ROM
    always_ff @(posedge clk or negedge resetN) begin
        if (!resetN) begin
            RGBout <= TRANSPARENT_ENCODING;
        end
        else begin
            RGBout <= TRANSPARENT_ENCODING; // default

            if (InsideRectangle == 1'b1) begin
                RGBout <= color;
            end
        end
    end

    // Split drawing requests according to the selected gift
    assign heartgiftdrawingRequest      = (gift_sel == 2'd0 && (RGBout != TRANSPARENT_ENCODING));
    assign shotstronggiftDrawingRequest = (gift_sel == 2'd1 && (RGBout != TRANSPARENT_ENCODING));
    assign shieldgiftDrawingRequest     = (gift_sel == 2'd2 && (RGBout != TRANSPARENT_ENCODING));
    assign aliengiftDrawingRequest      = (gift_sel == 2'd3 && (RGBout != TRANSPARENT_ENCODING));

endmodule