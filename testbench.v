`timescale 1ns/1ps

module tb_sobel;

reg clk;
reg rst;

// Pixel stream outputs
wire [7:0] pixel;
wire pixel_valid;
wire frame_done;

// Line buffer outputs (3x3 window)
wire [7:0] p1,p2,p3,p4,p5,p6,p7,p8,p9;
wire window_valid;

// Output file
integer file;

// Clock generation (100MHz → 10ns period)
always #5 clk = ~clk;

// ============================
// Instantiate Pixel Stream
// ============================
pixel_stream #(
    .IMG_WIDTH(64),
    .IMG_HEIGHT(64)
) ps (
    .clk(clk),
    .rst(rst),
    .pixel_out(pixel),
    .pixel_valid(pixel_valid),
    .frame_done(frame_done)
);

// ============================
// Instantiate Line Buffer
// ============================
line_buffer_3x3 #(
    .IMG_WIDTH(64)
) lb (
    .clk(clk),
    .rst(rst),
    .pixel_in(pixel),
    .pixel_valid(pixel_valid),

    .p1(p1), .p2(p2), .p3(p3),
    .p4(p4), .p5(p5), .p6(p6),
    .p7(p7), .p8(p8), .p9(p9),

    .window_valid(window_valid)
);

// ============================
// Testbench Control
// ============================
initial begin
    // Initialize
    clk = 0;
    rst = 1;

    // Open output file
    file = $fopen("window_output.txt", "w");

    // Reset pulse
    #20;
    rst = 0;

    // Run simulation long enough
    #100000;

    $fclose(file);
    $stop;
end

// ============================
// Capture Output
// ============================
always @(posedge clk) begin
    if (window_valid) begin
        $fwrite(file,
        "%d %d %d  %d %d %d  %d %d %d\n",
        p1,p2,p3,
        p4,p5,p6,
        p7,p8,p9
        );
    end
end

endmodule