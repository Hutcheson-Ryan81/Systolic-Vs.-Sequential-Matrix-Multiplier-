# Timing debugging notes

These notes describe the actual iterations reported by Quartus Prime Lite 25.1 for the Cyclone IV E EP4CE115F29C7, using a 10 ns clock and example 2 ns I/O delays. 

## Systolic Array Matrix Multiplier

| Version | Modification | Setup slack | Logic elements | Registers |
|---|---|---:|---:|---:|
| Systolic: original | Original combinational result readback | -2.670 ns | 1,450 | 937 |
| Systolic: registered readback | Registered result readback | -0.447 ns | 1,440 | 969 |
| Systolic: pipelined inputs (final) | Registered/pipelined A and B inputs | +0.549 ns | 1,530 | 1,033 |

The original worst path ran from a PE accumulator register through the indexed result selector to the read_data output. Registering the readback cut this problem mostly but added one read cycle. The new worst path began at the controller step register and ended at a PE accumulator. Registering the scheduled operands ahead of each compute step (including stalls) fixed that internal path. The final restricted Fmax was 105.81 MHz, with +0.384 ns hold slack and zero total negative setup slack.

[Original failure](Systolic/Systolic_Original_critical_path.png) · [Registered-readback critical path](Systolic/Systolic_Registered_Readback_critical_path.png) · [Final passing setup](Systolic/Systolic_Pipelined_Inputs_setup_pass.png)

## Sequential Matrix Multiplier

| Version | Modification | Setup slack | Logic elements | Registers |
|---|---|---:|---:|---:|
| Sequential: original | Original memory-based baseline | -3.923 ns | 356 | 230 |
| Sequential: registered readback | Added a second readback register | -3.135 ns | 368 | 262 |
| Sequential: prefetched operands (final) | Prefetched A and B before the MAC | +0.373 ns | 499 | 364 |

The initial worst path ran from inferred result RAM to the external read_data pin. An extra readback register improved that path, but the next worst path involved the A-matrix RAM feeding the arithmetic and result-memory write circuitry. Registering prefetched A/B operands before multiplication separated those operations across cycles, preserving 64 active compute cycles. The final restricted Fmax was 103.87 MHz, with +0.384 ns hold slack and zero total negative setup slack.

[Original failure](Sequential/Sequential_Original_critical_path.png) · [Registered-readback critical path](Sequential/Sequential_Registered_Readback_critical_path.png) · [Final passing setup](Sequential/Sequential_Prefetched_Operands_setup_pass.png)

## Outcome

Both versions passed their directed tests and met 100 MHz setup and hold requirements in the analyzed slow 1200 mV / 85°C corner. The systolic design needs more multipliers but uses fewer active compute cycles. Neither implementation has undergone physical board testing or full multi-corner signoff; the external timing constraints are illustrative rather than board measurements.


## Supporting evidence

[Final metrics](final_metrics.csv) · [Sequential screenshots](Sequential/) · [Systolic screenshots](Systolic/)

Each folder includes VCS simulation results, Yosys cell statistics and Quartus timing screenshots from successive revisions. Full VCS and Yosys logs and Quartus build databases are unavailable.

| Final version | VCS | Yosys | Quartus |
| --- | --- | --- | --- |
| Sequential | [Tests](Sequential/Sequential_Prefetched_Operands_vcs_pass.png) | [Cells](Sequential/Sequential_Prefetched_Operands_cell_statistics.png) | [Resources](Sequential/Sequential_Prefetched_Operands_quartus_resources.png) · [Fmax](Sequential/Sequential_Prefetched_Operands_restricted_fmax.png) · [Hold](Sequential/Sequential_Prefetched_Operands_hold_pass.png) |
| Systolic | [Tests](Systolic/Systolic_Pipelined_Inputs_vcs_pass.png) | [Cells](Systolic/Systolic_Pipelined_Inputs_cell_statistics.png) | [Resources](Systolic/Systolic_Pipelined_Inputs_quartus_resources.png) · [Fmax](Systolic/Systolic_Pipelined_Inputs_restricted_fmax.png) · [Hold](Systolic/Systolic_Pipelined_Inputs_hold_pass.png) |
