`timescale 1ns/1ps

module uart_tb;

    logic clk;

    uart_tb_if vif(clk);


    /*
     * DUT
     */

    uart_top #(
        .CLKS_PER_BIT(8),
        .FIFO_ADDR_WIDTH(4)
    ) dut (

        .clk        (clk),
        .rst_n      (vif.rst_n),

        .tx_data_in (vif.tx_data_in),
        .tx_write   (vif.tx_write),
        .tx_full    (vif.tx_full),

        .rx_read    (vif.rx_read),
        .rx_data_out(vif.rx_data_out),
        .rx_empty   (vif.rx_empty),

        .tx         (vif.tx),
        .rx         (vif.rx)

    );

    uart_fifo_assertions assertions (
    .clk      (clk),
    .rst_n    (vif.rst_n),
    .tx_write (vif.tx_write),
    .tx_full  (vif.tx_full),
    .rx_read  (vif.rx_read),
    .rx_empty (vif.rx_empty)
    );

    /*
     * UART loopback
     */

    assign vif.rx = vif.tx;


    /*
     * Clock
     */

    initial begin

        clk = 0;

        forever
            #5 clk = ~clk;

    end


    /*
     * Mailboxes
     */

    mailbox #(uart_transaction) gen2drv;
    mailbox #(uart_transaction) gen2sb;
    mailbox #(uart_transaction) mon2sb;


    /*
     * Verification components
     */

    uart_generator  generator;
    uart_driver     driver;
    uart_monitor    monitor;
    uart_scoreboard scoreboard;


    initial begin

        /*
         * Create mailboxes.
         */

        gen2drv = new();
        gen2sb  = new();
        mon2sb  = new();


        /*
         * Create components.
         */

        generator =
            new(gen2drv, gen2sb);

        driver =
            new(gen2drv, vif);

        monitor =
            new(mon2sb, vif);

        scoreboard =
            new(gen2sb, mon2sb);


        /*
         * Reset.
         */

        vif.rst_n      = 0;
        vif.tx_data_in = 0;
        vif.tx_write   = 0;
        vif.rx_read    = 0;


        repeat(5)
            @(posedge clk);

        vif.rst_n = 1;


        /*
         * Start verification components.
         */

        fork

            generator.run();
            driver.run();
            monitor.run();
            scoreboard.run();

        join_none


        /*
         * Allow enough time for transactions.
         */

        #50000;


        scoreboard.report();

        $finish;

    end


    /*
     * Waveform dump
     */

    initial begin

        $dumpfile("waves/uart.vcd");

        $dumpvars(0, uart_tb);

    end

endmodule
