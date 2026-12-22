module uart_top #(
    parameter CLKS_PER_BIT = 16,
    parameter FIFO_ADDR_WIDTH = 4
)(
    input wire        clk,
    input wire        rst_n,

    /*
     * TX FIFO interface
     */
    input  wire [7:0] tx_data_in,
    input  wire       tx_write,
    output wire       tx_full,

    /*
     * RX FIFO interface
     */
    input  wire       rx_read,
    output wire [7:0] rx_data_out,
    output wire       rx_empty,

    /*
     * UART pins
     */
    output wire       tx,
    input  wire       rx
);

    wire [7:0] tx_fifo_data;
    wire       tx_fifo_empty;

    wire       tx_busy;

    wire [7:0] rx_uart_data;
    wire       rx_uart_valid;


    /*
     * TX ASYNC FIFO
     */

    async_fifo #(
        .DATA_WIDTH(8),
        .ADDR_WIDTH(FIFO_ADDR_WIDTH)
    ) tx_fifo (

        .wr_clk  (clk),
        .wr_rst_n(rst_n),
        .wr_en   (tx_write),
        .wr_data (tx_data_in),
        .full    (tx_full),

        .rd_clk  (clk),
        .rd_rst_n(rst_n),
        .rd_en   (!tx_fifo_empty && !tx_busy),
        .rd_data (tx_fifo_data),
        .empty   (tx_fifo_empty)

    );


    /*
     * UART TRANSMITTER
     */

    uart_tx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) transmitter (

        .clk       (clk),
        .rst_n     (rst_n),

        .data_in   (tx_fifo_data),
        .data_valid(!tx_fifo_empty && !tx_busy),

        .busy      (tx_busy),
        .tx        (tx)

    );


    /*
     * UART RECEIVER
     */

    uart_rx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) receiver (

        .clk       (clk),
        .rst_n     (rst_n),

        .rx        (rx),

        .data_out  (rx_uart_data),
        .data_valid(rx_uart_valid)

    );


    /*
     * RX ASYNC FIFO
     */

    async_fifo #(
        .DATA_WIDTH(8),
        .ADDR_WIDTH(FIFO_ADDR_WIDTH)
    ) rx_fifo (

        .wr_clk  (clk),
        .wr_rst_n(rst_n),
        .wr_en   (rx_uart_valid),
        .wr_data (rx_uart_data),
        .full    (),

        .rd_clk  (clk),
        .rd_rst_n(rst_n),
        .rd_en   (rx_read),
        .rd_data (rx_data_out),
        .empty   (rx_empty)

    );

endmodule
