# Systolic Array vs. Sequential Matrix Multiplier

I built this project to get more experience with RTL design and to compare two approaches to matrix multiplication. I started with a multiply-accumulate (MAC) processing element, connected four into a row, and then built a 4x4 systolic array with 16 processing elements. I added a controller to load the matrices, schedule operands and indicate when computation was finished.

I also built a sequential version that uses one MAC unit to perform the same calculations. Both designs support signed 8-bit inputs and produce signed 32-bit results.

## Design and testing

The systolic design passes A values across the rows and B values down the columns. Each PE accumulates its own output. The sequential design works through the 64 products one at a time, reusing the same multiplier and accumulator.

I checked the results using SystemVerilog testbenches in EDA Playground with Synopsys VCS. The tests compared all 16 outputs against a software calculation and included signed values, random matrices, stalls, and resets. The final versions passed these tests.

I synthesized both designs with Yosys and Quartus Prime Lite 25.1 for a Cyclone IV E FPGA (EP4CE115F29C7).

## Results

The final Quartus results below use the same 100 MHz clock constraint and example external I/O delays.

| Measurement | Systolic array | Sequential |
|---|---:|---:|
| MAC units | 16 | 1 |
| Active compute cycles | 10 | 64 |
| Logic elements | 1,530 | 499 |
| Registers | 1,033 | 364 |
| Embedded multiplier elements | 16 | 1 |
| Dedicated memory bits | 0 | 512 |
| Restricted Fmax | 105.81 MHz | 103.87 MHz |
| Worst setup slack | +0.549 ns | +0.373 ns |
| Worst hold slack (slow 85°C) | +0.384 ns | +0.384 ns |

At an equal 100 MHz clock, this works out to 100 ns of active compute time for the systolic array and 640 ns for the sequential unit. The systolic version uses 6.4 times fewer compute cycles, but needs more hardware. These figures exclude input loading and output readback; they are not measured end-to-end throughput or physical board timings.

## Timing problems and changes

Both initial versions passed simulation but failed the 100 MHz setup requirement in Quartus. This turned into the most useful part of the project.

For the parallel design, the original worst-case setup slack was -2.670 ns. The slow path went from a PE accumulator through the result selector to an external output. Registering the result output improved slack to -0.447 ns. The new critical path then ran from the controller's step counter into a PE accumulator. By registering the A and B inputs one step ahead, I got the final setup slack to +0.549 ns.

For the sequential design, setup slack started at -3.923 ns. Its result-memory read path was too slow. Adding a readback stage improved it to -3.135 ns, but then the path from input memory to the computation became critical. Prefetching A and B into registers before the MAC brought the final slack to +0.373 ns.

These changes showed me why correct simulation results do not guarantee that a circuit can run at a given clock speed. Register placement and memory mapping can make a substantial difference.

See the [timing debugging notes](1.Documentation/TIMING_DEBUGGING.md) and the [timing screenshots](3.EDA_Simulation_Evidence/README.md) for the detailed failures and fixes.

## Source code and test results

- [Systolic array RTL](2.RTL_Designs_and_FPGA_Projects/Systolic_Array_Matrix_Multiplier/rtl/systolic_accelerator4_fpga.v) and [testbench](2.RTL_Designs_and_FPGA_Projects/Systolic_Array_Matrix_Multiplier/tb/tb_synthesis_top.sv)
- [Sequential multiplier RTL](2.RTL_Designs_and_FPGA_Projects/Sequential_Matrix_Multiplier/rtl/sequential_matrix4_fpga.v) and [testbench](2.RTL_Designs_and_FPGA_Projects/Sequential_Matrix_Multiplier/tb/tb_sequential_matrix4_fpga.sv)
- [Quartus and Yosys setup instructions](1.Documentation/REPRODUCING_RESULTS.md)
- [Technical report](1.Documentation/Matrix_Accelerator_Technical_Report.pdf) and [project overview](1.Documentation/Project_Overview_and_Reflection.pdf)
- [Systolic simulation pass](3.EDA_Simulation_Evidence/VCS_Simulation_Evidence/Systolic_Pipelined_Inputs_vcs_pass.png) and [sequential simulation pass](3.EDA_Simulation_Evidence/VCS_Simulation_Evidence/Sequential_Prefetched_Operands_vcs_pass.png)
- [Systolic setup timing pass](3.EDA_Simulation_Evidence/Systolic_Array_Timing_Evidence/Systolic_Pipelined_Inputs_setup_pass.png) and [sequential setup pass](3.EDA_Simulation_Evidence/Sequential_Multiplier_Timing_Evidence/Sequential_Prefetched_Operands_setup_pass.png)

The source and timing results here represent simulation, synthesis, and post-fit static timing analysis. I have not tested either design on a physical FPGA board.

## Technology and AI use

I worked with the RTL and personally ran and checked the VCS simulations, Yosys synthesis, Quartus compilations, and timing reports. AI assisted with some code examples, debugging suggestions, and preparing the final documentation. I reviewed the results and carried out the reported tool runs myself.
