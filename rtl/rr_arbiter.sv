`timescale 1ns/1ps

// ============================================================
// PULSE NoC - Parameterized Round-Robin Arbiter
//
// Description:
//   Selects one requester from NUM_REQUESTERS inputs.
//   Priority rotates after an accepted grant.
//
// Grant acceptance:
//   grant_valid && grant_ready
//
// Default configuration:
//   5 requesters for a five-port NoC router.
// ============================================================

module rr_arbiter #(
    parameter int NUM_REQUESTERS = 5,
    parameter int INDEX_WIDTH =
        (NUM_REQUESTERS > 1) ? $clog2(NUM_REQUESTERS) : 1
)(
    input  logic                         clk,
    input  logic                         rst_n,

    input  logic [NUM_REQUESTERS-1:0]     request,

    output logic [NUM_REQUESTERS-1:0]    grant,
    output logic                         grant_valid,
    input  logic                         grant_ready,

    output logic [INDEX_WIDTH-1:0]       grant_index
);

    logic [INDEX_WIDTH-1:0] priority_ptr;
    logic [INDEX_WIDTH-1:0] selected_index;
    logic [INDEX_WIDTH-1:0] candidate;

    logic found_request;

    integer offset;

    // --------------------------------------------------------
    // Combinational Round-Robin Selection
    // --------------------------------------------------------

    always_comb begin
        grant          = '0;
        grant_valid    = 1'b0;
        grant_index    = '0;
        selected_index = '0;
        candidate      = '0;
        found_request  = 1'b0;

        for (offset = 0; offset < NUM_REQUESTERS; offset = offset + 1) begin

            candidate = INDEX_WIDTH'(
                (int'(priority_ptr) + offset) % NUM_REQUESTERS
            );

            if (!found_request && request[candidate]) begin
                found_request  = 1'b1;
                selected_index = candidate;
            end
        end

        if (found_request) begin
            grant_valid = 1'b1;
            grant_index = selected_index;
            grant[selected_index] = 1'b1;
        end
    end

    // --------------------------------------------------------
    // Priority Pointer Update
    // --------------------------------------------------------

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            priority_ptr <= '0;
        end
        else if (grant_valid && grant_ready) begin

            if (selected_index == INDEX_WIDTH'(NUM_REQUESTERS - 1))
                priority_ptr <= '0;
            else
                priority_ptr <= selected_index + 1'b1;

        end
    end

endmodule
