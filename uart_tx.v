module uart_tx #(
	parameter integer datawidth=8,
	parameter integer stopbits =1
)(
	input wire clk,
	input wire rst_n,
	input wire baudtick,
	input wire tx_start,
	input wire [datawidth-1:0] tx_data,
	output reg tx,
	output reg tx_busy
);
localparam IDLE=2'd0;
localparam START=2'd1;
localparam DATA=2'd2;
localparam STOP=2'd3;

localparam BIT_W = $clog2(datawidth);

reg[1:0] state;
reg[BIT_W-1:0] bitcnt;
reg [3:0] stopcnt;
reg [datawidth-1:0] shiftreg;

always @(posedge clk or negedge rst_n)
begin
	if(!rst_n)begin
		state <=IDLE;
		bitcnt<=0;
		tx<=1'b1;
		tx_busy<=1'b0;
		stopcnt<=0;
	end
	else begin
		case(state)
		IDLE: begin
			tx<=1'b1;
			tx_busy<=1'b0;
			if(tx_start)begin
				shiftreg<=tx_data;
				tx_busy<=1'b1;
				state<=START;
			end
		end
		START: if(baudtick)begin
			tx=1'b0;
			bitcnt<=0;
			state<=DATA;
		end
		DATA: if(baudtick)begin
			tx<=shiftreg[0];
			shiftreg<= shiftreg>>1;
			if(bitcnt<=datawidth-1)
				state<=STOP;
			else
				bitcnt<=bitcnt+1'b1;
		end
		STOP: if(baudtick)begin
			tx<=1'b1;
			if(stopcnt == stopbits-1) begin
				stopcnt<=0;
				state<=IDLE;
			end else begin
				stopcnt<=stopcnt+1'b1;
			end
		end
		endcase 
	end
end
endmodule
