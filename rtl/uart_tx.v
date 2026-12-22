module uart_tx #(
    parameter CLKS_PER_BIT = 16
)(
    input  wire       clk,
    input  wire       rst_n,

    input  wire [7:0] data_in,
    input  wire       data_valid,

    output reg        busy,
    output reg        tx
);

    localparam IDLE  = 3'd0;
    localparam START = 3'd1;
    localparam DATA  = 3'd2;
    localparam STOP  = 3'd3;

    reg [2:0] state;

    reg [15:0] clk_count;
    reg [2:0]  bit_index;

    reg [7:0] data_reg;


    always @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            state     <= IDLE;
            clk_count <= 0;
            bit_index <= 0;
            data_reg  <= 0;

            tx   <= 1'b1;
            busy <= 1'b0;

        end

        else begin

            case(state)

                IDLE: begin

                    tx        <= 1'b1;
                    busy      <= 1'b0;
                    clk_count <= 0;
                    bit_index <= 0;

                    if(data_valid) begin

                        data_reg <= data_in;
                        busy     <= 1'b1;
                        state    <= START;

                    end

                end


                START: begin

                    tx <= 1'b0;

                    if(clk_count == CLKS_PER_BIT-1) begin

                        clk_count <= 0;
                        state     <= DATA;

                    end

                    else begin

                        clk_count <= clk_count + 1;

                    end

                end


                DATA: begin

                    tx <= data_reg[bit_index];

                    if(clk_count == CLKS_PER_BIT-1) begin

                        clk_count <= 0;

                        if(bit_index == 7) begin

                            bit_index <= 0;
                            state     <= STOP;

                        end

                        else begin

                            bit_index <= bit_index + 1;

                        end

                    end

                    else begin

                        clk_count <= clk_count + 1;

                    end

                end


                STOP: begin

                    tx <= 1'b1;

                    if(clk_count == CLKS_PER_BIT-1) begin

                        clk_count <= 0;
                        busy      <= 1'b0;
                        state     <= IDLE;

                    end

                    else begin

                        clk_count <= clk_count + 1;

                    end

                end


                default: begin

                    state <= IDLE;

                end

            endcase

        end

    end

endmodule
