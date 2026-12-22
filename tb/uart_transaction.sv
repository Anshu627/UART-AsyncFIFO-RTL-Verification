class uart_transaction;

    rand bit [7:0] data;

    constraint reasonable_data {

        data inside {
            [8'h00:8'hFF]
        };

    }


    function new();

    endfunction


    function void display(string prefix = "TRANSACTION");

        $display(
            "[%s] DATA = 0x%02h",
            prefix,
            data
        );

    endfunction

endclass
