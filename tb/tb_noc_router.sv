`timescale 1ns/1ps

module tb_noc_router;

    import noc_pkg::*;

    localparam int FLIT_WIDTH = 64;
    localparam int TB_NUM_PORTS = 5;

    logic clk;
    logic rst_n;

    logic [TB_NUM_PORTS-1:0] in_valid;
    logic [TB_NUM_PORTS*FLIT_WIDTH-1:0] in_flits;
    logic [TB_NUM_PORTS-1:0] in_ready;

    logic [TB_NUM_PORTS-1:0] out_valid;
    logic [TB_NUM_PORTS*FLIT_WIDTH-1:0] out_flits;
    logic [TB_NUM_PORTS-1:0] out_ready;

    logic [TB_NUM_PORTS-1:0] route_error;
    logic [TB_NUM_PORTS-1:0] crossbar_conflict;

    int errors;

    logic [63:0] header_flit;
    logic [63:0] body_flit;
    logic [63:0] tail_flit;

    noc_router #(
        .FLIT_WIDTH (FLIT_WIDTH),
        .FIFO_DEPTH (4),
        .ROUTER_X   (2'd0),
        .ROUTER_Y   (2'd0)
    ) dut (
        .clk               (clk),
        .rst_n             (rst_n),

        .in_valid          (in_valid),
        .in_flits          (in_flits),
        .in_ready          (in_ready),

        .out_valid         (out_valid),
        .out_flits         (out_flits),
        .out_ready         (out_ready),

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
    // Send one flit into a selected input port.
    // --------------------------------------------------------

    task automatic send_flit(
        input logic [2:0] port,
        input logic [63:0] flit
    );
        int port_index;
        begin

            port_index = int'(port);

            @(negedge clk);

            in_flits[port_index*FLIT_WIDTH +: FLIT_WIDTH] = flit;
            in_valid[port_index] = 1'b1;

            do begin
                @(posedge clk);
            end while (!in_ready[port_index]);

            @(negedge clk);

            in_valid[port_index] = 1'b0;

        end
    endtask

    // --------------------------------------------------------
    // Receive and check one flit from a selected output.
    // --------------------------------------------------------

    task automatic receive_flit(
        input logic [2:0] port,
        input logic [63:0] expected_flit,
        input string test_name
    );
        int port_index;
        int timeout_count;
        logic received;
        begin

            port_index = int'(port);
            timeout_count = 0;
            received = 1'b0;

            out_ready[port_index] = 1'b1;

            while (!received && timeout_count < 30) begin

                @(posedge clk);

                if (out_valid[port_index]) begin

                    if (
                        out_flits[port_index*FLIT_WIDTH +: FLIT_WIDTH]
                        !== expected_flit
                    ) begin

                        $display("FAIL: %s - data mismatch", test_name);
                        $display("Expected: %h", expected_flit);
                        $display("Received: %h",
                            out_flits[port_index*FLIT_WIDTH +: FLIT_WIDTH]);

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

            out_ready[port_index] = 1'b0;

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

        in_valid = '0;
        in_flits = '0;

        out_ready = '0;

        header_flit = '0;
        body_flit = '0;
        tail_flit = '0;

        // Header: destination (1,0), therefore East.
        header_flit[63:62] = FLIT_HEADER;
        header_flit[55:54] = 2'd1;
        header_flit[53:52] = 2'd0;
        header_flit[51:44] = 8'h21;
        header_flit[43:0] = 44'h12345;

        // Body.
        body_flit[63:62] = FLIT_BODY;
        body_flit[51:44] = 8'h21;
        body_flit[43:0] = 44'hABCDE;

        // Tail.
        tail_flit[63:62] = FLIT_TAIL;
        tail_flit[51:44] = 8'h21;
        tail_flit[43:0] = 44'h54321;

        $display("======================================");
        $display(" PULSE NoC - Router Testbench");
        $display("======================================");

        repeat (3) @(posedge clk);

        @(negedge clk);
        rst_n = 1'b1;

        // Test 1: Header routing Local -> East.
        send_flit(PORT_LOCAL, header_flit);

        receive_flit(
            PORT_EAST,
            header_flit,
            "Header routed from Local to East"
        );

        // Test 2: Body follows the established route.
        send_flit(PORT_LOCAL, body_flit);

        receive_flit(
            PORT_EAST,
            body_flit,
            "Body flit follows reserved route"
        );

        // Test 3: Tail follows route and releases reservation.
        send_flit(PORT_LOCAL, tail_flit);

        receive_flit(
            PORT_EAST,
            tail_flit,
            "Tail flit completes packet"
        );

        // Test 4: No routing errors or crossbar conflicts.
        #1;

        if (route_error == '0)
            $display("PASS: No routing errors");
        else begin
            $display("FAIL: Unexpected routing error");
            errors = errors + 1;
        end

        if (crossbar_conflict == '0)
            $display("PASS: No crossbar conflicts");
        else begin
            $display("FAIL: Unexpected crossbar conflict");
            errors = errors + 1;
        end

        $display("--------------------------------------");

        if (errors == 0)
            $display("ALL ROUTER TESTS PASSED");
        else
            $display("ROUTER TESTS FAILED: %0d errors", errors);

        $display("======================================");

        $finish;

    end

endmodule
