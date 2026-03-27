module pixel_stream #(
    parameter IMG_WIDTH  = 512,
    parameter IMG_HEIGHT = 512
)(
    input clk,
    input rst,

    output reg [7:0] pixel_out,
    output reg pixel_valid,
    output reg frame_done
);

localparam IMG_SIZE = IMG_WIDTH * IMG_HEIGHT;

// Memory to store image
reg [7:0] image_mem [0:IMG_SIZE-1];

// Pixel index
reg [$clog2(IMG_SIZE):0] index;

// Optional: row/column tracking (useful later)
reg [$clog2(IMG_WIDTH)-1:0] col;
reg [$clog2(IMG_HEIGHT)-1:0] row;

// Load image from file
initial begin
    $readmemh("image.mem", image_mem);
end

always @(posedge clk) begin
    if (rst) begin
        index       <= 0;
        pixel_out   <= 0;
        pixel_valid <= 0;
        frame_done  <= 0;
        row         <= 0;
        col         <= 0;
    end else begin
        // Output current pixel
        pixel_out   <= image_mem[index];
        pixel_valid <= 1;

        // Update index
        if (index < IMG_SIZE - 1) begin
            index <= index + 1;
            frame_done <= 0;
        end else begin
            index <= 0;          // loop (or stop if you want)
            frame_done <= 1;
        end

        // Track row/column (optional but useful)
        if (col == IMG_WIDTH - 1) begin
            col <= 0;
            if (row == IMG_HEIGHT - 1)
                row <= 0;
            else
                row <= row + 1;
        end else begin
            col <= col + 1;
        end
    end
end

endmodule