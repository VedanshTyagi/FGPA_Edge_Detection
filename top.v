module line_buffer_3x3 #(
    parameter IMG_WIDTH = 512,
    parameter IMG_HEIGHT = 512
)(
    input clk,
    input rst,
    input [7:0] pixel_in,
    input pixel_valid,

    output reg [7:0] p1, p2, p3,
    output reg [7:0] p4, p5, p6,
    output reg [7:0] p7, p8, p9,
    output reg window_valid
);

// Two line buffers (store previous 2 rows)
reg [7:0] line1 [0:IMG_WIDTH-1];
reg [7:0] line2 [0:IMG_WIDTH-1];

// Column pointer/ row pointer
reg [$clog2(IMG_WIDTH):0] col;
reg [$clog2(IMG_HEIGHT):0] row;

// Shift registers for 3 columns (per row)
reg [7:0] r0_0, r0_1, r0_2;  // current row
reg [7:0] r1_0, r1_1, r1_2;  // line1
reg [7:0] r2_0, r2_1, r2_2;  // line2

integer i;

always @(posedge clk) begin
    if (rst) begin
        col <= 0;
        row <= 0;
        window_valid <= 0;

        // clear buffers
        for (i = 0; i < IMG_WIDTH; i = i + 1) begin
            line1[i] <= 0;
            line2[i] <= 0;
        end

        // clear shift registers
        {r0_0,r0_1,r0_2} <= 0;
        {r1_0,r1_1,r1_2} <= 0;
        {r2_0,r2_1,r2_2} <= 0;
    end else if (pixel_valid) begin
               
        if (col == IMG_WIDTH) begin
            p1 <= r2_1; p2 <= r2_2; p3 <= r2_2;
            p4 <= r1_1; p5 <= r1_2; p6 <= r1_2;
            p7 <= r0_1; p8 <= r0_2; p9 <= r0_2;
            if (row == 1) begin
                p1 <= r2_1; p2 <= r2_2; p3 <= r2_2;
                p4 <= r1_1; p5 <= r1_2; p6 <= r1_2;
                p7 <= r1_1; p8 <= r1_2; p9 <= 0; end
            col <= 0;
            row <= row + 1;
            window_valid <= 1; 
            // Shift current row
            r0_0 <= r0_1;
            r0_1 <= r0_2;
            r0_2 <= pixel_in;
    
            // Shift line1 row
            r1_0 <= r1_1;
            r1_1 <= r1_2;
            r1_2 <= line1[0];
    
            // Shift line2 row
            r2_0 <= r2_1;
            r2_1 <= r2_2;
            r2_2 <= line2[0];
    
            // Update line buffers
            line2[0] <= line1[0];
            line1[0] <= pixel_in; end

        else begin
            // Shift current row
            r0_0 <= r0_1;
            r0_1 <= r0_2;
            r0_2 <= pixel_in;
    
            // Shift line1 row
            r1_0 <= r1_1;
            r1_1 <= r1_2;
            r1_2 <= line1[col];
    
            // Shift line2 row
            r2_0 <= r2_1;
            r2_1 <= r2_2;
            r2_2 <= line2[col];
    
            // Update line buffers
            line2[col] <= line1[col];
            line1[col] <= pixel_in;
    
            
            // Window becomes valid after first 1st row
            if (col >= 2) begin
                p1 <= r2_0; p2 <= r2_1; p3 <= r2_2;
                p4 <= r1_0; p5 <= r1_1; p6 <= r1_2;
                p7 <= r0_0; p8 <= r0_1; p9 <= r0_2;
                if (row == 1) begin
                    p1 <= r1_0; p2 <= r1_1; p3 <= r1_2;
                    p4 <= r1_0; p5 <= r1_1; p6 <= r1_2;
                    p7 <= r0_0; p8 <= r0_1; p9 <= r0_2; end end
            else if (col == 1) begin
                p1 <= r2_1; p2 <= r2_1; p3 <= r2_2;
                p4 <= r1_1; p5 <= r1_1; p6 <= r1_2;
                p7 <= r0_1; p8 <= r0_1; p9 <= r0_2;
                if (row == 1) begin
                    p1 <= 0   ; p2 <= r1_1; p3 <= r1_2;
                    p4 <= r1_0; p5 <= r1_1; p6 <= r1_2;
                    p7 <= r0_0; p8 <= r0_1; p9 <= r0_2; end end
            window_valid <= 1; 
            col <= col + 1; end
            
    end
    else begin
        if (col == IMG_WIDTH) begin
            r0_0 <= r0_1;
            r0_1 <= r0_2;
    
            r1_0 <= r1_1;
            r1_1 <= r1_2;
    
            r2_0 <= r2_1;
            r2_1 <= r2_2; end
        else if (col == 1) begin
            r0_0 <= line2[0];
            r0_1 <= line2[0];
            r0_2 <= line2[col];
             
            r1_0 <= line1[0];
            r1_1 <= line1[0];
            r1_2 <= line1[col]; 
             
            r2_0 <= 0;
            r2_1 <= line1[0];
            r2_2 <= line1[col]; end
            
         else begin
            r0_0 <= r0_1;
            r0_1 <= r0_2;
            r0_2 <= line2[col];
    
            r1_0 <= r1_1;
            r1_1 <= r1_2;
            r1_2 <= line1[col];
    
            r2_0 <= r2_1;
            r2_1 <= r2_2;
            r2_2 <= line1[col]; end
            
         col <= col + 1;
         p1 <= r2_0; p2 <= r2_1; p3 <= r2_2;
         p4 <= r1_0; p5 <= r1_1; p6 <= r1_2;
         p7 <= r0_0; p8 <= r0_1; p9 <= r0_2; 
         window_valid <= 1; end
end

endmodule
