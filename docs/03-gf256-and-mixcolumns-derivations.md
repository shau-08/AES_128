# 03 — GF(2^8), MixColumns, and InvMixColumns derivations

This document records the mathematical reasoning behind the arithmetic functions in the RTL. It is especially useful when revisiting the design later or explaining the implementation in a project review.

## 1. Why AES uses GF(2^8)

AES byte multiplication is performed in the finite field GF(2^8). A byte is treated as a polynomial with binary coefficients. The field uses the irreducible polynomial:

```text
m(x) = x^8 + x^4 + x^3 + x + 1
```

Its hexadecimal representation is `0x11B`.

Field addition is polynomial addition modulo 2, which is implemented as bitwise XOR. There are no carries in this addition.

## 2. Multiplication by 02 (`xtime`)

Multiplying a byte by `x` (hexadecimal 02) corresponds to a left shift. If the original most-significant bit is zero, the shifted result remains within eight bits. If the original most-significant bit is one, the shifted polynomial has an x^8 term and must be reduced modulo `m(x)`.

After dropping the ninth bit, the reduction byte is `8'h1B`:

```verilog
mul2 = {a[6:0], 1'b0} ^ (a[7] ? 8'h1B : 8'h00);
```

This is the `mul2` function used in both MixColumns modules.

## 3. Multiplication by 03

In GF(2^8), hexadecimal 03 is `02 XOR 01`. Therefore:

```text
03*a = (02*a) XOR a
```

The RTL implements:

```verilog
mul3 = mul2(a) ^ a;
```

This is a compact way to derive multiplication by 03 from multiplication by 02.

## 4. Forward MixColumns

For a column `[a0, a1, a2, a3]`, the forward matrix gives:

```text
b0 = 02*a0 XOR 03*a1 XOR a2 XOR a3
b1 = a0 XOR 02*a1 XOR 03*a2 XOR a3
b2 = a0 XOR a1 XOR 02*a2 XOR 03*a3
b3 = 03*a0 XOR a1 XOR a2 XOR 02*a3
```

Every multiplication and XOR is a GF(2^8) operation. The module writes these expressions directly for each of the four columns in the 128-bit state.

## 5. Deriving the inverse coefficients

The inverse matrix uses coefficients 09, 0B, 0D, and 0E. Define:

```text
02*a = mul2(a)
04*a = mul2(mul2(a))
08*a = mul2(mul2(mul2(a)))
```

The checked-in inverse module defines `mul8` as three successive `mul2` operations.

Now use XOR identities in the field:

### Coefficient 09

```text
09 = 08 XOR 01
09*a = 08*a XOR a
```

RTL function: `mul09(a) = mul8(a) ^ a`.

### Coefficient 0B

```text
0B = 08 XOR 03
0B*a = 08*a XOR 03*a
```

RTL function: `mul0B(a) = mul8(a) ^ mul3(a)`.

### Coefficient 0D

```text
0D = 08 XOR 05
05 = 03 × 03 in GF(2^8)
05*a = 03*(03*a)
0D*a = 08*a XOR mul3(mul3(a))
```

RTL function: `mul0D(a) = mul8(a) ^ mul3(mul3(a))`.

### Coefficient 0E

```text
0E = 08 XOR 06
06 = 03 × 02
06*a = 03*(02*a)
0E*a = 08*a XOR mul2(mul3(a))
```

Because multiplication in the field is commutative, `mul2(mul3(a))` produces `06*a`.

RTL function: `mul0E(a) = mul8(a) ^ mul2(mul3(a))`.

## 6. Inverse MixColumns equations

For input column `[a0, a1, a2, a3]`, the inverse matrix produces:

```text
b0 = 0E*a0 XOR 0B*a1 XOR 0D*a2 XOR 09*a3
b1 = 09*a0 XOR 0E*a1 XOR 0B*a2 XOR 0D*a3
b2 = 0D*a0 XOR 09*a1 XOR 0E*a2 XOR 0B*a3
b3 = 0B*a0 XOR 0D*a1 XOR 09*a2 XOR 0E*a3
```

The `Inv_Mix_Columns.v` concatenation implements these four equations for each of the four state columns.

## 7. Reuse versus hardware sharing

The functions make the source easier to understand and avoid manually repeating the same arithmetic derivation. For example, `mul09`, `mul0B`, `mul0D`, and `mul0E` all call `mul8`.

This is **source-level reuse**. It does not prove that the synthesized netlist shares one physical `mul8` circuit across all coefficient calculations. Synthesis may share, duplicate, or restructure logic based on optimization and timing goals. Confirm actual area and timing in synthesis reports.

## 8. Useful arithmetic checks

When writing focused tests for these functions, compare each function against independently calculated reference values or a trusted AES implementation. Also test both cases of `mul2`: inputs with MSB 0 and inputs with MSB 1, because the reduction path is only exercised in the latter case.
