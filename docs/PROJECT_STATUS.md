# Project status and evidence checklist

**Status snapshot:** 27 December 2026  
**Tool version recorded for behavioral simulation:** Vivado 2025.2

## Status summary

| Workstream | Status | Evidence / next action |
|---|---|---|
| AES-128 encryption RTL | Implemented | `AES_Encryption_Top.v` and its transformation modules |
| AES-128 decryption RTL | Implemented | `AES_Decryption_Top.v` and inverse transformation modules |
| AES-128 key expansion | Implemented | `Key_Expansion.v` and `g_function.v` |
| Forward/inverse S-box tables | Implemented | `FW/S_Box.hex` and `FW/Inv_S_Box.hex` |
| Top-level functional simulation | Passed for supplied vectors | 9 checks passed, 0 failed in the recorded run |
| Portable memory-file paths | Outstanding | Replace machine-specific `$readmemh` paths and rerun simulation |
| Expanded known-answer/randomized regression | Planned | Add more independent expected results |
| Synthesis and utilization | Not run / not included | Run Vivado synthesis and archive reports |
| Timing analysis and XDC | Not run / not included | Define timing environment and inspect critical paths |
| FPGA programming and board test | Not yet completed | Add board constraints and a usable data interface |
| Architecture comparison | Future work | Compare baseline with iterative and/or pipelined variants |

## What the current evidence supports

The recorded behavioral simulation supports this statement:

> The supplied AES-128 encryption and decryption testbench passed three known-answer vectors. For each vector, encryption, decryption, and round-trip checks passed, for a total of nine successful checks.

It does **not** support claims about maximum frequency, throughput, latency in hardware, FPGA resource usage, power, energy per block, or physical implementation. Those require synthesis/implementation reports and/or board measurements.

## Evidence to archive after each milestone

For reproducibility, save the following alongside future reports:

- Git commit hash (or source revision)
- Vivado version and target FPGA part
- XDC constraints and timing assumptions
- Test-vector source and number of cases
- Simulation transcript and warnings
- Synthesis/implementation utilization reports
- Timing summary and critical-path report
- Board setup and hardware-test observations

## Pre-release checklist

- [ ] Replace absolute `$readmemh` paths with portable project-managed paths.
- [ ] Confirm no S-box initialization warnings or unknown output bytes.
- [ ] Add independent test vectors and randomized tests.
- [ ] Add focused unit tests for ShiftRows, MixColumns, inverse transformations, and key expansion.
- [ ] Run synthesis for the intended design top.
- [ ] Record utilization and timing results without estimating missing values.
- [ ] Verify on the target FPGA before claiming hardware implementation.
- [ ] Add an architecture revision note when changing the unrolled baseline.
