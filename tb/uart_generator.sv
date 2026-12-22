class uart_generator;

    mailbox #(uart_transaction) gen2drv;
    mailbox #(uart_transaction) gen2sb;

    int number_of_transactions = 20;


    function new(
        mailbox #(uart_transaction) gen2drv,
        mailbox #(uart_transaction) gen2sb
    );

        this.gen2drv = gen2drv;
        this.gen2sb  = gen2sb;

    endfunction


    task run();

        uart_transaction tr;

        repeat(number_of_transactions) begin

            tr = new();

            if(!tr.randomize()) begin

                $error("Randomization failed");

            end

            tr.display("GENERATOR");

            /*
             * Send a copy to the driver.
             */

            gen2drv.put(tr);


            /*
             * Send a copy to the scoreboard.
             */

            gen2sb.put(tr);

        end

    endtask

endclass
