# Task 4: Document timing and results (simulation report)

## Summary
In this task, I documented how my Task 1 controller behaves over time. The output is 1 only when reset is 0 and enable, input_a and input_b are all 1. All 16 practice rows matched the expected output, and so did the 5 extra timing checks. This is a functional simulation only, not timing signoff.

## Tools and setup
I used Icarus Verilog 12.0 and Python 3. The waveforms are my EPWave screenshots from EDA Playground.

To run everything from this folder:

    sh run.sh

## How it works
1. scripts/check_inputs.py checks the 16 rows in data/practice-data.csv.
2. tb/tb_controller.v applies each row to rtl/controller.v and compares the output with the expected value.
3. tb/tb_timing.v tries some extra timing cases that I labelled as synthetic.
4. Logs and VCD files are saved in results/.

## Timing assumptions
The practice data says nothing about clock or reset timing, so I assumed the following:

| Item | Assumption |
|---|---|
| Clock | 10 ns period (100 MHz), 50% duty, first rising edge at 5 ns. A simulation value, not an achieved frequency |
| Sampling | Rising edge only |
| Reset | Synchronous, active high, priority over enable |
| Input timing | Inputs change on the falling edge, 5 ns before sampling |
| Latency | Output updates at the first rising edge after the inputs are applied |
| Delays | Zero gate and wire delay |

## Practice data results
Row Tnn is applied at (10 x nn) ns and sampled 5 ns later. Only T08 turns the output on, at 85 ns. The log shows Total=16 Errors=0.

![Practice data waveform](results/Task%204%20EP%20Wave%20run%201%20.png)

## What happens with late inputs
| Case | Time | Expected | Observed |
|---|---|---|---|
| input_b rises at 17 ns, just after an edge | 18 ns | 0 | 0 |
| Same change, after the 25 ns edge | 26 ns | 1 | 1 |
| Short input_b pulse from 37 to 40 ns | 46 ns | 0 | 0 |
| Reset raised at 57 ns, before the next edge | 58 ns | 1 | 1 |
| Same reset, after the 65 ns edge | 66 ns | 0 | 0 |

The main thing I learned: a late change has to wait for the next rising edge, and a short pulse between edges is missed completely.

![Timing waveform](results/Task%204%20EP%20Wave%20run%202.png)

## Validation
The three main test cases are in results/validation.csv: a normal input, a missing input and a timing violation. An invalid value (input_a = 2) is also rejected. Files named synthetic-* in data/ are made-up test data.

## Changes from Task 1
The design and input checker are unchanged. I updated the testbench file paths and added tb_timing.v and run.sh.

## Limitations
- Setup time, hold time, propagation delay and metastability are not checked.
- No synthesis, static timing analysis, place and route or hardware testing.
- Inputs changing exactly on a rising edge are not tested.
- The testbench does not reject bad rows itself; a separate script does that.
