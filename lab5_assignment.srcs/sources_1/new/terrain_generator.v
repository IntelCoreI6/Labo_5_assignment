`timescale 1ns / 1ps

module terrain_generator (
    input wire iClk, iRst,
    output reg [34:0] oMap = {7'd60, 7'd20, 7'd60, 7'd20, 7'd60}
    );

    reg [31:0] rLfsr = 32'hACE12345;
    reg rPrevRst = 0;

    function [6:0] random_height;
        input [6:0] value;
        begin
            random_height = (value * 81) / 128;
        end
    endfunction

    always @(posedge iClk) begin
        rLfsr <= {rLfsr[30:0],
                  rLfsr[31] ^ rLfsr[21] ^ rLfsr[1] ^ rLfsr[0]};

        rPrevRst <= iRst;

        if (iRst && !rPrevRst) begin
            oMap <= {random_height(rLfsr[31:25]),
                     random_height(rLfsr[25:19]),
                     random_height(rLfsr[19:13]),
                     random_height(rLfsr[13:7]),
                     random_height(rLfsr[6:0])};
        end
    end
endmodule
