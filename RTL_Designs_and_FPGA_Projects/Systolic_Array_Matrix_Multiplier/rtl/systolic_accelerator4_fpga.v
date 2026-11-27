// Stage 5C: pipelined-input, synthesis-friendly Verilog-2005 accelerator.
// Same 4x4 output-stationary array, 8-bit signed operands, 32-bit accumulators.
// Stage 5B registered output readback. Stage 5C additionally registers
// the matrix operands one cycle ahead, splitting the controller-step -> MAC path.
// Top-level module for both Yosys and Quartus: systolic_accelerator4_fpga

module systolic_pe_synth #(
    parameter DATA_WIDTH = 8,
    parameter ACC_WIDTH = 32
) (
    input clk,
    input rst_n,
    input clear,
    input enable,
    input signed [DATA_WIDTH-1:0] a_in,
    input signed [DATA_WIDTH-1:0] b_in,
    output reg signed [DATA_WIDTH-1:0] a_out,
    output reg signed [DATA_WIDTH-1:0] b_out,
    output reg signed [ACC_WIDTH-1:0] acc_out
);
    wire signed [2*DATA_WIDTH-1:0] product;
    assign product = a_in * b_in;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            a_out <= 0;
            b_out <= 0;
            acc_out <= 0;
        end else if (clear) begin
            a_out <= 0;
            b_out <= 0;
            acc_out <= 0;
        end else if (enable) begin
            a_out <= a_in;
            b_out <= b_in;
            acc_out <= acc_out + product;
        end
    end
endmodule

module systolic_array4_flat #(
    parameter DATA_WIDTH = 8,
    parameter ACC_WIDTH = 32
) (
    input clk,
    input rst_n,
    input clear,
    input enable,
    input [4*DATA_WIDTH-1:0] a_left_flat,
    input [4*DATA_WIDTH-1:0] b_top_flat,
    output [16*ACC_WIDTH-1:0] c_flat
);
    // a_link has four rows of five nodes, including unused right-edge outputs.
    // b_link has five rows of four nodes, including unused bottom-edge outputs.
    wire signed [DATA_WIDTH-1:0] a_link [0:19];
    wire signed [DATA_WIDTH-1:0] b_link [0:19];

    genvar r, col;
    generate
        for (r=0; r<4; r=r+1) begin : A_INPUTS
            assign a_link[5*r] = a_left_flat[r*DATA_WIDTH +: DATA_WIDTH];
        end
        for (col=0; col<4; col=col+1) begin : B_INPUTS
            assign b_link[col] = b_top_flat[col*DATA_WIDTH +: DATA_WIDTH];
        end
        for (r=0; r<4; r=r+1) begin : ROWS
            for (col=0; col<4; col=col+1) begin : COLS
                systolic_pe_synth #(
                    .DATA_WIDTH(DATA_WIDTH),
                    .ACC_WIDTH(ACC_WIDTH)
                ) u_pe (
                    .clk(clk), .rst_n(rst_n), .clear(clear), .enable(enable),
                    .a_in(a_link[5*r+col]),
                    .b_in(b_link[4*r+col]),
                    .a_out(a_link[5*r+col+1]),
                    .b_out(b_link[4*(r+1)+col]),
                    .acc_out(c_flat[(4*r+col)*ACC_WIDTH +: ACC_WIDTH])
                );
            end
        end
    endgenerate
endmodule

