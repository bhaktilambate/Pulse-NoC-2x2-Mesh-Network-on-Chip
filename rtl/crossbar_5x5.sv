`timescale 1ns/1ps

// ============================================================
// PULSE NoC - Parameterized 5x5 Crossbar Switch
//
// Supports simultaneous independent input-to-output transfers.
// An input cannot be selected by more than one output.
// Invalid selections and duplicate selections raise conflict.
// ============================================================

module crossbar_5x5 #(
    parameter int NUM_PORTS = 5,
    parameter int FLIT_WIDTH = 64,
    parameter int INDEX_WIDTH =
        (NUM_PORTS > 1) ? $clog2(NUM_PORTS) : 1
)(
    input  logic [NUM_PORTS*FLIT_WIDTH-1:0] input_flits,
    input  logic [NUM_PORTS-1:0]            input_valid,
    output logic [NUM_PORTS-1:0]            input_ready,

    input  logic [NUM_PORTS*INDEX_WIDTH-1:0] select_in,
    input  logic [NUM_PORTS-1:0]             output_enable,

    output logic [NUM_PORTS*FLIT_WIDTH-1:0] output_flits,
    output logic [NUM_PORTS-1:0]            output_valid,
    input  logic [NUM_PORTS-1:0]            output_ready,

    output logic [NUM_PORTS-1:0]            conflict
);

    always_comb begin : CROSSBAR_COMBINATIONAL

        integer usage_count [0:NUM_PORTS-1];
        integer out_i;
        integer in_i;
        integer selected;

        output_flits = '0;
        output_valid = '0;
        input_ready  = '0;
        conflict     = '0;

        // Initialize selection usage counts.
        for (in_i = 0; in_i < NUM_PORTS; in_i = in_i + 1)
            usage_count[in_i] = 0;

        // First pass: count how many outputs select each input.
        for (out_i = 0; out_i < NUM_PORTS; out_i = out_i + 1) begin

            selected = int'(
                select_in[out_i*INDEX_WIDTH +: INDEX_WIDTH]
            );

            if (output_enable[out_i]) begin

                if (selected >= NUM_PORTS) begin
                    conflict[out_i] = 1'b1;
                end
                else begin
                    usage_count[selected] =
                        usage_count[selected] + 1;
                end

            end
        end

        // Second pass: transfer data for valid, unique selections.
        for (out_i = 0; out_i < NUM_PORTS; out_i = out_i + 1) begin

            selected = int'(
                select_in[out_i*INDEX_WIDTH +: INDEX_WIDTH]
            );

            if (output_enable[out_i] &&
                selected < NUM_PORTS) begin

                if (usage_count[selected] > 1) begin
                    conflict[out_i] = 1'b1;
                end
                else if (input_valid[selected]) begin

                    output_flits[out_i*FLIT_WIDTH +: FLIT_WIDTH] =
                        input_flits[selected*FLIT_WIDTH +: FLIT_WIDTH];

                    output_valid[out_i] = 1'b1;

                    if (output_ready[out_i])
                        input_ready[selected] = 1'b1;

                end
            end
        end

    end

endmodule
