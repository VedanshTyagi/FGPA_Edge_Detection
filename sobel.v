module sobel_compute (
    input clk,
    input rst,
    input window_valid,

    input [7:0] p1, p2, p3,
    input [7:0] p4, p5, p6,
    input [7:0] p7, p8, p9,

    output reg [7:0] edge_out,
    output reg       edge_valid
);

parameter THRESHOLD = 100;

// FIX (Bug 1): use combinational wires so all stages
// see the current-cycle values, not the registered ones.
wire signed [10:0] gx_w =
    -$signed({1'b0,p1}) + $signed({1'b0,p3})
    - ($signed({1'b0,p4}) <<< 1) + ($signed({1'b0,p6}) <<< 1)
    - $signed({1'b0,p7}) + $signed({1'b0,p9});

wire signed [10:0] gy_w =
    -$signed({1'b0,p1}) - ($signed({1'b0,p2}) <<< 1) - $signed({1'b0,p3})
    + $signed({1'b0,p7} ) + ($signed({1'b0,p8}) <<< 1) + $signed({1'b0,p9});

wire [10:0] abs_gx_w   = gx_w[10] ? -gx_w : gx_w;
wire [10:0] abs_gy_w   = gy_w[10] ? -gy_w : gy_w;
wire [11:0] grad_mag_w = abs_gx_w + abs_gy_w;

always @(posedge clk) begin
    if (rst) begin
        edge_out   <= 0;
        edge_valid <= 0;
    end else if (window_valid) begin
        edge_out   <= (grad_mag_w > THRESHOLD) ? 8'd255 : 8'd0;
        edge_valid <= 1;
    end else begin
        edge_out   <= 0;
        edge_valid <= 0;
    end
end

endmodule