interface uart_tb_if(input logic clk);

    logic rst_n;

    logic [7:0] tx_data_in;
    logic       tx_write;
    logic       tx_full;

    logic       rx_read;
    logic [7:0] rx_data_out;
    logic       rx_empty;

    logic tx;
    logic rx;

endinterface
