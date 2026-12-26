module sync_fifo (
	clk,
	rst_n,
	wr_en,
	wr_data,
	rd_en,
	rd_data,
	full,
	empty,
	count,
	overflow,
	underflow
);
	parameter signed [31:0] DATA_WIDTH = 64;
	parameter signed [31:0] DEPTH = 4;
	parameter signed [31:0] PTR_WIDTH = (DEPTH > 1 ? $clog2(DEPTH) : 1);
	parameter signed [31:0] COUNT_WIDTH = $clog2(DEPTH + 1);
	input wire clk;
	input wire rst_n;
	input wire wr_en;
	input wire [DATA_WIDTH - 1:0] wr_data;
	input wire rd_en;
	output wire [DATA_WIDTH - 1:0] rd_data;
	output wire full;
	output wire empty;
	output reg [COUNT_WIDTH - 1:0] count;
	output reg overflow;
	output reg underflow;
	function automatic signed [COUNT_WIDTH - 1:0] sv2v_cast_C1BE4_signed;
		input reg signed [COUNT_WIDTH - 1:0] inp;
		sv2v_cast_C1BE4_signed = inp;
	endfunction
	localparam [COUNT_WIDTH - 1:0] DEPTH_COUNT = sv2v_cast_C1BE4_signed(DEPTH);
	function automatic signed [PTR_WIDTH - 1:0] sv2v_cast_62A53_signed;
		input reg signed [PTR_WIDTH - 1:0] inp;
		sv2v_cast_62A53_signed = inp;
	endfunction
	localparam [PTR_WIDTH - 1:0] LAST_PTR = sv2v_cast_62A53_signed(DEPTH - 1);
	reg [DATA_WIDTH - 1:0] mem [0:DEPTH - 1];
	reg [PTR_WIDTH - 1:0] wr_ptr;
	reg [PTR_WIDTH - 1:0] rd_ptr;
	wire push;
	wire pop;
	assign full = count == DEPTH_COUNT;
	assign empty = count == {COUNT_WIDTH {1'sb0}};
	assign rd_data = (empty ? {DATA_WIDTH {1'sb0}} : mem[rd_ptr]);
	assign push = wr_en && !full;
	assign pop = rd_en && !empty;
	function automatic [PTR_WIDTH - 1:0] next_ptr;
		input reg [PTR_WIDTH - 1:0] ptr;
		if (ptr == LAST_PTR)
			next_ptr = 1'sb0;
		else
			next_ptr = ptr + 1'b1;
	endfunction
	always @(posedge clk)
		if (!rst_n) begin
			wr_ptr <= 1'sb0;
			rd_ptr <= 1'sb0;
			count <= 1'sb0;
			overflow <= 1'b0;
			underflow <= 1'b0;
		end
		else begin
			overflow <= (wr_en && full) && !rd_en;
			underflow <= (rd_en && empty) && !wr_en;
			if (push) begin
				mem[wr_ptr] <= wr_data;
				wr_ptr <= next_ptr(wr_ptr);
			end
			if (pop)
				rd_ptr <= next_ptr(rd_ptr);
			case ({push, pop})
				2'b10: count <= count + 1'b1;
				2'b01: count <= count - 1'b1;
				default: count <= count;
			endcase
		end
endmodule
