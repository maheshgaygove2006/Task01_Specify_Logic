# Task 01: Specify logic (VLSI Design Internship)

All data is synthetic practice data.

## Specification
`y = (NOT reset) AND enable AND input_a AND input_b`, sampled on the rising edge of `clk`.

## Truth table
X = don't care.

| reset | enable | input_a | input_b | y after rising edge | Practice cases |
|:-:|:-:|:-:|:-:|:-:|---|
| 1 | X | X | X | 0 | T09-T16 |
| 0 | 0 | X | X | 0 | T01-T04 |
| 0 | 1 | 0 | 0 | 0 | T05 |
| 0 | 1 | 0 | 1 | 0 | T06 |
| 0 | 1 | 1 | 0 | 0 | T07 |
| 0 | 1 | 1 | 1 | **1** | T08 |

The full 16-row table is in `output/truth_table.csv`.

## Clock and reset assumptions
The supplied data has no clock column or timing information, so these are design choices:

1. One clock, `clk`; `y` changes only on its rising edge.
2. `reset` is synchronous and active high, and has priority over `enable`.
3. `enable = 0` clears `y` to 0 (it does not hold the previous value).
4. Inputs are synchronous to `clk` and meet setup and hold times.
5. `y` is unknown at power-up until the first rising edge; assert `reset` for at least one edge at start.
6. The testbench uses a 10 ns period. This is for simulation only, not a timing target.

## Input constraints
`reset`, `enable`, `input_a`, `input_b` and `expected_output` must each be 0 or 1. `case_id` is kept as text.
Missing or invalid values are rejected, not replaced.

## Workflow (original to output)
1. Originals are kept unchanged in `input/`.
2. `src/validate.py` checks the data against the specification and writes `output/truth_table.csv`.
   The `expected_output` column becomes `y_after_clock_edge`; values are unchanged.
3. `rtl/controller.v` implements the specification; `tb/tb_controller.v` applies the practice rows to it.
4. Results go to `output/validation-results.csv`, with logs in `evidence/`.

## Setup and run
Needs Python 3 and Icarus Verilog (tested with Python 3.12.3 and Icarus 12.0).

    bash run.sh

Files in `tests/` are synthetic examples made to test missing and invalid input.

## Limitations
- Functional simulation only: no synthesis, static timing analysis or hardware test.
- The data cannot show whether disable should clear or hold `y`; clear was chosen (assumption 3).
- Asynchronous inputs would need synchronizers, which are not included.
- The 0/1 checks apply to the CSV data; the RTL itself does not detect X or Z inputs.
