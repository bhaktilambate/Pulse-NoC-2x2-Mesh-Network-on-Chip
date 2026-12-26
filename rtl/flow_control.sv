`timescale 1ns/1ps

// ============================================================
// PULSE NoC - Valid/Ready Flow Control
//
// Description:
//   Implements a synchronous valid/ready handshake.
//
// Transfer occurs when:
//   valid_in && ready_out
//
// Features:
//   - Parameterized data width.
//   - Downstream backpressure support.
//   - Transfer acceptance indication.
//   - Data and valid forwarding.
//   - Receiver buffer-full protection.
//
// IMPORTANT:
//   The upstream sender must hold valid and data stable
//   until the transfer is accepted.
// ============================================================

module flow_control #(
    parameter int DATA_WIDTH = 64
)(
    input  logic                  valid_in,
    input  logic [DATA_WIDTH-1:0] data_in,
    output logic                  ready_in,

    input  logic                  ready_out,

    output logic                  valid_out,
    output logic [DATA_WIDTH-1:0] data_out,

    output logic                  transfer_accept
);

    // --------------------------------------------------------
    // Valid/Ready Handshake
    // --------------------------------------------------------

    assign ready_in = ready_out;

    assign valid_out = valid_in;

    assign data_out = valid_in ? data_in : '0;

    assign transfer_accept = valid_in && ready_out;

endmodule
