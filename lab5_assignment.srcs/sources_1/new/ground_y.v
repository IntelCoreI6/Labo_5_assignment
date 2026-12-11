`timescale 1ns / 1ps

module ground_y (
    input  wire [9:0] iX,
    input  wire [34:0] iMap,
    output reg  [9:0] oGroundY
);

    wire [9:0] H0 = 320 + iMap[6:0];
    wire [9:0] H1 = 320 + iMap[13:7];
    wire [9:0] H2 = 320 + iMap[20:14];
    wire [9:0] H3 = 320 + iMap[27:21];
    wire [9:0] H4 = 320 + iMap[34:28];

    reg [9:0] left_y, right_y;
    reg [7:0] offset;
    reg [17:0] weighted_y;

    always @(*) begin
        if (iX < 160) begin
            left_y = H0;
            right_y = H1;
            offset = iX;
        end
        else if (iX < 320) begin
            left_y = H1;
            right_y = H2;
            offset = iX - 160;
        end
        else if (iX < 480) begin
            left_y = H2;
            right_y = H3;
            offset = iX - 320;
        end
        else if (iX < 640) begin
            left_y = H3;
            right_y = H4;
            offset = iX - 480;
        end
        else begin
            left_y = H4;
            right_y = H4;
            offset = 0;
        end

        weighted_y = left_y * (8'd160 - offset)
                   + right_y * offset;

        oGroundY = weighted_y / 160;
    end

endmodule