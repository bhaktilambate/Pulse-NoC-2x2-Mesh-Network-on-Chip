`timescale 1ns/1ps

module tb_noc_mesh_2x2;

    import noc_pkg::*;

    localparam int FLIT_WIDTH = 64;

    logic clk;
    logic rst_n;

    logic [3:0] local_in_valid;
    logic [4*FLIT_WIDTH-1:0] local_in_flits;
    logic [3:0] local_in_ready;

    logic [3:0] local_out_valid;
    logic [4*FLIT_WIDTH-1:0] local_out_flits;
    logic [3:0] local_out_ready;

    logic [19:0] route_error;
    logic [19:0] crossbar_conflict;

    logic [63:0] header_flit;
    logic [63:0] body_flit;
    logic [63:0] tail_flit;

    int errors;

    noc_mesh_2x2 dut (
        .clk               (clk),
        .rst_n             (rst_n),

        .local_in_valid    (local_in_valid),
        .local_in_flits    (local_in_flits),
        .local_in_ready    (local_in_ready),

        .local_out_valid   (local_out_valid),
        .local_out_flits   (local_out_flits),
        .local_out_ready   (local_out_ready),

        .route_error       (route_error),
        .crossbar_conflict (crossbar_conflict)
    );

    // --------------------------------------------------------
    // Clock generation
    // --------------------------------------------------------

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // --------------------------------------------------------
    // Send one flit from a local router interface.
    // Router indices:
    //   0 = R00, 1 = R10, 2 = R01, 3 = R11
    // --------------------------------------------------------

    task automatic send_flit(
        input integer source,
        input logic [63:0] flit
    );
        begin

            @(negedge clk);

            local_in_flits[source*FLIT_WIDTH +: FLIT_WIDTH] = flit;
            local_in_valid[source] = 1'b1;

            do begin
                @(posedge clk);
            end while (!local_in_ready[source]);

            @(negedge clk);

            local_in_valid[source] = 1'b0;

        end
    endtask

    // --------------------------------------------------------
    // Receive and check one flit at a local destination.
    // --------------------------------------------------------

    task automatic receive_flit(
        input integer destination,
        input logic [63:0] expected_flit,
        input string test_name
    );
        integer timeout_count;
        logic received;
        begin

            timeout_count = 0;
            received = 1'b0;

            local_out_ready[destination] = 1'b1;

            while (!received && timeout_count < 100) begin

                @(posedge clk);

                if (local_out_valid[destination]) begin

                    if (
                        local_out_flits[
                            destination*FLIT_WIDTH +: FLIT_WIDTH
                        ] !== expected_flit
                    ) begin

                        $display("FAIL: %s - data mismatch", test_name);

                        $display("Expected: %h", expected_flit);

                        $display("Received: %h",
                            local_out_flits[
                                destination*FLIT_WIDTH +: FLIT_WIDTH
                            ]);

                        errors = errors + 1;

                    end
                    else begin

                        $display("PASS: %s", test_name);

                    end

                    received = 1'b1;

                end

                timeout_count = timeout_count + 1;

            end

            @(negedge clk);

            local_out_ready[destination] = 1'b0;

            if (!received) begin

                $display("FAIL: %s - timeout", test_name);

                errors = errors + 1;

            end

        end
    endtask

    // --------------------------------------------------------
    // Main test sequence
    // --------------------------------------------------------

    initial begin

        errors = 0;

        rst_n = 1'b0;

        local_in_valid = '0;
        local_in_flits = '0;
        local_out_ready = '0;

        header_flit = '0;
        body_flit = '0;
        tail_flit = '0;

        // Header: source (0,0), destination (1,1).
        header_flit[63:62] = FLIT_HEADER;
        header_flit[59:58] = 2'd0;
        header_flit[57:56] = 2'd0;
        header_flit[55:54] = 2'd1;
        header_flit[53:52] = 2'd1;
        header_flit[51:44] = 8'h31;
        header_flit[43:0] = 44'h12345;

        // Body.
        body_flit[63:62] = FLIT_BODY;
        body_flit[51:44] = 8'h31;
        body_flit[43:0] = 44'hABCDE;

        // Tail.
        tail_flit[63:62] = FLIT_TAIL;
        tail_flit[51:44] = 8'h31;
        tail_flit[43:0] = 44'h54321;

        $display("======================================");
        $display(" PULSE NoC - 2x2 Mesh Testbench");
        $display("======================================");

        repeat (4) @(posedge clk);

        @(negedge clk);
        rst_n = 1'b1;

        // ----------------------------------------------------
        // Test 1: Header from R00 to R11.
        // ----------------------------------------------------

        send_flit(0, header_flit);

        receive_flit(
            3,
            header_flit,
            "Header delivered R00 -> R11"
        );

        // ----------------------------------------------------
        // Test 2: Body from R00 to R11.
        // ----------------------------------------------------

        send_flit(0, body_flit);

        receive_flit(
            3,
            body_flit,
            "Body delivered R00 -> R11"
        );

        // ----------------------------------------------------
        // Test 3: Tail from R00 to R11.
        // ----------------------------------------------------

        send_flit(0, tail_flit);

        receive_flit(
            3,
            tail_flit,
            "Tail delivered R00 -> R11"
        );

        // ----------------------------------------------------
        // Test 4: Diagnostics.
        // ----------------------------------------------------

        #1;

        if (route_error == '0) begin
            $display("PASS: No routing errors across mesh");
        end
        else begin
            $display("FAIL: Routing error detected");
            errors = errors + 1;
        end

        if (crossbar_conflict == '0) begin
            $display("PASS: No crossbar conflicts across mesh");
        end
        else begin
            $display("FAIL: Crossbar conflict detected");
            errors = errors + 1;
        end

        $display("--------------------------------------");

        if (errors == 0)
            $display("ALL 2x2 MESH TESTS PASSED");
        else
            $display("2x2 MESH TESTS FAILED: %0d errors", errors);

        $display("======================================");

        $finish;

    end

endmodule
