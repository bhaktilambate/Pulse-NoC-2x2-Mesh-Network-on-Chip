module noc_router (
	clk,
	rst_n,
	in_valid,
	in_flits,
	in_ready,
	out_valid,
	out_flits,
	out_ready,
	route_error,
	crossbar_conflict
);
	reg _sv2v_0;
	localparam signed [31:0] noc_pkg_FLIT_W = 64;
	parameter signed [31:0] FLIT_WIDTH = noc_pkg_FLIT_W;
	localparam signed [31:0] noc_pkg_FIFO_DEPTH = 4;
	parameter signed [31:0] FIFO_DEPTH = noc_pkg_FIFO_DEPTH;
	localparam signed [31:0] noc_pkg_NUM_PORTS = 5;
	parameter signed [31:0] NUM_PORTS = noc_pkg_NUM_PORTS;
	parameter signed [31:0] INDEX_WIDTH = (NUM_PORTS > 1 ? $clog2(NUM_PORTS) : 1);
	parameter [1:0] ROUTER_X = 2'd0;
	parameter [1:0] ROUTER_Y = 2'd0;
	input wire clk;
	input wire rst_n;
	input wire [NUM_PORTS - 1:0] in_valid;
	input wire [(NUM_PORTS * FLIT_WIDTH) - 1:0] in_flits;
	output wire [NUM_PORTS - 1:0] in_ready;
	output wire [NUM_PORTS - 1:0] out_valid;
	output wire [(NUM_PORTS * FLIT_WIDTH) - 1:0] out_flits;
	input wire [NUM_PORTS - 1:0] out_ready;
	output wire [NUM_PORTS - 1:0] route_error;
	output wire [NUM_PORTS - 1:0] crossbar_conflict;
	wire [NUM_PORTS - 1:0] buffer_valid;
	wire [NUM_PORTS - 1:0] buffer_ready;
	wire [FLIT_WIDTH - 1:0] buffer_flit [0:NUM_PORTS - 1];
	wire [2:0] computed_route [0:NUM_PORTS - 1];
	wire [NUM_PORTS - 1:0] computed_route_valid;
	wire [NUM_PORTS - 1:0] computed_route_error;
	reg [NUM_PORTS - 1:0] route_active;
	reg [2:0] saved_route [0:NUM_PORTS - 1];
	reg [NUM_PORTS - 1:0] lock_valid;
	reg [INDEX_WIDTH - 1:0] lock_owner [0:NUM_PORTS - 1];
	reg [NUM_PORTS - 1:0] arb_request [0:NUM_PORTS - 1];
	wire [NUM_PORTS - 1:0] arb_grant_valid;
	wire [INDEX_WIDTH - 1:0] arb_grant_index [0:NUM_PORTS - 1];
	reg [NUM_PORTS - 1:0] arb_grant_ready;
	wire [(NUM_PORTS * FLIT_WIDTH) - 1:0] crossbar_input_flits;
	wire [NUM_PORTS - 1:0] crossbar_input_valid;
	wire [NUM_PORTS - 1:0] crossbar_input_ready;
	reg [(NUM_PORTS * INDEX_WIDTH) - 1:0] crossbar_select;
	reg [NUM_PORTS - 1:0] crossbar_output_enable;
	wire [(NUM_PORTS * FLIT_WIDTH) - 1:0] crossbar_output_flits;
	wire [NUM_PORTS - 1:0] crossbar_output_valid;
	genvar _gv_g_1;
	generate
		for (_gv_g_1 = 0; _gv_g_1 < NUM_PORTS; _gv_g_1 = _gv_g_1 + 1) begin : GEN_INPUT_BUFFERS
			localparam g = _gv_g_1;
			input_buffer #(
				.FLIT_WIDTH(FLIT_WIDTH),
				.FIFO_DEPTH(FIFO_DEPTH)
			) u_input_buffer(
				.clk(clk),
				.rst_n(rst_n),
				.in_valid(in_valid[g]),
				.in_flit(in_flits[g * FLIT_WIDTH+:FLIT_WIDTH]),
				.in_ready(in_ready[g]),
				.out_valid(buffer_valid[g]),
				.out_flit(buffer_flit[g]),
				.out_ready(buffer_ready[g]),
				.buffer_full(),
				.buffer_empty(),
				.occupancy(),
				.buffer_overflow(),
				.buffer_underflow()
			);
			assign crossbar_input_valid[g] = buffer_valid[g];
			assign crossbar_input_flits[g * FLIT_WIDTH+:FLIT_WIDTH] = buffer_flit[g];
			assign buffer_ready[g] = crossbar_input_ready[g];
		end
	endgenerate
	localparam signed [31:0] noc_pkg_TYPE_LSB = 62;
	localparam signed [31:0] noc_pkg_TYPE_MSB = 63;
	generate
		for (_gv_g_1 = 0; _gv_g_1 < NUM_PORTS; _gv_g_1 = _gv_g_1 + 1) begin : GEN_ROUTE_COMPUTE
			localparam g = _gv_g_1;
			xy_route_compute u_route_compute(
				.current_x(ROUTER_X),
				.current_y(ROUTER_Y),
				.header_flit(buffer_flit[g]),
				.route_port(computed_route[g]),
				.route_valid(computed_route_valid[g]),
				.route_error(computed_route_error[g])
			);
			assign route_error[g] = (buffer_valid[g] && (buffer_flit[g][noc_pkg_TYPE_MSB:noc_pkg_TYPE_LSB] == 2'b00)) && computed_route_error[g];
		end
	endgenerate
	function automatic [2:0] sv2v_cast_3;
		input reg [2:0] inp;
		sv2v_cast_3 = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_1
			reg signed [31:0] req_o;
			for (req_o = 0; req_o < NUM_PORTS; req_o = req_o + 1)
				begin
					arb_request[req_o] = 1'sb0;
					if (lock_valid[req_o])
						arb_request[req_o][lock_owner[req_o]] = buffer_valid[lock_owner[req_o]] && route_active[lock_owner[req_o]];
					else begin : sv2v_autoblock_2
						reg signed [31:0] req_i;
						for (req_i = 0; req_i < NUM_PORTS; req_i = req_i + 1)
							if (buffer_valid[req_i]) begin
								if (route_active[req_i]) begin
									if (saved_route[req_i] == sv2v_cast_3(req_o))
										arb_request[req_o][req_i] = 1'b1;
								end
								else if (buffer_flit[req_i][noc_pkg_TYPE_MSB:noc_pkg_TYPE_LSB] == 2'b00) begin
									if (computed_route_valid[req_i] && (computed_route[req_i] == sv2v_cast_3(req_o)))
										arb_request[req_o][req_i] = 1'b1;
								end
							end
					end
				end
		end
	end
	generate
		for (_gv_g_1 = 0; _gv_g_1 < NUM_PORTS; _gv_g_1 = _gv_g_1 + 1) begin : GEN_ARBITERS
			localparam g = _gv_g_1;
			rr_arbiter #(
				.NUM_REQUESTERS(NUM_PORTS),
				.INDEX_WIDTH(INDEX_WIDTH)
			) u_arbiter(
				.clk(clk),
				.rst_n(rst_n),
				.request(arb_request[g]),
				.grant(),
				.grant_valid(arb_grant_valid[g]),
				.grant_ready(arb_grant_ready[g]),
				.grant_index(arb_grant_index[g])
			);
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		crossbar_select = 1'sb0;
		crossbar_output_enable = 1'sb0;
		begin : sv2v_autoblock_3
			reg signed [31:0] cfg_o;
			for (cfg_o = 0; cfg_o < NUM_PORTS; cfg_o = cfg_o + 1)
				begin
					crossbar_select[cfg_o * INDEX_WIDTH+:INDEX_WIDTH] = arb_grant_index[cfg_o];
					crossbar_output_enable[cfg_o] = arb_grant_valid[cfg_o];
				end
		end
	end
	crossbar_5x5 #(
		.NUM_PORTS(NUM_PORTS),
		.FLIT_WIDTH(FLIT_WIDTH),
		.INDEX_WIDTH(INDEX_WIDTH)
	) u_crossbar(
		.input_flits(crossbar_input_flits),
		.input_valid(crossbar_input_valid),
		.input_ready(crossbar_input_ready),
		.select_in(crossbar_select),
		.output_enable(crossbar_output_enable),
		.output_flits(crossbar_output_flits),
		.output_valid(crossbar_output_valid),
		.output_ready(out_ready),
		.conflict(crossbar_conflict)
	);
	assign out_flits = crossbar_output_flits;
	assign out_valid = crossbar_output_valid;
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_4
			reg signed [31:0] ready_o;
			for (ready_o = 0; ready_o < NUM_PORTS; ready_o = ready_o + 1)
				arb_grant_ready[ready_o] = (arb_grant_valid[ready_o] && crossbar_output_valid[ready_o]) && out_ready[ready_o];
		end
	end
	always @(posedge clk)
		if (!rst_n) begin
			route_active <= 1'sb0;
			lock_valid <= 1'sb0;
			begin : sv2v_autoblock_5
				reg signed [31:0] seq_i;
				for (seq_i = 0; seq_i < NUM_PORTS; seq_i = seq_i + 1)
					begin
						saved_route[seq_i] <= 3'd4;
						lock_owner[seq_i] <= 1'sb0;
					end
			end
		end
		else begin : sv2v_autoblock_6
			reg signed [31:0] seq_o;
			for (seq_o = 0; seq_o < NUM_PORTS; seq_o = seq_o + 1)
				if ((arb_grant_valid[seq_o] && crossbar_output_valid[seq_o]) && out_ready[seq_o]) begin
					if (crossbar_output_flits[(seq_o * FLIT_WIDTH) + noc_pkg_TYPE_MSB-:2] == 2'b00) begin
						route_active[arb_grant_index[seq_o]] <= 1'b1;
						saved_route[arb_grant_index[seq_o]] <= computed_route[arb_grant_index[seq_o]];
						lock_valid[seq_o] <= 1'b1;
						lock_owner[seq_o] <= arb_grant_index[seq_o];
					end
					else if (crossbar_output_flits[(seq_o * FLIT_WIDTH) + noc_pkg_TYPE_MSB-:2] == 2'b10) begin
						route_active[arb_grant_index[seq_o]] <= 1'b0;
						lock_valid[seq_o] <= 1'b0;
					end
				end
		end
	initial _sv2v_0 = 0;
endmodule
