module uart_fifo_assertions(
    input logic clk,
    input logic rst_n,

    input logic tx_write,
    input logic tx_full,

    input logic rx_read,
    input logic rx_empty
);


    /*
     * TX FIFO must not be written when full.
     */

    property no_write_when_full;

        @(posedge clk)
        tx_full |-> !tx_write;

    endproperty

    assert property(no_write_when_full)
        else $error("TX FIFO write attempted while FULL");


    /*
     * RX FIFO must not be read when empty.
     */

    property no_read_when_empty;

        @(posedge clk)
        rx_empty |-> !rx_read;

    endproperty

    assert property(no_read_when_empty)
        else $error("RX FIFO read attempted while EMPTY");


endmodule
