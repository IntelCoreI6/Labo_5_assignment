`timescale 1ns / 1ps

module shapeFSM #(
    parameter CLK_FREQ = 25_000_000,
    parameter WIDTH = 640,
    parameter HEIGHT = 480,
    parameter SHAPE_SIZE = 60,
    parameter BORDER_WIDTH = 4,
    parameter MOVE_STEP = 10,
    parameter UPDATE_CYCLES = 800 * 525
)(
    input wire iClk, iRst,
    input wire iPushUp, iPushDown, iPushLeft, iPushRight,
    output wire [9:0] oShapeX, oShapeY
);
    localparam sInit = 3'b000;
    localparam sIdle = 3'b001;
    localparam sPushUp = 3'b010;
    localparam sPushDown = 3'b011;
    localparam sPushLeft = 3'b100;
    localparam sPushRight = 3'b101;

    // The entire square stays inside the visible border.
    localparam integer X_MIN = BORDER_WIDTH;
    localparam integer Y_MIN = BORDER_WIDTH;
    localparam integer X_MAX = WIDTH - BORDER_WIDTH - SHAPE_SIZE;
    localparam integer Y_MAX = HEIGHT - BORDER_WIDTH - SHAPE_SIZE;
    localparam integer X_INIT = (WIDTH - SHAPE_SIZE) / 2;
    localparam integer Y_INIT = (HEIGHT - SHAPE_SIZE) / 2;

    reg [2:0] rFSM_current, wFSM_next;
    reg [9:0] r_oShapeX, r_oShapeY;

    always @(posedge iClk) begin
        if (iRst)
            rFSM_current <= sInit;
        else
            rFSM_current <= wFSM_next;
    end

    always @(*) begin
        wFSM_next = sInit;
        case (rFSM_current)
            sInit: wFSM_next = sIdle;
            sIdle: begin
                if (iPushUp)         wFSM_next = sPushUp;
                else if (iPushDown)  wFSM_next = sPushDown;
                else if (iPushLeft)  wFSM_next = sPushLeft;
                else if (iPushRight) wFSM_next = sPushRight;
                else                wFSM_next = sIdle;
            end
            sPushUp:    wFSM_next = iPushUp    ? sPushUp    : sIdle;
            sPushDown:  wFSM_next = iPushDown  ? sPushDown  : sIdle;
            sPushLeft:  wFSM_next = iPushLeft  ? sPushLeft  : sIdle;
            sPushRight: wFSM_next = iPushRight ? sPushRight : sIdle;
            default:    wFSM_next = sInit;
        endcase
    end

    wire wPulse;
    wire wTimerEn = (rFSM_current == sPushUp) ||
                    (rFSM_current == sPushDown) ||
                    (rFSM_current == sPushLeft) ||
                    (rFSM_current == sPushRight);

    timer_1s #(
        .CLK_FREQ(UPDATE_CYCLES)
    ) timer_inst (
        .iClk(iClk), .iRst(iRst), .iEn(wTimerEn), .oQ(wPulse)
    );

    always @(posedge iClk) begin
        if (iRst || rFSM_current == sInit) begin
            r_oShapeX <= X_INIT;
            r_oShapeY <= Y_INIT;
        end
        else if (wPulse) begin
            case (rFSM_current)
                sPushUp:
                    if (r_oShapeY >= Y_MIN + MOVE_STEP)
                        r_oShapeY <= r_oShapeY - MOVE_STEP;
                    else
                        r_oShapeY <= Y_MIN;
                sPushDown:
                    if (r_oShapeY + MOVE_STEP <= Y_MAX)
                        r_oShapeY <= r_oShapeY + MOVE_STEP;
                    else
                        r_oShapeY <= Y_MAX;
                sPushLeft:
                    if (r_oShapeX >= X_MIN + MOVE_STEP)
                        r_oShapeX <= r_oShapeX - MOVE_STEP;
                    else
                        r_oShapeX <= X_MIN;
                sPushRight:
                    if (r_oShapeX + MOVE_STEP <= X_MAX)
                        r_oShapeX <= r_oShapeX + MOVE_STEP;
                    else
                        r_oShapeX <= X_MAX;
                default: begin end
            endcase
        end
    end

    assign oShapeX = r_oShapeX;
    assign oShapeY = r_oShapeY;
endmodule
