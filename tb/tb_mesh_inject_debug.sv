`timescale 1ns/1ps

module tb_mesh_inject_debug;

    import noc_pkg::*;

    logic clk;
    logic rst_n;

    logic [3:0] local_in_valid;
    logic [255:0] local_in_flits;
    logic [3:0] local_in_ready;

    logic [3:0] local_out_valid;
    logic [255:0] local_out_flits;
    logic [3:0] local_out_ready;

    logic [19:0] route_error;
    logic [19:0] crossbar_conflict;

    logic [63:0] header_flit;

    noc_mesh_2x2 dut (
        .clk(clk),
        .rst_n(rst_n),
        .local_in_valid(local_in_valid),
        .local_in_flits(local_in_flits),
        .local_in_ready(local_in_ready),
        .local_out_valid(local_out_valid),
        .local_out_flits(local_out_flits),
        .local_out_ready(local_out_ready),
        .route_error(route_error),
        .crossbar_conflict(crossbar_conflict)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        rst_n = 0;
        local_in_valid = 0;
        local_in_flits = 0;
        local_out_ready = 0;

        header_flit = 0;
        header_flit[63:62] = FLIT_HEADER;
        header_flit[59:58] = 2'd0;
        header_flit[57:56] = 2'd0;
        header_flit[55:54] = 2'd1;
        header_flit[53:52] = 2'd1;
        header_flit[51:44] = 8'h31;
        header_flit[43:0] = 44'h12345;

        $display("INJECTION DEBUG START");

        repeat (4) @(posedge clk);
        @(negedge clk);

        rst_n = 1;

        $display("RESET RELEASED: %0t", $time);
        $display("READY BEFORE INJECTION: %b", local_in_ready);

        @(negedge clk);

        $display("ASSERTING HEADER VALID: %0t", $time);

        local_in_flits[63:0] = header_flit;
        local_in_valid[0] = 1'b1;

        #1;

        $display("HEADER VALID ASSERTED: %0t", $time);
        $display("LOCAL INPUT READY: %b", local_in_ready);
        $display("ROUTE ERRORS: %b", route_error);
        $display("CROSSBAR CONFLICTS: %b", crossbar_conflict);
        $display("LOCAL OUTPUT VALID: %b", local_out_valid);

        @(posedge clk);
        #1;

        $display("FIRST CLOCK AFTER INJECTION: %0t", $time);
        $display("LOCAL INPUT READY: %b", local_in_ready);
        $display("LOCAL OUTPUT VALID: %b", local_out_valid);

        @(negedge clk);
        local_in_valid[0] = 1'b0;

        $display("INJECTION DEBUG COMPLETED");
        $finish;
    end

    initial begin
        #200;
        $display("DEBUG TIMEOUT");
        $finish;
    end

endmodule
