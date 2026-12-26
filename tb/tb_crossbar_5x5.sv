`timescale 1ns/1ps

module tb_crossbar_5x5;

    localparam int NUM_PORTS = 5;
    localparam int FLIT_WIDTH = 64;
    localparam int INDEX_WIDTH = $clog2(NUM_PORTS);

    logic [NUM_PORTS*FLIT_WIDTH-1:0] input_flits;
    logic [NUM_PORTS-1:0] input_valid;
    logic [NUM_PORTS-1:0] input_ready;

    logic [NUM_PORTS*INDEX_WIDTH-1:0] select_in;
    logic [NUM_PORTS-1:0] output_enable;

    logic [NUM_PORTS*FLIT_WIDTH-1:0] output_flits;
    logic [NUM_PORTS-1:0] output_valid;
    logic [NUM_PORTS-1:0] output_ready;

    logic [NUM_PORTS-1:0] conflict;

    int errors;

    crossbar_5x5 #(
        .NUM_PORTS(NUM_PORTS),
        .FLIT_WIDTH(FLIT_WIDTH)
    ) dut (
        .input_flits(input_flits),
        .input_valid(input_valid),
        .input_ready(input_ready),

        .select_in(select_in),
        .output_enable(output_enable),

        .output_flits(output_flits),
        .output_valid(output_valid),
        .output_ready(output_ready),

        .conflict(conflict)
    );

    // --------------------------------------------------------
    // Test result checker
    // --------------------------------------------------------

    task automatic check_result(
        input logic [NUM_PORTS-1:0] expected_valid,
        input logic [NUM_PORTS-1:0] expected_ready,
        input logic [NUM_PORTS-1:0] expected_conflict,
        input string test_name
    );
        begin
            #1;

            if (output_valid !== expected_valid ||
                input_ready !== expected_ready ||
                conflict !== expected_conflict) begin

                $display("FAIL: %s", test_name);
                $display("  Output valid: expected %b, got %b",
                         expected_valid, output_valid);
                $display("  Input ready: expected %b, got %b",
                         expected_ready, input_ready);
                $display("  Conflict: expected %b, got %b",
                         expected_conflict, conflict);

                errors = errors + 1;
            end
            else begin
                $display("PASS: %s", test_name);
            end
        end
    endtask

    initial begin

        errors        = 0;
        input_flits   = '0;
        input_valid   = '0;
        select_in     = '0;
        output_enable = '0;
        output_ready  = '0;

        // Unique data for each input.
        input_flits[0*FLIT_WIDTH +: FLIT_WIDTH] = 64'h1111;
        input_flits[1*FLIT_WIDTH +: FLIT_WIDTH] = 64'h2222;
        input_flits[2*FLIT_WIDTH +: FLIT_WIDTH] = 64'h3333;
        input_flits[3*FLIT_WIDTH +: FLIT_WIDTH] = 64'h4444;
        input_flits[4*FLIT_WIDTH +: FLIT_WIDTH] = 64'h5555;

        $display("======================================");
        $display(" PULSE NoC - 5x5 Crossbar Testbench");
        $display("======================================");

        // Test 1: No outputs enabled.
        check_result(5'b00000, 5'b00000, 5'b00000,
                     "No outputs enabled");

        // Test 2: Single input-to-output connection.
        input_valid = 5'b00001;
        output_enable = 5'b00001;
        output_ready = 5'b00001;
        select_in[0*INDEX_WIDTH +: INDEX_WIDTH] = 0;

        check_result(5'b00001, 5'b00001, 5'b00000,
                     "Single input-to-output transfer");

        if (output_flits[0*FLIT_WIDTH +: FLIT_WIDTH] !== 64'h1111) begin
            $display("FAIL: Single transfer data mismatch");
            errors = errors + 1;
        end
        else begin
            $display("PASS: Single transfer data integrity");
        end

        // Test 3: Three independent simultaneous transfers.
        input_valid = 5'b00111;
        output_enable = 5'b00111;
        output_ready = 5'b00111;

        select_in[0*INDEX_WIDTH +: INDEX_WIDTH] = 0;
        select_in[1*INDEX_WIDTH +: INDEX_WIDTH] = 1;
        select_in[2*INDEX_WIDTH +: INDEX_WIDTH] = 2;

        check_result(5'b00111, 5'b00111, 5'b00000,
                     "Three simultaneous independent transfers");

        if (output_flits[0*FLIT_WIDTH +: FLIT_WIDTH] !== 64'h1111 ||
            output_flits[1*FLIT_WIDTH +: FLIT_WIDTH] !== 64'h2222 ||
            output_flits[2*FLIT_WIDTH +: FLIT_WIDTH] !== 64'h3333) begin

            $display("FAIL: Simultaneous transfer data mismatch");
            errors = errors + 1;
        end
        else begin
            $display("PASS: Simultaneous transfer data integrity");
        end

        // Test 4: All five independent transfers.
        input_valid = 5'b11111;
        output_enable = 5'b11111;
        output_ready = 5'b11111;

        for (int i = 0; i < NUM_PORTS; i = i + 1)
            select_in[i*INDEX_WIDTH +: INDEX_WIDTH] = INDEX_WIDTH'(i);

        check_result(5'b11111, 5'b11111, 5'b00000,
                     "Five simultaneous independent transfers");

        if (output_flits[0*FLIT_WIDTH +: FLIT_WIDTH] !== 64'h1111 ||
            output_flits[1*FLIT_WIDTH +: FLIT_WIDTH] !== 64'h2222 ||
            output_flits[2*FLIT_WIDTH +: FLIT_WIDTH] !== 64'h3333 ||
            output_flits[3*FLIT_WIDTH +: FLIT_WIDTH] !== 64'h4444 ||
            output_flits[4*FLIT_WIDTH +: FLIT_WIDTH] !== 64'h5555) begin

            $display("FAIL: Five-port data integrity");
            errors = errors + 1;
        end
        else begin
            $display("PASS: Five-port data integrity");
        end

        // Test 5: Two outputs select the same input.
        select_in[0*INDEX_WIDTH +: INDEX_WIDTH] = 1;
        select_in[1*INDEX_WIDTH +: INDEX_WIDTH] = 1;

        check_result(5'b11100, 5'b11100, 5'b00011,
                     "Duplicate input selection conflict");

        // Test 6: Downstream backpressure.
        input_valid = 5'b00011;
        output_enable = 5'b00011;
        output_ready = 5'b00001;

        select_in[0*INDEX_WIDTH +: INDEX_WIDTH] = 0;
        select_in[1*INDEX_WIDTH +: INDEX_WIDTH] = 1;

        check_result(5'b00011, 5'b00001, 5'b00000,
                     "Downstream backpressure");

        // Test 7: Invalid input selection.
        input_valid = 5'b11111;
        output_enable = 5'b00001;
        output_ready = 5'b11111;

        select_in[0*INDEX_WIDTH +: INDEX_WIDTH] = 7;

        check_result(5'b00000, 5'b00000, 5'b00001,
                     "Invalid input selection");

        // Test 8: Selected input is not valid.
        input_valid = 5'b00000;
        output_enable = 5'b00001;
        output_ready = 5'b00001;

        select_in[0*INDEX_WIDTH +: INDEX_WIDTH] = 2;

        check_result(5'b00000, 5'b00000, 5'b00000,
                     "Selected input is not valid");

        // Final result.
        $display("--------------------------------------");

        if (errors == 0)
            $display("ALL CROSSBAR TESTS PASSED");
        else
            $display("CROSSBAR TESTS FAILED: %0d errors", errors);

        $display("======================================");

        $finish;

    end

endmodule
