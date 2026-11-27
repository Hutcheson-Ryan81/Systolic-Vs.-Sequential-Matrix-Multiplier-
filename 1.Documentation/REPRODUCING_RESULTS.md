# Reproducing the tests

For the final systolic-array design, use the RTL in `2.RTL_Designs_and_FPGA_Projects/Systolic_Array_Matrix_Multiplier/rtl/` and testbench in `2.RTL_Designs_and_FPGA_Projects/Systolic_Array_Matrix_Multiplier/tb/`. In EDA Playground select SystemVerilog and Synopsys VCS for language and simulator, then save and press 'Run'. the successful final testbench message is `[TB] ALL PIPELINED-INPUT SYNTHESIS-TOP TESTS PASSED`.

For the final sequential matrix multiplier, use `2.RTL_Designs_and_FPGA_Projects/Sequential_Matrix_Multiplier/rtl/` and `2.RTL_Designs_and_FPGA_Projects/Sequential_Matrix_Multiplier/tb/` with the same simulator and language. The successful final testbench message is `[TB] ALL PREFETCHED-OPERAND SEQUENTIAL TESTS PASSED`.

For Yosys, first run 'yosys -V' and then paste in `yosys -l yosys/synthesis.log -s yosys/run_yosys.ys` from the directory in OSS CAD Suite. Check the `check` and `stat` sections of the synthesis log; Yosys is a synthesis tool, not a simulator.

For Quartus Prime Lite 25.1, open the `.qpf` in the implementation's `quartus/` folder, compile, and inspect the Timing Analyzer setup, hold, and Fmax reports. This project uses the Cyclone IV E EP4CE115F29C7. The `.sdc` files assume a 10 ns clock with example I/O delays, not measured board constraints and there are no board specific pin assignments.

Quartus Fmax, resource counts and timing can vary with version, compilation settings, and FPGA target. The included screenshots show the reported results. Full Quartus project build databases and raw VCS stdout logs are not included due to length.
