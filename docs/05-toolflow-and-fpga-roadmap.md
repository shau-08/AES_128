# 05 — Vivado toolflow, timing, and FPGA roadmap

## 1. Current status

The project has been behaviorally simulated in Vivado 2025.2 and the included testbench reported 9 passes and 0 failures.

The current repository snapshot does not contain synthesis reports, implementation reports, timing constraints, a bitstream, or board-level test evidence. Therefore the project should currently be described as **RTL implemented and functionally simulated**, not as FPGA-implemented or timing-closed.

## 2. Add sources in Vivado

Typical project setup:

1. Add all Verilog files under `RTL/` as Design Sources.
2. Add `TB/AES_Architecture_TB.v` as a Simulation Source.
3. Set `AES_Architecture_TB` as the simulation top.
4. Make the `.hex` lookup files visible to the simulator.
5. Run Behavioral Simulation and inspect the testbench report.

The testbench is not a hardware top and must not be selected as the synthesis top.

For FPGA synthesis, select the actual design top intended for the experiment, such as `AES_Encryption_Top` or `AES_Decryption_Top`. A future combined top could expose a mode signal, but none exists in the current repository.

## 3. `$readmemh` portability

The current forward and inverse SubBytes files use absolute Windows paths in `$readmemh`. These paths refer to the original development computer and will not work on another machine without editing.

Recommended cleanup:

- Keep `S_Box.hex` and `Inv_S_Box.hex` in a known project directory.
- Use a relative path that is valid from the simulator's working directory, or configure the memory-file path in the Vivado project.
- Confirm the simulation transcript shows both tables loaded correctly.
- Avoid relying on a personal OneDrive/Desktop directory.

A relative path is interpreted from the simulator process's working directory, which may differ from the RTL source directory. Verify the actual path in Vivado rather than assuming it.

## 4. Synthesis

After simulation passes:

1. Select the intended AES top.
2. Run synthesis.
3. Inspect the synthesized design and utilization report.
4. Record LUT, FF, BRAM, DSP, and other relevant resource counts.
5. Check whether the lookup tables map to distributed logic or memory resources as expected.
6. Inspect warnings, especially inferred latches, undriven nets, and memory initialization issues.

Do not infer area from the number of Verilog lines or functions. The synthesized netlist is the evidence.

## 5. Timing constraints and static timing analysis

Timing constraints describe the timing environment and required performance. They do not insert delays into the Verilog.

For a clocked FPGA interface, an XDC commonly defines:

- primary clock period and source;
- input delays relative to the clock;
- output delays relative to the clock;
- clock uncertainty or other timing relationships when appropriate.

For example, a 100 MHz clock has a 10 ns period:

```text
T = 1 / f = 1 / 100 MHz = 10 ns
```

This is an example target only, not a claim that the current design meets 100 MHz.

The present AES top modules are purely combinational and have no clock port. A meaningful synchronous timing experiment generally needs a defined register boundary and a realistic interface. One possible experiment is to register the inputs and outputs around the combinational AES block, then constrain the clock and external input/output timing. The timing report can then show whether the combinational path fits the clock period.

For a purely combinational block, report its analyzed path delay under a clearly defined timing environment; do not claim a clock frequency without explaining the register and timing assumptions.

Important timing report terms:

- **WNS (Worst Negative Slack):** the worst setup slack.
- **TNS (Total Negative Slack):** the sum of negative setup slack across failing endpoints.
- **Critical path:** the path with the most restrictive timing result.
- **Data path delay:** delay through the analyzed combinational path, under the timing model.

## 6. FPGA implementation

The intended board mentioned during project planning is a Digilent Nexys A7-100T with an Artix-7 FPGA. Before deployment:

- confirm the exact board part/device in the Vivado project;
- create or obtain the board's pin/clock constraints;
- define a practical external interface (switches/buttons are not sufficient for entering arbitrary 128-bit blocks conveniently);
- consider UART, SPI, or another host interface for loading plaintext/key and reading ciphertext;
- run synthesis, implementation, timing analysis, and bitstream generation;
- program the board and compare hardware outputs with the same known-answer vectors.

The current RTL has no UART/SPI interface, no board I/O wrapper, and no pin constraints.

## 7. Architecture experiments after a baseline

The present implementation is fully unrolled and combinational. After measuring it, useful future comparisons include:

- iterative architecture: reuse one round datapath over multiple cycles;
- pipelined architecture: insert registers between round stages;
- alternative S-box implementation or memory mapping;
- area/throughput trade-offs.

For fair comparisons, use the same vectors, device, clock constraints, synthesis settings, and reporting method. Record latency, throughput, resource use, and timing for each architecture.
