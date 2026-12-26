`timescale 1ns/1ps

module tb_rr_arbiter;

    localparam int NUM_REQUESTERS = 5;
    localparam int INDEX_WIDTH = $clog2(NUM_REQUESTERS);

    logic clk;
    logic rst_n;

    logic [NUM_REQUESTERS-1:0] request;
    logic [NUM_REQUESTERS-1:0] grant;

    logic grant_valid;
    logic grant_ready;

    logic [INDEX_WIDTH-1:0] grant_index;

    int errors;

    rr_arbiter #(
        .NUM_REQUESTERS(NUM_REQUESTERS)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .request(request),
        .grant(grant),
        .grant_valid(grant_valid),
        .grant_ready(grant_ready),
        .grant_index(grant_index)
    );

    // Clock generation
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    task automatic check_grant(
        input logic [NUM_REQUESTERS-1:0] expected_grant,
        input logic expected_valid,
        input logic [INDEX_WIDTH-1:0] expected_index,
        input string test_name
    );
        begin
            #1;

            if (grant !== expected_grant ||
                grant_valid !== expected_valid ||
                (expected_valid && grant_index !== expected_index)) begin

                $display("FAIL: %s", test_name);
                $display("  Expected grant: %b, Got: %b",
                         expected_grant, grant);
                $display("  Expected valid: %b, Got: %b",
                         expected_valid, grant_valid);
                $display("  Expected index: %0d, Got: %0d",
                         expected_index, grant_index);

                errors = errors + 1;
            end
            else begin
                $display("PASS: %s", test_name);
            end
        end
    endtask

    task automatic accept_grant;
        begin
            @(posedge clk);
            #1;
        end
    endtask

    initial begin
        rst_n       = 1'b0;
        request     = '0;
        grant_ready = 1'b0;
        errors      = 0;

        $display("======================================");
        $display(" PULSE NoC - Round-Robin Arbiter Test");
        $display("======================================");

        // Reset
        repeat (2) @(posedge clk);
        rst_n = 1'b1;
        #1;

        // Test 1: No requests
        request = 5'b00000;
        check_grant(5'b00000, 1'b0, 0, "No requests");

        // Test 2: Single requester
        request = 5'b00100;
        check_grant(5'b00100, 1'b1, 2, "Single requester");

        // Test 3: Initial priority
        request = 5'b11111;
        check_grant(5'b00001, 1'b1, 0, "Initial priority");

        // Test 4: Priority advances to requester 1
        grant_ready = 1'b1;
        accept_grant();
        check_grant(5'b00010, 1'b1, 1,
                    "Priority advances to requester 1");

        // Test 5: Priority advances to requester 2
        accept_grant();
        check_grant(5'b00100, 1'b1, 2,
                    "Priority advances to requester 2");

        // Test 6: Priority advances to requester 3
        accept_grant();
        check_grant(5'b01000, 1'b1, 3,
                    "Priority advances to requester 3");

        // Test 7: Priority advances to requester 4
        accept_grant();
        check_grant(5'b10000, 1'b1, 4,
                    "Priority advances to requester 4");

        // Test 8: Priority wraps around
        accept_grant();
        check_grant(5'b00001, 1'b1, 0,
                    "Priority wraps to requester 0");

        // Test 9: Grant held when downstream is not ready
        grant_ready = 1'b0;
        check_grant(5'b00001, 1'b1, 0,
                    "Grant held when downstream not ready");

        repeat (2) @(posedge clk);
        #1;
        check_grant(5'b00001, 1'b1, 0,
                    "Priority remains unchanged");

        // Test 10: Sparse requests
        grant_ready = 1'b1;
        request = 5'b10100;
        check_grant(5'b00100, 1'b1, 2,
                    "Sparse request selects requester 2");

        accept_grant();
        check_grant(5'b10000, 1'b1, 4,
                    "Sparse request selects requester 4");

        // Test 11: All requests deasserted
        request = 5'b00000;
        check_grant(5'b00000, 1'b0, 0,
                    "No grant after requests deassert");

        // Final result
        $display("--------------------------------------");

        if (errors == 0)
            $display("ALL ROUND-ROBIN ARBITER TESTS PASSED");
        else
            $display("ROUND-ROBIN ARBITER TESTS FAILED: %0d errors",
                     errors);

        $display("======================================");

        $finish;
    end

endmodule
