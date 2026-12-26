`timescale 1ns/1ps

// ============================================================
// PULSE NoC - Five-Port Router
//
// Architecture:
//   5 input buffers
//   5 XY routing computation units
//   5 round-robin arbiters
//   1 shared 5x5 crossbar
//   Packet-level output reservation
//
// Port encoding:
//   0 = North
//   1 = South
//   2 = East
//   3 = West
//   4 = Local
//
// Packet behavior:
//   Header establishes the route and output reservation.
//   Body flits retain the established route.
//   Tail releases the route and output reservation.
//
// Handshake:
//   Transfer occurs when valid && ready.
// ============================================================

module noc_router #(
    parameter int FLIT_WIDTH = noc_pkg::FLIT_W,
    parameter int FIFO_DEPTH = noc_pkg::FIFO_DEPTH,
    parameter int NUM_PORTS  = noc_pkg::NUM_PORTS,
    parameter int INDEX_WIDTH = (NUM_PORTS > 1) ? $clog2(NUM_PORTS) : 1,

    parameter logic [1:0] ROUTER_X = 2'd0,
    parameter logic [1:0] ROUTER_Y = 2'd0
)(
    input logic clk,
    input logic rst_n,

    // Five incoming ports.
    input logic [NUM_PORTS-1:0] in_valid,
    input logic [NUM_PORTS*FLIT_WIDTH-1:0] in_flits,
    output logic [NUM_PORTS-1:0] in_ready,

    // Five outgoing ports.
    output logic [NUM_PORTS-1:0] out_valid,
    output logic [NUM_PORTS*FLIT_WIDTH-1:0] out_flits,
    input logic [NUM_PORTS-1:0] out_ready,

    // Diagnostic outputs.
    output logic [NUM_PORTS-1:0] route_error,
    output logic [NUM_PORTS-1:0] crossbar_conflict
);

    import noc_pkg::*;

    // --------------------------------------------------------
    // Input buffer signals
    // --------------------------------------------------------

    logic [NUM_PORTS-1:0] buffer_valid;
    logic [NUM_PORTS-1:0] buffer_ready;

    logic [FLIT_WIDTH-1:0] buffer_flit [0:NUM_PORTS-1];

    // --------------------------------------------------------
    // Routing signals
    // --------------------------------------------------------

    port_t computed_route [0:NUM_PORTS-1];

    logic [NUM_PORTS-1:0] computed_route_valid;
    logic [NUM_PORTS-1:0] computed_route_error;

    // Per-input packet route state.
    logic [NUM_PORTS-1:0] route_active;
    port_t saved_route [0:NUM_PORTS-1];

    // --------------------------------------------------------
    // Output reservation state
    // --------------------------------------------------------

    logic [NUM_PORTS-1:0] lock_valid;
    logic [INDEX_WIDTH-1:0] lock_owner [0:NUM_PORTS-1];

    // --------------------------------------------------------
    // Arbiter signals
    // --------------------------------------------------------

    logic [NUM_PORTS-1:0] arb_request [0:NUM_PORTS-1];
    logic [NUM_PORTS-1:0] arb_grant_valid;

    logic [INDEX_WIDTH-1:0] arb_grant_index [0:NUM_PORTS-1];

    logic [NUM_PORTS-1:0] arb_grant_ready;

    // --------------------------------------------------------
    // Crossbar signals
    // --------------------------------------------------------

    logic [NUM_PORTS*FLIT_WIDTH-1:0] crossbar_input_flits;
    logic [NUM_PORTS-1:0] crossbar_input_valid;
    logic [NUM_PORTS-1:0] crossbar_input_ready;

    logic [NUM_PORTS*INDEX_WIDTH-1:0] crossbar_select;
    logic [NUM_PORTS-1:0] crossbar_output_enable;

    logic [NUM_PORTS*FLIT_WIDTH-1:0] crossbar_output_flits;
    logic [NUM_PORTS-1:0] crossbar_output_valid;

    // ========================================================
    // 1. Five Input Buffers
    // ========================================================

    genvar g;

    generate
        for (g = 0; g < NUM_PORTS; g = g + 1) begin : GEN_INPUT_BUFFERS

            input_buffer #(
                .FLIT_WIDTH (FLIT_WIDTH),
                .FIFO_DEPTH (FIFO_DEPTH)
            ) u_input_buffer (
                .clk              (clk),
                .rst_n            (rst_n),

                .in_valid         (in_valid[g]),
                .in_flit          (in_flits[g*FLIT_WIDTH +: FLIT_WIDTH]),
                .in_ready         (in_ready[g]),

                .out_valid        (buffer_valid[g]),
                .out_flit         (buffer_flit[g]),
                .out_ready        (buffer_ready[g]),

                .buffer_full      (),
                .buffer_empty     (),
                .occupancy        (),

                .buffer_overflow  (),
                .buffer_underflow ()
            );

            assign crossbar_input_valid[g] = buffer_valid[g];

            assign crossbar_input_flits[g*FLIT_WIDTH +: FLIT_WIDTH]
                = buffer_flit[g];

            assign buffer_ready[g] = crossbar_input_ready[g];

        end
    endgenerate

    // ========================================================
    // 2. Five XY Routing Computation Units
    // ========================================================

    generate
        for (g = 0; g < NUM_PORTS; g = g + 1) begin : GEN_ROUTE_COMPUTE

            xy_route_compute u_route_compute (
                .current_x   (ROUTER_X),
                .current_y   (ROUTER_Y),

                .header_flit (buffer_flit[g]),

                .route_port  (computed_route[g]),
                .route_valid (computed_route_valid[g]),
                .route_error (computed_route_error[g])
            );

            assign route_error[g] =
                buffer_valid[g] &&
                (buffer_flit[g][TYPE_MSB:TYPE_LSB] == FLIT_HEADER) &&
                computed_route_error[g];

        end
    endgenerate

    // ========================================================
    // 3. Arbitration Request Generation
    //
    // If an output is reserved, only its owner may request it.
    // Otherwise, eligible inputs request their computed or
    // previously saved output route.
    // ========================================================

    always_comb begin

        for (int req_o = 0; req_o < NUM_PORTS; req_o++) begin

            arb_request[req_o] = '0;

            if (lock_valid[req_o]) begin

                arb_request[req_o][lock_owner[req_o]] =
                    buffer_valid[lock_owner[req_o]] &&
                    route_active[lock_owner[req_o]];

            end
            else begin

                for (int req_i = 0; req_i < NUM_PORTS; req_i++) begin

                    if (buffer_valid[req_i]) begin

                        if (route_active[req_i]) begin

                            if (saved_route[req_i] == port_t'(req_o))
                                arb_request[req_o][req_i] = 1'b1;

                        end
                        else if (
                            buffer_flit[req_i][TYPE_MSB:TYPE_LSB]
                            == FLIT_HEADER
                        ) begin

                            if (
                                computed_route_valid[req_i] &&
                                computed_route[req_i] == port_t'(req_o)
                            )
                                arb_request[req_o][req_i] = 1'b1;

                        end

                    end

                end

            end

        end

    end

    // ========================================================
    // 4. Five Independent Round-Robin Arbiters
    // ========================================================

    generate
        for (g = 0; g < NUM_PORTS; g = g + 1) begin : GEN_ARBITERS

            rr_arbiter #(
                .NUM_REQUESTERS (NUM_PORTS),
                .INDEX_WIDTH    (INDEX_WIDTH)
            ) u_arbiter (
                .clk         (clk),
                .rst_n       (rst_n),

                .request     (arb_request[g]),

                .grant       (),
                .grant_valid (arb_grant_valid[g]),
                .grant_ready (arb_grant_ready[g]),

                .grant_index (arb_grant_index[g])
            );

        end
    endgenerate

    // ========================================================
    // 5. Crossbar Configuration
    // ========================================================

    always_comb begin

        crossbar_select = '0;
        crossbar_output_enable = '0;

        for (int cfg_o = 0; cfg_o < NUM_PORTS; cfg_o++) begin

            crossbar_select[cfg_o*INDEX_WIDTH +: INDEX_WIDTH]
                = arb_grant_index[cfg_o];

            crossbar_output_enable[cfg_o] = arb_grant_valid[cfg_o];

        end

    end

    crossbar_5x5 #(
        .NUM_PORTS   (NUM_PORTS),
        .FLIT_WIDTH  (FLIT_WIDTH),
        .INDEX_WIDTH (INDEX_WIDTH)
    ) u_crossbar (
        .input_flits   (crossbar_input_flits),
        .input_valid   (crossbar_input_valid),
        .input_ready   (crossbar_input_ready),

        .select_in     (crossbar_select),
        .output_enable (crossbar_output_enable),

        .output_flits  (crossbar_output_flits),
        .output_valid  (crossbar_output_valid),
        .output_ready  (out_ready),

        .conflict      (crossbar_conflict)
    );

    assign out_flits = crossbar_output_flits;
    assign out_valid = crossbar_output_valid;

    // ========================================================
    // 6. Arbiter Grant Acceptance
    //
    // The arbiter advances only after a successful transfer.
    // ========================================================

    always_comb begin

        for (int ready_o = 0; ready_o < NUM_PORTS; ready_o++) begin

            arb_grant_ready[ready_o] =
                arb_grant_valid[ready_o] &&
                crossbar_output_valid[ready_o] &&
                out_ready[ready_o];

        end

    end

    // ========================================================
    // 7. Packet Route and Output Reservation State
    //
    // Header transfer:
    //   Save route and reserve output.
    //
    // Body transfer:
    //   Keep route and reservation.
    //
    // Tail transfer:
    //   Release route and reservation.
    //
    // A stalled transfer does not update reservation state.
    // ========================================================

    always_ff @(posedge clk) begin

        if (!rst_n) begin

            route_active <= '0;
            lock_valid <= '0;

            for (int seq_i = 0; seq_i < NUM_PORTS; seq_i++) begin

                saved_route[seq_i] <= PORT_LOCAL;
                lock_owner[seq_i] <= '0;

            end

        end
        else begin

            for (int seq_o = 0; seq_o < NUM_PORTS; seq_o++) begin

                if (
                    arb_grant_valid[seq_o] &&
                    crossbar_output_valid[seq_o] &&
                    out_ready[seq_o]
                ) begin

                    if (
                        crossbar_output_flits[
                            seq_o*FLIT_WIDTH + TYPE_MSB -: 2
                        ] == FLIT_HEADER
                    ) begin

                        route_active[arb_grant_index[seq_o]] <= 1'b1;

                        saved_route[arb_grant_index[seq_o]]
                            <= computed_route[arb_grant_index[seq_o]];

                        lock_valid[seq_o] <= 1'b1;
                        lock_owner[seq_o] <= arb_grant_index[seq_o];

                    end

                    else if (
                        crossbar_output_flits[
                            seq_o*FLIT_WIDTH + TYPE_MSB -: 2
                        ] == FLIT_TAIL
                    ) begin

                        route_active[arb_grant_index[seq_o]] <= 1'b0;
                        lock_valid[seq_o] <= 1'b0;

                    end

                end

            end

        end

    end

endmodule
