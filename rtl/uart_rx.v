module uart_rx #(
    parameter CLKS_PER_BIT = 16
)(
    input  wire       clk,
    input  wire       rst_n,

    input  wire       rx,

    output reg [7:0]  data_out,
    output reg        data_valid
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

        if(!rst_n) begin

            state      <= IDLE;
            clk_count  <= 0;
            bit_index  <= 0;

            data_reg   <= 0;
            data_out   <= 0;
            data_valid <= 0;

        end

        else begin

            data_valid <= 1'b0;

            case(state)

                IDLE: begin

                    clk_count <= 0;
                    bit_index <= 0;

                    if(!rx)
                        state <= START;

                end


                START: begin

                    if(clk_count == (CLKS_PER_BIT/2)-1) begin

                        clk_count <= 0;

                        if(!rx)

                            state <= DATA;

                        else

                            state <= IDLE;

                    end

                    else begin

                        clk_count <= clk_count + 1;

                    end

                end


                DATA: begin

                    if(clk_count == CLKS_PER_BIT-1) begin

                        clk_count <= 0;

                        data_reg[bit_index] <= rx;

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

                    if(clk_count == CLKS_PER_BIT-1) begin

                        clk_count <= 0;

                        if(rx) begin

                            data_out   <= data_reg;
                            data_valid <= 1'b1;

                        end

                        state <= IDLE;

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
