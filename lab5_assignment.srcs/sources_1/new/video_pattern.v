`timescale 1ns / 1ps

module video_pattern #(
    parameter WIDTH = 640,
    parameter H_FP = 16,
    parameter H_PW = 96,
    parameter H_BP = 48,
    parameter H_TOT = WIDTH + H_FP + H_PW + H_BP,
    parameter H_bits = $clog2(H_TOT),
    parameter HEIGHT = 480,
    parameter V_FP = 10,
    parameter V_PW = 2,
    parameter V_BP = 33,
    parameter V_TOT = HEIGHT + V_FP + V_PW + V_BP,
    parameter V_bits = $clog2(V_TOT),
    parameter BORDER_WIDTH = 4
)(
    input wire iClk, iRst,
    input wire [H_bits-1:0] oCountH,
    input wire [V_bits-1:0] oCountV,
    input wire [9:0] iShape1X, iShape1Y,
    input wire [9:0] iShape2X, iShape2Y,
    input wire [5:0] iShapeSize,
    output wire [7:0] oBlue, oGreen, oRed,
    output wire oActive
);
    reg [7:0] r_oBlue, r_oGreen, r_oRed;
    reg r_oActive;

    // Keep the original one-clock video pipeline.
    always @(posedge iClk) begin
        r_oActive <= 1'b0;
        r_oRed <= 8'd0;
        r_oGreen <= 8'd0;
        r_oBlue <= 8'd0;

        if (!iRst && oCountH < WIDTH && oCountV < HEIGHT) begin
            r_oActive <= 1'b1;
            if (oCountH < BORDER_WIDTH || oCountH >= WIDTH - BORDER_WIDTH ||
                oCountV < BORDER_WIDTH || oCountV >= HEIGHT - BORDER_WIDTH) begin
                r_oRed <= 8'd255;
                r_oGreen <= 8'd255;
                r_oBlue <= 8'd255;
            end
            else if (oCountH >= iShape1X && oCountH < iShape1X + iShapeSize &&
                     oCountV >= iShape1Y && oCountV < iShape1Y + iShapeSize) begin
                r_oRed <= 8'd255;
            end
            else if (oCountH >= iShape2X && oCountH < iShape2X + iShapeSize &&
                     oCountV >= iShape2Y && oCountV < iShape2Y + iShapeSize) begin
                r_oGreen <= 8'd255;
            end
        end
    end

    assign oRed = r_oRed;
    assign oGreen = r_oGreen;
    assign oBlue = r_oBlue;
    assign oActive = r_oActive;
endmodule
