# How I met the 100 MHz target

I used Quartus Prime Lite 25.1 with the Cyclone IV E EP4CE115F29C7. For each run, I used a 10 ns clock and example I/O delays of 0 ns minimum and 2 ns maximum.

## Systolic Array Matrix Multiplier

| Version | Modification | Setup slack | Logic elements | Registers |
|---|---|---:|---:|---:|
| Systolic: original | Original combinational result readback | -2.670 ns | 1,450 | 937 |
| Systolic: registered readback | Registered result readback | -0.447 ns | 1,440 | 969 |
| Systolic: pipelined inputs (final) | Loaded the next inputs one clock early | +0.549 ns | 1,530 | 1,033 |

The first delay came from selecting which result to send to `read_data`. Registering the output added a read cycle and brought the setup violation down to 0.447 ns. I then traced the delay from the step counter to the accumulators. I loaded the next inputs one step early and held them steady during stalls. The final restricted Fmax was 105.81 MHz.

[Original failure](Systolic/Systolic_Original_critical_path.png) · [Registered-readback critical path](Systolic/Systolic_Registered_Readback_critical_path.png) · [Final passing setup](Systolic/Systolic_Pipelined_Inputs_setup_pass.png)

## Sequential Matrix Multiplier

| Version | Modification | Setup slack | Logic elements | Registers |
|---|---|---:|---:|---:|
| Sequential: original | Original memory-based baseline | -3.923 ns | 356 | 230 |
| Sequential: registered readback | Added a second readback register | -3.135 ns | 368 | 262 |
| Sequential: prefetched operands (final) | Prefetched A and B before the MAC | +0.373 ns | 499 | 364 |

I added a second register on the way from result memory to read_data. That shortened the readback path, but now reading A, doing the arithmetic and writing the result took too long. I prefetched both operands into registers so the MAC could use them on the next cycle. The calculation still took 64 active cycles. The final restricted Fmax was 103.87 MHz.

[Original failure](Sequential/Sequential_Original_critical_path.png) · [Registered-readback critical path](Sequential/Sequential_Registered_Readback_critical_path.png) · [Final passing setup](Sequential/Sequential_Prefetched_Operands_setup_pass.png)

## Outcome

Both final designs met setup and hold at the slow 1,200 mV, 85°C corner, with +0.384 ns hold slack and zero total negative setup slack. I haven't checked every timing corner or tested on a board.


## Supporting evidence

[Final metrics](final_metrics.csv) · [Sequential screenshots](Sequential/) · [Systolic screenshots](Systolic/)

The original screenshots show the success messages used at the time. Both current testbenches print `[TB] ALL TESTS PASSED`.

Each folder includes VCS simulation results, Yosys cell statistics and Quartus timing screenshots from successive revisions. Full VCS and Yosys logs and Quartus build databases are unavailable.

| Final version | VCS | Yosys | Quartus |
| --- | --- | --- | --- |
| Sequential | [Tests](Sequential/Sequential_Prefetched_Operands_vcs_pass.png) | [Cells](Sequential/Sequential_Prefetched_Operands_cell_statistics.png) | [Resources](Sequential/Sequential_Prefetched_Operands_quartus_resources.png) · [Fmax](Sequential/Sequential_Prefetched_Operands_restricted_fmax.png) · [Hold](Sequential/Sequential_Prefetched_Operands_hold_pass.png) |
| Systolic | [Tests](Systolic/Systolic_Pipelined_Inputs_vcs_pass.png) | [Cells](Systolic/Systolic_Pipelined_Inputs_cell_statistics.png) | [Resources](Systolic/Systolic_Pipelined_Inputs_quartus_resources.png) · [Fmax](Systolic/Systolic_Pipelined_Inputs_restricted_fmax.png) · [Hold](Systolic/Systolic_Pipelined_Inputs_hold_pass.png) |
