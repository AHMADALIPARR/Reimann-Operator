# APD-64 Failure-Mode: simp Stall under Non-Abelian AddGroup

This document records a deliberate failure scenario. It does not constitute verification.

## Residual goal (observed in prior CI)

When `grade_add` is stated over `[AddGroup α]` (not `[AddCommGroup α]`) and the odd branch uses only `simp [h, Pi.add_apply]`, the goal that remains is:

```
⊢ -b k + -a k = -a k + -b k
```

`neg_add` alone does not close it; `add_comm` (or `abel`) is required. Under a non-commutative addition the residual is unsolvable by the current simp set.

Current `main` strengthens the hypothesis to `[AddCommGroup α]` and closes the goal with `rw [neg_add]; abel`. That discharge is valid only for abelian groups.

## Inverted-debt holes (BQN-style fan-out)

Ladder: first 64 primes reversed, then null point 0.

Structural weight `w = 3 * (1 - 2*(p % 2))`.  
Inverted debt `d = -1` if `p = 0`, else `w - |p|`.

All 65 nodes carry non-zero inverted debt under this definition (status OPEN).  
Null sink: `H_null` (prime 0, parity_sign -1, weight 3, inverted_debt -1).

No hole is discharged by the present kernel. No formal receipt is issued.

Evidence or Silence.