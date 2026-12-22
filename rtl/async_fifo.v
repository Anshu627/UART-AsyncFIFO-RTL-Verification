module async_fifo #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 4
)(
    input  wire                  wr_clk,
    input  wire                  wr_rst_n,
    input  wire                  wr_en,
    input  wire [DATA_WIDTH-1:0] wr_data,
    output wire                  full,

    input  wire                  rd_clk,
    input  wire                  rd_rst_n,
    input  wire                  rd_en,
    output reg  [DATA_WIDTH-1:0] rd_data,
    output wire                  empty
);

    localparam PTR_WIDTH = ADDR_WIDTH + 1;
    localparam DEPTH = (1 << ADDR_WIDTH);

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    /* Binary and Gray-code pointers */
    reg [PTR_WIDTH-1:0] wr_ptr_bin;
    reg [PTR_WIDTH-1:0] wr_ptr_gray;

    reg [PTR_WIDTH-1:0] rd_ptr_bin;
    reg [PTR_WIDTH-1:0] rd_ptr_gray;

    /* Synchronized pointers */
    reg [PTR_WIDTH-1:0] rd_ptr_gray_sync1;
    reg [PTR_WIDTH-1:0] rd_ptr_gray_sync2;

    reg [PTR_WIDTH-1:0] wr_ptr_gray_sync1;
    reg [PTR_WIDTH-1:0] wr_ptr_gray_sync2;

    wire [PTR_WIDTH-1:0] wr_ptr_bin_next;
    wire [PTR_WIDTH-1:0] wr_ptr_gray_next;

    wire [PTR_WIDTH-1:0] rd_ptr_bin_next;
    wire [PTR_WIDTH-1:0] rd_ptr_gray_next;


    /*
     * Next write pointer
     */

    assign wr_ptr_bin_next =
        wr_ptr_bin + ((wr_en && !full) ? 1'b1 : 1'b0);

    assign wr_ptr_gray_next =
        (wr_ptr_bin_next >> 1) ^ wr_ptr_bin_next;


    /*
     * Next read pointer
     */

    assign rd_ptr_bin_next =
        rd_ptr_bin + ((rd_en && !empty) ? 1'b1 : 1'b0);

    assign rd_ptr_gray_next =
        (rd_ptr_bin_next >> 1) ^ rd_ptr_bin_next;


    /*
     * FIFO FULL
     *
     * Full occurs when the next write pointer
     * catches the synchronized read pointer with
     * the two MSBs inverted.
     */

    assign full =
        (wr_ptr_gray_next ==
        {
            ~rd_ptr_gray_sync2[PTR_WIDTH-1:PTR_WIDTH-2],
             rd_ptr_gray_sync2[PTR_WIDTH-3:0]
        });


    /*
     * FIFO EMPTY
     */

    assign empty =
        (rd_ptr_gray_next == wr_ptr_gray_sync2);


    /*
     * Write clock domain
     */

    always @(posedge wr_clk or negedge wr_rst_n) begin

        if (!wr_rst_n) begin

            wr_ptr_bin  <= 0;
            wr_ptr_gray <= 0;

        end
        else begin

            if (wr_en && !full)
                mem[wr_ptr_bin[ADDR_WIDTH-1:0]] <= wr_data;

            wr_ptr_bin  <= wr_ptr_bin_next;
            wr_ptr_gray <= wr_ptr_gray_next;

        end

    end


    /*
     * Read clock domain
     */

    always @(posedge rd_clk or negedge rd_rst_n) begin

        if (!rd_rst_n) begin

            rd_ptr_bin  <= 0;
            rd_ptr_gray <= 0;
            rd_data     <= 0;

        end
        else begin

            if (rd_en && !empty)
                rd_data <= mem[rd_ptr_bin[ADDR_WIDTH-1:0]];

            rd_ptr_bin  <= rd_ptr_bin_next;
            rd_ptr_gray <= rd_ptr_gray_next;

        end

    end


    /*
     * Synchronize READ pointer into WRITE clock domain
     */

    always @(posedge wr_clk or negedge wr_rst_n) begin

        if (!wr_rst_n) begin

            rd_ptr_gray_sync1 <= 0;
            rd_ptr_gray_sync2 <= 0;

        end
        else begin

            rd_ptr_gray_sync1 <= rd_ptr_gray;
            rd_ptr_gray_sync2 <= rd_ptr_gray_sync1;

        end

    end


    /*
     * Synchronize WRITE pointer into READ clock domain
     */

    always @(posedge rd_clk or negedge rd_rst_n) begin

        if (!rd_rst_n) begin

            wr_ptr_gray_sync1 <= 0;
            wr_ptr_gray_sync2 <= 0;

        end
        else begin

            wr_ptr_gray_sync1 <= wr_ptr_gray;
            wr_ptr_gray_sync2 <= wr_ptr_gray_sync1;

        end

    end

endmodule
