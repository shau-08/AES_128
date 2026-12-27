# Project demo and technical discussion guide

This guide helps present the implementation clearly in a portfolio review or technical interview. Use it as a prompt for explaining the design in your own words; the strongest discussion will come from being able to derive and defend each choice.

## 1. A 45–60 second project introduction

> I implemented AES-128 encryption and decryption as separate Verilog RTL datapaths. The design includes the round transformations, inverse transformations, and the AES-128 key schedule. I wrote the transformations as individual modules, including the GF(2⁸) arithmetic for MixColumns and InvMixColumns. I then built a self-checking Vivado testbench and verified encryption, decryption, and round-trip behavior against three known-answer vectors, passing all nine checks. The current baseline is a fully unrolled combinational architecture; FPGA synthesis, timing analysis, and board validation are the next milestones.

## 2. Suggested demo sequence

1. **Start with the architecture diagram.** Explain that the repository has separate encryption and decryption top modules.
2. **Open `AES_Encryption_Top.v`.** Trace the initial AddRoundKey, nine full rounds, and final round without MixColumns.
3. **Open `AES_Decryption_Top.v`.** Explain the reverse round-key order and why the final inverse round omits InvMixColumns.
4. **Open `Key_Expansion.v`.** Show the 1408-bit packed round-key bus and explain the K0-to-K10 slice convention.
5. **Open `Mix_Columns.v` and `Inv_Mix_Columns.v`.** Explain `mul2`, `mul3`, reduction by `0x1B`, and how the inverse coefficients are composed.
6. **Run `AES_Architecture_TB.v`.** Show the independent encryption/decryption checks and the final 9/9 result.
7. **Be explicit about what remains.** Point to the portability, synthesis, STA, and FPGA roadmap items.

## 3. Topics worth being ready to derive

### Why is the reduction constant `0x1B`?

AES byte arithmetic is performed modulo `x^8 + x^4 + x^3 + x + 1` (`0x11B`). After an 8-bit left shift, the high-degree term is reduced by the lower eight bits of the polynomial, represented by `0x1B`.

### Why is `mul3(a) = mul2(a) XOR a`?

Because `0x03 = 0x02 XOR 0x01`, and addition in GF(2⁸) is XOR.

### Why does decryption use the round keys in reverse?

The inverse cipher undoes encryption's key additions in reverse order. With this repository's packed bus, K0 is the most-significant 128-bit slice and K10 is the least-significant slice.

### Why are the final rounds different?

The AES specification omits MixColumns from the final encryption round. The corresponding inverse final round omits InvMixColumns.

### What does “fully unrolled” mean here?

The generate loop elaborates nine copies of the middle-round hardware. It does not execute one round nine times over nine clock cycles. The current top has no round counter or pipeline registers.

### Does calling a Verilog function once or multiple times guarantee shared hardware?

No. Function reuse improves RTL organization, but synthesis determines whether logic is shared, duplicated, or restructured. Area and timing claims must come from reports.

### Why is a passing round-trip test not sufficient by itself?

Two matching implementation errors can sometimes cancel during an encrypt/decrypt round trip. That is why the testbench also compares encryption and decryption independently against expected known-answer values.

## 4. Be transparent about current limitations

- The testbench currently covers three vectors, not the full input/key space.
- S-box memory initialization uses machine-specific absolute paths in the checked-in source.
- No Vivado synthesis or implementation report is included in the current repository.
- No XDC timing constraints or measured clock frequency are included.
- No FPGA bitstream or physical-board demonstration is included.
- The implementation has not been hardened or evaluated against side-channel attacks.

Explaining these boundaries accurately is better engineering communication than overstating the maturity of the design.
