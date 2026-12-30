# SWYNEX-Documenting-Timing-and-Results-Task-4
# Task 4: Document timing and results (simulation report)

## Summary
The controller from Task 1 gives out = 1 only when reset is 0 and enable, input_a and input_b are all 1. All 16 practice rows matched (Errors=0). The 5 synthetic timing checks also matched. This is a functional simulation only, not timing signoff.

## Tools and setup
Icarus Verilog 12.0, Python 3 and matplotlib (for the waveform images).

Run from this folder:

    sh run.sh

## Workflow (input to output)
1. data/practice-data.csv (16 rows) is checked by scripts/check_inputs.py.
2. tb/tb_controller.v applies each row to rtl/controller.v and compares out with expected_output.
3. tb/tb_timing.v runs extra synthetic timing cases.
4. Logs and VCD files go to results/, and scripts/plot_vcd.py draws the waveforms from the VCD files.

## Timing assumptions
| Item | Assumption |
|---|---|
| Clock | 10 ns period (100 MHz), 50% duty, first rising edge at 5 ns. Chosen for simulation, not an achieved frequency |
| Sampling | Rising edge only |
| Reset | Synchronous, active high, priority over enable |
| Input timing | Inputs change on the falling edge, 5 ns before sampling |
| Latency | out updates at the first rising edge after the inputs are applied |
| Delays | Zero gate and wire delay |

The practice data has no clock or reset information, so these are design choices.

## Functional results
Row Tnn is applied at (10 x nn) ns and sampled 5 ns later. T08 is sampled at 85 ns and is the only row where out = 1. Total=16 Errors=0 (results/simulation-log.txt).

![Practice data waveform](results/waveform-functional.png)

## Timing cases (synthetic)
| Case | Time | Expected | Observed |
|---|---|---|---|
| input_b rises at 17 ns, after the edge: before next edge | 18 ns | 0 | 0 |
| Same change, after the 25 ns edge | 26 ns | 1 | 1 |
| input_b pulse 37 to 40 ns, between edges (missed) | 46 ns | 0 | 0 |
| reset raised at 57 ns: before next edge | 58 ns | 1 | 1 |
| Same reset, after the 65 ns edge | 66 ns | 0 | 0 |

These show that a late change or a short pulse has no effect until a rising edge samples it.

![Timing waveform](results/waveform-timing.png)

## Validation
See results/validation.csv. Besides the three cases there, a non-binary value (input_a = 2) is also rejected (results/check-synthetic-invalid.txt). Files in data/ named synthetic-* are made-up test data.

## Changes from Task 1
The RTL and input checker are unchanged. The testbench now reads from data/ and writes to results/. Added tb_timing.v, plot_vcd.py and run.sh.

## Limitations
- Setup time, hold time, propagation delay and metastability are not checked.
- No synthesis, static timing analysis, place and route or hardware test.
- Inputs that change exactly at the rising edge are not tested.
- The input check is a separate script; the testbench does not reject bad rows itself.
