# EDA Simulation, Synthesis, and FPGA Timing Evidence

These PNG files are screenshots taken during development

## VCS functional simulation

The screenshots show earlier runs. The current testbenches print `[TB] ALL TESTS PASSED` after all checks pass.
- `VCS_Simulation_Evidence/Systolic_Controller_13_matrix_tests.png` shows that the controller-driven 4x4 accelerator passed 13 matrix test groups and control checks
- `VCS_Simulation_Evidence/Systolic_Registered_Readback_vcs_pass.png` shows that the registered readback tests passed
- `VCS_Simulation_Evidence/Systolic_Pipelined_Inputs_vcs_pass.png` shows that the final parallel RTL with pipelined inputs passed
- `VCS_Simulation_Evidence/Sequential_Original_vcs_pass.png` shows that the original sequential baseline passed
- `VCS_Simulation_Evidence/Sequential_Registered_Readback_vcs_pass.png` shows that the two-stage readback tests passed
- `VCS_Simulation_Evidence/Sequential_Prefetched_Operands_vcs_pass.png` shows that the final sequential RTL with prefetched operands passed

## FPGA timing for the systolic array
- `Systolic_Array_Timing_Evidence/Systolic_Original_quartus_resources.png` shows the original FPGA resource summary
- `Systolic_Array_Timing_Evidence/Systolic_Original_setup_failure.png` shows -2.670 ns setup slack
- `Systolic_Array_Timing_Evidence/Systolic_Original_critical_path.png` shows the path from the accumulator to the `read_data` pin
- `Systolic_Array_Timing_Evidence/Systolic_Registered_Readback_setup_failure.png` shows -0.447 ns setup slack
- `Systolic_Array_Timing_Evidence/Systolic_Registered_Readback_critical_path.png` shows the path from the `step` register to the PE accumulator
- `Systolic_Array_Timing_Evidence/Systolic_Pipelined_Inputs_quartus_resources.png` shows 1,530 LEs, 1,033 registers, 16 multiplier elements
- `Systolic_Array_Timing_Evidence/Systolic_Pipelined_Inputs_setup_pass.png` shows +0.549 ns setup slack
- `Systolic_Array_Timing_Evidence/Systolic_Pipelined_Inputs_hold_pass.png` shows +0.384 ns hold slack
- `Systolic_Array_Timing_Evidence/Systolic_Pipelined_Inputs_restricted_fmax.png` shows 105.81 MHz restricted Fmax

## FPGA timing for the sequential matrix multiplier
- `Sequential_Multiplier_Timing_Evidence/Sequential_Original_quartus_resources.png` shows the original FPGA resource summary
- `Sequential_Multiplier_Timing_Evidence/Sequential_Original_setup_failure.png` shows -3.923 ns setup slack
- `Sequential_Multiplier_Timing_Evidence/Sequential_Original_critical_path.png` shows the path from the inferred result RAM to the output pin
- `Sequential_Multiplier_Timing_Evidence/Sequential_Registered_Readback_quartus_resources.png` shows resource use after two-stage readback
- `Sequential_Multiplier_Timing_Evidence/Sequential_Registered_Readback_setup_failure.png` shows -3.135 ns setup slack
- `Sequential_Multiplier_Timing_Evidence/Sequential_Registered_Readback_critical_path.png` shows the path from the inferred A RAM to the write data path
- `Sequential_Multiplier_Timing_Evidence/Sequential_Prefetched_Operands_quartus_resources.png` shows 499 LEs, 364 registers, one multiplier element
- `Sequential_Multiplier_Timing_Evidence/Sequential_Prefetched_Operands_setup_pass.png` shows +0.373 ns setup slack
- `Sequential_Multiplier_Timing_Evidence/Sequential_Prefetched_Operands_hold_pass.png` shows +0.384 ns hold slack
- `Sequential_Multiplier_Timing_Evidence/Sequential_Prefetched_Operands_restricted_fmax.png` shows 103.87 MHz restricted Fmax
- `Sequential_Multiplier_Timing_Evidence/Sequential_Prefetched_Operands_critical_path.png` shows the path from the controller `state.COMPUTE` to `busy`

## Yosys synthesis screenshots
- `Yosys_Synthesis_Evidence/` contains portions of generic cell statistics displayed during synthesis (20,582 parallel and 3,996 sequential)

