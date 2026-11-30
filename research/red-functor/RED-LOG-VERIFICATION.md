<!-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0 -->
<!-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab -->

# RED Logarithmic Expression — Verification

**Date:** 2026-11-29.
**Interpreter:** CBQN (dzaima/CBQN, cloned 2026-11-29, `make` exit 0,
79/79 files, binary `BQN` 2,024,816 bytes, installed at
`~/workspace/.tools/bqn/bqn`).

## Authoritative mathematical specification

```
O_log(v) = ln(1 + |v| / c),   c = 2*pi*e
```

For a physical circuit representation the logarithmic argument must be
dimensionless. The reference voltage is:

```
Vref = 1 V
c = Vref * 2 * pi * e
O_log(v) = ln(1 + |v| / (Vref * 2 * pi * e))
```

With Vref = 1 V and v in volts, |v|/(Vref*2*pi*e) is dimensionless.
Numerically c = 2*pi*e = 17.079468445347132.

## Verified BQN implementation

File: `research/red-functor/olog-verified.bqn`.

```bqn
vref ← 1
pi ← 3.141592653589793
e ← 2.718281828459045
c ← vref×2×pi×e
Olog ← {•math.Log1p (|𝕩)÷c}
```

Notes on the BQN used (all verified by running CBQN; no glyph guessed):

- `•math.Log1p` is ln(1+x) (the C `log1p`). The `•math` field names
  are CAPITALIZED (`Log1p`, `Sin`, `Log2`, ...). The namespace display
  lowercases them, but the actual field is `Log1p`; `•math.log1p`
  (lowercase) does not work.
- `|` is absolute value for numbers (`|¯5` = 5).
- `×` is multiply, `÷` is divide.
- BQN naming: a lowercase first letter is a VALUE (`vref`, `pi`, `e`,
  `c`); an uppercase first letter is a FUNCTION (`Olog`). Using the
  wrong case gives "Role of the two sides in assignment must match"
  or "Double subjects".
- `⋆` (U+22C6) is power, NOT ASCII `*` (`*` is "Unknown character").
- `√` is square root.

## Verification (BQN vs independent C computation)

Independent check: a C program computing ln(1+x) via the atanh series
`ln(1+x) = 2*(y + y^3/3 + y^5/5 + ...)`, `y = x/(2+x)` — no libm
`log`/`log1p` used, so it is independent of BQN's `Log1p`.

| v | BQN Olog(v) | C series ln(1+\|v\|/c) | Match |
|---|---|---|---|
| 0 | 0 | 0.000000000000000 | exact |
| 1 | 0.05689988797576287 | 0.056899887975763 | 14 digits |
| -1 | 0.05689988797576287 | 0.056899887975763 | 14 digits (even: \|v\|) |
| 2 | 0.1107357399641827 | 0.110735739964183 | 14 digits |
| 10 | 0.46089875239285694 | 0.460898752392857 | 14 digits |

c = 17.079468445347132 in both. Agreement to 14–15 decimal places
(double precision). The BQN implementation is verified against the
mathematical specification.

## Status of the ADR's O_log BQN sketch

The ADR's sketch reads `O_log ← {⍟1+∣⊢÷2×π×⍴}`. Two problems,
both confirmed by running CBQN:

1. The last glyph is `⍴` U+2374 (rho/shape), not Euler's number e.
   The prose says 2πe but the code glyph is rho. It must be replaced
   by e (a literal `2.718281828459045`, or `•math.Expm1 1 + 1`).
   The `⍴` must NOT be guessed as e.
2. `⍟` (U+235F) did not behave as the log function in the CBQN
   contexts tested (bare `⍟` errors "Invalid 2-modifier use";
   `⍟2` produced no output). The verified implementation uses
   `•math.Log1p` instead, which is ln(1+x) directly and is verified
   above. Whether `⍟` is a valid log glyph in some other BQN
   dialect is NOT asserted here; the verified form does not depend
   on it.

**Mathematical validity and BQN implementation equivalence are kept
separate:** the math (O_log(v) = ln(1+|v|/(Vref*2πe))) is the
specification; the BQN above is one verified implementation of it.
The ADR sketch is NOT the verified implementation.

## Disposition

- O_log mathematical specification: ESTABLISHED (above).
- O_log BQN implementation: VERIFIED (above, `olog-verified.bqn`).
- ADR O_log sketch (`⍟`/`⍴`): NOT verified; the `⍴` glyph is wrong
  and `⍟` did not behave as log in CBQN. The ADR sketch should be
  replaced by the verified form, or the `⍴`→e fix applied and `⍟`
  re-verified, at Ahmad's direction.
- Vref = 1 V: SPECIFIED (makes the log argument dimensionless).

**Recorded:** 2026-11-29.
