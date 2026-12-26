package noc_pkg;

    // =====================================================
    // PULSE NoC - Shared Architecture Definitions
    // =====================================================

    parameter int FLIT_W       = 64;
    parameter int MESH_X       = 2;
    parameter int MESH_Y       = 2;
    parameter int NUM_PORTS    = 5;
    parameter int FIFO_DEPTH   = 4;
    parameter int PACKET_ID_W  = 8;
    parameter int PAYLOAD_W    = 44;

    // =====================================================
    // Router Port Encoding
    // =====================================================

    typedef enum logic [2:0] {
        PORT_NORTH = 3'd0,
        PORT_SOUTH = 3'd1,
        PORT_EAST  = 3'd2,
        PORT_WEST  = 3'd3,
        PORT_LOCAL = 3'd4
    } port_t;

    // =====================================================
    // Flit Type Encoding
    // =====================================================

    typedef enum logic [1:0] {
        FLIT_HEADER   = 2'b00,
        FLIT_BODY     = 2'b01,
        FLIT_TAIL     = 2'b10,
        FLIT_RESERVED = 2'b11
    } flit_type_t;

    // =====================================================
    // Traffic Class Encoding
    // =====================================================

    typedef enum logic [1:0] {
        TRAFFIC_BEST_EFFORT = 2'b00,
        TRAFFIC_NORMAL      = 2'b01,
        TRAFFIC_HIGH        = 2'b10,
        TRAFFIC_REALTIME    = 2'b11
    } traffic_class_t;

    // =====================================================
    // Packet Field Positions
    // =====================================================

    localparam int TYPE_MSB       = 63;
    localparam int TYPE_LSB       = 62;

    localparam int CLASS_MSB      = 61;
    localparam int CLASS_LSB      = 60;

    localparam int SRC_X_MSB      = 59;
    localparam int SRC_X_LSB      = 58;

    localparam int SRC_Y_MSB      = 57;
    localparam int SRC_Y_LSB      = 56;

    localparam int DST_X_MSB      = 55;
    localparam int DST_X_LSB      = 54;

    localparam int DST_Y_MSB      = 53;
    localparam int DST_Y_LSB      = 52;

    localparam int PACKET_ID_MSB  = 51;
    localparam int PACKET_ID_LSB  = 44;

    localparam int PAYLOAD_MSB    = 43;
    localparam int PAYLOAD_LSB    = 0;

    // =====================================================
    // Coordinate Convention
    // Increasing X = East
    // Increasing Y = North
    // XY routing resolves X before Y.
    // =====================================================

    localparam logic [1:0] COORD_MIN = 2'd0;
    localparam logic [1:0] COORD_MAX = 2'd1;

endpackage

