// Stage 6C: operand-prefetched single-MAC sequential baseline for the 4x4 systolic array.
// Verilog-2005 compatible. Same external interface / data widths as Stage 5C.
// One multiply-accumulate operation per active COMPUTE clock.
// Prefetch A/B operands one active step ahead to remove RAM->MAC->acc path.
// 16 outputs * 4 products/output = 64 active compute cycles.
module sequential_matrix4_fpga #(
    parameter DATA_WIDTH = 8,
    parameter ACC_WIDTH = 32
) (
    input clk,
    input rst_n,
    input load_valid,
    input load_matrix,            // 0=A, 1=B
    input [3:0] load_index,      // row*4 + col
    input signed [DATA_WIDTH-1:0] load_data,
    input start,
    input stall,
    input [3:0] read_index,
    output busy,
    output done,
    output reg signed [ACC_WIDTH-1:0] read_data
);
    localparam [1:0] IDLE     = 2'd0,
                     CLEAR    = 2'd1,
                     COMPUTE  = 2'd2,
                     FINISHED = 2'd3;

    reg [1:0] state;
    reg signed [DATA_WIDTH-1:0] a_mem [0:15];
    reg signed [DATA_WIDTH-1:0] b_mem [0:15];
    reg signed [ACC_WIDTH-1:0] c_mem [0:15];
    reg [15:0] a_written, b_written;

    reg [3:0] out_index;        // Output C row*4 + col, 0...15
    reg [1:0] k;                // Which dot-product term, 0...3
    reg signed [ACC_WIDTH-1:0] acc;

    // For output C[row,col], multiply A[row,k] with B[k,col].
    // Prefetch A/B ahead of MAC. CLEAR preloads product (out_index=0,k=0).
    // Each unstalled COMPUTE edge consumes current operands and prefetches
    // the next term; both operands and indices hold on stall.
    reg signed [DATA_WIDTH-1:0] a_operand;
    reg signed [DATA_WIDTH-1:0] b_operand;

    wire [3:0] next_out_index = out_index + ((k == 2'd3) ? 4'd1 : 4'd0);
    wire [1:0] next_k = k + 2'd1;
    wire [3:0] next_a_address = {next_out_index[3:2], next_k};
    wire [3:0] next_b_address = {next_k, next_out_index[1:0]};
    wire signed [2*DATA_WIDTH-1:0] product;
    assign product = a_operand * b_operand;

    assign busy = (state == CLEAR) || (state == COMPUTE);
    assign done = (state == FINISHED);

    // Two-stage result readback. Results valid only after done.
    reg signed [ACC_WIDTH-1:0] read_stage;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            read_stage <= {ACC_WIDTH{1'b0}};
            read_data  <= {ACC_WIDTH{1'b0}};
        end else begin
            read_stage <= c_mem[read_index];
            read_data  <= read_stage;
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
            out_index <= 4'd0;
            k <= 2'd0;
            acc <= {ACC_WIDTH{1'b0}};
            a_operand <= {DATA_WIDTH{1'b0}};
            b_operand <= {DATA_WIDTH{1'b0}};
            a_written <= 16'd0;
            b_written <= 16'd0;
            // Arrays intentionally not reset. Written masks guard start.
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
                    out_index <= 4'd0;
                    k <= 2'd0;
                    acc <= {ACC_WIDTH{1'b0}};
                    a_operand <= a_mem[4'd0];
                    b_operand <= b_mem[4'd0];
                    state <= COMPUTE;
                end
                COMPUTE: begin
                    if (!stall) begin
                        if (!(k == 2'd3 && out_index == 4'd15)) begin
                            a_operand <= a_mem[next_a_address];
                            b_operand <= b_mem[next_b_address];
                        end
                        if (k == 2'd3) begin
                            c_mem[out_index] <= acc + product;
                            acc <= {ACC_WIDTH{1'b0}};
                            k <= 2'd0;
                            if (out_index == 4'd15)
                                state <= FINISHED;
                            else
                                out_index <= out_index + 4'd1;
                        end else begin
                            acc <= acc + product;
                            k <= k + 2'd1;
                        end
                    end
                end
                default: state <= IDLE;
            endcase
        end
    end
endmodule
