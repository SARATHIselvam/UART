module uart_top #(
    parameter integer CLK_FREQ   = 50_000_000,
    parameter integer BAUDRATE   = 115200,
    parameter integer OVERSAMPLE = 16,
    parameter integer DATAWIDTH  = 8,
    parameter integer FIFO_DEPTH = 16
)(
    input  wire                   clk,
    input  wire                   rst_n,

    
    input  wire                   rx,
    output wire                   tx,

    input  wire                   tx_wr_en,
    input  wire [DATAWIDTH-1:0]   tx_din,
    output wire                   tx_full,

    input  wire                   rx_rd_en,
    output wire [DATAWIDTH-1:0]   rx_dout,
    output wire                   rx_empty
);

wire baudtick;

uart_baudgen #(
    .clk_freq  (CLK_FREQ),
    .baudrate  (BAUDRATE),
    .oversample(OVERSAMPLE)
) u_baudgen (
    .clk      (clk),
    .rst_n    (rst_n),
    .baudtick (baudtick)
);

wire [DATAWIDTH-1:0] rx_data;
wire                 rx_valid;

uart_rx #(
    .datawidth(DATAWIDTH)
) u_uart_rx (
    .clk       (clk),
    .rst_n     (rst_n),
    .baudtick  (baudtick),
    .rx        (rx),
    .rx_data   (rx_data),
    .rx_valid  (rx_valid)
);


uart_fifo #(
    .datawidth(DATAWIDTH),
    .depth    (FIFO_DEPTH)
) u_rx_fifo (
    .clk    (clk),
    .rst_n  (rst_n),
    .wr_en  (rx_valid),
    .rd_en  (rx_rd_en),
    .din    (rx_data),
    .dout   (rx_dout),
    .full   (),
    .empty  (rx_empty)
);


wire [DATAWIDTH-1:0] tx_fifo_dout;
wire                 tx_fifo_empty;
wire                 tx_fifo_rd;

uart_fifo #(
    .datawidth(DATAWIDTH),
    .depth    (FIFO_DEPTH)
) u_tx_fifo (
    .clk    (clk),
    .rst_n  (rst_n),
    .wr_en  (tx_wr_en),
    .rd_en  (tx_fifo_rd),
    .din    (tx_din),
    .dout   (tx_fifo_dout),
    .full   (tx_full),
    .empty  (tx_fifo_empty)
);


wire tx_busy;

assign tx_fifo_rd = (!tx_busy && !tx_fifo_empty);

uart_tx #(
    .datawidth(DATAWIDTH),
    .stopbits (1)
) u_uart_tx (
    .clk       (clk),
    .rst_n     (rst_n),
    .baudtick  (baudtick),
    .tx_start  (tx_fifo_rd),
    .tx_data   (tx_fifo_dout),
    .tx        (tx),
    .tx_busy   (tx_busy)
);

endmodule