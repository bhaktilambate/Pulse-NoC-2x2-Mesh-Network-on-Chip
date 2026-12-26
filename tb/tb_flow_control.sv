`timescale 1ns/1ps

module tb_flow_control;

    localparam int DATA_WIDTH = 64;

    logic valid_in;
    logic [DATA_WIDTH-1:0] data_in;
    logic ready_in;

    logic ready_out;

    logic valid_out;
    logic [DATA_WIDTH-1:0] data_out;

    logic transfer_accept;

    int errors;

    flow_control #(
        .DATA_WIDTH(DATA_WIDTH)
    ) dut (
        .valid_in(valid_in),
        .data_in(data_in),
        .ready_in(ready_in),

        .ready_out(ready_out),

        .valid_out(valid_out),
        .data_out(data_out),

        .transfer_accept(transfer_accept)
    );

    task automatic check_result(
        input logic expected_ready,
        input logic expected_valid,
        input logic expected_accept,
        input logic [DATA_WIDTH-1:0] expected_data,
        input string test_name
    );
        begin
            #1;

            if (ready_in !== expected_ready ||
                valid_out !== expected_valid ||
                transfer_accept !== expected_accept ||
                data_out !== expected_data) begin

                $display("FAIL: %s", test_name);

                $display("  ready_in: expected %b, got %b",
                         expected_ready, ready_in);

                $display("  valid_out: expected %b, got %b",
                         expected_valid, valid_out);

                $display("  transfer_accept: expected %b, got %b",
                         expected_accept, transfer_accept);

                $display("  data_out: expected %h, got %h",
                         expected_data, data_out);

                errors = errors + 1;
            end
            else begin
                $display("PASS: %s", test_name);
            end
        end
    endtask

    initial begin

        errors = 0;

        valid_in = 1'b0;
        data_in = '0;
        ready_out = 1'b0;

        $display("======================================");
        $display(" PULSE NoC - Flow Control Testbench");
        $display("======================================");

        // Test 1: No valid data.
        check_result(
            1'b0, 1'b0, 1'b0, 64'h0,
            "No valid input"
        );

        // Test 2: Valid data, receiver ready.
        valid_in = 1'b1;
        ready_out = 1'b1;
        data_in = 64'h123456789ABCDEF0;

        check_result(
            1'b1, 1'b1, 1'b1, 64'h123456789ABCDEF0,
            "Successful handshake"
        );

        // Test 3: Valid data, receiver not ready.
        ready_out = 1'b0;

        check_result(
            1'b0, 1'b1, 1'b0, 64'h123456789ABCDEF0,
            "Downstream backpressure"
        );

        // Test 4: Data changes while receiver is ready.
        data_in = 64'hAABBCCDDEEFF0011;
        ready_out = 1'b1;

        check_result(
            1'b1, 1'b1, 1'b1, 64'hAABBCCDDEEFF0011,
            "Second successful transfer"
        );

        // Test 5: Invalid data must not be forwarded.
        valid_in = 1'b0;
        data_in = 64'hFFFFFFFFFFFFFFFF;

        check_result(
            1'b1, 1'b0, 1'b0, 64'h0,
            "Invalid data suppression"
        );

        // Test 6: Receiver remains not ready.
        ready_out = 1'b0;

        check_result(
            1'b0, 1'b0, 1'b0, 64'h0,
            "Receiver not ready with no valid input"
        );

        // Test 7: Different payload transfer.
        valid_in = 1'b1;
        ready_out = 1'b1;
        data_in = 64'hCAFEBABEDEADBEEF;

        check_result(
            1'b1, 1'b1, 1'b1, 64'hCAFEBABEDEADBEEF,
            "Payload integrity"
        );

        // Final result.
        $display("--------------------------------------");

        if (errors == 0)
            $display("ALL FLOW CONTROL TESTS PASSED");
        else
            $display("FLOW CONTROL TESTS FAILED: %0d errors", errors);

        $display("======================================");

        $finish;

    end

endmodule
