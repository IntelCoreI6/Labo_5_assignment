`timescale 1ns / 1ps

module shapeFSM #(
    parameter CLK_FREQ = 25_000_000,
    parameter start_x = 290
    )
    (
    input  wire iClk, iRst, 
    input  wire [5:0] iShapeSize,
    input  wire [34:0] iMap,
    input  wire [9:0] iEnemyX, iEnemyY,
    input  wire iPushUp, iPushDown, iPushLeft, iPushRight, iPushShoot,
    output wire [9:0] oShapeX, oShapeY,
    output wire [7:0] oTurretAngle,
    output wire [9:0] oTurretX, oTurretY,
    output wire [9:0] oBulletX, oBulletY,
    output wire oBulletVisible,
    output reg oHit
    );
        
    localparam sInit    = 3'b000;
    localparam sIdle    = 3'b001;
    localparam sPushUp    = 3'b010;
    localparam sPushDown  = 3'b011;
    localparam sPushLeft    = 3'b100;
    localparam sPushRight  = 3'b101;
    localparam sPushShoot  = 3'b111;
  
    localparam [9:0] increase = 1;
  
    reg[2:0] rFSM_current, wFSM_next;
    wire wPushUp, wPushDown, wPushLeft, wPushRight, wPushShoot;


    Debounce_Switch deb_up    (.i_Clk(iClk), .i_Switch(iPushUp),    .o_Switch(wPushUp));
    Debounce_Switch deb_down  (.i_Clk(iClk), .i_Switch(iPushDown),  .o_Switch(wPushDown));
    Debounce_Switch deb_left  (.i_Clk(iClk), .i_Switch(iPushLeft),  .o_Switch(wPushLeft));
    Debounce_Switch deb_right (.i_Clk(iClk), .i_Switch(iPushRight), .o_Switch(wPushRight));
    Debounce_Switch deb_shoot (.i_Clk(iClk), .i_Switch(iPushShoot), .o_Switch(wPushShoot));
  

    always @(posedge iClk)
    begin
        if (iRst == 1)
            rFSM_current <= sInit;
        else
            rFSM_current <= wFSM_next;
    end
  

  always @(*)
  begin
    case (rFSM_current)
    
      sInit:    wFSM_next = sIdle;
      sIdle:      begin
                    if (wPushUp == 1)
                        wFSM_next = sPushUp;
                    else if (wPushDown == 1)
                        wFSM_next = sPushDown;
                    else if (wPushLeft == 1)
                        wFSM_next = sPushLeft;
                    else if (wPushRight == 1)
                        wFSM_next = sPushRight;
                    else if (wPushShoot == 1)
                        wFSM_next = sPushShoot;
                    else
                        wFSM_next = sIdle;
                  end
                  
                  
      sPushUp:    if (wPushUp == 1)
                        wFSM_next = sPushUp;
                  else
                        wFSM_next = sIdle;
                    
      sPushDown:  if (wPushDown == 1)
                        wFSM_next = sPushDown;
                  else
                        wFSM_next = sIdle;
                    
      sPushLeft:  if (wPushLeft == 1)
                        wFSM_next = sPushLeft;
                  else
                        wFSM_next = sIdle;
                    
      sPushRight: if (wPushRight == 1)
                        wFSM_next = sPushRight;
                  else
                        wFSM_next = sIdle;
      sPushShoot: if (wPushShoot == 1)
                        wFSM_next = sPushShoot;
                  else 
                        wFSM_next = sIdle;
   
      default: wFSM_next = sInit;
    endcase
  end
 


  wire wFramePulse;

  reg  [9:0] r_oShapeX;  

  reg  [7:0] r_oTurretAngle;
  reg  [9:0] r_oTurretX, r_oTurretY;
   
  wire [9:0] oGroundY;
  wire [9:0] TankCenterX =  r_oShapeX + iShapeSize/2;


                  
  timer_1s #(
    .CLK_FREQ(800 * 525) // for updating once per frame each, one pixel per clock cyle => H_TOT*V_TOT = total amount of cycles per frame
  ) timer_inst (
    .iClk(iClk),
    .iRst(iRst),
    .iEn(1),
    .oQ(wFramePulse)
  );
  reg signed [7:0] vx_lut [0:180];
  reg signed [7:0] vy_lut [0:180];

  initial begin
        $readmemh("vx_lut.mem", vx_lut);
        $readmemh("vy_lut.mem", vy_lut);
  end
  reg rBulletActive;
  reg signed [10:0] r_oBulletX, r_oBulletY; // singed => so it can go above the screen and come back
  reg signed [10:0] rVx, rVy;
  wire wHit = rBulletActive &&
              (r_oBulletX >= 0) && (r_oBulletY >= 0) &&
              (r_oBulletX + 4 >= iEnemyX) &&
              (r_oBulletX < iEnemyX + iShapeSize) &&
              (r_oBulletY + 4 >= iEnemyY) &&
              (r_oBulletY < iEnemyY + iShapeSize / 2);
  
  ground_y ground_y_inst(.iX(TankCenterX), .iMap(iMap), .oGroundY(oGroundY));
  
  
  
  always @(posedge iClk)
  begin
      oHit <= 0;
    if (rFSM_current == sInit) begin
        r_oShapeX <= start_x;
        r_oTurretAngle <= 40;
        r_oBulletX <= 0;
        r_oBulletY <= 0;
        rVx <= 0;
        rVy <= 0;
        rBulletActive <= 0;
        
    end
   
    else if (wFramePulse) begin
        
        if (rFSM_current == sIdle) begin
            r_oShapeX <= r_oShapeX;
        end
        
        else if (rFSM_current == sPushShoot) begin
            rBulletActive <= 1;
        end
        else if (rFSM_current == sPushUp) begin
            if (r_oTurretAngle + 20 <= 180)
                r_oTurretAngle <= r_oTurretAngle + 1; // reversed from intuition because y is counted from the top, 4 ==> this is the bodrer
    
        end
        
        else if (rFSM_current == sPushDown) begin
                if (r_oTurretAngle >= 20)
                    r_oTurretAngle <= r_oTurretAngle - 1;
    
        end
        // bordersize = 4 
        else if (rFSM_current == sPushLeft) begin
                if (r_oShapeX >= 4 + increase)
                    r_oShapeX <= r_oShapeX - increase;
        end
        else if (rFSM_current == sPushRight) begin
                if (r_oShapeX + increase <= 606) 
                    r_oShapeX <=  r_oShapeX + increase;
        end

        if (rFSM_current == sPushShoot) begin
            r_oBulletX <= r_oTurretX;
            r_oBulletY <= r_oTurretY;
            rVx      <= vx_lut[r_oTurretAngle];
            rVy      <= vy_lut[r_oTurretAngle];
        end
        
        else if (rBulletActive) begin
            if (wHit) begin
                oHit <= 1;
                rBulletActive <= 0;
            end
            else if ((r_oBulletX < 0) || (r_oBulletX >= 640) || (r_oBulletY >= 480)) begin
                rBulletActive <= 0;
            end
            else begin
                r_oBulletX <= r_oBulletX + rVx;
                r_oBulletY <= r_oBulletY + rVy;
                rVy <= rVy + 1;
            end
        end
        else begin
                r_oBulletX <= r_oTurretX;
                r_oBulletY <= r_oTurretY;
        
        end

        

    end
    r_oTurretX <= TankCenterX + 18 - (r_oTurretAngle / 5);
    if (r_oTurretAngle <= 90)
        r_oTurretY <= oShapeY - (r_oTurretAngle / 5);
    else
        r_oTurretY <= oShapeY - ((180 - r_oTurretAngle) / 5);
        
    
    
end
    assign oShapeX = r_oShapeX;
    assign oShapeY = oGroundY - (iShapeSize / 2);
    
    assign oTurretAngle = r_oTurretAngle;
    assign oTurretX     = r_oTurretX;
    assign oTurretY     = r_oTurretY;
    assign oBulletX = r_oBulletX[9:0]; // removing the bits that are for signed numbers
    assign oBulletY = r_oBulletY[9:0];
    assign oBulletVisible = rBulletActive &&
                        (r_oBulletX >= 0) && (r_oBulletX < 640) &&
                        (r_oBulletY >= 0) && (r_oBulletY < 480);
endmodule

