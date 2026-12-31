#!/bin/sh
# Run from the task-4 folder
iverilog -o results/func.vvp rtl/controller.v tb/tb_controller.v
vvp results/func.vvp > results/simulation-log.txt
iverilog -o results/timing.vvp rtl/controller.v tb/tb_timing.v
vvp results/timing.vvp > results/timing-log.txt
python3 scripts/check_inputs.py data/practice-data.csv > results/check-practice-data.txt
python3 scripts/check_inputs.py data/synthetic-missing.csv > results/check-synthetic-missing.txt
python3 scripts/check_inputs.py data/synthetic-invalid.csv > results/check-synthetic-invalid.txt
rm results/func.vvp results/timing.vvp
