# Reproducing the matrix multiplier results

Start in `2.Sequential` or `3.Systolic`. Each contains one Verilog design and its SystemVerilog testbench.

## Functional simulation

In EDA Playground, select SystemVerilog and Synopsys VCS. Paste the .v file into Design and the .sv file into Testbench. Run and check the final message.

- Sequential — `[TB] ALL PREFETCHED-OPERAND SEQUENTIAL TESTS PASSED`
- Systolic — `[TB] ALL PIPELINED-INPUT SYNTHESIS-TOP TESTS PASSED`

## Synthesis

Run `yosys -l yosys/synthesis.log -s yosys/run_yosys.ys` from the chosen design directory. Check the log for structural issues and cell counts.

## Quartus

For Quartus Prime Lite 25.1, open the `.qpf` in the implementation's `quartus/` folder, compile, and inspect the Timing Analyzer setup, hold, and Fmax reports. This project uses the Cyclone IV E EP4CE115F29C7. The `.sdc` files assume a 10 ns clock with example I/O delays, with no board-specific pin assignments.

Quartus Fmax, resource counts and timing can vary with version, compilation settings, and FPGA target. The included screenshots show the reported results. Full Quartus project build databases and raw VCS stdout logs are not included due to length.
