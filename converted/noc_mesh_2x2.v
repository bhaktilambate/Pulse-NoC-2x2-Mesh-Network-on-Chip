module noc_mesh_2x2 (
	clk,
	rst_n,
	local_in_valid,
	local_in_flits,
	local_in_ready,
	local_out_valid,
	local_out_flits,
	local_out_ready,
	route_error,
	crossbar_conflict
);
	localparam signed [31:0] noc_pkg_FLIT_W = 64;
	parameter signed [31:0] FLIT_WIDTH = noc_pkg_FLIT_W;
	localparam signed [31:0] noc_pkg_FIFO_DEPTH = 4;
	parameter signed [31:0] FIFO_DEPTH = noc_pkg_FIFO_DEPTH;
	localparam signed [31:0] noc_pkg_NUM_PORTS = 5;
	parameter signed [31:0] NUM_PORTS = noc_pkg_NUM_PORTS;
	input wire clk;
	input wire rst_n;
	input wire [3:0] local_in_valid;
	input wire [(4 * FLIT_WIDTH) - 1:0] local_in_flits;
	output wire [3:0] local_in_ready;
	output wire [3:0] local_out_valid;
	output wire [(4 * FLIT_WIDTH) - 1:0] local_out_flits;
	input wire [3:0] local_out_ready;
	output wire [(4 * NUM_PORTS) - 1:0] route_error;
	output wire [(4 * NUM_PORTS) - 1:0] crossbar_conflict;
	localparam signed [31:0] R00 = 0;
	localparam signed [31:0] R10 = 1;
	localparam signed [31:0] R01 = 2;
	localparam signed [31:0] R11 = 3;
	wire [NUM_PORTS - 1:0] router_in_valid [0:3];
	wire [(NUM_PORTS * FLIT_WIDTH) - 1:0] router_in_flits [0:3];
	wire [NUM_PORTS - 1:0] router_in_ready [0:3];
	wire [NUM_PORTS - 1:0] router_out_valid [0:3];
	wire [(NUM_PORTS * FLIT_WIDTH) - 1:0] router_out_flits [0:3];
	wire [NUM_PORTS - 1:0] router_out_ready [0:3];
	wire [NUM_PORTS - 1:0] router_route_error [0:3];
	wire [NUM_PORTS - 1:0] router_crossbar_conflict [0:3];
	noc_router #(
		.FLIT_WIDTH(FLIT_WIDTH),
		.FIFO_DEPTH(FIFO_DEPTH),
		.NUM_PORTS(NUM_PORTS),
		.ROUTER_X(2'd0),
		.ROUTER_Y(2'd0)
	) u_router_R00(
		.clk(clk),
		.rst_n(rst_n),
		.in_valid(router_in_valid[R00]),
		.in_flits(router_in_flits[R00]),
		.in_ready(router_in_ready[R00]),
		.out_valid(router_out_valid[R00]),
		.out_flits(router_out_flits[R00]),
		.out_ready(router_out_ready[R00]),
		.route_error(router_route_error[R00]),
		.crossbar_conflict(router_crossbar_conflict[R00])
	);
	noc_router #(
		.FLIT_WIDTH(FLIT_WIDTH),
		.FIFO_DEPTH(FIFO_DEPTH),
		.NUM_PORTS(NUM_PORTS),
		.ROUTER_X(2'd1),
		.ROUTER_Y(2'd0)
	) u_router_R10(
		.clk(clk),
		.rst_n(rst_n),
		.in_valid(router_in_valid[R10]),
		.in_flits(router_in_flits[R10]),
		.in_ready(router_in_ready[R10]),
		.out_valid(router_out_valid[R10]),
		.out_flits(router_out_flits[R10]),
		.out_ready(router_out_ready[R10]),
		.route_error(router_route_error[R10]),
		.crossbar_conflict(router_crossbar_conflict[R10])
	);
	noc_router #(
		.FLIT_WIDTH(FLIT_WIDTH),
		.FIFO_DEPTH(FIFO_DEPTH),
		.NUM_PORTS(NUM_PORTS),
		.ROUTER_X(2'd0),
		.ROUTER_Y(2'd1)
	) u_router_R01(
		.clk(clk),
		.rst_n(rst_n),
		.in_valid(router_in_valid[R01]),
		.in_flits(router_in_flits[R01]),
		.in_ready(router_in_ready[R01]),
		.out_valid(router_out_valid[R01]),
		.out_flits(router_out_flits[R01]),
		.out_ready(router_out_ready[R01]),
		.route_error(router_route_error[R01]),
		.crossbar_conflict(router_crossbar_conflict[R01])
	);
	noc_router #(
		.FLIT_WIDTH(FLIT_WIDTH),
		.FIFO_DEPTH(FIFO_DEPTH),
		.NUM_PORTS(NUM_PORTS),
		.ROUTER_X(2'd1),
		.ROUTER_Y(2'd1)
	) u_router_R11(
		.clk(clk),
		.rst_n(rst_n),
		.in_valid(router_in_valid[R11]),
		.in_flits(router_in_flits[R11]),
		.in_ready(router_in_ready[R11]),
		.out_valid(router_out_valid[R11]),
		.out_flits(router_out_flits[R11]),
		.out_ready(router_out_ready[R11]),
		.route_error(router_route_error[R11]),
		.crossbar_conflict(router_crossbar_conflict[R11])
	);
	assign router_in_valid[R00][3'd4] = local_in_valid[R00];
	assign router_in_flits[R00][3'd4 * FLIT_WIDTH+:FLIT_WIDTH] = local_in_flits[R00 * FLIT_WIDTH+:FLIT_WIDTH];
	assign local_in_ready[R00] = router_in_ready[R00][3'd4];
	assign local_out_valid[R00] = router_out_valid[R00][3'd4];
	assign local_out_flits[R00 * FLIT_WIDTH+:FLIT_WIDTH] = router_out_flits[R00][3'd4 * FLIT_WIDTH+:FLIT_WIDTH];
	assign router_out_ready[R00][3'd4] = local_out_ready[R00];
	assign router_in_valid[R10][3'd4] = local_in_valid[R10];
	assign router_in_flits[R10][3'd4 * FLIT_WIDTH+:FLIT_WIDTH] = local_in_flits[R10 * FLIT_WIDTH+:FLIT_WIDTH];
	assign local_in_ready[R10] = router_in_ready[R10][3'd4];
	assign local_out_valid[R10] = router_out_valid[R10][3'd4];
	assign local_out_flits[R10 * FLIT_WIDTH+:FLIT_WIDTH] = router_out_flits[R10][3'd4 * FLIT_WIDTH+:FLIT_WIDTH];
	assign router_out_ready[R10][3'd4] = local_out_ready[R10];
	assign router_in_valid[R01][3'd4] = local_in_valid[R01];
	assign router_in_flits[R01][3'd4 * FLIT_WIDTH+:FLIT_WIDTH] = local_in_flits[R01 * FLIT_WIDTH+:FLIT_WIDTH];
	assign local_in_ready[R01] = router_in_ready[R01][3'd4];
	assign local_out_valid[R01] = router_out_valid[R01][3'd4];
	assign local_out_flits[R01 * FLIT_WIDTH+:FLIT_WIDTH] = router_out_flits[R01][3'd4 * FLIT_WIDTH+:FLIT_WIDTH];
	assign router_out_ready[R01][3'd4] = local_out_ready[R01];
	assign router_in_valid[R11][3'd4] = local_in_valid[R11];
	assign router_in_flits[R11][3'd4 * FLIT_WIDTH+:FLIT_WIDTH] = local_in_flits[R11 * FLIT_WIDTH+:FLIT_WIDTH];
	assign local_in_ready[R11] = router_in_ready[R11][3'd4];
	assign local_out_valid[R11] = router_out_valid[R11][3'd4];
	assign local_out_flits[R11 * FLIT_WIDTH+:FLIT_WIDTH] = router_out_flits[R11][3'd4 * FLIT_WIDTH+:FLIT_WIDTH];
	assign router_out_ready[R11][3'd4] = local_out_ready[R11];
	assign router_in_valid[R10][3'd3] = router_out_valid[R00][3'd2];
	assign router_in_flits[R10][3'd3 * FLIT_WIDTH+:FLIT_WIDTH] = router_out_flits[R00][3'd2 * FLIT_WIDTH+:FLIT_WIDTH];
	assign router_out_ready[R00][3'd2] = router_in_ready[R10][3'd3];
	assign router_in_valid[R00][3'd2] = router_out_valid[R10][3'd3];
	assign router_in_flits[R00][3'd2 * FLIT_WIDTH+:FLIT_WIDTH] = router_out_flits[R10][3'd3 * FLIT_WIDTH+:FLIT_WIDTH];
	assign router_out_ready[R10][3'd3] = router_in_ready[R00][3'd2];
	assign router_in_valid[R01][3'd1] = router_out_valid[R00][3'd0];
	assign router_in_flits[R01][3'd1 * FLIT_WIDTH+:FLIT_WIDTH] = router_out_flits[R00][3'd0 * FLIT_WIDTH+:FLIT_WIDTH];
	assign router_out_ready[R00][3'd0] = router_in_ready[R01][3'd1];
	assign router_in_valid[R00][3'd0] = router_out_valid[R01][3'd1];
	assign router_in_flits[R00][3'd0 * FLIT_WIDTH+:FLIT_WIDTH] = router_out_flits[R01][3'd1 * FLIT_WIDTH+:FLIT_WIDTH];
	assign router_out_ready[R01][3'd1] = router_in_ready[R00][3'd0];
	assign router_in_valid[R11][3'd1] = router_out_valid[R10][3'd0];
	assign router_in_flits[R11][3'd1 * FLIT_WIDTH+:FLIT_WIDTH] = router_out_flits[R10][3'd0 * FLIT_WIDTH+:FLIT_WIDTH];
	assign router_out_ready[R10][3'd0] = router_in_ready[R11][3'd1];
	assign router_in_valid[R10][3'd0] = router_out_valid[R11][3'd1];
	assign router_in_flits[R10][3'd0 * FLIT_WIDTH+:FLIT_WIDTH] = router_out_flits[R11][3'd1 * FLIT_WIDTH+:FLIT_WIDTH];
	assign router_out_ready[R11][3'd1] = router_in_ready[R10][3'd0];
	assign router_in_valid[R11][3'd3] = router_out_valid[R01][3'd2];
	assign router_in_flits[R11][3'd3 * FLIT_WIDTH+:FLIT_WIDTH] = router_out_flits[R01][3'd2 * FLIT_WIDTH+:FLIT_WIDTH];
	assign router_out_ready[R01][3'd2] = router_in_ready[R11][3'd3];
	assign router_in_valid[R01][3'd2] = router_out_valid[R11][3'd3];
	assign router_in_flits[R01][3'd2 * FLIT_WIDTH+:FLIT_WIDTH] = router_out_flits[R11][3'd3 * FLIT_WIDTH+:FLIT_WIDTH];
	assign router_out_ready[R11][3'd3] = router_in_ready[R01][3'd2];
	assign router_in_valid[R00][3'd1] = 1'b0;
	assign router_in_valid[R00][3'd3] = 1'b0;
	assign router_in_flits[R00][3'd1 * FLIT_WIDTH+:FLIT_WIDTH] = 1'sb0;
	assign router_in_flits[R00][3'd3 * FLIT_WIDTH+:FLIT_WIDTH] = 1'sb0;
	assign router_out_ready[R00][3'd1] = 1'b0;
	assign router_out_ready[R00][3'd3] = 1'b0;
	assign router_in_valid[R10][3'd1] = 1'b0;
	assign router_in_valid[R10][3'd2] = 1'b0;
	assign router_in_flits[R10][3'd1 * FLIT_WIDTH+:FLIT_WIDTH] = 1'sb0;
	assign router_in_flits[R10][3'd2 * FLIT_WIDTH+:FLIT_WIDTH] = 1'sb0;
	assign router_out_ready[R10][3'd1] = 1'b0;
	assign router_out_ready[R10][3'd2] = 1'b0;
	assign router_in_valid[R01][3'd0] = 1'b0;
	assign router_in_valid[R01][3'd3] = 1'b0;
	assign router_in_flits[R01][3'd0 * FLIT_WIDTH+:FLIT_WIDTH] = 1'sb0;
	assign router_in_flits[R01][3'd3 * FLIT_WIDTH+:FLIT_WIDTH] = 1'sb0;
	assign router_out_ready[R01][3'd0] = 1'b0;
	assign router_out_ready[R01][3'd3] = 1'b0;
	assign router_in_valid[R11][3'd0] = 1'b0;
	assign router_in_valid[R11][3'd2] = 1'b0;
	assign router_in_flits[R11][3'd0 * FLIT_WIDTH+:FLIT_WIDTH] = 1'sb0;
	assign router_in_flits[R11][3'd2 * FLIT_WIDTH+:FLIT_WIDTH] = 1'sb0;
	assign router_out_ready[R11][3'd0] = 1'b0;
	assign router_out_ready[R11][3'd2] = 1'b0;
	genvar _gv_g_2;
	generate
		for (_gv_g_2 = 0; _gv_g_2 < 4; _gv_g_2 = _gv_g_2 + 1) begin : GEN_DIAGNOSTICS
			localparam g = _gv_g_2;
			assign route_error[g * NUM_PORTS+:NUM_PORTS] = router_route_error[g];
			assign crossbar_conflict[g * NUM_PORTS+:NUM_PORTS] = router_crossbar_conflict[g];
		end
	endgenerate
endmodule
