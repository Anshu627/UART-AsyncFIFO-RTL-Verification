class uart_scoreboard;

    mailbox #(uart_transaction) gen2sb;
    mailbox #(uart_transaction) mon2sb;

    uart_transaction expected_tr;
    uart_transaction actual_tr;

    int pass_count = 0;
    int fail_count = 0;


    function new(
        mailbox #(uart_transaction) gen2sb,
        mailbox #(uart_transaction) mon2sb
    );

        this.gen2sb = gen2sb;
        this.mon2sb = mon2sb;

    endfunction


    task run();

        forever begin

            gen2sb.get(expected_tr);

            mon2sb.get(actual_tr);

            if(expected_tr.data == actual_tr.data) begin

                pass_count++;

                $display(
                    "[SCOREBOARD] PASS expected=%02h actual=%02h",
                    expected_tr.data,
                    actual_tr.data
                );

            end

            else begin

                fail_count++;

                $display(
                    "[SCOREBOARD] FAIL expected=%02h actual=%02h",
                    expected_tr.data,
                    actual_tr.data
                );

            end

        end

    endtask


    task report();

        $display("--------------------------------");
        $display("UART SCOREBOARD SUMMARY");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);
        $display("--------------------------------");

    endtask

endclass
