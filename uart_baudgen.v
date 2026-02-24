module uart_baudgen #(
	parameter integer clk_freq = 50_000_000,
	parameter integer baudrate = 115200,
	parameter integer oversample = 16
)
(
	input wire clk,
	input wire rst_n,
	output reg baudtick
);

localparam integer divisor = clk_freq/(baudrate*oversample);
localparam integer cnt_w= $clog2(divisor);

reg [cnt_w-1:0] counter;
always @(posedge clk or negedge rst_n)begin

	if(!rst_n) begin
		counter <=0;
		baudtick<=1'b0;
	end
	else begin
		if(counter == divisor -1) begin
			counter<=0;
			baudtick<=1'b1;
		end else begin
			counter<=counter +1'b1;
			baudtick<=1'b0;
		end
	end
end
endmodule
