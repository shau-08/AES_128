<div align="center">

# AES-128 RTL Core

### A hand-written Verilog implementation of AES-128 encryption and decryption

<p>
  <img src="https://img.shields.io/badge/RTL-Verilog-2563EB?style=for-the-badge" alt="RTL Verilog" />
  <img src="https://img.shields.io/badge/Cipher-AES--128-0F766E?style=for-the-badge" alt="AES-128" />
  <img src="https://img.shields.io/badge/Simulation-Vivado%202025.2-7C3AED?style=for-the-badge" alt="Vivado 2025.2" />
  <img src="https://img.shields.io/badge/Behavioral%20Checks-9%2F9%20Passed-15803D?style=for-the-badge" alt="9 of 9 behavioral checks passed" />
</p>

**Digital Design · RTL Development · Cryptographic Datapaths · Functional Verification**

</div>

---

## Project at a glance

This project implements the **AES-128 block cipher in Verilog RTL**, with separate encryption and decryption datapaths. The design includes the AES round transformations, inverse transformations, key expansion, and a self-checking simulation testbench.

The implementation is built from individual RTL modules rather than a pre-built AES IP core. The current architecture is **fully unrolled and combinational**: the round logic is instantiated spatially, rather than reusing a single round over multiple clock cycles.

| Attribute | Current implementation |
|---|---|
| Algorithm | AES-128, based on NIST FIPS 197 |
| Block size | 128 bits |
| Cipher key | 128 bits |
| Rounds | 10 |
| Datapaths | Separate encryption and decryption top modules |
| RTL style | Verilog, combinational, fully unrolled |
| Verification | Vivado 2025.2 behavioral simulation |
| Recorded result | 9 checks passed, 0 failed across 3 test vectors |
| FPGA status | Not yet implemented on hardware |

> **Current status:** Encryption and decryption RTL are implemented and have passed the included simulation regression. FPGA synthesis, timing closure, resource measurement, and board-level validation remain planned work—not completed results.

## Architecture

The project exposes two independent RTL tops. Both instantiate the same key-expansion module, but apply the round keys in opposite orders.

<p align="center">
  <img src="assets/aes_architecture.svg" alt="AES-128 encryption and decryption datapath architecture" width="100%" />
</p>

### Encryption flow

1. Expand the 128-bit cipher key into K0 through K10.
2. Apply the initial `AddRoundKey` using K0.
3. Execute nine full rounds: `SubBytes → ShiftRows → MixColumns → AddRoundKey`.
4. Execute the final round without `MixColumns`, using K10.

### Decryption flow

1. Generate the same K0 through K10 key schedule.
2. Apply the initial `AddRoundKey` using K10.
3. Execute nine inverse rounds: `InvShiftRows → InvSubBytes → AddRoundKey → InvMixColumns`, using K9 down to K1.
4. Execute the final inverse round without `InvMixColumns`, using K0.

### Key-schedule packing convention

`Key_Expansion` produces a 1408-bit bus containing eleven 128-bit round keys. The packing convention is important to both top-level modules:

| Round key | `expanded_key` slice |
|---|---|
| K0 | `[1407:1280]` |
| K1 | `[1279:1152]` |
| K2 | `[1151:1024]` |
| K3 | `[1023:896]` |
| K4 | `[895:768]` |
| K5 | `[767:640]` |
| K6 | `[639:512]` |
| K7 | `[511:384]` |
| K8 | `[383:256]` |
| K9 | `[255:128]` |
| K10 | `[127:0]` |

## Design highlights

| Area | Implementation detail | What it demonstrates |
|---|---|---|
| Round datapath | Separate encryption and decryption tops | Hierarchical RTL integration and round sequencing |
| Key schedule | `g_function` plus word-wise XOR recurrence | Parameterized modules, rotations, substitutions, and round constants |
| S-boxes | 256-entry forward and inverse lookup tables | Memory initialization and byte-parallel substitution |
| MixColumns | GF(2⁸) multiplication using `mul2` and `mul3` | Finite-field arithmetic mapped into combinational logic |
| InvMixColumns | `mul8`, `mul09`, `mul0B`, `mul0D`, and `mul0E` | Building larger field multipliers from reusable operations |
| Verification | Known-answer, decryption, and round-trip checks | Self-checking testbench design and 4-state comparisons |

