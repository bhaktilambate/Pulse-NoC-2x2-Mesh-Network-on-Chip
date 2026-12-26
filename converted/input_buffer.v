module input_buffer (
	clk,
	rst_n,
	in_valid,
	in_flit,
	in_ready,
	out_valid,
	out_flit,
	out_ready,
	buffer_full,
	buffer_empty,
	occupancy,
	buffer_overflow,
	buffer_underflow
);
	parameter signed [31:0] FLIT_WIDTH = 64;
	parameter signed [31:0] FIFO_DEPTH = 4;
	parameter signed [31:0] COUNT_WIDTH = $clog2(FIFO_DEPTH + 1);
	input wire clk;
	input wire rst_n;
	input wire in_valid;
	input wire [FLIT_WIDTH - 1:0] in_flit;
	output wire in_ready;
	output wire out_valid;
	output wire [FLIT_WIDTH - 1:0] out_flit;
	input wire out_ready;
	output wire buffer_full;
	output wire buffer_empty;
	output wire [COUNT_WIDTH - 1:0] occupancy;
	output wire buffer_overflow;
	output wire buffer_underflow;
	wire fifo_wr_en;
	wire fifo_rd_en;
	wire fifo_full;
	wire fifo_empty;
	wire [FLIT_WIDTH - 1:0] fifo_rd_data;
	wire [COUNT_WIDTH - 1:0] fifo_count;
	assign in_ready = !fifo_full;
	assign fifo_wr_en = in_valid && in_ready;
	assign out_valid = !fifo_empty;
	assign fifo_rd_en = out_valid && out_ready;
	assign out_flit = fifo_rd_data;
	assign buffer_full = fifo_full;
	assign buffer_empty = fifo_empty;
	assign occupancy = fifo_count;
	sync_fifo #(
		.DATA_WIDTH(FLIT_WIDTH),
		.DEPTH(FIFO_DEPTH),
		.COUNT_WIDTH(COUNT_WIDTH)
	) u_input_fifo(
		.clk(clk),
		.rst_n(rst_n),
		.wr_en(fifo_wr_en),
		.wr_data(in_flit),
		.rd_en(fifo_rd_en),
		.rd_data(fifo_rd_data),
		.full(fifo_full),
		.empty(fifo_empty),
		.count(fifo_count),
		.overflow(buffer_overflow),
		.underflow(buffer_underflow)
	);
endmodule
