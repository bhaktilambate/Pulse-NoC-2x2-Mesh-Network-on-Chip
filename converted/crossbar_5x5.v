module crossbar_5x5 (
	input_flits,
	input_valid,
	input_ready,
	select_in,
	output_enable,
	output_flits,
	output_valid,
	output_ready,
	conflict
);
	reg _sv2v_0;
	parameter signed [31:0] NUM_PORTS = 5;
	parameter signed [31:0] FLIT_WIDTH = 64;
	parameter signed [31:0] INDEX_WIDTH = (NUM_PORTS > 1 ? $clog2(NUM_PORTS) : 1);
	input wire [(NUM_PORTS * FLIT_WIDTH) - 1:0] input_flits;
	input wire [NUM_PORTS - 1:0] input_valid;
	output reg [NUM_PORTS - 1:0] input_ready;
	input wire [(NUM_PORTS * INDEX_WIDTH) - 1:0] select_in;
	input wire [NUM_PORTS - 1:0] output_enable;
	output reg [(NUM_PORTS * FLIT_WIDTH) - 1:0] output_flits;
	output reg [NUM_PORTS - 1:0] output_valid;
	input wire [NUM_PORTS - 1:0] output_ready;
	output reg [NUM_PORTS - 1:0] conflict;
	function automatic signed [31:0] sv2v_cast_32_signed;
		input reg signed [31:0] inp;
		sv2v_cast_32_signed = inp;
	endfunction
	always @(*) begin : CROSSBAR_COMBINATIONAL
		integer usage_count [0:NUM_PORTS - 1];
		integer out_i;
		integer in_i;
		integer selected;
		if (_sv2v_0)
			;
		output_flits = 1'sb0;
		output_valid = 1'sb0;
		input_ready = 1'sb0;
		conflict = 1'sb0;
		for (in_i = 0; in_i < NUM_PORTS; in_i = in_i + 1)
			usage_count[in_i] = 0;
		for (out_i = 0; out_i < NUM_PORTS; out_i = out_i + 1)
			begin
				selected = sv2v_cast_32_signed(select_in[out_i * INDEX_WIDTH+:INDEX_WIDTH]);
				if (output_enable[out_i]) begin
					if (selected >= NUM_PORTS)
						conflict[out_i] = 1'b1;
					else
						usage_count[selected] = usage_count[selected] + 1;
				end
			end
		for (out_i = 0; out_i < NUM_PORTS; out_i = out_i + 1)
			begin
				selected = sv2v_cast_32_signed(select_in[out_i * INDEX_WIDTH+:INDEX_WIDTH]);
				if (output_enable[out_i] && (selected < NUM_PORTS)) begin
					if (usage_count[selected] > 1)
						conflict[out_i] = 1'b1;
					else if (input_valid[selected]) begin
						output_flits[out_i * FLIT_WIDTH+:FLIT_WIDTH] = input_flits[selected * FLIT_WIDTH+:FLIT_WIDTH];
						output_valid[out_i] = 1'b1;
						if (output_ready[out_i])
							input_ready[selected] = 1'b1;
					end
				end
			end
	end
	initial _sv2v_0 = 0;
endmodule
