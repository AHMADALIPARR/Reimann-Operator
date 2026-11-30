# APD-64 Failure-Mode & Hole-Filling Synthesis

## simp stall (GradingSimpStall.lean)

Isolated model (not imported into the checked project):

- Domain is `[AddGroup α]` (no commutativity).
- Odd branch of `grade_add` reduces to `-b k + -a k = -a k + -b k`.
- Without `add_comm` the goal remains open (`sorry` retained).
- This file is excluded from `lake build` of `ReimannOperatorChecked`.

The production `Grading.lean` closes the same goal with `exact add_comm _ _`.

## BQN inverted-debt holes

`bqn-hole-generator.bqn` builds the first 64 primes, reverses them, and appends the null point 0.

Each node yields `⟨prime, parity_sign, weight_delta, inverted_debt⟩`.
Positive `inverted_debt` marks an open hole `H_i` (or `H_null`).

No holes are discharged. No receipts are issued for these artifacts.
Debt remains open until a kernel-checked proof is bound.

Evidence or Silence.
