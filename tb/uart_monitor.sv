class uart_monitor;

    mailbox #(uart_transaction) mon2sb;

    virtual uart_tb_if vif;


    function new(
        mailbox #(uart_transaction) mon2sb,
        virtual uart_tb_if vif
    );

        this.mon2sb = mon2sb;
        this.vif    = vif;

    endfunction


    task run();

        uart_transaction tr;

        forever begin

            /*
             * Wait for data to appear in RX FIFO.
             */

            wait(!vif.rx_empty);

            @(posedge vif.clk);

            vif.rx_read <= 1'b1;

            @(posedge vif.clk);

            tr = new();

            tr.data = vif.rx_data_out;

            vif.rx_read <= 1'b0;

            tr.display("MONITOR");

            mon2sb.put(tr);

        end

    endtask

endclass
