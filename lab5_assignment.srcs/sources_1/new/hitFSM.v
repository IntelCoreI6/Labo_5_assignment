`timescale 1ns / 1ps

module hitFSM #(
    parameter CLK_FREQ = 25_000_000
    )(
    input wire iClk, iRst, iHit,
    output wire oHide
    );

    localparam sIdle  = 2'b00;
    localparam sHide1 = 2'b01;
    localparam sShow  = 2'b10;
    localparam sHide2 = 2'b11;

    reg [1:0] rState;
    wire wToggle;
    wire wToggleRst = iRst || (rState == sIdle);

    toggle #(
        .CLK_FREQ(CLK_FREQ / 2)
    ) toggle_inst (
        .iClk(iClk),
        .iRst(wToggleRst),
        .iEn(1'b1),
        .oToggle(wToggle)
    );

    always @(posedge iClk) begin
        if (iRst)
            rState <= sIdle;
        else begin
            case (rState)
                sIdle:  if (iHit)
                            rState <= sHide1;

                sHide1: if (wToggle)
                            rState <= sShow;

                sShow:  if (!wToggle)
                            rState <= sHide2;

                sHide2: if (wToggle)
                            rState <= sIdle;

                default: rState <= sIdle;
            endcase
        end
    end

    assign oHide = (rState == sHide1) || (rState == sHide2);

endmodule