The inverse MixColumns coefficients are derived from shared field operations. For example, multiplication by `0x0B` is expressed as `0x08·a XOR 0x03·a`. The derivation and the associated GF(2⁸) identities are documented in the [finite-field design notes](docs/03-gf256-and-mixcolumns-derivations.md).

## Verification evidence

The simulation testbench independently checks encryption and decryption against expected values, then checks an encryption-to-decryption round trip for each vector.

| Vector | Plaintext | Key | Expected ciphertext |
|---|---|---|---|
| 1 | `00112233445566778899AABBCCDDEEFF` | `000102030405060708090A0B0C0D0E0F` | `69C4E0D86A7B0430D8CDB78070B4C55A` |
| 2 | `3243F6A8885A308D313198A2E0370734` | `2B7E151628AED2A6ABF7158809CF4F3C` | `3925841D02DC09FBDC118597196A0B32` |
| 3 | `00000000000000000000000000000000` | `00000000000000000000000000000000` | `66E94BD4EF8A2C3B884CFA59CA342B2E` |

Each vector produces three checks:

- **Encryption:** RTL ciphertext equals the expected ciphertext.
- **Decryption:** RTL plaintext equals the expected plaintext for the known ciphertext.
- **Round trip:** decrypting the RTL encryption output recovers the original plaintext.

<details>
<summary><strong>Recorded Vivado console result</strong></summary>

```text
Total Tests Passed : 9
Total Tests Failed : 0
ALL TESTS PASSED!
```

Recorded from the project's Vivado 2025.2 behavioral simulation session. The testbench source is in [`TB/AES_Architecture_TB.v`](TB/AES_Architecture_TB.v).

</details>

This is evidence for the applied vectors, not an exhaustive proof over every possible key and plaintext. More vectors, randomized differential testing, and isolated transformation tests are part of the verification roadmap.

## Repository structure

```text
AES_128-main/
├── README.md
├── assets/
│   └── aes_architecture.svg
├── docs/
│   ├── README.md
│   ├── 00-project-map.md
│   ├── 01-aes-128-fundamentals.md
│   ├── 02-rtl-file-by-file.md
│   ├── 03-gf256-and-mixcolumns-derivations.md
│   ├── 04-verification-and-test-results.md
│   ├── 05-toolflow-and-fpga-roadmap.md
│   ├── 06-design-decisions-and-engineering-notes.md
│   └── PROJECT_STATUS.md
├── FW/
│   ├── S_Box.hex
│   └── Inv_S_Box.hex
├── RTL/
│   ├── Encryption/
│   ├── Decryption/
│   └── Key_Modifications/
└── TB/
    └── AES_Architecture_TB.v
```

### RTL module map

| Directory | File | Responsibility |
|---|---|---|
| `RTL/Encryption` | `AES_Encryption_Top.v` | Integrates all encryption rounds |
| `RTL/Encryption` | `Sub_Bytes.v` | Applies the forward S-box to each byte |
| `RTL/Encryption` | `Shift_Rows.v` | Forward row permutation |
| `RTL/Encryption` | `Mix_Columns.v` | Forward GF(2⁸) column transform |
| `RTL/Decryption` | `AES_Decryption_Top.v` | Integrates all inverse rounds |
| `RTL/Decryption` | `Inv_Sub_Bytes.v` | Applies the inverse S-box to each byte |
| `RTL/Decryption` | `Inv_Shift_Rows.v` | Inverse row permutation |
| `RTL/Decryption` | `Inv_Mix_Columns.v` | Inverse GF(2⁸) column transform |
| `RTL/Key_Modifications` | `Key_Expansion.v` | Generates K0 through K10 |
| `RTL/Key_Modifications` | `g_function.v` | RotWord, SubWord, and Rcon operation |
| `RTL/Key_Modifications` | `Add_Round_Key.v` | 128-bit state/key XOR |
| `FW` | `S_Box.hex`, `Inv_S_Box.hex` | Forward and inverse substitution tables |
| `TB` | `AES_Architecture_TB.v` | Top-level behavioral regression |

