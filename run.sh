#!/usr/bin/env bash
# Run from this folder: bash run.sh
set -u
python3 src/validate.py input/practice-data.csv output/truth_table.csv > evidence/normal.log 2>&1; n=$?
iverilog -Wall -o sim.vvp rtl/controller.v tb/tb_controller.v || exit 1
vvp sim.vvp > evidence/simulation.log; rm sim.vvp
python3 src/validate.py tests/synthetic-missing.csv > evidence/missing.log 2>&1; m=$?
python3 src/validate.py tests/synthetic-invalid.csv > evidence/invalid.log 2>&1; v=$?
python3 - "$n" "$m" "$v" <<'PY'
import csv, sys
n, m, v = map(int, sys.argv[1:])
read = lambda p: open(p).read().strip()
sim = read("evidence/simulation.log")
def row(i, case, exp, ok, obs, ev):
    return [i, case, exp, obs, "PASS" if ok else "FAIL", ev]
out = [["test_id", "test_case", "expected", "observed", "pass_fail", "evidence"],
  row("T01", "Normal input", "16 rows accepted; simulation 0 fails",
      n == 0 and "SUMMARY rows=16 fails=0" in sim,
      read("evidence/normal.log") + "; " + next(l for l in sim.splitlines() if l.startswith("SUMMARY")),
      "evidence/normal.log; evidence/simulation.log"),
  row("T02", "Missing or empty input", "Rejected; input_b reported missing",
      m == 1 and "input_b is missing" in read("evidence/missing.log"),
      read("evidence/missing.log").replace("\n", "; "), "evidence/missing.log"),
  row("T03", "Constraint violation", "Rejected; input_a=2 reported as not 0/1",
      v == 1 and "input_a is not 0/1: 2" in read("evidence/invalid.log"),
      read("evidence/invalid.log").replace("\n", "; "), "evidence/invalid.log"),
  row("T04", "Synchronous reset timing", "y holds until rising edge, then 0",
      "TIMING_SUMMARY fails=0" in sim,
      "; ".join(l for l in sim.splitlines() if l.startswith("TIMING ")), "evidence/simulation.log")]
csv.writer(open("output/validation-results.csv", "w", newline="")).writerows(out)
for r in out[1:]: print(r[0], r[4], "|", r[3])
PY
