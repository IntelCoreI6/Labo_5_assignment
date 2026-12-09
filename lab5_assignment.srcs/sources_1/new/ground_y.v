`timescale 1ns / 1ps

module ground_y (
    input  wire [9:0] iX,
    input  wire [34:0] iMap,
    output reg  [9:0] oGroundY
);
    wire [9:0] H0 = 10'd320 + iMap[6:0];
    wire [9:0] H1 = 10'd320 + iMap[13:7];
    wire [9:0] H2 = 10'd320 + iMap[20:14];
    wire [9:0] H3 = 10'd320 + iMap[27:21];
    wire [9:0] H4 = 10'd320 + iMap[34:28];
    reg [9:0] left_y;
    reg [9:0] right_y;
    reg [7:0] offset;
    reg [17:0] weighted_y;
    always @(*) begin
        if (iX < 160) begin
            left_y  = H0;
            right_y = H1;
            offset  = iX;
        end
        else if (iX < 320) begin
            left_y  = H1;
            right_y = H2;
            offset  = iX - 160;
        end
        else if (iX < 480) begin
            left_y  = H2;
            right_y = H3;
            offset  = iX - 320;
        end
        else if (iX < 640) begin
            left_y  = H3;
            right_y = H4;
            offset  = iX - 480;
        end
        else begin
            left_y  = H4;
            right_y = H4;
            offset  = 0;
        end
        weighted_y =
            left_y * (8'd160 - offset)
            + right_y * offset;
        oGroundY = weighted_y / 160;
    end
endmodule

module terrain_generator (
    input wire iClk,
    input wire iRst,
    output reg [34:0] oMap = {7'd60, 7'd20, 7'd60, 7'd20, 7'd60}
);
    
    // Random number generate
    reg [31:0] lfsr = 32'hACE12345; 
    reg prev_rst = 0;
    wire feedback;
    wire new_game;
    assign feedback = lfsr[31] ^ lfsr[21] ^ lfsr[1]  ^ lfsr[0];
    
    function [6:0] random_height;
        input [6:0] value;
        begin
            random_height = (value * 81) / 128;
        end
    endfunction

    // Generate five terrain height offsets
    wire [6:0] h0, h1, h2, h3, h4;
    wire [34:0] new_map;
    assign h0 = random_height(lfsr[6:0]);
    assign h1 = random_height(lfsr[13:7]);
    assign h2 = random_height(lfsr[19:13]);
    assign h3 = random_height(lfsr[25:19]);
    assign h4 = random_height(lfsr[31:25]);
    assign new_map = {h4, h3, h2, h1, h0};
    assign new_game = iRst && !prev_rst;
    always @(posedge iClk) begin
        lfsr <= {lfsr[30:0], feedback};
        prev_rst <= iRst;
        if (new_game) begin
            if (new_map == oMap) begin
                if (h0 == 80)
                    oMap <= {h4, h3, h2, h1, 7'd79};
                else
                    oMap <= {h4, h3, h2, h1, h0 + 7'd1};
            end
            else begin
                oMap <= new_map;
            end
        end
    end
endmodule
