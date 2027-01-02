# Reproducing the tests

For the final systolic array design, use the RTL in `2.RTL_Designs_and_FPGA_Projects/Systolic_Array_Matrix_Multiplier/rtl/` and testbench in `2.RTL_Designs_and_FPGA_Projects/Systolic_Array_Matrix_Multiplier/tb/`. In EDA Playground select SystemVerilog and Synopsys VCS for language and simulator, then save and press 'Run'. The successful final testbench message is `[TB] ALL TESTS PASSED`.

For the final sequential matrix multiplier, use `2.RTL_Designs_and_FPGA_Projects/Sequential_Matrix_Multiplier/rtl/` and `2.RTL_Designs_and_FPGA_Projects/Sequential_Matrix_Multiplier/tb/` with the same simulator and language. The successful final testbench message is `[TB] ALL TESTS PASSED`.

For Yosys, first run 'yosys -V' and then paste in `yosys -l yosys/synthesis.log -s yosys/run_yosys.ys` from the corresponding multiplier folder containing `rtl/`, `tb/` and `yosys/`. Check the `check` and `stat` sections of the synthesis log.

For Quartus Prime Lite 25.1, open the `.qpf` in the implementation's `quartus/` folder, compile, and inspect the Timing Analyzer setup, hold, and Fmax reports. This project uses the Cyclone IV E EP4CE115F29C7. 

The original VCS screenshots in `3.EDA_Simulation_Evidence` show older success messages. The current testbenches use the same short message.
