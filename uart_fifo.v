module uart_fifo
#(
    parameter integer datawidth = 8,
    parameter integer depth      = 16
)
(
    input  wire                   clk,
    input  wire                   rst_n,
    input  wire                   wr_en,
    input  wire                   rd_en,
    input  wire [datawidth-1:0]  din,
    output reg  [datawidth-1:0]  dout,
    output wire                   full,
    output wire                   empty
);

localparam ADDR_W = $clog2(depth);

reg [datawidth-1:0] mem [0:depth-1];
reg [ADDR_W:0] wr_ptr, rd_ptr;

assign full  = (wr_ptr - rd_ptr) == depth;
assign empty = (wr_ptr == rd_ptr);

always @(posedge clk) begin
    if (wr_en && !full)
        mem[wr_ptr[ADDR_W-1:0]] <= din;
end

always @(posedge clk) begin
    if (rd_en && !empty)
        dout <= mem[rd_ptr[ADDR_W-1:0]];
end

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        wr_ptr <= 0;
        rd_ptr <= 0;
    end else begin
        if (wr_en && !full)
            wr_ptr <= wr_ptr + 1'b1;
        if (rd_en && !empty)
            rd_ptr <= rd_ptr + 1'b1;
    end
end

endmodule