# 00 — Project map, conventions, and signal flow

## 1. Scope

This repository implements AES with a 128-bit block and 128-bit cipher key (AES-128). A 128-bit AES state contains 16 bytes. The implementation uses separate encryption and decryption top modules and combinational transformations.

The project is written in Verilog. It is not a software AES implementation and does not instantiate a vendor AES IP block.

## 2. Top-level ports

### `AES_Encryption_Top`

| Port | Width | Meaning |
|---|---:|---|
| `plaintext` | 128 | Input block to encrypt |
| `key` | 128 | AES-128 cipher key |
| `ciphertext` | 128 | Encrypted output block |

### `AES_Decryption_Top`

| Port | Width | Meaning |
|---|---:|---|
| `ciphertext` | 128 | Input block to decrypt |
| `key` | 128 | Same 128-bit cipher key used for encryption |
| `plaintext` | 128 | Recovered output block |

Both top modules instantiate `Key_Expansion` internally. The testbench instantiates both top modules independently; it is not a combined hardware top.

## 3. State and byte ordering

The design represents an AES state as a 128-bit packed vector. Each byte is selected with 8-bit slices. For example:

- `data_in[127:120]` is the most-significant byte.
- `data_in[119:112]` is the next byte.
- ...
- `data_in[7:0]` is the least-significant byte.

The ShiftRows and MixColumns concatenations depend on this convention. If byte ordering is changed in one module, all transformations and test vectors must be interpreted consistently.

AES standard notation usually writes the state as four rows and four columns. The RTL's packed-vector order is a serialization of that state; the permutation modules implement the mapping between the packed representation and AES row/column operations.

## 4. Key schedule packing

`Key_Expansion` produces 1408 bits = 11 × 128 bits. In this repository:

| Round key | Packed slice |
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

This is why encryption begins with `expanded_key[1407 -: 128]` (K0) and ends with `expanded_key[127:0]` (K10). Decryption starts with K10 and ends with K0.

The `-:` part-select selects a fixed-width descending slice. For example, `[1407 -: 128]` is equivalent to `[1407:1280]`.

## 5. Combinational nature

The current top-level designs connect transformations with wires and continuous assignments. The round generate loops instantiate hardware for all nine middle rounds at once. They do not describe a loop that executes over nine clock cycles.

Consequences:

- No clock input is present.
- No sequential round register is present.
- All rounds are spatially unrolled into combinational logic.
- The critical path can pass through much of the complete AES datapath.
- Timing and area must be measured after synthesis and implementation; source-level function reuse alone does not establish hardware sharing.

## 6. File ownership

- `RTL/Encryption/`: forward AES transformations and encryption top.
- `RTL/Decryption/`: inverse AES transformations and decryption top.
- `RTL/Key_Modifications/`: common key schedule and AddRoundKey.
- `FW/`: lookup-table data loaded by `$readmemh`.
- `TB/`: simulation-only testbench.
- `docs/`: explanation of algorithm, RTL, verification, and next engineering steps.
