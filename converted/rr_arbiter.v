module rr_arbiter (
	clk,
	rst_n,
	request,
	grant,
	grant_valid,
	grant_ready,
	grant_index
);
	reg _sv2v_0;
	parameter signed [31:0] NUM_REQUESTERS = 5;
	parameter signed [31:0] INDEX_WIDTH = (NUM_REQUESTERS > 1 ? $clog2(NUM_REQUESTERS) : 1);
	input wire clk;
	input wire rst_n;
	input wire [NUM_REQUESTERS - 1:0] request;
	output reg [NUM_REQUESTERS - 1:0] grant;
	output reg grant_valid;
	input wire grant_ready;
	output reg [INDEX_WIDTH - 1:0] grant_index;
	reg [INDEX_WIDTH - 1:0] priority_ptr;
	reg [INDEX_WIDTH - 1:0] selected_index;
	reg [INDEX_WIDTH - 1:0] candidate;
	reg found_request;
	integer offset;
	function automatic signed [INDEX_WIDTH - 1:0] sv2v_cast_5F989_signed;
		input reg signed [INDEX_WIDTH - 1:0] inp;
		sv2v_cast_5F989_signed = inp;
	endfunction
	function automatic signed [31:0] sv2v_cast_32_signed;
		input reg signed [31:0] inp;
		sv2v_cast_32_signed = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		grant = 1'sb0;
		grant_valid = 1'b0;
		grant_index = 1'sb0;
		selected_index = 1'sb0;
		candidate = 1'sb0;
		found_request = 1'b0;
		for (offset = 0; offset < NUM_REQUESTERS; offset = offset + 1)
			begin
				candidate = sv2v_cast_5F989_signed((sv2v_cast_32_signed(priority_ptr) + offset) % NUM_REQUESTERS);
				if (!found_request && request[candidate]) begin
					found_request = 1'b1;
					selected_index = candidate;
				end
			end
		if (found_request) begin
			grant_valid = 1'b1;
			grant_index = selected_index;
			grant[selected_index] = 1'b1;
		end
	end
	always @(posedge clk)
		if (!rst_n)
			priority_ptr <= 1'sb0;
		else if (grant_valid && grant_ready) begin
			if (selected_index == sv2v_cast_5F989_signed(NUM_REQUESTERS - 1))
				priority_ptr <= 1'sb0;
			else
				priority_ptr <= selected_index + 1'b1;
		end
	initial _sv2v_0 = 0;
endmodule
