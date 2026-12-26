// ============================================================
// PULSE NoC - XY Route Computation
//
// Description:
//   Implements deterministic XY dimension-order routing.
//   Horizontal routing is resolved before vertical routing.
//
// Coordinate convention:
//   Increasing X = East
//   Increasing Y = North
//
// Dependencies:
//   noc_pkg.sv
// ============================================================

module xy_route_compute (
    input  logic [1:0]          current_x,
    input  logic [1:0]          current_y,

    input  logic [noc_pkg::FLIT_W-1:0] header_flit,

    output noc_pkg::port_t      route_port,
    output logic                route_valid,
    output logic                route_error
);

    import noc_pkg::*;

    // --------------------------------------------------------
    // Destination coordinate extraction
    // --------------------------------------------------------

    logic [1:0] dst_x;
    logic [1:0] dst_y;

    assign dst_x = header_flit[DST_X_MSB:DST_X_LSB];
    assign dst_y = header_flit[DST_Y_MSB:DST_Y_LSB];

    // --------------------------------------------------------
    // Coordinate validation
    // --------------------------------------------------------

    assign route_error =
        (current_x > COORD_MAX) ||
        (current_y > COORD_MAX) ||
        (dst_x > COORD_MAX)     ||
        (dst_y > COORD_MAX);

    assign route_valid = !route_error;

    // --------------------------------------------------------
    // XY dimension-order routing
    // X direction is always resolved before Y direction.
    // --------------------------------------------------------

    always_comb begin

        // Safe default.
        route_port = PORT_LOCAL;

        if (!route_error) begin

            // First: resolve horizontal direction.
            if (dst_x > current_x) begin
                route_port = PORT_EAST;
            end

            else if (dst_x < current_x) begin
                route_port = PORT_WEST;
            end

            // Second: resolve vertical direction.
            else if (dst_y > current_y) begin
                route_port = PORT_NORTH;
            end

            else if (dst_y < current_y) begin
                route_port = PORT_SOUTH;
            end

            // Destination is the current router.
            else begin
                route_port = PORT_LOCAL;
            end

        end
    end

endmodule

// ============================================================
// End of xy_route_compute.sv
// ============================================================