## Run the simulation

1. Open the Vivado project or create a project for the target FPGA.
2. Add all Verilog files under `RTL/` as **Design Sources**.
3. Add `TB/AES_Architecture_TB.v` as a **Simulation Source**.
4. Make `S_Box.hex` and `Inv_S_Box.hex` available to the simulator.
5. Set `AES_Architecture_TB` as the simulation top and run **Behavioral Simulation**.
6. Check the Tcl console for the test summary.

**Important portability note:** the current `Sub_Bytes.v` and `Inv_Sub_Bytes.v` source files contain absolute Windows paths in `$readmemh`. These paths are machine-specific and should be changed to project-relative paths (or configured as Vivado memory initialization files) before cloning or sharing the project. See the [Vivado and FPGA workflow notes](docs/05-toolflow-and-fpga-roadmap.md).

The testbench is simulation-only. For synthesis, select `AES_Encryption_Top` or `AES_Decryption_Top` as the design top. There is no combined encrypt/decrypt hardware wrapper in the current source.

## Engineering roadmap

| Stage | Work item | Status |
|---|---|---|
| 1 | Implement encryption datapath | Complete |
| 2 | Implement decryption datapath | Complete |
| 3 | Run known-answer and round-trip simulation | Complete — 9/9 checks |
| 4 | Make lookup-table paths portable | Next |
| 5 | Expand test coverage and add randomized/reference checks | Planned |
| 6 | Run synthesis and record LUT / FF / BRAM / DSP utilization | Planned |
| 7 | Add appropriate timing constraints and inspect critical paths | Planned |
| 8 | Implement and validate on the target FPGA board | Planned |
| 9 | Compare iterative / pipelined variants against the baseline | Future exploration |

No area, frequency, throughput, power, or FPGA results are claimed yet. These should be added only after the relevant Vivado reports and hardware tests exist.

## Documentation

The `docs/` directory is an engineering notebook for the project—not just a collection of summaries.

- [Documentation index](docs/README.md)
- [Project map and signal conventions](docs/00-project-map.md)
- [AES-128 algorithm fundamentals](docs/01-aes-128-fundamentals.md)
- [RTL file-by-file walkthrough](docs/02-rtl-file-by-file.md)
- [GF(2⁸) and MixColumns derivations](docs/03-gf256-and-mixcolumns-derivations.md)
- [Verification strategy and results](docs/04-verification-and-test-results.md)
- [Vivado, timing, and FPGA roadmap](docs/05-toolflow-and-fpga-roadmap.md)
- [Design decisions and engineering notes](docs/06-design-decisions-and-engineering-notes.md)
- [Project status and evidence checklist](docs/PROJECT_STATUS.md)

## Resume-ready summary

> Designed separate AES-128 encryption and decryption datapaths in Verilog, including key expansion, byte substitution, row permutations, and forward/inverse MixColumns transformations. Built a self-checking Vivado testbench and passed three known-answer vectors with encryption, decryption, and round-trip checks (9/9 behavioral checks).

**Current claim boundary:** describe the project as RTL-designed and behaviorally verified. Add FPGA implementation, timing, utilization, or throughput claims only after measuring and documenting them.

## Reference standard

The implementation follows the AES algorithm specified by [NIST FIPS 197-upd1](https://csrc.nist.gov/pubs/fips/197/final). The 2023 update includes editorial improvements and does not change the AES algorithm.
