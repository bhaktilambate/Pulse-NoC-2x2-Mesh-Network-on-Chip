`timescale 1ns/1ps

module tb_router_inject_debug;

    import noc_pkg::*;

    logic clk;
    logic rst_n;

    logic [4:0] in_valid;
    logic [319:0] in_flits;
    logic [4:0] in_ready;

    logic [4:0] out_valid;
    logic [319:0] out_flits;
    logic [4:0] out_ready;

    logic [4:0] route_error;
    logic [4:0] crossbar_conflict;

    logic [63:0] header_flit;

    noc_router #(
        .ROUTER_X(2'd0),
        .ROUTER_Y(2'd0)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .in_valid(in_valid),
        .in_flits(in_flits),
        .in_ready(in_ready),
        .out_valid(out_valid),
        .out_flits(out_flits),
        .out_ready(out_ready),
        .route_error(route_error),
        .crossbar_conflict(crossbar_conflict)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        rst_n = 0;
        in_valid = 0;
        in_flits = 0;
        out_ready = 0;

        out_ready[PORT_EAST] = 1'b1;

        header_flit = 64'd0;
        header_flit[63:62] = FLIT_HEADER;
        header_flit[61:60] = TRAFFIC_NORMAL;
        header_flit[59:58] = 2'd0;
        header_flit[57:56] = 2'd0;
        header_flit[55:54] = 2'd1;
        header_flit[53:52] = 2'd1;
        header_flit[51:44] = 8'h31;
        header_flit[43:0] = 44'h12345;

        $display("STANDALONE ROUTER DEBUG START");

        repeat (4) @(posedge clk);
        @(negedge clk);

        rst_n = 1'b1;

        $display("RESET RELEASED: %0t", $time);
        $display("INPUT READY: %b", in_ready);

        @(negedge clk);

        in_flits[4*64 +: 64] = header_flit;
        in_valid[PORT_LOCAL] = 1'b1;

        $display("HEADER PRESENTED: %0t", $time);

        #1;

        $display("AFTER COMBINATIONAL SETTLE: %0t", $time);
        $display("INPUT READY: %b", in_ready);
        $display("OUTPUT VALID: %b", out_valid);
        $display("OUTPUT FLIT EAST: %h", out_flits[2*64 +: 64]);
        $display("ROUTE ERROR: %b", route_error);
        $display("CROSSBAR CONFLICT: %b", crossbar_conflict);

        @(posedge clk);
        #1;

        $display("AFTER FIRST CLOCK: %0t", $time);
        $display("INPUT READY: %b", in_ready);
        $display("OUTPUT VALID: %b", out_valid);
        $display("OUTPUT FLIT EAST: %h", out_flits[2*64 +: 64]);

        @(negedge clk);
        in_valid[PORT_LOCAL] = 1'b0;

        $display("ROUTER DEBUG COMPLETED");
        $finish;
    end

    initial begin
        #200;
        $display("ROUTER DEBUG TIMEOUT");
        $finish;
    end

endmodule
