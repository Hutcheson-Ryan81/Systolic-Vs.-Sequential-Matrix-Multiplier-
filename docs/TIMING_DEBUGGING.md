# Timing debugging notes

These notes describe the actual iterations reported by Quartus Prime Lite 25.1 for the Cyclone IV E EP4CE115F29C7, using a 10 ns clock and example 2 ns I/O delays. The figures are static-timing results, not measurements on a board.

## Parallel accelerator

| Version | Modification | Setup slack | Logic elements | Registers |
|---|---|---:|---:|---:|
| Stage 5 | Original combinational result readback | -2.670 ns | 1,450 | 937 |
| Stage 5B | Registered result readback | -0.447 ns | 1,440 | 969 |
| Stage 5C | Registered/pipelined A and B inputs | +0.549 ns | 1,530 | 1,033 |

The original worst path ran from a PE accumulator register through the indexed result selector to the read_data output. Registering readback cut this problem substantially but added one read cycle. The new worst path began at the controller step register and ended at a PE accumulator. Registering the scheduled operands ahead of each compute step (including stalls) fixed that internal path. The final restricted Fmax was 105.81 MHz, with +0.384 ns hold slack and zero total negative setup slack.

[Original failure](../evidence/parallel/Stage5_critical_path.png) · [Stage 5B critical path](../evidence/parallel/Stage5B_critical_path.png) · [Final passing setup](../evidence/parallel/Stage5C_setup_pass.png)

## Sequential accelerator

| Version | Modification | Setup slack | Logic elements | Registers |
|---|---|---:|---:|---:|
| Stage 6 | Original memory-based baseline | -3.923 ns | 356 | 230 |
| Stage 6B | Added a second readback register | -3.135 ns | 368 | 262 |
| Stage 6C | Prefetched A and B before the MAC | +0.373 ns | 499 | 364 |

The initial worst path ran from inferred result RAM to the external read_data pin. An extra readback register improved that path, but the next worst path involved the A-matrix RAM feeding the arithmetic and result-memory write circuitry. Registering prefetched A/B operands before multiplication separated those operations across cycles, preserving 64 active compute cycles. The final restricted Fmax was 103.87 MHz, with +0.384 ns hold slack and zero total negative setup slack.

[Original failure](../evidence/sequential/Stage6_critical_path.png) · [Stage 6B critical path](../evidence/sequential/Stage6B_critical_path.png) · [Final passing setup](../evidence/sequential/Stage6C_setup_pass.png)

## Outcome

Both versions passed their directed tests and met 100 MHz setup and hold requirements in the analyzed slow 1200 mV / 85°C corner. The systolic design needs more multipliers but uses fewer active compute cycles. Neither implementation has undergone physical board testing or full multi-corner signoff; the external timing constraints are illustrative rather than board measurements.
