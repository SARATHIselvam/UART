module uart_rx #(
	parameter integer datawidth = 8
)(
	input wire clk,
	input wire rst_n,
	input wire baudtick,
	input wire rx,
	output reg [datawidth-1:0]rx_data,
	output reg rx_valid
	
);

localparam IDLE=2'd0;
localparam START=2'd1;
localparam DATA=2'd2;
localparam STOP=2'd3;

localparam BIT_W = $clog2(datawidth);

reg[1:0] state;
reg[BIT_W-1:0] bitcnt;
reg [3:0] samplecnt;
reg [datawidth-1:0] shiftreg;

always @(posedge clk or negedge rst_n)
begin
	if(!rst_n)begin
		state<=IDLE;
		rx_valid<=1'b0;
	end else begin
		rx_valid<=1'b0;
		if (baudtick) begin
			case(state)
			IDLE: begin
				if(!rx) begin
					samplecnt<=0;
					state<=START;
				end
			end
			START: begin
				if(samplecnt == 7)begin
					if(!rx)begin
						bitcnt<=0;
						samplecnt<=0;
						state<=DATA;
					end
					else begin
						state<=IDLE;
					end
				end
				else begin
					samplecnt<=samplecnt+1'b1;
				end
			end
			DATA: begin
                if (samplecnt == 15) begin
                    shiftreg[bitcnt] <= rx;
                    samplecnt <= 0;
                    if (bitcnt == datawidth-1)
                        state <= STOP;
                    else
                        bitcnt <= bitcnt + 1'b1;
                end else
                    samplecnt <= samplecnt + 1'b1;
            end

            STOP: begin
                if (samplecnt == 15) begin
                    rx_data  <= shiftreg;
                    rx_valid <= 1'b1;
                    state    <= IDLE;
                end else
                    samplecnt <= samplecnt + 1'b1;
            end

			endcase
		end
	end
end
endmodule 