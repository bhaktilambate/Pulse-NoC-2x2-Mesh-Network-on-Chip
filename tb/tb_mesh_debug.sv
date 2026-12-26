`timescale 1ns/1ps

module tb_mesh_debug;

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

        $display("MESH DEBUG START");

        repeat (4) @(posedge clk);
        @(negedge clk);

        rst_n = 1;

        $display("RESET RELEASED at %0t", $time);
        $display("local_in_ready = %b", local_in_ready);

        @(negedge clk);
        $display("TIME = %0t", $time);
        $display("local_in_ready = %b", local_in_ready);
        $display("local_out_valid = %b", local_out_valid);

        #1;
        $display("DEBUG TEST COMPLETED");
        $finish;
    end

    initial begin
        #200;
        $display("DEBUG TIMEOUT");
        $finish;
    end

endmodule
