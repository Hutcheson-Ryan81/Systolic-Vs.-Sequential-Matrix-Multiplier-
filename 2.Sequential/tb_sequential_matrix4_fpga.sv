`timescale 1ns/1ps
// Check all 16 results and allow two clocks for each read.
module tb_sequential_matrix4_fpga;
    logic clk = 0;
    always #5 clk = ~clk;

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
    integer i, n, seed;

    sequential_matrix4_fpga dut (
        .clk(clk), .rst_n(rst_n),
        .load_valid(load_valid), .load_matrix(load_matrix),
        .load_index(load_index), .load_data(load_data),
        .start(start), .stall(stall), .read_index(read_index),
        .busy(busy), .done(done), .read_data(read_data)
    );

    task automatic write_one(input bit mat, input integer addr, input integer value);
        begin
            @(negedge clk);
            load_valid = 1;
            load_matrix = mat;
            load_index = addr;
            load_data = value;
            @(posedge clk); #1;
            load_valid = 0;
        end
    endtask

    task automatic load_both;
        integer idx;
        begin
            for (idx = 0; idx < 16; idx++) write_one(0, idx, a[idx]);
            for (idx = 0; idx < 16; idx++) write_one(1, idx, b[idx]);
        end
    endtask

    task automatic try_start_before_ready;
        begin
            @(negedge clk); start = 1;
            @(posedge clk); #1; start = 0;
            if (busy || done)
                $fatal(1, "Accepted start before both matrices were loaded");
        end
    endtask

    task automatic software_matmul;
        integer row, col, j;
        begin
            for (row = 0; row < 4; row++)
                for (col = 0; col < 4; col++) begin
                    expected[4*row+col] = 0;
                    for (j = 0; j < 4; j++)
                        expected[4*row+col] = expected[4*row+col]
                            + a[4*row+j] * b[4*j+col];
                end
        end
    endtask

    task automatic start_calculation;
        begin
            @(negedge clk); start = 1;
            @(posedge clk); #1; start = 0;
            if (!busy || done) $fatal(1, "Expected busy after start");
            @(posedge clk); #1;
            if (!busy || done) $fatal(1, "Expected COMPUTE after CLEAR");
            if ($signed(dut.a_operand) !== a[0] || $signed(dut.b_operand) !== b[0])
                $fatal(1, "CLEAR did not prefetch first A/B operands");
        end
    endtask

    task automatic check_results(input string label);
        integer idx;
        reg signed [31:0] before_edge;
        begin
            software_matmul();
            if (!done || busy)
                $fatal(1, "%s: expected done=1 and busy=0", label);
            for (idx = 0; idx < 16; idx++) begin
                @(negedge clk);
                before_edge = read_data;
                read_index = idx;
                #1;
                if (read_data !== before_edge)
                    $fatal(1, "%s: read_data changed without rising edge", label);
                @(posedge clk); #1;
                @(posedge clk); #1;
                if ($signed(read_data) !== expected[idx])
                    $fatal(1, "%s: C[%0d][%0d] got %0d, expected %0d",
                           label, idx/4, idx%4, $signed(read_data), expected[idx]);
                if (!done || busy)
                    $fatal(1, "%s: done should remain high while reading", label);
            end
            $display("[PASS] %s: all 16 results match software reference",label);
        end
    endtask

    task automatic run_test(input string label, input integer inject_stall_at);
        integer active, st;
        begin
            start_calculation();
            active = 0;
            while (active < 64) begin
                if (active == inject_stall_at) begin
                    @(negedge clk); stall = 1;
                    for (st = 0; st < 3; st++) begin
                        @(posedge clk); #1;
                        if (!busy || done)
                            $fatal(1, "%s: changed state while stalled", label);
                    end
                    @(negedge clk); stall = 0;
                end
                @(posedge clk); #1;
                active = active + 1;
                if (active < 64 && done)
                    $fatal(1, "%s: done early at active cycle %0d", label,active);
                if (active == 64 && (!done || busy))
                    $fatal(1, "%s: expected done exactly after 64 active cycles",label);
            end
            check_results(label);
        end
    endtask

    initial begin
        repeat (2) @(posedge clk);
        @(negedge clk); rst_n = 1;
        try_start_before_ready();

        for (i = 0; i < 16; i++) begin
            a[i] = i+1;
            b[i] = i+1;
        end
        for (i = 0; i < 16; i++) write_one(0, i, a[i]);
        try_start_before_ready();
        for (i = 0; i < 16; i++) write_one(1, i, b[i]);
        run_test("positive matrices", -1);
        run_test("stall at first product", 0);
        run_test("stall at final product of first output", 3);
        run_test("stall at last product", 63);

        for (i = 0; i < 16; i++) begin
            a[i] = (i%7)-3;
            b[i] = 4-(i%9);
        end
        load_both();
        run_test("signed matrices with 3 stalled cycles", 17);

        start_calculation();
        repeat (5) begin @(posedge clk); #1; end
        @(negedge clk); rst_n = 0;
        #1;
        if (busy || done) $fatal(1,"Reset failed to clear FSM");
        @(negedge clk); rst_n = 1;
        try_start_before_ready();
        load_both();
        run_test("after mid-compute reset", -1);

        // Repeat the same five matrix pairs on each run.
        seed = 32'h13579bdf;
        for (n = 0; n < 5; n++) begin
            for (i = 0; i < 16; i++) begin
                seed = seed * 1664525 + 1013904223;
                a[i] = (seed[7:0] % 17) - 8;
                seed = seed * 1664525 + 1013904223;
                b[i] = (seed[7:0] % 17) - 8;
            end
            load_both();
            run_test($sformatf("random_%0d", n), -1);
        end
        $display("[TB] ALL PREFETCHED-OPERAND SEQUENTIAL TESTS PASSED");
        $finish;
    end
endmodule
