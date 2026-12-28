# Systolic vs. sequential matrix multiplication

I built two 4×4 matrix multipliers to see how much computation time I could save by using more hardware. Both take signed 8-bit inputs and produce signed 32-bit results. At 100 MHz, the systolic array needs 10 active cycles (100 ns) and the sequential design needs 64 (640 ns). These figures exclude loading and readback.

[Technical report](1.Docs/Matrix_Accelerator_Technical_Report.pdf) · [Project reflection](1.Docs/Project_Overview_and_Reflection.pdf) · [Run the designs](1.Docs/REPRODUCING_RESULTS.md) · [Timing fixes and screenshots](4.Results/README.md)

## Compare the designs

| Design | Data flow | Source | VCS results | Quartus setup |
| --- | --- | --- | --- | --- |
| Systolic | 16 MACs pass operands across rows and down columns | [RTL](3.Systolic/systolic_accelerator4_fpga.v) · [Testbench](3.Systolic/tb_synthesis_top.sv) | [Passed](4.Results/Systolic/Systolic_Pipelined_Inputs_vcs_pass.png) | [+0.549 ns](4.Results/Systolic/Systolic_Pipelined_Inputs_setup_pass.png) |
| Sequential | One MAC processes all 64 products in order | [RTL](2.Sequential/sequential_matrix4_fpga.v) · [Testbench](2.Sequential/tb_sequential_matrix4_fpga.sv) | [Passed](4.Results/Sequential/Sequential_Prefetched_Operands_vcs_pass.png) | [+0.373 ns](4.Results/Sequential/Sequential_Prefetched_Operands_setup_pass.png) |

Both designs passed simulation before they met timing. Registering the result output helped both designs. Pipelining the systolic inputs and prefetching the sequential operands resolved the remaining setup violations.

Quartus Prime Lite targeted a Cyclone IV E with example I/O delays. The [full comparison](4.Results/final_metrics.csv) reports post-fit estimates. Neither design has been tested on a physical board.

## Technology and AI use

I worked with the RTL and personally ran and checked the VCS simulations, Yosys synthesis, Quartus compilations, and timing reports. AI assisted with some code examples, debugging suggestions, and preparing the final documentation. I reviewed the results and carried out the reported tool runs myself.
