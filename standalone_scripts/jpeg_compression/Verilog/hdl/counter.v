module counter (
	input				clk_i,
	input				rst_ni,
	input 	[7:0]		img_pixel_i,
	output	[11:0]		DCT_pixel_o,
	input 				valid_i,
	output 				valid_o
);

reg [5:0]	pixel_count;

reg [7:0] 	pixel_block [0:63]; // RAM

always @(posedge clk_i or negedge rst_ni)
if (!rst_ni)	pixel_count  <= 0; else
if (valid_i)	begin
	pixel_count 		 	 <= pixel_count +1;
	pixel_block[pixel_count] <= img_pixel_i;	
end



endmodule


