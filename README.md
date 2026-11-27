# Screenshot Evidence Index

These PNG files are **copies of screenshots submitted during development**, not generated timing reports. The project uses the numbers visible in those screenshots; the original full Quartus compilation database and full VCS/Yosys log files are not part of this package.

## Functional simulation
- `simulation/parallel_stage4_13_matrix_tests.png` — controller-driven 4x4 accelerator, 13 matrix test groups and control checks passed
- `simulation/parallel_stage5B_vcs_pass.png` — registered readback tests passed
- `simulation/parallel_stage5C_vcs_pass.png` — final pipelined-input parallel RTL passed
- `simulation/sequential_stage6_vcs_pass.png` — original sequential baseline passed
- `simulation/sequential_stage6B_vcs_pass.png` — two-stage readback tests passed
- `simulation/sequential_stage6C_vcs_pass.png` — final prefetched-operand sequential RTL passed

## Parallel implementation
- `parallel/Stage5_quartus_resources.png` — original FPGA resource summary
- `parallel/Stage5_setup_failure.png` — -2.670 ns setup slack
- `parallel/Stage5_critical_path.png` — accumulator to `read_data` pin
- `parallel/Stage5B_setup_failure.png` — -0.447 ns setup slack
- `parallel/Stage5B_critical_path.png` — `step` register to PE accumulator
- `parallel/Stage5C_quartus_resources.png` — 1,530 LEs, 1,033 registers, 16 multiplier elements
- `parallel/Stage5C_setup_pass.png` — +0.549 ns setup slack
- `parallel/Stage5C_hold_pass.png` — +0.384 ns hold slack
- `parallel/Stage5C_restricted_fmax.png` — 105.81 MHz restricted Fmax

## Sequential implementation
- `sequential/Stage6_quartus_resources.png` — original FPGA resource summary
- `sequential/Stage6_setup_failure.png` — -3.923 ns setup slack
- `sequential/Stage6_critical_path.png` — inferred result RAM to output pin
- `sequential/Stage6B_quartus_resources.png` — after two-stage readback
- `sequential/Stage6B_setup_failure.png` — -3.135 ns setup slack
- `sequential/Stage6B_critical_path.png` — inferred A RAM to write-data path
- `sequential/Stage6C_quartus_resources.png` — 499 LEs, 364 registers, one multiplier element
- `sequential/Stage6C_setup_pass.png` — +0.373 ns setup slack
- `sequential/Stage6C_hold_pass.png` — +0.384 ns hold slack
- `sequential/Stage6C_restricted_fmax.png` — 103.87 MHz restricted Fmax
- `sequential/Stage6C_critical_path.png` — controller `state.COMPUTE` to `busy`

## Yosys screenshots
- `yosys/` — portions of generic cell statistics displayed during synthesis (20,582 parallel; 3,996 sequential)

## Evidence scope
The source packages and submitted screenshots are included. Full raw VCS stdout logs, complete Yosys `synthesis.log` outputs, exported Quartus Timing Analyzer reports, and physical board measurements are not part of this portfolio.
