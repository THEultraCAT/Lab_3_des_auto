`timescale 1ns/1ns
module tb_intersection;
    localparam integer TICK_US = 100; // 5000 cycles at 50 MHz
    localparam integer TOLERANCE_NS = 5000; // Allow polling latency with UART traffic.
    reg clk = 0;
    reg key_n = 0;
    reg [7:0] sw = 8'h02;
    wire [3:0] red, green;
    wire [7:0] lamps = {green[3:2], green[1], red[3:2], green[0], red[1:0]};
    always #10 clk = ~clk;
    intersection_de1 dut (clk, key_n, sw, red, green);

    task expect_change(input [7:0] expected, input integer ticks);
        realtime started, duration_ns;
        integer duration_us;
        begin
            started = $realtime;
            duration_us = ticks * TICK_US;
            @(lamps);
            duration_ns = $realtime - started;
            if (lamps !== expected) $fatal(1, "Expected %02h, got %02h", expected, lamps);
            if (duration_us != 0 && (duration_ns < duration_us*1000 - TOLERANCE_NS ||
                                     duration_ns > duration_us*1000 + TOLERANCE_NS))
                $fatal(1, "Expected interval %0d us, got %0.3f us", duration_us, duration_ns/1000);
            $display("t=%9.3f us lamps=0x%02h interval=%9.3f us", $realtime/1000, lamps, duration_ns/1000);
        end
    endtask

    initial begin
        #1000 key_n = 0;
        #1000;
        if (lamps !== 8'h09) $fatal(1, "Reset must assert both red lights");
        key_n = 1;
        expect_change(8'h0C, 0);
        expect_change(8'h0A, 10);
        expect_change(8'h09, 2);
        expect_change(8'h21, 1);
        expect_change(8'h11, 10);
        expect_change(8'h09, 2);
        expect_change(8'h0C, 1);
        #150000 sw = 8'h03;
        expect_change(8'h09, 0);
        #600000;
        if (lamps !== 8'h09) $fatal(1, "SW0 must hold both reds");
        sw = 8'h02;
        expect_change(8'h0C, 0);
        #1000 key_n = 0;
        expect_change(8'h09, 0);
        $display("PASS: Nios II firmware, fast phase cycle, duration, SW0 hold/release, and KEY0 reset");
        $finish;
    end

    always @(lamps) begin
        if (lamps[2] && lamps[5]) $fatal(1, "Conflicting green lights");
    end
    initial begin
        #10000000 $fatal(1, "Simulation timed out");
    end
endmodule
