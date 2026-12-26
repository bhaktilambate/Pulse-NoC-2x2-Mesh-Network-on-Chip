`timescale 1ns/1ps

// ============================================================
// PULSE NoC - 2x2 Mesh Network
//
// Router placement:
//
//       R01 -------- R11
//        |            |
//        |            |
//       R00 -------- R10
//
// Coordinates:
//   R00 = (0,0)
//   R10 = (1,0)
//   R01 = (0,1)
//   R11 = (1,1)
//
// Port encoding:
//   0 = North
//   1 = South
//   2 = East
//   3 = West
//   4 = Local
//
// Inter-router connections use continuous assignments.
// ============================================================

module noc_mesh_2x2 #(
    parameter int FLIT_WIDTH = noc_pkg::FLIT_W,
    parameter int FIFO_DEPTH = noc_pkg::FIFO_DEPTH,
    parameter int NUM_PORTS  = noc_pkg::NUM_PORTS
)(
    input  logic clk,
    input  logic rst_n,

    // Local injection interfaces
    input  logic [3:0] local_in_valid,
    input  logic [4*FLIT_WIDTH-1:0] local_in_flits,
    output logic [3:0] local_in_ready,

    // Local ejection interfaces
    output logic [3:0] local_out_valid,
    output logic [4*FLIT_WIDTH-1:0] local_out_flits,
    input  logic [3:0] local_out_ready,

    // Diagnostics: five bits per router
    output logic [4*NUM_PORTS-1:0] route_error,
    output logic [4*NUM_PORTS-1:0] crossbar_conflict
);

    import noc_pkg::*;

    localparam int R00 = 0;
    localparam int R10 = 1;
    localparam int R01 = 2;
    localparam int R11 = 3;

    // --------------------------------------------------------
    // Router interface arrays
    // --------------------------------------------------------

    logic [NUM_PORTS-1:0] router_in_valid [0:3];

    logic [NUM_PORTS*FLIT_WIDTH-1:0]
        router_in_flits [0:3];

    logic [NUM_PORTS-1:0] router_in_ready [0:3];

    logic [NUM_PORTS-1:0] router_out_valid [0:3];

    logic [NUM_PORTS*FLIT_WIDTH-1:0]
        router_out_flits [0:3];

    logic [NUM_PORTS-1:0] router_out_ready [0:3];

    logic [NUM_PORTS-1:0] router_route_error [0:3];

    logic [NUM_PORTS-1:0] router_crossbar_conflict [0:3];

    // ========================================================
    // 1. Router R00 at coordinate (0,0)
    // ========================================================

    noc_router #(
        .FLIT_WIDTH (FLIT_WIDTH),
        .FIFO_DEPTH (FIFO_DEPTH),
        .NUM_PORTS  (NUM_PORTS),
        .ROUTER_X   (2'd0),
        .ROUTER_Y   (2'd0)
    ) u_router_R00 (
        .clk               (clk),
        .rst_n             (rst_n),
        .in_valid          (router_in_valid[R00]),
        .in_flits          (router_in_flits[R00]),
        .in_ready          (router_in_ready[R00]),
        .out_valid         (router_out_valid[R00]),
        .out_flits         (router_out_flits[R00]),
        .out_ready         (router_out_ready[R00]),
        .route_error       (router_route_error[R00]),
        .crossbar_conflict (router_crossbar_conflict[R00])
    );

    // ========================================================
    // 2. Router R10 at coordinate (1,0)
    // ========================================================

    noc_router #(
        .FLIT_WIDTH (FLIT_WIDTH),
        .FIFO_DEPTH (FIFO_DEPTH),
        .NUM_PORTS  (NUM_PORTS),
        .ROUTER_X   (2'd1),
        .ROUTER_Y   (2'd0)
    ) u_router_R10 (
        .clk               (clk),
        .rst_n             (rst_n),
        .in_valid          (router_in_valid[R10]),
        .in_flits          (router_in_flits[R10]),
        .in_ready          (router_in_ready[R10]),
        .out_valid         (router_out_valid[R10]),
        .out_flits         (router_out_flits[R10]),
        .out_ready         (router_out_ready[R10]),
        .route_error       (router_route_error[R10]),
        .crossbar_conflict (router_crossbar_conflict[R10])
    );

    // ========================================================
    // 3. Router R01 at coordinate (0,1)
    // ========================================================

    noc_router #(
        .FLIT_WIDTH (FLIT_WIDTH),
        .FIFO_DEPTH (FIFO_DEPTH),
        .NUM_PORTS  (NUM_PORTS),
        .ROUTER_X   (2'd0),
        .ROUTER_Y   (2'd1)
    ) u_router_R01 (
        .clk               (clk),
        .rst_n             (rst_n),
        .in_valid          (router_in_valid[R01]),
        .in_flits          (router_in_flits[R01]),
        .in_ready          (router_in_ready[R01]),
        .out_valid         (router_out_valid[R01]),
        .out_flits         (router_out_flits[R01]),
        .out_ready         (router_out_ready[R01]),
        .route_error       (router_route_error[R01]),
        .crossbar_conflict (router_crossbar_conflict[R01])
    );

    // ========================================================
    // 4. Router R11 at coordinate (1,1)
    // ========================================================

    noc_router #(
        .FLIT_WIDTH (FLIT_WIDTH),
        .FIFO_DEPTH (FIFO_DEPTH),
        .NUM_PORTS  (NUM_PORTS),
        .ROUTER_X   (2'd1),
        .ROUTER_Y   (2'd1)
    ) u_router_R11 (
        .clk               (clk),
        .rst_n             (rst_n),
        .in_valid          (router_in_valid[R11]),
        .in_flits          (router_in_flits[R11]),
        .in_ready          (router_in_ready[R11]),
        .out_valid         (router_out_valid[R11]),
        .out_flits         (router_out_flits[R11]),
        .out_ready         (router_out_ready[R11]),
        .route_error       (router_route_error[R11]),
        .crossbar_conflict (router_crossbar_conflict[R11])
    );

    // ========================================================
    // 5. Local injection and ejection connections
    // ========================================================

    // R00
    assign router_in_valid[R00][PORT_LOCAL] = local_in_valid[R00];
    assign router_in_flits[R00][PORT_LOCAL*FLIT_WIDTH +: FLIT_WIDTH]
        = local_in_flits[R00*FLIT_WIDTH +: FLIT_WIDTH];
    assign local_in_ready[R00] = router_in_ready[R00][PORT_LOCAL];
    assign local_out_valid[R00] = router_out_valid[R00][PORT_LOCAL];
    assign local_out_flits[R00*FLIT_WIDTH +: FLIT_WIDTH]
        = router_out_flits[R00][PORT_LOCAL*FLIT_WIDTH +: FLIT_WIDTH];
    assign router_out_ready[R00][PORT_LOCAL] = local_out_ready[R00];

    // R10
    assign router_in_valid[R10][PORT_LOCAL] = local_in_valid[R10];
    assign router_in_flits[R10][PORT_LOCAL*FLIT_WIDTH +: FLIT_WIDTH]
        = local_in_flits[R10*FLIT_WIDTH +: FLIT_WIDTH];
    assign local_in_ready[R10] = router_in_ready[R10][PORT_LOCAL];
    assign local_out_valid[R10] = router_out_valid[R10][PORT_LOCAL];
    assign local_out_flits[R10*FLIT_WIDTH +: FLIT_WIDTH]
        = router_out_flits[R10][PORT_LOCAL*FLIT_WIDTH +: FLIT_WIDTH];
    assign router_out_ready[R10][PORT_LOCAL] = local_out_ready[R10];

    // R01
    assign router_in_valid[R01][PORT_LOCAL] = local_in_valid[R01];
    assign router_in_flits[R01][PORT_LOCAL*FLIT_WIDTH +: FLIT_WIDTH]
        = local_in_flits[R01*FLIT_WIDTH +: FLIT_WIDTH];
    assign local_in_ready[R01] = router_in_ready[R01][PORT_LOCAL];
    assign local_out_valid[R01] = router_out_valid[R01][PORT_LOCAL];
    assign local_out_flits[R01*FLIT_WIDTH +: FLIT_WIDTH]
        = router_out_flits[R01][PORT_LOCAL*FLIT_WIDTH +: FLIT_WIDTH];
    assign router_out_ready[R01][PORT_LOCAL] = local_out_ready[R01];

    // R11
    assign router_in_valid[R11][PORT_LOCAL] = local_in_valid[R11];
    assign router_in_flits[R11][PORT_LOCAL*FLIT_WIDTH +: FLIT_WIDTH]
        = local_in_flits[R11*FLIT_WIDTH +: FLIT_WIDTH];
    assign local_in_ready[R11] = router_in_ready[R11][PORT_LOCAL];
    assign local_out_valid[R11] = router_out_valid[R11][PORT_LOCAL];
    assign local_out_flits[R11*FLIT_WIDTH +: FLIT_WIDTH]
        = router_out_flits[R11][PORT_LOCAL*FLIT_WIDTH +: FLIT_WIDTH];
    assign router_out_ready[R11][PORT_LOCAL] = local_out_ready[R11];

    // ========================================================
    // 6. Horizontal connection: R00 <-> R10
    // ========================================================

    // R00 East -> R10 West
    assign router_in_valid[R10][PORT_WEST]
        = router_out_valid[R00][PORT_EAST];

    assign router_in_flits[R10][PORT_WEST*FLIT_WIDTH +: FLIT_WIDTH]
        = router_out_flits[R00][PORT_EAST*FLIT_WIDTH +: FLIT_WIDTH];

    assign router_out_ready[R00][PORT_EAST]
        = router_in_ready[R10][PORT_WEST];

    // R10 West -> R00 East
    assign router_in_valid[R00][PORT_EAST]
        = router_out_valid[R10][PORT_WEST];

    assign router_in_flits[R00][PORT_EAST*FLIT_WIDTH +: FLIT_WIDTH]
        = router_out_flits[R10][PORT_WEST*FLIT_WIDTH +: FLIT_WIDTH];

    assign router_out_ready[R10][PORT_WEST]
        = router_in_ready[R00][PORT_EAST];

    // ========================================================
    // 7. Vertical connection: R00 <-> R01
    // ========================================================

    // R00 North -> R01 South
    assign router_in_valid[R01][PORT_SOUTH]
        = router_out_valid[R00][PORT_NORTH];

    assign router_in_flits[R01][PORT_SOUTH*FLIT_WIDTH +: FLIT_WIDTH]
        = router_out_flits[R00][PORT_NORTH*FLIT_WIDTH +: FLIT_WIDTH];

    assign router_out_ready[R00][PORT_NORTH]
        = router_in_ready[R01][PORT_SOUTH];

    // R01 South -> R00 North
    assign router_in_valid[R00][PORT_NORTH]
        = router_out_valid[R01][PORT_SOUTH];

    assign router_in_flits[R00][PORT_NORTH*FLIT_WIDTH +: FLIT_WIDTH]
        = router_out_flits[R01][PORT_SOUTH*FLIT_WIDTH +: FLIT_WIDTH];

    assign router_out_ready[R01][PORT_SOUTH]
        = router_in_ready[R00][PORT_NORTH];

    // ========================================================
    // 8. Vertical connection: R10 <-> R11
    // ========================================================

    // R10 North -> R11 South
    assign router_in_valid[R11][PORT_SOUTH]
        = router_out_valid[R10][PORT_NORTH];

    assign router_in_flits[R11][PORT_SOUTH*FLIT_WIDTH +: FLIT_WIDTH]
        = router_out_flits[R10][PORT_NORTH*FLIT_WIDTH +: FLIT_WIDTH];

    assign router_out_ready[R10][PORT_NORTH]
        = router_in_ready[R11][PORT_SOUTH];

    // R11 South -> R10 North
    assign router_in_valid[R10][PORT_NORTH]
        = router_out_valid[R11][PORT_SOUTH];

    assign router_in_flits[R10][PORT_NORTH*FLIT_WIDTH +: FLIT_WIDTH]
        = router_out_flits[R11][PORT_SOUTH*FLIT_WIDTH +: FLIT_WIDTH];

    assign router_out_ready[R11][PORT_SOUTH]
        = router_in_ready[R10][PORT_NORTH];

    // ========================================================
    // 9. Horizontal connection: R01 <-> R11
    // ========================================================

    // R01 East -> R11 West
    assign router_in_valid[R11][PORT_WEST]
        = router_out_valid[R01][PORT_EAST];

    assign router_in_flits[R11][PORT_WEST*FLIT_WIDTH +: FLIT_WIDTH]
        = router_out_flits[R01][PORT_EAST*FLIT_WIDTH +: FLIT_WIDTH];

    assign router_out_ready[R01][PORT_EAST]
        = router_in_ready[R11][PORT_WEST];

    // R11 West -> R01 East
    assign router_in_valid[R01][PORT_EAST]
        = router_out_valid[R11][PORT_WEST];

    assign router_in_flits[R01][PORT_EAST*FLIT_WIDTH +: FLIT_WIDTH]
        = router_out_flits[R11][PORT_WEST*FLIT_WIDTH +: FLIT_WIDTH];

    assign router_out_ready[R11][PORT_WEST]
        = router_in_ready[R01][PORT_EAST];

    // ========================================================
    // 10. Boundary ports are inactive
    // ========================================================

    // R00: South and West boundaries
    assign router_in_valid[R00][PORT_SOUTH] = 1'b0;
    assign router_in_valid[R00][PORT_WEST]  = 1'b0;
    assign router_in_flits[R00][PORT_SOUTH*FLIT_WIDTH +: FLIT_WIDTH] = '0;
    assign router_in_flits[R00][PORT_WEST*FLIT_WIDTH +: FLIT_WIDTH]  = '0;
    assign router_out_ready[R00][PORT_SOUTH] = 1'b0;
    assign router_out_ready[R00][PORT_WEST]  = 1'b0;

    // R10: South and East boundaries
    assign router_in_valid[R10][PORT_SOUTH] = 1'b0;
    assign router_in_valid[R10][PORT_EAST]  = 1'b0;
    assign router_in_flits[R10][PORT_SOUTH*FLIT_WIDTH +: FLIT_WIDTH] = '0;
    assign router_in_flits[R10][PORT_EAST*FLIT_WIDTH +: FLIT_WIDTH]  = '0;
    assign router_out_ready[R10][PORT_SOUTH] = 1'b0;
    assign router_out_ready[R10][PORT_EAST]  = 1'b0;

    // R01: North and West boundaries
    assign router_in_valid[R01][PORT_NORTH] = 1'b0;
    assign router_in_valid[R01][PORT_WEST]  = 1'b0;
    assign router_in_flits[R01][PORT_NORTH*FLIT_WIDTH +: FLIT_WIDTH] = '0;
    assign router_in_flits[R01][PORT_WEST*FLIT_WIDTH +: FLIT_WIDTH]  = '0;
    assign router_out_ready[R01][PORT_NORTH] = 1'b0;
    assign router_out_ready[R01][PORT_WEST]  = 1'b0;

    // R11: North and East boundaries
    assign router_in_valid[R11][PORT_NORTH] = 1'b0;
    assign router_in_valid[R11][PORT_EAST]  = 1'b0;
    assign router_in_flits[R11][PORT_NORTH*FLIT_WIDTH +: FLIT_WIDTH] = '0;
    assign router_in_flits[R11][PORT_EAST*FLIT_WIDTH +: FLIT_WIDTH]  = '0;
    assign router_out_ready[R11][PORT_NORTH] = 1'b0;
    assign router_out_ready[R11][PORT_EAST]  = 1'b0;

    // ========================================================
    // 11. Diagnostic output aggregation
    // ========================================================

    genvar g;

    generate
        for (g = 0; g < 4; g = g + 1) begin : GEN_DIAGNOSTICS

            assign route_error[g*NUM_PORTS +: NUM_PORTS]
                = router_route_error[g];

            assign crossbar_conflict[g*NUM_PORTS +: NUM_PORTS]
                = router_crossbar_conflict[g];

        end
    endgenerate

endmodule
