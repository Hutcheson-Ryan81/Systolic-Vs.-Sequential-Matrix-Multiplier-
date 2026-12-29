# How I tested the matrix multipliers

I used the same procedure for [the sequential multiplier](../2.Sequential/) and [the systolic array](../3.Systolic/). Each folder contains the Verilog design and its SystemVerilog testbench.

## Functional simulation

The original VCS screenshots show the longer messages used at the time.

In EDA Playground, select SystemVerilog and Synopsys VCS. Paste the .v file into Design and the .sv file into Testbench. Run and check the final message.

Both testbenches end with `[TB] ALL TESTS PASSED`. The sequential version also checks five random matrix pairs with a fixed seed.

## Synthesis

Run `yosys -l yosys/synthesis.log -s yosys/run_yosys.ys` from the chosen design directory. Check the log for structural issues and cell counts.

## Quartus

I used Quartus Prime Lite 25.1 with the Cyclone IV E EP4CE115F29C7. Open the .qpf in the design’s quartus folder, compile and check setup, hold and restricted Fmax in the Timing Analyzer.

I used a 10 ns clock and example I/O delays. I haven't assigned pins for a specific board. The [screenshots](../4.Results/) show my original runs. Results can vary with the Quartus version and fitter settings. I kept screenshots in place of full build databases and raw simulation logs.
