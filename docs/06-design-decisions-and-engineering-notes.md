# 06 — Design decisions and engineering notes

This file records why the current structure looks the way it does and what should be revisited during future optimization.

## 1. Separate encryption and decryption tops

The repository has `AES_Encryption_Top` and `AES_Decryption_Top` as separate modules. This keeps each direction easy to inspect and test. The simulation testbench instantiates both; it does not imply that the FPGA design has a shared mode-select interface.

A future wrapper could select encryption or decryption, but that should be a deliberate architecture decision rather than an assumption about the current design.

## 2. Fully unrolled combinational datapaths

The generate loops create all nine middle rounds in hardware. This is a straightforward first architecture because the full round sequence is visible in RTL and can be reasoned about as a direct datapath.

Trade-offs to measure later:

- likely larger combinational logic than a round-reuse design;
- potentially long combinational paths;
- no multi-cycle controller or round counter;
- possible high throughput if registered appropriately, but the current design has no pipeline registers.

Do not call it pipelined: it currently has no round-boundary registers.

## 3. Lookup-table S-boxes

The forward and inverse S-boxes are stored as 256-entry byte arrays initialized from `.hex` files. This makes the substitution table easy to inspect and keeps the table data separate from the Verilog logic.

Synthesis mapping and FPGA resource use must be checked in Vivado. A behavioral array lookup does not guarantee a particular physical memory implementation.

## 4. Functions in MixColumns

The forward MixColumns module defines `mul2` and `mul3`. The inverse module builds `mul8`, `mul09`, `mul0B`, `mul0D`, and `mul0E` from the smaller operations.

This expresses the GF(2^8) derivation in the RTL and reduces duplicated source expressions. However, calling a function multiple times does not guarantee that one shared physical circuit is created. Inspect synthesized results before making area claims.

## 5. Key schedule generated combinationally

Both top modules instantiate `Key_Expansion`, which generates the full 1408-bit key bus. This makes all round keys available to the unrolled datapath.

This is convenient for the first implementation, but it may create a substantial combinational key-generation network. A future iterative architecture could instead generate or store round keys differently. Such changes should be measured and verified independently.

## 6. Testbench architecture

The testbench instantiates encryption and decryption separately. It checks known-answer encryption, known-answer decryption, and a round-trip property.

The testbench's `#10` delays are simulation scheduling delays that allow the combinational logic to settle. They are not part of the synthesized hardware.

## 7. Portability and reproducibility

The current `$readmemh` paths are absolute paths on the original Windows machine. This is the most immediate repository portability issue. Fix the paths before sharing the project or cloning it elsewhere.

Also record:

- Vivado version (the reported run used 2025.2);
- target FPGA/board and exact part;
- XDC constraints used;
- synthesis and implementation settings;
- testbench version and vector source;
- Git commit for each report.

## 8. Claims to make accurately on a resume

Reasonable wording at the current stage:

> Designed and verified separate combinational AES-128 encryption and decryption datapaths in Verilog, including key expansion, S-box transformations, ShiftRows, MixColumns, and inverse transformations; passed three known-answer vectors and round-trip checks in Vivado simulation.

Do not yet claim FPGA deployment, timing closure, throughput, power, or area optimization until those have been measured and documented.

## 9. Future experiment log template

Use a table like this when architecture experiments begin:

| Experiment | RTL revision | Device | Clock target | LUT | FF | BRAM | WNS | Latency | Throughput | Notes |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---|
| Baseline unrolled | TBD | TBD | TBD | TBD | TBD | TBD | TBD | TBD | TBD | Not measured yet |

Never fill unknown measurements with estimates. Keep the raw Vivado reports alongside summarized values when available.
