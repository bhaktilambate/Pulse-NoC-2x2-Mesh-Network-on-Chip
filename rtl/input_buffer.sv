
module input_buffer #(
    parameter int FLIT_WIDTH = 64,
    parameter int FIFO_DEPTH = 4,
    parameter int COUNT_WIDTH = $clog2(FIFO_DEPTH + 1)
)(
    input  logic                    clk,
    input  logic                    rst_n,

    input  logic                    in_valid,
    input  logic [FLIT_WIDTH-1:0]   in_flit,
    output logic                    in_ready,

    output logic                    out_valid,
    output logic [FLIT_WIDTH-1:0]   out_flit,
    input  logic                    out_ready,

    output logic                    buffer_full,
    output logic                    buffer_empty,
    output logic [COUNT_WIDTH-1:0]  occupancy,

    output logic                    buffer_overflow,
    output logic                    buffer_underflow
);

    logic fifo_wr_en;
    logic fifo_rd_en;

    logic fifo_full;
    logic fifo_empty;

    logic [FLIT_WIDTH-1:0] fifo_rd_data;
    logic [COUNT_WIDTH-1:0] fifo_count;

    assign in_ready = !fifo_full;
    assign fifo_wr_en = in_valid && in_ready;

    assign out_valid = !fifo_empty;
    assign fifo_rd_en = out_valid && out_ready;

    assign out_flit = fifo_rd_data;

    assign buffer_full  = fifo_full;
    assign buffer_empty = fifo_empty;
    assign occupancy    = fifo_count;

    sync_fifo #(
        .DATA_WIDTH  (FLIT_WIDTH),
        .DEPTH       (FIFO_DEPTH),
        .COUNT_WIDTH (COUNT_WIDTH)
    ) u_input_fifo (
        .clk       (clk),
        .rst_n     (rst_n),

        .wr_en     (fifo_wr_en),
        .wr_data   (in_flit),

        .rd_en     (fifo_rd_en),
        .rd_data   (fifo_rd_data),

        .full      (fifo_full),
        .empty     (fifo_empty),
        .count     (fifo_count),

        .overflow  (buffer_overflow),
        .underflow (buffer_underflow)
    );

endmodule
