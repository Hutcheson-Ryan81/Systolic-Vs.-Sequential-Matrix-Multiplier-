# EDA Simulation, Synthesis, and FPGA Timing Evidence

These PNG files are **copies of screenshots submitted during development**, not generated timing reports. The project uses the numbers visible in those screenshots, and the original full Quartus compilation database and full VCS/Yosys log files are not part of this package.

## VCS functional simulation

The screenshots show earlier runs. The current testbenches print `[TB] ALL TESTS PASSED` after all checks pass.
- `VCS_Simulation_Evidence/Systolic_Controller_13_matrix_tests.png` — controller-driven 4x4 accelerator, 13 matrix test groups and control checks passed
- `VCS_Simulation_Evidence/Systolic_Registered_Readback_vcs_pass.png` — registered readback tests passed
- `VCS_Simulation_Evidence/Systolic_Pipelined_Inputs_vcs_pass.png` — final pipelined-input parallel RTL passed
- `VCS_Simulation_Evidence/Sequential_Original_vcs_pass.png` — original sequential baseline passed
- `VCS_Simulation_Evidence/Sequential_Registered_Readback_vcs_pass.png` — two-stage readback tests passed
- `VCS_Simulation_Evidence/Sequential_Prefetched_Operands_vcs_pass.png` — final prefetched-operand sequential RTL passed

## Systolic array — FPGA timing
- `Systolic_Array_Timing_Evidence/Systolic_Original_quartus_resources.png` — original FPGA resource summary
- `Systolic_Array_Timing_Evidence/Systolic_Original_setup_failure.png` — -2.670 ns setup slack
- `Systolic_Array_Timing_Evidence/Systolic_Original_critical_path.png` — accumulator to `read_data` pin
- `Systolic_Array_Timing_Evidence/Systolic_Registered_Readback_setup_failure.png` — -0.447 ns setup slack
- `Systolic_Array_Timing_Evidence/Systolic_Registered_Readback_critical_path.png` — `step` register to PE accumulator
- `Systolic_Array_Timing_Evidence/Systolic_Pipelined_Inputs_quartus_resources.png` — 1,530 LEs, 1,033 registers, 16 multiplier elements
- `Systolic_Array_Timing_Evidence/Systolic_Pipelined_Inputs_setup_pass.png` — +0.549 ns setup slack
- `Systolic_Array_Timing_Evidence/Systolic_Pipelined_Inputs_hold_pass.png` — +0.384 ns hold slack
- `Systolic_Array_Timing_Evidence/Systolic_Pipelined_Inputs_restricted_fmax.png` — 105.81 MHz restricted Fmax

## Sequential matrix multiplier — FPGA timing
- `Sequential_Multiplier_Timing_Evidence/Sequential_Original_quartus_resources.png` — original FPGA resource summary
- `Sequential_Multiplier_Timing_Evidence/Sequential_Original_setup_failure.png` — -3.923 ns setup slack
- `Sequential_Multiplier_Timing_Evidence/Sequential_Original_critical_path.png` — inferred result RAM to output pin
- `Sequential_Multiplier_Timing_Evidence/Sequential_Registered_Readback_quartus_resources.png` — after two-stage readback
- `Sequential_Multiplier_Timing_Evidence/Sequential_Registered_Readback_setup_failure.png` — -3.135 ns setup slack
- `Sequential_Multiplier_Timing_Evidence/Sequential_Registered_Readback_critical_path.png` — inferred A RAM to write-data path
- `Sequential_Multiplier_Timing_Evidence/Sequential_Prefetched_Operands_quartus_resources.png` — 499 LEs, 364 registers, one multiplier element
- `Sequential_Multiplier_Timing_Evidence/Sequential_Prefetched_Operands_setup_pass.png` — +0.373 ns setup slack
- `Sequential_Multiplier_Timing_Evidence/Sequential_Prefetched_Operands_hold_pass.png` — +0.384 ns hold slack
- `Sequential_Multiplier_Timing_Evidence/Sequential_Prefetched_Operands_restricted_fmax.png` — 103.87 MHz restricted Fmax
- `Sequential_Multiplier_Timing_Evidence/Sequential_Prefetched_Operands_critical_path.png` — controller `state.COMPUTE` to `busy`

## Yosys synthesis screenshots
- `Yosys_Synthesis_Evidence/` — portions of generic cell statistics displayed during synthesis (20,582 parallel and 3,996 sequential)

## Evidence scope
The source packages and submitted screenshots are included. Full raw VCS stdout logs, complete Yosys `synthesis.log` outputs, exported Quartus Timing Analyzer reports, and physical board measurements are not part of this portfolio.
