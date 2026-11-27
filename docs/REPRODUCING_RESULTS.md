# Reproducing the tests

For the final working parallel design, use the RTL in `implementations/parallel/rtl/` and testbench in `implementations/parallel/tb/`. In EDA Playground select SystemVerilog and Synopsys VCS for language and simulator, then save and press 'Run'. the passing message should be `[TB] ALL TESTS PASSED`.

For the final sequential design, use `implementations/sequential/rtl/` and `implementations/sequential/tb/` with the same simulator and language. The passing message was `[TB] ALL TESTS PASSED`.

For Yosys, first run 'yosys -V' and then paste in `yosys -l yosys/synthesis.log -s yosys/run_yosys.ys` from the directory in OSS CAD Suite. You should see the statistics as well as 2 tests passed.

For Quartus Prime Lite 25.1, open the `.qpf` in the implementation's `quartus/` folder, compile, and inspect the Timing Analyzer setup, hold, and Fmax reports. This project uses the Cyclone IV E EP4CE115F29C7. The `.sdc` files assume a 10 ns clock with example I/O delays, not measured board constraints and there are no board specific pin assignments.

Quartus Fmax, resource counts and timing can vary with version, compilation settings, and FPGA target. The included screenshots show the reported results. Full Quartus project build databases and raw VCS stdout logs are not included due to length.
