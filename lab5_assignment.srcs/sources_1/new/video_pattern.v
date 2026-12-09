`timescale 1ns / 1ps

module video_pattern #(
    parameter WIDTH = 640,
    parameter H_FP = 16,
    parameter H_PW = 96,
    parameter H_BP = 48,
    parameter H_TOT = WIDTH + H_FP + H_PW + H_BP,
    parameter H_bits = $clog2(H_TOT), // $clog2 returns the ceiling of log_2

    parameter HEIGHT = 480,
    parameter V_FP = 10,
    parameter V_PW = 2,
    parameter V_BP = 33,
    parameter V_TOT = HEIGHT + V_FP + V_PW + V_BP,
    parameter V_bits = $clog2(V_TOT)
    )(
    input wire iClk, iRst,
    input wire [34:0] iMap,
    input wire [H_bits-1:0] oCountH,
    input wire [V_bits-1:0] oCountV,
    input wire [9:0] iShape1X, iShape1Y, iTurret1X, iTurret1Y, iBullet1X, iBullet1Y,
    input wire [9:0] iShape2X, iShape2Y, iTurret2X, iTurret2Y, iBullet2X, iBullet2Y,
    input wire [5:0] iShapeSize,
    input wire iBullet1Visible, iBullet2Visible,
    input wire iHit1, iHit2,
    output wire [7:0] oBlue,
    output wire [7:0] oGreen,
    output wire [7:0] oRed,
    output wire oActive
    );
    reg [7:0] r_oBlue;
    reg [7:0] r_oGreen;
    reg [7:0] r_oRed;
    
    // Tank blinking after a hit
    localparam BLINK_HALF = 12_500_000;
    localparam BLINK_TOTAL = 37_500_000;

    reg [25:0] blinkTimer1;
    reg [25:0] blinkTimer2;
    wire hideTank1, hideTank2;

    always @(posedge iClk) begin
        if (iRst) begin
            blinkTimer1 <= 0;
            blinkTimer2 <= 0;
        end
        else begin
            if (iHit1)
                blinkTimer1 <= BLINK_TOTAL;
            else if (blinkTimer1 > 0)
                blinkTimer1 <= blinkTimer1 - 1;
            if (iHit2)
                blinkTimer2 <= BLINK_TOTAL;
            else if (blinkTimer2 > 0)
                blinkTimer2 <= blinkTimer2 - 1;
        end
    end

    assign hideTank1 = (blinkTimer1 > 0) && ((blinkTimer1 > 2 * BLINK_HALF) || (blinkTimer1 <= BLINK_HALF));
    assign hideTank2 = (blinkTimer2 > 0) && ((blinkTimer2 > 2 * BLINK_HALF) || (blinkTimer2 <= BLINK_HALF));

    
    reg r_oActive;
    wire [9:0] rGroundY;
    ground_y ground_y_inst(.iX(oCountH), .iMap(iMap), .oGroundY(rGroundY));
    
    always @(posedge iClk) begin
        if ((oCountH < WIDTH) && (oCountV < HEIGHT)) begin  // <!!! anders tel je 1 pixel te veel <== beginnen tellen van nul
        // active writing gebied
            r_oActive <= 1;
            if (!hideTank1 && (oCountH >= iShape1X && oCountH < iShape1X + iShapeSize) && (oCountV >= iShape1Y && oCountV < iShape1Y + iShapeSize/2)) begin
                r_oRed <= 255;
                r_oGreen <= 0;
                r_oBlue <= 255;   
            end
                else if (!hideTank2 && (oCountH >= iShape2X && oCountH < iShape2X + iShapeSize) && (oCountV >= iShape2Y && oCountV < iShape2Y + iShapeSize/2)) begin
                r_oRed <= 0;
                r_oGreen <= 255;
                r_oBlue <= 0;   
            end
            else if (!hideTank1 && (oCountH >= iTurret1X && oCountH < iTurret1X + 6) &&
                     (oCountV >= iTurret1Y && oCountV < iTurret1Y + 6)) begin
                r_oRed   <= 150;
                r_oGreen <= 150;
                r_oBlue  <= 255;
            end
            else if (!hideTank2 && (oCountH >= iTurret2X && oCountH < iTurret2X + 6) &&
                     (oCountV >= iTurret2Y && oCountV < iTurret2Y + 6)) begin
                r_oRed   <= 150;
                r_oGreen <= 255;
                r_oBlue  <= 150;
            end
            else if (iBullet1Visible && (oCountH >= iBullet1X && oCountH < iBullet1X + 5) &&
                     (oCountV >= iBullet1Y && oCountV < iBullet1Y + 5)) begin
                r_oRed   <= 255;
                r_oGreen <= 0;
                r_oBlue  <= 0;
            end
            else if (iBullet2Visible && (oCountH >= iBullet2X && oCountH < iBullet2X + 5) &&
                     (oCountV >= iBullet2Y && oCountV < iBullet2Y + 5)) begin
                r_oRed   <= 255;
                r_oGreen <= 0;
                r_oBlue  <= 0;
            end
            
            else if (oCountV >= rGroundY) begin // ground
                r_oRed   <= 203;
                r_oGreen <= 189;
                r_oBlue  <= 147;
            end
           else begin
                r_oRed <= 0;
                r_oGreen <= 0;
                r_oBlue <= 0;
           
           end
            if (oCountH < 4 || oCountH >= WIDTH - 4 || oCountV < 4 || oCountV >= HEIGHT - 4)
                {r_oRed, r_oGreen, r_oBlue} <= 24'hFFFFFF;
        end
        else begin
            r_oActive <= 0;
            r_oRed <= 0;
            r_oGreen <= 0;
            r_oBlue <= 0;
        end
            
    end

    
    
    assign oRed = r_oRed;
    assign oGreen = r_oGreen;
    assign oBlue = r_oBlue;
    assign oActive = r_oActive;
    
    
    
endmodule
