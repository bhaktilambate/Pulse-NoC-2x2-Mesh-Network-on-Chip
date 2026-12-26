
module sync_fifo #(
    parameter int DATA_WIDTH  = 64,
    parameter int DEPTH       = 4,
    parameter int PTR_WIDTH   = (DEPTH > 1) ? $clog2(DEPTH) : 1,
    parameter int COUNT_WIDTH = $clog2(DEPTH + 1)
)(
    input  logic                    clk,
    input  logic                    rst_n,

    input  logic                    wr_en,
    input  logic [DATA_WIDTH-1:0]   wr_data,

    input  logic                    rd_en,
    output logic [DATA_WIDTH-1:0]   rd_data,

    output logic                    full,
    output logic                    empty,
    output logic [COUNT_WIDTH-1:0]  count,

    output logic                    overflow,
    output logic                    underflow
);

    localparam logic [COUNT_WIDTH-1:0] DEPTH_COUNT =
        COUNT_WIDTH'(DEPTH);

    localparam logic [PTR_WIDTH-1:0] LAST_PTR =
        PTR_WIDTH'(DEPTH - 1);

    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    logic [PTR_WIDTH-1:0] wr_ptr;
    logic [PTR_WIDTH-1:0] rd_ptr;

    logic push;
    logic pop;

    assign full  = (count == DEPTH_COUNT);
    assign empty = (count == '0);

    assign rd_data = empty ? '0 : mem[rd_ptr];

    assign push = wr_en && !full;
    assign pop  = rd_en && !empty;

    function automatic logic [PTR_WIDTH-1:0] next_ptr(
        input logic [PTR_WIDTH-1:0] ptr
    );
        if (ptr == LAST_PTR)
            next_ptr = '0;
        else
            next_ptr = ptr + 1'b1;
    endfunction

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            wr_ptr    <= '0;
            rd_ptr    <= '0;
            count     <= '0;
            overflow  <= 1'b0;
            underflow <= 1'b0;
        end
        else begin
            overflow  <= wr_en && full && !rd_en;
            underflow <= rd_en && empty && !wr_en;

            if (push) begin
                mem[wr_ptr] <= wr_data;
                wr_ptr <= next_ptr(wr_ptr);
            end

            if (pop) begin
                rd_ptr <= next_ptr(rd_ptr);
            end

            case ({push, pop})
                2'b10: count <= count + 1'b1;
                2'b01: count <= count - 1'b1;
                default: count <= count;
            endcase
        end
    end

endmodule
