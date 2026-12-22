class uart_driver;

    mailbox #(uart_transaction) gen2drv;

    virtual uart_tb_if vif;


    function new(
        mailbox #(uart_transaction) gen2drv,
        virtual uart_tb_if vif
    );

        this.gen2drv = gen2drv;
        this.vif     = vif;

    endfunction


    task run();

        uart_transaction tr;

        forever begin

            gen2drv.get(tr);

            tr.display("DRIVER");

            /*
             * Wait until TX FIFO is not full.
             */

            wait(!vif.tx_full);

            @(posedge vif.clk);

            vif.tx_data_in <= tr.data;
            vif.tx_write   <= 1'b1;

            @(posedge vif.clk);

            vif.tx_write <= 1'b0;

        end

    endtask

endclass
