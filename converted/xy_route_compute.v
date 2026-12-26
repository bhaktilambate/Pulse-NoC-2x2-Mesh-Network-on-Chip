module xy_route_compute (
	current_x,
	current_y,
	header_flit,
	route_port,
	route_valid,
	route_error
);
	reg _sv2v_0;
	input wire [1:0] current_x;
	input wire [1:0] current_y;
	localparam signed [31:0] noc_pkg_FLIT_W = 64;
	input wire [63:0] header_flit;
	output reg [2:0] route_port;
	output wire route_valid;
	output wire route_error;
	wire [1:0] dst_x;
	wire [1:0] dst_y;
	localparam signed [31:0] noc_pkg_DST_X_LSB = 54;
	localparam signed [31:0] noc_pkg_DST_X_MSB = 55;
	assign dst_x = header_flit[noc_pkg_DST_X_MSB:noc_pkg_DST_X_LSB];
	localparam signed [31:0] noc_pkg_DST_Y_LSB = 52;
	localparam signed [31:0] noc_pkg_DST_Y_MSB = 53;
	assign dst_y = header_flit[noc_pkg_DST_Y_MSB:noc_pkg_DST_Y_LSB];
	localparam [1:0] noc_pkg_COORD_MAX = 2'd1;
	assign route_error = (((current_x > noc_pkg_COORD_MAX) || (current_y > noc_pkg_COORD_MAX)) || (dst_x > noc_pkg_COORD_MAX)) || (dst_y > noc_pkg_COORD_MAX);
	assign route_valid = !route_error;
	always @(*) begin
		if (_sv2v_0)
			;
		route_port = 3'd4;
		if (!route_error) begin
			if (dst_x > current_x)
				route_port = 3'd2;
			else if (dst_x < current_x)
				route_port = 3'd3;
			else if (dst_y > current_y)
				route_port = 3'd0;
			else if (dst_y < current_y)
				route_port = 3'd1;
			else
				route_port = 3'd4;
		end
	end
	initial _sv2v_0 = 0;
endmodule
