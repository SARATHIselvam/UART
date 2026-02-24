`timescale 1ns/1ps

module uart_top_tb;

parameter CLK_FREQ   = 50_000_000;
parameter BAUDRATE   = 115200;
parameter OVERSAMPLE = 16;
parameter DATAWIDTH  = 8;
parameter FIFO_DEPTH = 16;

reg clk;
reg rst_n;

reg  tx_wr_en;
reg  [DATAWIDTH-1:0] tx_din;
wire tx_full;

reg  rx_rd_en;
wire [DATAWIDTH-1:0] rx_dout;
wire rx_empty;

wire tx;
wire rx;

assign rx = tx;

uart_top #(
    .CLK_FREQ   (CLK_FREQ),
    .BAUDRATE   (BAUDRATE),
    .OVERSAMPLE (OVERSAMPLE),
    .DATAWIDTH  (DATAWIDTH),
    .FIFO_DEPTH (FIFO_DEPTH)
) dut (
    .clk        (clk),
    .rst_n      (rst_n),
    .rx         (rx),
    .tx         (tx),
    .tx_wr_en   (tx_wr_en),
    .tx_din     (tx_din),
    .tx_full    (tx_full),
    .rx_rd_en   (rx_rd_en),
    .rx_dout    (rx_dout),
    .rx_empty   (rx_empty)
);

always #10 clk = ~clk;

initial begin
    clk = 0;
    rst_n = 0;
    tx_wr_en = 0;
    rx_rd_en = 0;

    #100;
    rst_n = 1;

    repeat (2) @(posedge clk);

    tx_din = 8'h55; tx_wr_en = 1; @(posedge clk); tx_wr_en = 0;
    tx_din = 8'hA3; tx_wr_en = 1; @(posedge clk); tx_wr_en = 0;
    tx_din = 8'h7E; tx_wr_en = 1; @(posedge clk); tx_wr_en = 0;
    tx_din = 8'h00; tx_wr_en = 1; @(posedge clk); tx_wr_en = 0;
    tx_din = 8'hFF; tx_wr_en = 1; @(posedge clk); tx_wr_en = 0;

    #5_000_000;

    repeat (5) begin
        wait (!rx_empty);
        rx_rd_en = 1;
        @(posedge clk);
        rx_rd_en = 0;
    end

    #1000;
    $stop;
end

endmodule