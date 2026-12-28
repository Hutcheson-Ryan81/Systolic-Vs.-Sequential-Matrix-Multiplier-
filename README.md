# Systolic vs. sequential matrix multiplication

I wanted to see how much time I could save on a 4×4 matrix multiplication if I used 16 multiply-accumulate (MAC) units instead of one. I gave both designs the same signed 8-bit inputs and checked all 16 signed 32-bit results. At 100 MHz, the array takes 10 active cycles (100 ns) and the sequential version takes 64 (640 ns). These times exclude loading, clearing, stalls and readback.

[Technical report](1.Docs/Matrix_Accelerator_Technical_Report.pdf) · [Project reflection](1.Docs/Project_Overview_and_Reflection.pdf) · [Run the designs](1.Docs/REPRODUCING_RESULTS.md) · [Timing fixes and screenshots](4.Results/README.md)

## Compare the designs

| Design | Data flow | Source | VCS results | Quartus setup |
| --- | --- | --- | --- | --- |
| Systolic | 16 MACs pass operands across rows and down columns | [RTL](3.Systolic/systolic_accelerator4_fpga.v) · [Testbench](3.Systolic/tb_synthesis_top.sv) | [Passed](4.Results/Systolic/Systolic_Pipelined_Inputs_vcs_pass.png) | [+0.549 ns](4.Results/Systolic/Systolic_Pipelined_Inputs_setup_pass.png) |
| Sequential | One MAC processes all 64 products in order | [RTL](2.Sequential/sequential_matrix4_fpga.v) · [Testbench](2.Sequential/tb_sequential_matrix4_fpga.sv) | [Passed](4.Results/Sequential/Sequential_Prefetched_Operands_vcs_pass.png) | [+0.373 ns](4.Results/Sequential/Sequential_Prefetched_Operands_setup_pass.png) |

The most interesting part came after both designs passed simulation. Both missed my 100 MHz target in Quartus, and in both cases the first delay I had to fix came from reading out a result. I added an output register, checked the new critical paths and then changed when each design loaded its operands.

I used example I/O delays for the Cyclone IV E in Quartus Prime Lite. The [full comparison](4.Results/final_metrics.csv) shows how much hardware each design used. I haven't tested either design on a board.

## Technology and AI use

I worked on the RTL and testbenches and ran the VCS simulations, Yosys synthesis and Quartus timing analysis myself. I used AI for code examples, debugging suggestions and help writing and formatting the reports. I checked the results against my own tool runs.
