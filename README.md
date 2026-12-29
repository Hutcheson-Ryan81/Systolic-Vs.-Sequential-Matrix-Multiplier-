# Systolic vs. sequential matrix multiplication

I built two 4×4 matrix multipliers to see how much time I could save with 16 multiply-accumulate units instead of one. At 100 MHz, the array needs 10 active cycles (100 ns) and the single MAC needs 64 (640 ns). That leaves out loading, clearing, stalls and readback.

[Technical report](1.Docs/Matrix_Accelerator_Technical_Report.pdf) · [Project reflection](1.Docs/Project_Overview_and_Reflection.pdf) · [Run the designs](1.Docs/REPRODUCING_RESULTS.md) · [Timing fixes and screenshots](4.Results/README.md)

## Compare the designs

| Design | Data flow | Source | VCS results | Quartus setup |
| --- | --- | --- | --- | --- |
| Systolic | 16 MACs pass operands across rows and down columns | [RTL](3.Systolic/systolic_accelerator4_fpga.v) · [Testbench](3.Systolic/tb_synthesis_top.sv) | [Passed](4.Results/Systolic/Systolic_Pipelined_Inputs_vcs_pass.png) | [+0.549 ns](4.Results/Systolic/Systolic_Pipelined_Inputs_setup_pass.png) |
| Sequential | One MAC processes all 64 products in order | [RTL](2.Sequential/sequential_matrix4_fpga.v) · [Testbench](2.Sequential/tb_sequential_matrix4_fpga.sv) | [Passed](4.Results/Sequential/Sequential_Prefetched_Operands_vcs_pass.png) | [+0.373 ns](4.Results/Sequential/Sequential_Prefetched_Operands_setup_pass.png) |

Both designs passed simulation but missed 100 MHz in Quartus. The first delay came from reading out a result I had already calculated. Registering the output helped. To meet timing, I also had to load the next inputs one clock early.

I used example I/O delays for the Cyclone IV E in Quartus Prime Lite. The [full comparison](4.Results/final_metrics.csv) shows how much hardware each design used. I haven't tested either design on a board.

## Tools and assistance

I ran the VCS simulations, Yosys synthesis and Quartus timing analysis. I used AI for code examples, debugging, testbench cleanup and help writing and formatting the reports.
