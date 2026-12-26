`timescale 1ns/1ps

module tb_xy_route_compute;

    import noc_pkg::*;

    logic [1:0] current_x;
    logic [1:0] current_y;
    logic [FLIT_W-1:0] header_flit;

    port_t route_port;
    logic route_valid;
    logic route_error;

    int pass_count = 0;
    int fail_count = 0;

    xy_route_compute dut (
        .current_x   (current_x),
        .current_y   (current_y),
        .header_flit (header_flit),
        .route_port  (route_port),
        .route_valid (route_valid),
        .route_error (route_error)
    );

    task automatic run_case(
        input string test_name,
        input logic [1:0] router_x,
        input logic [1:0] router_y,
        input logic [1:0] destination_x,
        input logic [1:0] destination_y,
        input port_t expected_port,
        input logic expected_valid,
        input logic expected_error
    );
        begin
            current_x = router_x;
            current_y = router_y;

            header_flit = '0;
            header_flit[DST_X_MSB:DST_X_LSB] = destination_x;
            header_flit[DST_Y_MSB:DST_Y_LSB] = destination_y;

            #5;

            if ((route_port === expected_port) &&
                (route_valid === expected_valid) &&
                (route_error === expected_error)) begin

                $display("[PASS] %s", test_name);
                pass_count++;

            end
            else begin

                $display("[FAIL] %s", test_name);
                $display("       Expected port=%0d valid=%b error=%b",
                         expected_port, expected_valid, expected_error);
                $display("       Actual   port=%0d valid=%b error=%b",
                         route_port, route_valid, route_error);

                fail_count++;

            end
        end
    endtask

    initial begin

        $display("========================================");
        $display(" PULSE NoC - XY ROUTING TESTBENCH");
        $display("========================================");

        run_case("East routing",
                 2'd0, 2'd0, 2'd1, 2'd0,
                 PORT_EAST, 1'b1, 1'b0);

        run_case("West routing",
                 2'd1, 2'd0, 2'd0, 2'd0,
                 PORT_WEST, 1'b1, 1'b0);

        run_case("North routing",
                 2'd0, 2'd0, 2'd0, 2'd1,
                 PORT_NORTH, 1'b1, 1'b0);

        run_case("South routing",
                 2'd0, 2'd1, 2'd0, 2'd0,
                 PORT_SOUTH, 1'b1, 1'b0);

        run_case("Local routing",
                 2'd1, 2'd1, 2'd1, 2'd1,
                 PORT_LOCAL, 1'b1, 1'b0);

        run_case("XY priority: East before North",
                 2'd0, 2'd0, 2'd1, 2'd1,
                 PORT_EAST, 1'b1, 1'b0);

        run_case("Invalid destination coordinate",
                 2'd0, 2'd0, 2'd2, 2'd0,
                 PORT_LOCAL, 1'b0, 1'b1);

        $display("----------------------------------------");
        $display("TOTAL PASSED : %0d", pass_count);
        $display("TOTAL FAILED : %0d", fail_count);
        $display("----------------------------------------");

        if (fail_count == 0)
            $display("RESULT: ALL TESTS PASSED");
        else
            $display("RESULT: TEST FAILURE");

        $finish;
    end

endmodule
