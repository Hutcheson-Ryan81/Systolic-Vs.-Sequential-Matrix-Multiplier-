`timescale 1ns/1ps
// Stage 5C regression for registered input scheduling and synchronous readback.
// Run this in EDA Playground with rtl/systolic_accelerator4_fpga.v as Design.
module tb_synthesis_top;
    logic clk = 0;
    always #5 clk = ~clk; // 10 ns period in simulation

    logic rst_n = 0;
    logic load_valid = 0;
    logic load_matrix = 0;
    logic [3:0] load_index = 0;
    logic signed [7:0] load_data = 0;
    logic start = 0;
    logic stall = 0;
    logic [3:0] read_index = 0;
    wire busy, done;
    wire signed [31:0] read_data;

    integer a [0:15];
    integer b [0:15];
    integer expected [0:15];
    integer i, j, k;

    systolic_accelerator4_fpga dut (
        .clk(clk), .rst_n(rst_n),
        .load_valid(load_valid), .load_matrix(load_matrix),
        .load_index(load_index), .load_data(load_data),
        .start(start), .stall(stall), .read_index(read_index),
        .busy(busy), .done(done), .read_data(read_data)
    );

    task automatic load_one(input bit mat, input integer addr, input integer value);
        @(negedge clk);
        load_valid = 1;
        load_matrix = mat;
        load_index = addr;
        load_data = value;
        @(posedge clk);
        #1;
        load_valid = 0;
    endtask

    task automatic load_both;
        integer n;
        begin
            for (n=0; n<16; n=n+1) load_one(0, n, a[n]);
            for (n=0; n<16; n=n+1) load_one(1, n, b[n]);
        end
    endtask

    task automatic compute_expected;
        integer r, col, t;
        begin
            for (r=0; r<4; r=r+1)
                for (col=0; col<4; col=col+1) begin
                    expected[4*r+col] = 0;
                    for (t=0; t<4; t=t+1)
                        expected[4*r+col] = expected[4*r+col] +
                            a[4*r+t] * b[4*t+col];
                end
        end
    endtask

    task automatic start_operation;
        begin
            @(negedge clk);
            start = 1;
            @(posedge clk);
            #1;
            start = 0;
            if (!busy || done)
                $fatal(1, "Expected busy=1, done=0 after accepted start");
            @(posedge clk); // CLEAR phase
            #1;
            if (!busy || done)
                $fatal(1, "Expected COMPUTE after CLEAR");
        end
    endtask

    task automatic check_matrix(input string label);
        integer addr;
        reg signed [31:0] previous_data;
        begin
            compute_expected();
            if (!done || busy)
                $fatal(1, "%s: expected done=1, busy=0", label);
            for (addr=0; addr<16; addr=addr+1) begin
                @(negedge clk);
                previous_data = read_data;
                read_index = addr;
                #1; // A synchronous read must NOT change until posedge.
                if (read_data !== previous_data)
                    $fatal(1, "%s: read_data changed before a clock edge", label);
                @(posedge clk);
                #1; // Registered read_data now contains selected result.
                if ($signed(read_data) !== expected[addr])
                    $fatal(1, "%s C[%0d][%0d]: got %0d, expected %0d",
                           label, addr/4, addr%4, read_data, expected[addr]);
            end
            $display("[PASS] %s: all 16 results match software reference", label);
        end
    endtask

    task automatic run_operation(input string label, input integer stall_after_cycle);
        integer active, pause_count;
        reg signed [31:0] held_result;
        begin
            start_operation();
            active = 0;
            while (active < 10) begin
                if (active == stall_after_cycle) begin
                    @(negedge clk);
                    read_index = 0;
                    stall = 1;
                    @(posedge clk);
                    #1; // First stalled edge captures PE(0,0) into read_data.
                    held_result = read_data;
                    if (!busy || done)
                        $fatal(1, "%s: stall changed busy/done", label);
                    for (pause_count=0; pause_count<2; pause_count=pause_count+1) begin
                        @(posedge clk);
                        #1;
                        if (!busy || done || read_data !== held_result)
                            $fatal(1, "%s: stall failed to hold datapath", label);
                    end
                    @(negedge clk);
                    stall = 0;
                end
                @(posedge clk);
                #1;
                active = active + 1;
                if (active < 10 && done)
                    $fatal(1, "%s: done asserted too early", label);
            end
            check_matrix(label);
        end
    endtask

    initial begin
        // Active-low asynchronous reset.
        repeat (2) @(posedge clk);
        @(negedge clk); rst_n = 1;
        @(negedge clk); start = 1; // Should be ignored: buffers empty.
        @(posedge clk); #1;
        start = 0;
        if (busy || done) $fatal(1, "Start accepted with unloaded matrices");
        $display("[PASS] Cannot start before loading both matrices");

        for (i=0; i<16; i=i+1) begin
            a[i] = i+1;
            b[i] = i+1;
        end
        load_both();
        run_operation("positive matrices", -1);

        // Second operation with signed inputs. Reuses the same hardware.
        for (i=0; i<16; i=i+1) begin
            a[i] = (i%7)-3;
            b[i] = 4-(i%9);
        end
        load_both();
        run_operation("signed matrices with three stalled cycles", 4);

        // Interrupt an in-progress operation with async reset, then reload.
        start_operation();
        repeat (3) begin @(posedge clk); #1; end
        @(negedge clk); rst_n = 0;
        #1;
        if (busy || done) $fatal(1, "Reset did not clear state");
        @(negedge clk); rst_n = 1;
        @(negedge clk); start = 1;
        @(posedge clk); #1;
        start = 0;
        if (busy || done) $fatal(1, "Reset did not clear load masks");
        $display("[PASS] Mid-computation reset invalidated the load masks");

        load_both();
        run_operation("reloaded after reset", -1);
        $display("[TB] ALL PIPELINED-INPUT SYNTHESIS-TOP TESTS PASSED");
        $finish;
    end
endmodule