module systolic_accelerator4_fpga #(
    parameter DATA_WIDTH = 8,
    parameter ACC_WIDTH = 32
) (
    input clk,
    input rst_n,
    input load_valid,
    input load_matrix,             // 0 = A, 1 = B
    input [3:0] load_index,       // row*4 + col
    input signed [DATA_WIDTH-1:0] load_data,
    input start,
    input stall,
    input [3:0] read_index,       // row*4 + col
    output busy,
    output done,
    output reg signed [ACC_WIDTH-1:0] read_data
);
    localparam [1:0] IDLE = 2'd0,
                     CLEAR = 2'd1,
                     COMPUTE = 2'd2,
                     FINISHED = 2'd3;

    reg [1:0] state;
    reg [3:0] step;                // 0 through 9, advances only when not stalled
    reg signed [DATA_WIDTH-1:0] a_mem [0:15];
    reg signed [DATA_WIDTH-1:0] b_mem [0:15];
    reg [15:0] a_written;
    reg [15:0] b_written;

    reg [4*DATA_WIDTH-1:0] a_left_flat;
    reg [4*DATA_WIDTH-1:0] b_top_flat;
    wire [16*ACC_WIDTH-1:0] results_flat;

    assign busy = (state == CLEAR) || (state == COMPUTE);
    assign done = (state == FINISHED);

    // Stage 5B: register the selected result on each rising clock edge.
    // External read contract: set read_index before a rising clk edge, then
    // sample read_data after that edge. The selected output does not change
    // combinationally when read_index changes between clock edges.
    // The PE accumulator registers remain unchanged; readback is one cycle.
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            read_data <= {ACC_WIDTH{1'b0}};
        else
            read_data <= results_flat[read_index*ACC_WIDTH +: ACC_WIDTH];
    end

    // Input-pipeline stage: precompute the next set of operands and register
    // them on the preceding edge. CLEAR has a spare cycle, so it prepares
    // step 0. COMPUTE consumes the registered operands for the current step
    // and, on the same edge, preloads those for the following step.
    //
    // Important: while stalled, BOTH the step counter and the input registers
    // hold. The PE enable is also low, so the array resumes without skipping
    // any multiply-accumulate operations.
    reg [3:0] feed_step;
    reg [4*DATA_WIDTH-1:0] scheduled_a;
    reg [4*DATA_WIDTH-1:0] scheduled_b;
    integer row, col;
    always @* begin
        if (state == CLEAR)
            feed_step = 4'd0;
        else
            feed_step = step + 4'd1;

        scheduled_a = {4*DATA_WIDTH{1'b0}};
        scheduled_b = {4*DATA_WIDTH{1'b0}};
        for (row=0; row<4; row=row+1) begin
            if ((feed_step >= row) && (feed_step < row+4))
                scheduled_a[row*DATA_WIDTH +: DATA_WIDTH] =
                    a_mem[4*row + feed_step - row];
        end
        for (col=0; col<4; col=col+1) begin
            if ((feed_step >= col) && (feed_step < col+4))
                scheduled_b[col*DATA_WIDTH +: DATA_WIDTH] =
                    b_mem[4*(feed_step-col) + col];
        end
    end

    // These are the registered input operands used by the original array.
    // Do not reset matrix storage; the load masks still enforce valid data.
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            a_left_flat <= {4*DATA_WIDTH{1'b0}};
            b_top_flat  <= {4*DATA_WIDTH{1'b0}};
        end else if (state == CLEAR || (state == COMPUTE && !stall)) begin
            a_left_flat <= scheduled_a;
            b_top_flat  <= scheduled_b;
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
            step <= 0;
            a_written <= 0;
            b_written <= 0;
            // Matrix storage is intentionally not reset. The written masks
            // guarantee that both matrices are initialized before start.
        end else begin
            case (state)
                IDLE, FINISHED: begin
                    if (load_valid) begin
                        if (load_matrix) begin
                            b_mem[load_index] <= load_data;
                            b_written[load_index] <= 1'b1;
                        end else begin
                            a_mem[load_index] <= load_data;
                            a_written[load_index] <= 1'b1;
                        end
                    end else if (start && (&a_written) && (&b_written)) begin
                        state <= CLEAR;
                    end
                end
                CLEAR: begin
                    step <= 0;
                    state <= COMPUTE;
                end
                COMPUTE: begin
                    if (!stall) begin
                        if (step == 4'd9)
                            state <= FINISHED;
                        else
                            step <= step + 4'd1;
                    end
                end
                default: state <= IDLE;
            endcase
        end
    end

    systolic_array4_flat #(
        .DATA_WIDTH(DATA_WIDTH), .ACC_WIDTH(ACC_WIDTH)
    ) u_array (
        .clk(clk),
        .rst_n(rst_n),
        .clear(state == CLEAR),
        .enable((state == COMPUTE) && !stall),
        .a_left_flat(a_left_flat),
        .b_top_flat(b_top_flat),
        .c_flat(results_flat)
    );
endmodule
